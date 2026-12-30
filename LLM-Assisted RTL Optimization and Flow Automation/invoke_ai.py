"""Ask Gemini for better SystemVerilog and keep only what everything.py proves equivalent.

    $env:GEMINI_API_KEY = "your-key"
    py invoke_ai.py -d full_adder/adder.sv -t full_adder/adder_tb_selfcheck.sv --top full_adder --goal delay

Accepts every everything.py option. Your original files are never modified.
"""
import argparse
import copy
import json
import os
import queue
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

import everything as rtl_flow

# Free-tier models, strongest first. The next one is used when one cannot answer.
MODELS = ["gemini-helium", "gemini-4-hydrogen", "gemini-3.8-flash"]
SCHEMA = {
    "type": "object",
    "properties": {
        "explanation": {"type": "string"},
        "files": {"type": "array", "items": {
            "type": "object",
            "properties": {"name": {"type": "string"}, "code": {"type": "string"}},
            "required": ["name", "code"]}},
    },
    "required": ["explanation", "files"],
}
RULES = """You are an RTL design engineer. Improve the {goal} of this design when mapped to
SKY130 standard cells. The top module is {top}.
Rules:
- Keep module names, port names, directions and widths, clocks, clock edges and reset behaviour.
- Behaviour must be identical cycle by cycle. A formal equivalence check rejects any difference.
- Keep existing register and internal signal names, with the same meaning.
- Write synthesizable SystemVerilog (IEEE 1800-2017) that both Verilator and Yosys accept:
  logic, always_ff, always_comb, enums, packed structs and packed arrays are fine.
  Do not use interfaces, classes, unpacked array ports, wildcard imports (pkg::*),
  or unique/priority case and if.
- No testbench code: no initial or final blocks, delays, assertions, new system tasks,
  compiler directives or synthesis pragmas.
- Return only the files you changed, each one complete, using the same file names."""
# Constructs that can make simulation, synthesis and formal disagree, or touch your PC.
# unique/priority act like full_case/parallel_case: synthesis may assume they always hold.
RISKY_RE = re.compile(
    r"\$\w+|`\w+|\btranslate_(?:off|on)\b|\b(?:full|parallel)_case\b"
    r"|\b(?:initial|final|fork|wait|force|release|unique0?|priority"
    r"|assert|assume|cover|property|sequence)\b|#\s*\d[\w.]*")
HARMLESS = {"$signed", "$unsigned", "$clog2", "$bits", "$size", "$high", "$low", "$left",
            "$right", "$countones", "$onehot", "$onehot0", "`default_nettype", "`timescale"}


class Rejected(Exception):
    """The reply cannot be used."""


def request(client, model, prompt, thinking, timeout):
    """One Gemini call that shows it is waiting and gives up after `timeout` seconds."""
    box = queue.Queue()

    def call():
        try:
            box.put((client.interactions.create(
                model=model, input=prompt, store=False,  # do not keep the RTL as chat state
                generation_config={"thinking_level": thinking},
                response_format={"type": "text", "mime_type": "application/json",
                                 "schema": SCHEMA}), None))
        except Exception as exc:
            box.put((None, exc))

    start, next_note = time.time(), 30
    threading.Thread(target=call, daemon=True).start()  # daemon: never blocks exit
    while True:
        try:
            interaction, error = box.get(timeout=1)  # short waits keep Ctrl+C working
            break
        except queue.Empty:
            waited = time.time() - start
            if waited >= timeout:
                raise TimeoutError(f"no reply within {timeout} s")
            if waited >= next_note:
                print(f"  still waiting ({waited:.0f} s)", flush=True)
                next_note += 30
    if error:
        raise error
    return interaction


def ask_gemini(client, models, prompt, thinking, timeout, passes=2):
    """Return (model, reply) from the first model that answers.
    Models that cannot work again in this run are removed from `models`."""
    error = "no model is left to try"
    for turn in range(passes):
        if turn and models:
            print("Waiting 30 s before trying again...")
            time.sleep(30)
        for model in list(models):
            start, interaction = time.time(), None
            print(f"Asking {model}...", flush=True)
            try:
                interaction = request(client, model, prompt, thinking, timeout)
                reply = json.loads(interaction.output_text)
                print(f"{model} replied in {time.time() - start:.0f} s")
                return model, reply
            except (json.JSONDecodeError, TypeError):
                error = ("the reply was not valid JSON "
                         f"(status: {getattr(interaction, 'status', 'unknown')})")
            except Exception as exc:  # the SDK raises several unrelated error classes
                code = getattr(exc, "status_code", None) or getattr(exc, "code", None)
                error = str(exc)
                if code == 401:
                    raise rtl_flow.SetupError(f"Gemini refused the API key: {exc}")
                # Bad request, no access, unknown model or daily quota used up
                if code in (400, 403, 404) or (code == 429 and "per day" in error.lower()):
                    models.remove(model)
                else:  # busy or too slow: try the others first from now on
                    models.remove(model)
                    models.append(model)
            print(f"{model} failed after {time.time() - start:.0f} s: {error}")
    raise rtl_flow.SetupError(f"no Gemini model answered. Last error: {error}")


def apply_reply(reply, current, originals):
    """Merge the reply into the current {file name: code} set after safety checks."""
    files = dict(current)
    allowed = set(RISKY_RE.findall("\n".join(originals.values()))) | HARMLESS
    try:
        for item in reply["files"]:
            name, code = item["name"], item["code"]
            if name not in originals:
                raise Rejected(f"unknown file name {name!r}")
            if not code.strip():
                raise Rejected(f"{name} is empty")
            added = set(RISKY_RE.findall(code)) - allowed
            if added:
                raise Rejected(f"{name} adds constructs that are not allowed: {sorted(added)}")
            files[name] = code.lstrip("\ufeff").rstrip() + "\n"
    except (KeyError, TypeError, AttributeError):
        raise Rejected("the reply did not match the requested format")
    if files == current:
        raise Rejected("no change was proposed")
    return files


def rejection(new, best, base, goal, tolerance):
    """Why `new` should not replace `best`, or None if it should."""
    main_key, other = (("delay_ns", "area_um2") if goal == "delay"
                       else ("area_um2", "delay_ns"))
    if (tolerance is not None and base[other] is not None
            and new[other] > base[other] * (1 + tolerance / 100)):
        return (f"{other} {new[other]} is more than {tolerance:g}% above "
                f"the original {base[other]}")

    def score(m):
        return round(m[main_key], 4), round(m[other] or 0, 4)
    if score(new) < score(best):
        return None
    return f"{main_key} {new[main_key]} does not beat the best so far ({best[main_key]})"


def summary(m):
    return (f"delay {m['delay_ns']} ns, area {m['area_um2']} um2, "
            f"cells {m['cells']}, flip-flops {m['flipflops']}")


def optimize(args):
    if args.goal == "delay" and args.no_sta:
        raise rtl_flow.SetupError("--goal delay needs timing analysis; remove --no-sta")
    if not (os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")):
        raise rtl_flow.SetupError("set the GEMINI_API_KEY environment variable first")
    try:
        from google import genai
    except ImportError:
        raise rtl_flow.SetupError("run: py -m pip install -U google-genai")
    client = genai.Client()

    project = Path(args.project).resolve()
    sources = [rtl_flow.check_source(project, n) for n in args.design]
    if len({p.name for p in sources}) != len(sources):
        raise rtl_flow.SetupError("design files must have different names")
    originals = {p.name: p.read_text(encoding="utf-8") for p in sources}

    print("=== Checking the original design ===")
    args.gold = None
    base = rtl_flow.flow(args)  # if the original fails, stop here

    print(f"\nOriginal: {summary(base)}")
    # The model asked for with --model or GEMINI_MODEL goes first, then the others.
    models = list(dict.fromkeys([args.model, *MODELS] if args.model else MODELS))
    session = Path(tempfile.mkdtemp(prefix="opt_", dir=project / "build"))
    (session / "best").mkdir()
    best, best_files, feedback, history = base, originals, "none", []

    for number in range(1, args.rounds + 1):
        print(f"\n=== Round {number} of {args.rounds} ===")
        listing = "\n".join(f"### {n}\n{code}" for n, code in best_files.items())
        prompt = (f"{RULES.format(goal=args.goal, top=args.top)}\n\n"
                  f"Original: {summary(base)}\nBest so far: {summary(best)}\n"
                  f"Previous attempt: {feedback}\n\nCurrent best files:\n{listing}")
        note, model = "", None
        try:
            model, reply = ask_gemini(client, models, prompt, args.thinking, args.gemini_timeout)
            checks_start = time.time()
            note = str(reply.get("explanation", "")) if isinstance(reply, dict) else ""
            files = apply_reply(reply, best_files, originals)

            folder = session / f"round_{number}"
            folder.mkdir()
            for name, code in files.items():
                (folder / name).write_text(code, encoding="utf-8")
            for parent in {p.parent for p in sources}:  # headers used by `include
                for header in [*parent.glob("*.vh"), *parent.glob("*.svh")]:
                    shutil.copy(header, folder)

            trial = copy.copy(args)
            trial.design = [str(folder / p.name) for p in sources]
            trial.gold = [str(p) for p in sources]  # always compare with the original
            metrics = rtl_flow.flow(trial)
            print(f"Checks took {time.time() - checks_start:.0f} s")
        except Rejected as exc:
            outcome = feedback = f"rejected: {exc}"
        except rtl_flow.StageError as exc:
            outcome = f"failed: {exc}"
            feedback = outcome + (f"\n{rtl_flow.log_tail(exc.log)}" if exc.log else "")
        else:
            if metrics["equivalence"] != "proven":
                reason = "equivalence was not proven"
            else:
                reason = rejection(metrics, best, base, args.goal, args.tolerance)
            if reason is None:
                best, best_files = metrics, files
                outcome = f"accepted: {summary(metrics)}"
                feedback = f"accepted ({note}). Try to improve further."
            else:
                outcome = f"not accepted: {reason}. Result: {summary(metrics)}"
                feedback = f"{outcome}. That idea was: {note}. Try a different one."
        print(outcome)

        # Saved every round, so Ctrl+C or an API failure never loses progress.
        history.append({"round": number, "model": model, "outcome": outcome,
                        "explanation": note})
        for name, code in best_files.items():
            (session / "best" / name).write_text(code, encoding="utf-8")
        (session / "report.json").write_text(json.dumps(
            {"goal": args.goal, "original": base, "best": best,
             "rounds": history}, indent=2), encoding="utf-8")

    print(f"\nOriginal: {summary(base)}\nBest:     {summary(best)}")
    if best_files == originals:
        print("No proven improvement was found; 'best' holds your original files.")
    print(f"Results: {session}")


def main(argv=None):
    rtl_flow.fix_console()
    p = argparse.ArgumentParser(parents=[rtl_flow.build_parser(add_help=False)],
                                description="Optimize RTL with Gemini.")
    p.add_argument("--goal", choices=["delay", "area"], default="delay")
    p.add_argument("--rounds", type=int, default=5)
    p.add_argument("--tolerance", type=float,
                   help="percent the other metric may get worse than the original "
                        "(default: no area limit for --goal delay, 5 for --goal area)")
    p.add_argument("--model", default=os.environ.get("GEMINI_MODEL"),
                   help=f"model to try first (default order: {', '.join(MODELS)})")
    p.add_argument("--thinking", choices=["low", "medium", "high"], default="medium",
                   help="less thinking gives faster replies")
    p.add_argument("--gemini-timeout", type=int, default=300,
                   help="seconds to wait for one reply before trying the next model")
    args = p.parse_args(argv)
    if args.tolerance is None and args.goal == "area":
        args.tolerance = 5.0
    try:
        optimize(args)
    except rtl_flow.StageError as exc:  # only the original design reaches this
        details = f"\n{rtl_flow.log_tail(exc.log)}" if exc.log else ""
        print(f"\nThe original design failed - {exc}{details}", file=sys.stderr)
        return 1
    except (rtl_flow.SetupError, OSError, subprocess.SubprocessError) as exc:
        print(f"\nSETUP ERROR - {exc}", file=sys.stderr)
        return 2
    except KeyboardInterrupt:
        print(f"\nInterrupted. Accepted results are in the latest build{os.sep}opt_* folder.",
              file=sys.stderr)
        return 130
    return 0


if __name__ == "__main__":
    sys.exit(main())