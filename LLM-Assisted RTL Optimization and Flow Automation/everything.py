"""RTL flow: lint -> simulate -> equivalence -> SKY130 synthesis -> gate sim -> timing.

    py everything.py -d full_adder/adder.sv -t full_adder/adder_tb_selfcheck.sv --top full_adder
    py everything.py -d new/adder.sv --gold full_adder/adder.sv -t full_adder/adder_tb_selfcheck.sv --top full_adder

Designs and testbenches are SystemVerilog (.sv; .v files also work). Verilator lints and
simulates them, Yosys checks equivalence and synthesizes, OpenSTA does timing.
On Windows, Yosys runs from OSS CAD Suite, while Verilator (with make and g++) and OpenSTA
run in Ubuntu under WSL. On Linux, every tool runs natively.
The testbench must print "TEST PASSED" only after every check has succeeded.
Exit codes: 0 passed, 1 design failed, 2 setup problem, 130 interrupted.
"""
import argparse
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
IS_WINDOWS = os.name == "nt"
MAX_LOG_BYTES = 20 * 1024 * 1024
MIN_VERILATOR = (5, 0)  # --binary and --timing
LIB_NAME = "sky130_fd_sc_hd__tt_025C_1v80.lib"
CELL = "sky130_fd_sc_hd__"
# Power-gating, probe and delay cells must not be picked for ordinary logic.
DONT_USE = " ".join(f"-dont_use {CELL}{p}*"
                    for p in ("lpflow", "probe", "dlygate", "dlymetal", "clkdly"))
# ABC ignores fanout unless it knows what drives and loads the logic (set_load is in fF).
ABC_CONSTRAINTS = f"set_driving_cell {CELL}inv_2\nset_load 33.44\n"
# Map, then buffer high-fanout nets (-p: flip-flop outputs and inputs too) and size the gates.
ABC_SCRIPT = "+strash;&get,-n;&dch,-f;&nf;&put;buffer,-p,-N,8;topo;upsize;dnsize"

FAIL_RE = re.compile(r"^[ \t]*(?:ERROR:|FATAL:|FAIL\b|FAILED\b|TEST FAILED|MISMATCH\b"
                     r"|%Error|%Fatal).*", re.M)
VERILATOR_ERROR_RE = re.compile(r"^%(?:Error|Fatal)\b.*", re.M)
VERILATOR_WARNING_RE = re.compile(r"^%Warning-[A-Z0-9_]+:.*", re.M)
WARNING_RE = re.compile(r"^(?!(?:Warning: )?ABC:).*\bwarning:.*", re.M | re.I)  # Yosys
LATCH_RE = re.compile(r"^Latch inferred for signal.*", re.M)
INCLUDE_RE = re.compile(r'^[ \t]*`include[ \t]+"([^"]+)"', re.M)
MODULE_RE = re.compile(r"^[ \t]*module[ \t]+(?:(?:static|automatic)[ \t]+)?"
                       r"([A-Za-z_][A-Za-z0-9_$]*)", re.M)
COMMENT_RE = re.compile(r"//[^\n]*|/\*.*?\*/", re.S)
DUMP_RE = re.compile(r"\$dump(?:file|vars)\b")
IDENTIFIER_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_$]*")
CRASH_CODES = {
    0xC0000135: "a DLL is missing; re-extract OSS CAD Suite",
    0xC0000005: "the tool crashed (access violation)",
    0xC00000FD: "the tool crashed (stack overflow)",
}


class SetupError(Exception):
    """Bad input or broken installation."""


class StageError(Exception):
    """The design or testbench failed a stage."""

    def __init__(self, stage, reason, log=None):
        super().__init__(f"{stage}: {reason}")
        self.stage, self.log = stage, log


# ---------------------------------------------------------------- tool handling

def suite_root():
    default = r"C:\oss-cad-suite" if IS_WINDOWS else str(Path.home() / "oss-cad-suite")
    return Path(os.environ.get("OSS_CAD_SUITE", default))


def tool_env(root):
    """Environment for the tools. On Windows, run the suite's environment.bat once."""
    if not IS_WINDOWS:
        env = os.environ.copy()
        if (root / "bin").is_dir():
            env["PATH"] = f"{root / 'bin'}{os.pathsep}{env.get('PATH', '')}"
        return env
    script = root / "environment.bat"
    if not script.is_file():
        if "OSS_CAD_SUITE" in os.environ:
            raise SetupError(f"environment.bat not found in {root}")
        return os.environ.copy()  # the tools may already be on PATH
    if " " in str(root):
        print(f"WARNING: spaces in the OSS CAD Suite path can break tools: {root}")
    done = subprocess.run(f'cmd.exe /u /d /s /c "call "{script}" >nul && set"',
                          capture_output=True, timeout=60)  # /u: UTF-16 output
    if done.returncode != 0:
        raise SetupError(f"environment.bat failed with exit code {done.returncode}")
    env = {}
    for line in done.stdout.decode("utf-16-le", "replace").splitlines():
        name, sep, value = line.partition("=")
        if sep and name:
            env[name.upper()] = value
    return env


def find_tool(name, root, env):
    exe = f"{name}.exe" if IS_WINDOWS else name
    if (root / "bin" / exe).is_file():
        return str(root / "bin" / exe)
    found = shutil.which(exe, path=env.get("PATH"))
    if not found:
        raise SetupError(f"{exe} not found. Set OSS_CAD_SUITE to your install folder.")
    return found


def linux_command(argv, args, cwd=None):
    """A command for a Linux tool: as it is on Linux, wrapped in wsl.exe on Windows."""
    if not IS_WINDOWS:
        return list(argv)
    where = ["--cd", str(cwd)] if cwd else []
    return ["wsl.exe", "-d", args.wsl_distro, *where, "-e", *argv]


def linux_path(text):
    """C:\\x\\y -> /mnt/c/x/y for WSL. Relative paths work as they are."""
    if IS_WINDOWS and re.match(r"[A-Za-z]:[\\/]", text):
        return f"/mnt/{text[0].lower()}/" + text[3:].replace("\\", "/")
    return text


def check_linux_tools(args, env):
    """Check that Verilator 5+, make, g++ (and OpenSTA) can run, before doing any work."""
    where = f"in WSL distro '{args.wsl_distro}'" if IS_WINDOWS else "on this computer"
    names = [args.verilator, "make", "g++"] + ([] if args.no_sta else [args.sta])
    probe = ('for t in "$@"; do command -v "$t" >/dev/null 2>&1 || '
             '{ echo "MISSING $t"; exit 3; }; done; "$1" --version')
    try:
        done = subprocess.run(linux_command(["sh", "-c", probe, "sh", *names], args),
                              capture_output=True, timeout=120, env=dict(env, WSL_UTF8="1"))
    except FileNotFoundError as exc:
        raise SetupError("wsl.exe not found: install WSL with Ubuntu" if IS_WINDOWS
                         else f"cannot run sh: {exc}") from exc
    out = (done.stdout + done.stderr).decode("utf-8", "replace")
    missing = re.search(r"^MISSING (.+)$", out, re.M)
    if missing:
        tool = missing.group(1).strip()
        if tool == args.sta:
            raise SetupError(f"OpenSTA '{tool}' not found {where}. Give its full Linux "
                             "path with --sta, or use --no-sta.")
        if tool == args.verilator:
            raise SetupError(f"Verilator '{tool}' not found {where}. On Ubuntu 24.04: "
                             "sudo apt install verilator make g++ (or give --verilator PATH).")
        raise SetupError(f"'{tool}' not found {where}; Verilator needs it to build "
                         "simulations: sudo apt install make g++")
    if done.returncode != 0:
        raise SetupError(f"cannot run tools {where}: {out.strip()[:300]}")
    version = re.search(r"Verilator (\d+)\.(\d+)", out)
    if not version or (int(version.group(1)), int(version.group(2))) < MIN_VERILATOR:
        found = version.group(0) if version else "an unknown version"
        raise SetupError(f"{found} found {where}; version 5.0 or newer is needed for "
                         "--binary and --timing. Ubuntu 22.04 ships 4.038: use Ubuntu 24.04, "
                         "build Verilator from source, or use OSS CAD Suite for Linux.")


def make_scratch(args, env):
    """A Linux folder for Verilator's build files. GNU make cannot build in a folder whose
    path has spaces, and inside WSL a Linux folder is also much faster than /mnt/c."""
    if not IS_WINDOWS:
        path = tempfile.mkdtemp(prefix="rtlflow_")
        if " " in path:
            shutil.rmtree(path, ignore_errors=True)
            raise SetupError(f"the temporary folder has spaces ({path}); "
                             "set TMPDIR to a folder without spaces")
        return path
    done = subprocess.run(linux_command(["mktemp", "-d", "/tmp/rtlflow_XXXXXX"], args),
                          capture_output=True, timeout=60, env=dict(env, WSL_UTF8="1"))
    path = done.stdout.decode("utf-8", "replace").strip()
    if done.returncode != 0 or not path.startswith("/tmp/rtlflow_"):
        raise SetupError(f"cannot create a temporary folder in WSL: {path or done.returncode}")
    return path


def remove_scratch(path, args, env):
    if not Path(path).name.startswith("rtlflow_"):
        return  # never delete anything else
    if IS_WINDOWS:
        subprocess.run(linux_command(["rm", "-rf", path], args), capture_output=True,
                       timeout=60, env=dict(env, WSL_UTF8="1"))
    else:
        shutil.rmtree(path, ignore_errors=True)


def kill_tree(proc):
    """Kill a tool and its children (yosys starts yosys-abc, Verilator starts make and g++)."""
    if IS_WINDOWS:
        subprocess.run(["taskkill", "/F", "/T", "/PID", str(proc.pid)], capture_output=True)
    else:
        try:
            os.killpg(proc.pid, signal.SIGKILL)
        except OSError:
            pass
    try:
        proc.kill()
    except OSError:
        pass


def describe_exit(code):
    if code < 0:
        return f"stopped by signal {-code}"
    hint = CRASH_CODES.get(code & 0xFFFFFFFF) if IS_WINDOWS else None
    return f"exit code 0x{code & 0xFFFFFFFF:08X}: {hint}" if hint else f"exit code {code}"


def run_tool(stage, cmd, log, cwd, env, timeout):
    """Run one tool. Return its combined output, or raise StageError."""
    problem = None
    with open(log, "wb") as sink:
        try:
            proc = subprocess.Popen(cmd, cwd=cwd, env=env, stdin=subprocess.DEVNULL,
                                    stdout=sink, stderr=subprocess.STDOUT,
                                    start_new_session=not IS_WINDOWS)
        except OSError as exc:
            raise SetupError(f"cannot start {cmd[0]}: {exc}") from exc
        deadline = time.monotonic() + timeout
        try:
            while proc.poll() is None and problem is None:
                if time.monotonic() > deadline:
                    problem = f"timed out after {timeout:g}s"
                elif os.fstat(sink.fileno()).st_size > MAX_LOG_BYTES:
                    problem = "too much output (runaway loop?)"
                else:
                    time.sleep(0.05)
        finally:  # also runs on Ctrl+C
            if proc.poll() is None:
                kill_tree(proc)
            proc.wait()

    if problem is None and log.stat().st_size > MAX_LOG_BYTES:
        problem = "too much output (runaway loop?)"
    if problem is None and proc.returncode != 0:
        problem = describe_exit(proc.returncode)
    if problem:
        raise StageError(stage, problem, log)
    return log.read_bytes().decode("utf-8", "replace").replace("\r\n", "\n")


def tail(text, lines):
    rows = text.rstrip().splitlines()
    skipped = [f"... {len(rows) - lines} earlier lines omitted ..."] if len(rows) > lines else []
    return "\n".join(skipped + rows[-lines:])


def log_tail(log, lines=40):
    with open(log, "rb") as f:
        f.seek(max(0, log.stat().st_size - 16_000))
        return tail(f.read().decode("utf-8", "replace"), lines)


def with_tool_message(exc, pattern, what):
    """Replace "exit code 1" with the tool's own first error line, when there is one."""
    if exc.log and exc.log.is_file():
        found = pattern.search(exc.log.read_bytes().decode("utf-8", "replace"))
        if found:
            return StageError(exc.stage, f"{what}: {found.group().strip()}", exc.log)
    return exc


# ---------------------------------------------------------------- file helpers

def check_source(project, name):
    path = (project / name).resolve()  # an absolute name replaces the project folder
    if not path.is_file():
        hint = ""
        if Path(f"{path}.txt").is_file():  # Explorer hides extensions by default
            hint = f" (found {path.name}.txt: show file extensions and rename it)"
        raise SetupError(f"file not found: {path}{hint}")
    if path.suffix not in (".v", ".sv"):
        raise SetupError(f"extension must be .sv or .v, in lowercase: {path}")
    data = path.read_bytes()
    if data.startswith((b"\xff\xfe", b"\xfe\xff", b"\xef\xbb\xbf")):
        raise SetupError(f"file has a byte-order mark; save as UTF-8 without BOM: {path}")
    if not data.strip():
        raise SetupError(f"file is empty (not saved?): {path}")
    return path


def as_arg(path, project):
    """Prefer relative paths, so spaces or Unicode in parent folders never matter."""
    try:
        return "./" + path.relative_to(project).as_posix()
    except ValueError:
        return str(path)


def quoted(text):
    """Quote a path for a Yosys script when it has spaces."""
    return f'"{text}"' if " " in text else text


def testbench_top(tb, override):
    """The testbench's top module: the one no other module in the file instantiates."""
    if override:
        if not IDENTIFIER_RE.fullmatch(override):
            raise SetupError(f"invalid testbench top name: {override!r}")
        return override
    text = COMMENT_RE.sub("", tb.read_text(encoding="utf-8", errors="replace"))
    names = list(dict.fromkeys(MODULE_RE.findall(text)))
    if not names:
        raise SetupError(f"no module found in the testbench {tb.name}")
    tops = [n for n in names
            if not re.search(rf"^[ \t]*{re.escape(n)}\s*(?:#\s*\(|[A-Za-z_]\w*\s*[(\[])",
                             text, re.M)]
    if len(tops) == 1:
        return tops[0]
    raise SetupError(f"cannot tell which testbench module is the top ({', '.join(names)}); "
                     "give it with --tb-top")


def lib_areas(lib):
    """Cell name -> area in um^2, read from the Liberty file."""
    areas = {}
    text = lib.read_text(encoding="utf-8", errors="replace")
    for chunk in re.split(r"(?m)^\s*cell\s*\(", text)[1:]:
        name = re.match(r'\s*"?([\w$]+)', chunk)
        area = re.search(r"(?m)^\s*area\s*:\s*([\d.]+)", chunk)
        if name and area:
            areas[name.group(1)] = float(area.group(1))
    return areas


def read_design(json_path, top):
    """Return (ports, clocks, is_sequential) from a Yosys JSON file."""
    module = json.loads(json_path.read_text(encoding="utf-8"))["modules"][top]
    ports = {n: (p["direction"], len(p["bits"])) for n, p in module["ports"].items()}
    names = {}
    for table in (module.get("netnames", {}), module["ports"]):  # port names win
        for name, net in table.items():
            for i, bit in enumerate(net["bits"]):
                names[bit] = name if len(net["bits"]) == 1 else f"{name}[{i}]"
    clocks, sequential = set(), False
    for cell in module["cells"].values():
        sequential |= bool(re.search(r"ff|latch|\$sr$|mem", cell["type"]))
        if "CLK" in cell["connections"]:
            edge = int(str(cell["parameters"].get("CLK_POLARITY", "1")), 2)
            clocks.add((names.get(cell["connections"]["CLK"][0], "?"), edge))
    return ports, clocks, sequential


# ---------------------------------------------------------------- the stages

class Run:
    def __init__(self, args, project, build, env, tools, tb_top, scratch):
        self.args, self.project, self.build = args, project, build
        self.env, self.tools, self.tb_top = env, tools, tb_top
        self.scratch = scratch  # Linux path for Verilator's object files

    def arg(self, path):
        return as_arg(path, self.project)

    def larg(self, path):
        """A path as a Linux tool sees it (inside WSL on Windows)."""
        return linux_path(self.arg(path))

    def tool(self, stage, cmd, timeout=None):
        return run_tool(stage, cmd, self.build / f"{stage}.log", self.project,
                        self.env, timeout or self.args.tool_timeout)

    def linux(self, stage, argv, timeout, cwd=None):
        """Run Verilator, a compiled simulation or OpenSTA (in WSL on Windows)."""
        cwd, log = cwd or self.project, self.build / f"{stage}.log"
        if not IS_WINDOWS:
            return run_tool(stage, argv, log, cwd, self.env, timeout)
        limit = max(1, int(timeout))  # 'timeout' also stops the Linux side if wsl.exe dies
        cmd = linux_command(["timeout", "-k", "5", str(limit), *argv], self.args, cwd)
        try:
            return run_tool(stage, cmd, log, self.project, dict(self.env, WSL_UTF8="1"),
                            limit + 30)
        except StageError as exc:
            if str(exc).endswith(("exit code 124", "exit code 137")):
                raise StageError(stage, f"timed out after {limit}s", log) from None
            raise

    def yosys(self, stage, commands):
        script = self.build / f"{stage}.ys"
        script.write_text("\n".join(commands) + "\n", encoding="utf-8")
        return self.tool(stage, [self.tools["yosys"], "-s", self.arg(script)])

    def read_commands(self, sources):
        """Yosys commands that read the sources in order. SystemVerilog goes to the slang
        frontend (built into Yosys 0.67+), all files at once so they can share packages."""
        dirs = " ".join(quoted(f"-I{self.arg(d)}") for d in dict.fromkeys(p.parent for p in sources))
        if any(p.suffix == ".sv" for p in sources):
            files = " ".join(quoted(self.arg(p)) for p in sources)
            return [f"read_slang --ignore-assertions --top {self.args.top} {dirs} {files}"]
        return [f"read_verilog -noassert -noassume {dirs} {quoted(self.arg(p))}" for p in sources]

    def warnings(self, stage, text, pattern=WARNING_RE):
        found = list(dict.fromkeys(pattern.findall(text)))
        for line in found:
            print("  " + line)
        if found and self.args.strict:
            raise StageError(stage, f"{len(found)} warning(s) with --strict",
                             self.build / f"{stage}.log")
        return found

    def lint(self, designs):
        """Verilator lint of the design files alone (-Wall without the file-name rule)."""
        includes = [f"-I{self.larg(d)}" for d in dict.fromkeys(p.parent for p in designs)]
        try:
            text = self.linux("lint", [
                self.args.verilator, "--lint-only", "-Wall", "-Wno-DECLFILENAME", "-Wno-fatal",
                "--timescale", "1ns/1ps", "--top-module", self.args.top, *includes,
                *map(self.larg, designs)], self.args.tool_timeout)
        except StageError as exc:
            raise with_tool_message(exc, VERILATOR_ERROR_RE, "Verilator") from None
        if not self.warnings("lint", text, VERILATOR_WARNING_RE):
            print("No lint warnings.")

    def simulate(self, label, sources, include_dirs, trace=False):
        """Build the testbench with Verilator, run it and judge it from its output.
        The simulation runs in the project folder, so files it writes (VCD) land there."""
        obj = f"{self.scratch}/{label}_obj"
        includes = [f"-I{self.larg(d)}" for d in dict.fromkeys(include_dirs)]
        try:
            self.linux(f"{label}_build", [
                self.args.verilator, "--binary", "--timing", "--assert", "-j", "0",
                "-Wno-fatal", "-Wno-lint", "-Wno-style", "--timescale", "1ns/1ps",
                # Uninitialized registers get random values, so a missing reset shows up.
                "--x-assign", "unique", "--x-initial", "unique", *(["--trace"] if trace else []),
                "--top-module", self.tb_top, "-Mdir", obj, "-o", "sim",
                *includes, *map(self.larg, sources)], self.args.tool_timeout)
        except StageError as exc:
            raise with_tool_message(exc, VERILATOR_ERROR_RE, "Verilator") from None

        stage = f"{label}_sim"
        try:
            text = self.linux(stage, [f"{obj}/sim", f"+verilator+seed+{self.args.seed}",
                                      "+verilator+rand+reset+2"], self.args.sim_timeout)
        except StageError as exc:
            raise with_tool_message(exc, VERILATOR_ERROR_RE, "simulation stopped") from None
        print(tail(text, 30))
        log = self.build / f"{stage}.log"
        bad = FAIL_RE.search(text)
        if bad:
            raise StageError(stage, f"testbench reported: {bad.group().strip()}", log)
        if self.args.pass_marker and self.args.pass_marker not in text:
            raise StageError(stage, f"no '{self.args.pass_marker}' line, so nothing "
                                    "proves the design is correct", log)

    def elaborate(self, side, sources):
        """Flatten one version of the design for checking."""
        top = self.args.top
        il, js = self.build / f"{side}.il", self.build / f"{side}.json"
        stage = f"elaborate_{side}"
        text = self.yosys(stage, [
            *self.read_commands(sources),
            f"hierarchy -check -top {top}", "proc", "flatten", "memory", "opt_clean",
            f"hierarchy -top {top}", "delete t:$scopeinfo",
            f"write_rtlil {self.arg(il)}", f"write_json {self.arg(js)}"])
        latch = LATCH_RE.search(text)
        if latch:
            raise StageError(stage, latch.group(), self.build / f"{stage}.log")
        return read_design(js, top)

    def equivalence(self, gold_info, new_info):
        (ports_g, clocks_g, seq_g), (ports_n, clocks_n, seq_n) = gold_info, new_info
        if ports_g != ports_n:
            raise StageError("equivalence", f"ports changed: {ports_g} became {ports_n}")
        if all(direction == "input" for direction, _ in ports_g.values()):
            raise StageError("equivalence", "there are no outputs to compare")
        # The formal engine does not model clock edges, so compare them here.
        if clocks_g != clocks_n:
            raise StageError("equivalence", f"clock or edge changed: {clocks_g} became {clocks_n}")
        top = self.args.top
        commands = [f"read_rtlil {self.arg(self.build / 'gold.il')}", f"rename {top} _gold_",
                    f"read_rtlil {self.arg(self.build / 'new.il')}", f"rename {top} _gate_"]
        if seq_g or seq_n:  # inductive proof; registers are matched by name
            commands += ["async2sync", "equiv_make _gold_ _gate_ equiv", "hierarchy -top equiv",
                         "equiv_simple -undef -seq 5", "equiv_induct -undef -seq 5",
                         "equiv_status -assert"]
        else:  # SAT proof over every possible input
            commands += ["miter -equiv -flatten -ignore_gold_x -make_outputs _gold_ _gate_ miter",
                         "hierarchy -top miter",
                         "sat -verify -prove trigger 0 -enable_undef -set-def-inputs "
                         "-show-ports miter"]
        self.yosys("equivalence", commands)
        print("Proven equivalent to the original.")

    def synthesize(self, sources, lib):
        top = self.args.top
        cells = self.build / "cells.lib"
        shutil.copyfile(lib, cells)
        netlist, js = self.build / "netlist.v", self.build / "netlist.json"
        constraints = self.build / "abc.constr"
        constraints.write_text(ABC_CONSTRAINTS, encoding="utf-8", newline="\n")
        text = self.yosys("synthesis", [
            *self.read_commands(sources),
            f"hierarchy -check -top {top}", f"synth -top {top} -flatten", "check -assert",
            f"read_liberty -lib {self.arg(cells)}",
            f"dfflibmap -liberty {self.arg(cells)} {DONT_USE}",
            f"abc -liberty {self.arg(cells)} {DONT_USE} "
            f"-constr {quoted(self.arg(constraints))} -script {ABC_SCRIPT}",
            "setundef -zero",
            f"hilomap -singleton -hicell {CELL}conb_1 HI -locell {CELL}conb_1 LO",
            "splitnets", "opt_clean -purge", "delete t:$scopeinfo",
            f"write_json {self.arg(js)}",
            f"write_verilog -noattr -noexpr -nohex -nodec {self.arg(netlist)}"])
        self.warnings("synthesis", text)
        log = self.build / "synthesis.log"
        if not netlist.is_file() or not js.is_file():
            raise StageError("synthesis", "yosys did not write the netlist", log)
        areas = lib_areas(cells)
        used = [c["type"] for c in
                json.loads(js.read_text(encoding="utf-8"))["modules"][top]["cells"].values()]
        unmapped = sorted(set(used) - set(areas))
        if unmapped:
            raise StageError("synthesis", f"cells not mapped to SKY130: {unmapped}", log)
        flops = sum(t.startswith((CELL + "df", CELL + "sdf", CELL + "edf")) for t in used)
        return netlist, {"cells": len(used), "flipflops": flops,
                         "area_um2": round(sum(areas[t] for t in used), 4)}

    def cell_models(self, netlist):
        """Verilog models of the cells the netlist uses, made from the Liberty file.

        Verilator cannot compile the PDK's own cell models (they use UDP tables), so the
        gate-level simulation uses each cell's function from the same Liberty file that
        synthesis and timing use."""
        top, models = self.args.top, self.build / "cell_models.v"
        self.yosys("cell_models", [
            f"read_liberty -ignore_miss_func -ignore_miss_dir {self.arg(self.build / 'cells.lib')}",
            f"read_verilog {self.arg(netlist)}", f"hierarchy -top {top}", f"delete {top}",
            f"write_verilog -noattr {self.arg(models)}"])
        if not models.is_file():
            raise StageError("cell_models", "yosys did not write the cell models",
                             self.build / "cell_models.log")
        return models

    def timing(self, ports, clocks, sdc):
        period, top = self.args.period, self.args.top
        if sdc:
            shutil.copyfile(sdc, self.build / "user.sdc")
            limits = ["read_sdc user.sdc"]
        else:
            names = sorted({name for name, _ in clocks})
            internal = [n for n in names if ports.get(n) != ("input", 1)]
            if internal:
                raise StageError("timing", f"generated clock {internal}: supply --sdc")
            limits = [f"create_clock -name c{i} -period {period} [get_ports {{{n}}}]"
                      for i, n in enumerate(names)]
            limits = limits or [f"create_clock -name c0 -period {period}"]  # virtual clock
            data = [n for n, (direction, _) in ports.items()
                    if direction == "input" and n not in names]  # not the clock itself
            if data:
                limits.append(f"set_input_delay 0 -clock c0 [get_ports {{{' '.join(data)}}}]")
            limits += ["set_output_delay 0 -clock c0 [all_outputs]",
                       "set_load 0.01 [all_outputs]"]
        (self.build / "sta.tcl").write_text("\n".join([
            "read_liberty cells.lib", "read_verilog netlist.v", f"link_design {top}", *limits,
            "report_checks -path_delay max -digits 4",
            "report_worst_slack -max -digits 4"]) + "\n", encoding="utf-8", newline="\n")
        text = self.linux("timing", [self.args.sta, "-no_splash", "-exit", "sta.tcl"],
                          self.args.tool_timeout, cwd=self.build)
        print(tail(text, 40))
        slack = re.search(r"worst slack(?:\s+max)?\s+(-?\d+(?:\.\d+)?)", text)
        if re.search(r"^Error", text, re.M) or not slack:
            raise StageError("timing", "OpenSTA error or no constrained path",
                             self.build / "timing.log")
        slack = float(slack.group(1))
        return {"worst_slack_ns": slack, "delay_ns": round(period - slack, 4)}


def flow(args):
    """Run every stage and return the metrics. Raises SetupError or StageError."""
    # The top name goes into Yosys and Tcl scripts, so it must be a plain identifier.
    if not IDENTIFIER_RE.fullmatch(args.top):
        raise SetupError(f"invalid top module name: {args.top!r}")
    if not (args.sim_timeout > 0 and args.tool_timeout >= 1 and args.period > 0):
        raise SetupError("timeouts and period must be positive")
    if args.seed < 0:
        raise SetupError("--seed must be 0 (random) or a positive number")

    project = Path(args.project).resolve()
    designs = [check_source(project, n) for n in args.design]
    gold = [check_source(project, n) for n in args.gold or []]
    tb = check_source(project, args.tb)
    if len(set(designs + [tb])) != len(designs) + 1:
        raise SetupError("a file was given twice (is the testbench listed as a design?)")
    tb_text = tb.read_text(encoding="utf-8", errors="replace")
    design_names = {p.name.lower() for p in designs}
    for included in INCLUDE_RE.findall(tb_text):
        if Path(included).name.lower() in design_names:
            raise SetupError(f'remove `include "{included}" from the testbench')
    tb_top = testbench_top(tb, args.tb_top)
    if tb_top == args.top:
        raise SetupError(f"the testbench top and the design top are both '{tb_top}'")

    pdk = (project / args.pdk).resolve()
    if (pdk / "SKY130_lib").is_dir():  # Explorer's "Extract All" nests the folder
        pdk = pdk / "SKY130_lib"
    lib = pdk / "lib" / LIB_NAME
    if not lib.is_file():
        raise SetupError(f"library file not found: {lib}")
    sdc = (project / args.sdc).resolve() if args.sdc else None
    if sdc and not sdc.is_file():
        raise SetupError(f"constraints file not found: {sdc}")

    root = suite_root()
    env = tool_env(root)
    tools = {"yosys": find_tool("yosys", root, env)}
    check_linux_tools(args, env)

    (project / "build").mkdir(exist_ok=True)
    build = Path(tempfile.mkdtemp(prefix="run_", dir=project / "build"))
    scratch = make_scratch(args, env)
    try:
        return stages(Run(args, project, build, env, tools, tb_top, scratch),
                      designs, gold, tb, tb_text, lib, sdc)
    finally:
        remove_scratch(scratch, args, env)


def stages(run, designs, gold, tb, tb_text, lib, sdc):
    args, build = run.args, run.build
    print("\n== Lint (Verilator) ==")
    run.lint(designs)

    print("\n== RTL simulation (Verilator) ==")
    run.simulate("rtl", designs + [tb], [p.parent for p in designs + [tb]],
                 trace=bool(DUMP_RE.search(COMMENT_RE.sub("", tb_text))))

    info = run.elaborate("new", designs)
    if gold:
        print("\n== Equivalence check ==")
        run.equivalence(run.elaborate("gold", gold), info)

    print("\n== SKY130 synthesis ==")
    netlist, metrics = run.synthesize(designs, lib)

    if not args.no_gls:
        print("\n== Gate-level simulation (Verilator) ==")
        run.simulate("gate", [netlist, run.cell_models(netlist), tb], [tb.parent])

    metrics.update(worst_slack_ns=None, delay_ns=None)
    if not args.no_sta:
        print("\n== Timing analysis ==")
        metrics.update(run.timing(info[0], info[1], sdc))

    metrics.update(equivalence="proven" if gold else "not checked", build=str(build))
    (build / "metrics.json").write_text(json.dumps(metrics, indent=2), encoding="utf-8")
    return metrics


def build_parser(add_help=True):
    p = argparse.ArgumentParser(add_help=add_help,
                                description="Verify, synthesize and time a SystemVerilog design.")
    p.add_argument("-d", "--design", nargs="+", required=True,
                   help="design file(s), in compile order")
    p.add_argument("-t", "--tb", required=True, help="testbench file")
    p.add_argument("--top", required=True, help="design top module")
    p.add_argument("--tb-top", help="testbench top module (found automatically)")
    p.add_argument("--gold", nargs="+", help="original design files to prove equivalence against")
    p.add_argument("--project", default=HERE)
    p.add_argument("--pdk", default="SKY130_lib", help="folder containing lib/")
    p.add_argument("--period", type=float, default=10.0, help="clock period in ns")
    p.add_argument("--sdc", help="your own constraints file (set --period to match it)")
    p.add_argument("--verilator", default=os.environ.get("VERILATOR_BIN", "verilator"),
                   help="Verilator command (inside WSL on Windows)")
    p.add_argument("--wsl-distro", default=os.environ.get("WSL_DISTRO", "Ubuntu"),
                   help="WSL distro with Verilator and OpenSTA (Windows only)")
    p.add_argument("--sta", default=os.environ.get("STA_BIN", "sta"),
                   help="OpenSTA command (inside WSL on Windows)")
    p.add_argument("--no-sta", action="store_true", help="skip timing analysis")
    p.add_argument("--no-gls", action="store_true", help="skip gate-level simulation")
    p.add_argument("--pass-marker", default="TEST PASSED", help='"" disables (not advised)')
    p.add_argument("--seed", type=int, default=1,
                   help="simulation random seed (0 = different every run)")
    p.add_argument("--sim-timeout", type=float, default=30)
    p.add_argument("--tool-timeout", type=float, default=300)
    p.add_argument("--strict", action="store_true", help="treat warnings as errors")
    return p


def fix_console():
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(errors="replace")  # old console code pages


def main(argv=None):
    fix_console()
    args = build_parser().parse_args(argv)
    try:
        m = flow(args)
    except StageError as exc:
        sys.stdout.flush()
        details = f"\n{log_tail(exc.log)}\nFull log: {exc.log}" if exc.log else ""
        print(f"\nFAIL - {exc}{details}", file=sys.stderr)
        return 1
    except (SetupError, OSError, subprocess.SubprocessError) as exc:
        sys.stdout.flush()
        print(f"\nSETUP ERROR - {exc}", file=sys.stderr)
        return 2
    except KeyboardInterrupt:
        print("\nInterrupted.", file=sys.stderr)
        return 130
    print(f"\nPASS - cells {m['cells']}, area {m['area_um2']} um2, delay {m['delay_ns']} ns, "
          f"equivalence {m['equivalence']}\nOutputs: {m['build']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())