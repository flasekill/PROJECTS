# RTL Optimizer AI Agent (Gemini + Verilator + Yosys + SKY130)

An AI agent that asks **Google Gemini** to rewrite SystemVerilog RTL for better **timing (delay)** or **area**, and keeps a change **only if open-source EDA tools prove it is correct and measure it as better**.

> **LLM proposes, the tools decide.** Every AI suggestion must pass Verilator lint and simulation, a **formal equivalence check** against your original design, synthesis to **SkyWater SKY130** standard cells, gate-level simulation and static timing analysis before it is accepted.

---

## Highlights

- **Complete RTL-to-netlist flow in one command** (`everything.py`): lint → RTL simulation → elaboration → formal equivalence (LEC) → SKY130 synthesis → gate-level simulation (GLS) → static timing analysis (STA) → `metrics.json`.
- **SystemVerilog with Verilator**: Verilator 5 lints the design (`-Wall`) and compiles the testbench with `--timing`, so `#` delays, `@(posedge clk)` and tasks work. Uninitialized registers start with random values, so a missing reset shows up as a failure.
- **Agentic optimization loop** (`invoke_ai.py`): Gemini proposes code, the flow verifies and measures it, and the result (or the exact tool error, such as Verilator's line and column) goes back to Gemini in the next round.
- **Formal safety net**: a SAT-based miter proof for combinational logic, or a k-step induction proof for sequential logic. AI output that changes behaviour is rejected.
- **Guardrails on AI output**: schema-constrained JSON replies, a whitelist of file names, and a block on constructs that can make simulation and synthesis disagree: `initial`/`final`, delays, new system tasks, compiler directives, `unique`/`priority`, `full_case`/`parallel_case`, `translate_off` and assertions.
- **Real PPA numbers**: area from the SKY130 Liberty file (µm²), critical-path delay from OpenSTA (ns), cell and flip-flop counts.
- **Your files are never modified.** Every run gets its own `build/run_*` folder; every optimization session gets a `build/opt_*` folder with each round's code, the best code and a JSON report.
- **Runs on Windows and Linux**: on Windows, Yosys runs from OSS CAD Suite while Verilator and OpenSTA run in WSL; on Linux every tool runs natively. Paths with spaces are handled.
- **Robust tool handling**: per-tool timeouts (enforced inside WSL too), a log-size cap against runaway `$display` loops, process-tree kill on Ctrl+C, tool error lines quoted in failure messages, and clear exit codes.

---

## How it works

```mermaid
flowchart TD
    A["Original RTL + self-checking testbench"] --> B["Baseline run of everything.py"]
    B --> C{"Round n of N"}
    C --> D["Prompt Gemini: rules + original and best metrics + best RTL + last feedback"]
    D --> E["JSON reply: explanation + changed files"]
    E --> F{"Guardrail checks (apply_reply)"}
    F -- rejected --> C
    F -- ok --> G["everything.py on candidate, gold = original RTL"]
    G -- "a stage failed (error log fed back)" --> C
    G -- "proven equivalent" --> H{"Better on goal and within tolerance?"}
    H -- no --> C
    H -- yes --> I["Becomes the new best"]
    I --> C
    C -- "all rounds done" --> J["build/opt_*/best + report.json"]
```

The verification and measurement flow (`everything.py`):

```
lint (Verilator) -> RTL sim (Verilator) -> elaborate (Yosys)
   -> equivalence check (Yosys SAT/induction, only with --gold)
   -> SKY130 synthesis (Yosys + ABC) -> gate-level sim (Verilator + cell models from the Liberty file)
   -> timing (OpenSTA) -> metrics.json
```

A full explanation of the scripts and the code flow is in [`PROJECT_EXPLANATION.txt`](PROJECT_EXPLANATION.txt).

---

## Repository layout

```
.
├── everything.py          # Verification + synthesis + timing flow (the "judge")
├── invoke_ai.py           # Gemini optimization agent (the "proposer"), uses everything.py
├── updated_synth.py       # Earlier version: Icarus sim -> generic synthesis -> GLS
├── full_synth.py          # Earlier version: PowerShell-driven sim + Yosys generic synthesis
├── compile+verify.py      # Earlier version: compile + simulate through PowerShell
├── compile.py             # First version: compile only
├── full_adder/
│   ├── adder.sv                 # Example design: 1-bit full adder (SystemVerilog)
│   ├── adder_tb_selfcheck.sv    # Self-checking testbench (prints TEST PASSED / TEST FAILED)
│   └── ...                      # Verilog versions and outputs of the earlier scripts
├── SKY130_lib/
│   └── lib/sky130_fd_sc_hd__tt_025C_1v80.lib   # Liberty timing/area library
├── imp commands/          # Setup notes, CLI option list, available Gemini models
└── achievements/          # Screenshots and the log of a full AI optimization session
```

---

## Requirements

| Tool | Used for | Notes |
|---|---|---|
| Windows 10/11 with WSL, or Linux | Host OS | On Windows, Verilator and OpenSTA run inside WSL |
| Python 3.10+ | Running the scripts | `py` launcher on Windows |
| [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) | Yosys | Default `C:\oss-cad-suite` (Windows) or `~/oss-cad-suite` (Linux), or set `OSS_CAD_SUITE`; Yosys on the PATH also works |
| [Verilator](https://github.com/verilator/verilator) **5.0 or newer**, `make`, `g++` | Lint, RTL and gate-level simulation | In WSL Ubuntu 24.04: `sudo apt install verilator make g++` (gives 5.020). Ubuntu 22.04 ships 4.038, which is too old |
| [OpenSTA](https://github.com/parallaxsw/OpenSTA) | Static timing analysis | `sta` on the PATH (inside WSL on Windows), or pass `--sta /full/path/sta` |
| SKY130 `sky130_fd_sc_hd` Liberty file | Synthesis, timing, gate-level cell models | Included in `SKY130_lib/lib/` (from the SkyWater open PDK) |
| `google-genai` Python package + Gemini API key | AI agent only | `py -m pip install -U google-genai` |

---

## Setup

1. **Install OSS CAD Suite** and extract it to `C:\oss-cad-suite` (a path without spaces). If you put it elsewhere:
   ```powershell
   setx OSS_CAD_SUITE "D:\tools\oss-cad-suite"
   ```
2. **Install Verilator, make and g++ in WSL Ubuntu**, and check the version is 5.0 or newer:
   ```powershell
   wsl -d Ubuntu -e sh -c "sudo apt update && sudo apt install -y verilator make g++"
   wsl -d Ubuntu -e verilator --version
   ```
3. **Install OpenSTA in WSL** and check it:
   ```powershell
   wsl -d Ubuntu -e sh -c "command -v sta"
   ```
   If your distro has another name (see `wsl -l -v`), pass `--wsl-distro <name>` or set `WSL_DISTRO`.
4. **Install the Gemini SDK and set your API key** (only needed for the AI agent):
   ```powershell
   py -m pip install -U google-genai
   setx GEMINI_API_KEY "your-key"
   ```
   Open a new terminal after `setx` so the variable is visible.
5. **Clone this repository** to a folder of your choice.

On Linux, install the same tools natively and run the scripts with `python3`.

---

## Usage

### 1. Verify, synthesize and time a design

```powershell
py everything.py -d full_adder/adder.sv -t full_adder/adder_tb_selfcheck.sv --top full_adder
```

(These are also the defaults, so `py everything.py` alone runs the full adder.)

Prove that a modified design is equivalent to the original, then measure it:

```powershell
py everything.py -d new/adder.sv --gold full_adder/adder.sv -t full_adder/adder_tb_selfcheck.sv --top full_adder
```

Example output (excerpt):

```
== Lint (Verilator) ==
No lint warnings.
== RTL simulation (Verilator) ==
TEST PASSED
== SKY130 synthesis ==
== Gate-level simulation (Verilator) ==
TEST PASSED
== Timing analysis ==
   0.4231    0.4231 v _0_/X (sky130_fd_sc_hd__xor3_1)
             9.5769   slack (MET)
PASS - cells 2, area 33.7824 um2, delay 0.4231 ns, equivalence not checked
```

### 2. Optimize a design with Gemini

```powershell
py invoke_ai.py -d full_adder/adder.sv -t full_adder/adder_tb_selfcheck.sv --top full_adder --goal delay --rounds 5
```

- `--goal delay` (default) aims for a shorter critical path; `--goal area` aims for less SKY130 cell area.
- The original design is always used as the equivalence reference (any `--gold` you pass is ignored).
- Results are saved after every round, so Ctrl+C or an API failure never loses accepted progress.
- A faster design is often bigger: if the other metric may grow by more than 5 %, raise `--tolerance`.

### Testbench contract

The flow decides pass/fail from the testbench output. Your testbench must:

- print `TEST PASSED` **only after every check has succeeded** (change the text with `--pass-marker`), as a plain string: Verilator prints `$display(ok ? "TEST PASSED" : "TEST FAILED")` as a number;
- print lines starting with `ERROR:`, `FAIL`, `FAILED`, `TEST FAILED` or `MISMATCH` on failure (`$error`/`$fatal` also fail the run);
- call `$finish` (simulations are stopped after `--sim-timeout` seconds);
- **not** `` `include `` the design file (the design is compiled alongside it);
- **not** override the design's parameters on the instance (`dut #(.N(8))`): the synthesized netlist has no parameters, so gate-level simulation would fail. Set the default parameter values in the design instead;
- drive the design's ports from separate signals or **packed** arrays (`logic [7:0][7:0] d`), not elements of an unpacked array (`logic [7:0] d [8]`): Verilator 5.020 does not pass writes to unpacked array elements through to module ports.

Good to know about Verilator:

- It is a 2-state simulator: there are no X or Z values, so `!== 'x` checks never fire. Uninitialized registers get random values (`--seed`, default 1), so a missing reset makes the test fail instead of hiding.
- `$dumpfile`/`$dumpvars` in the testbench produce a VCD of the RTL simulation in the project folder (the flow adds `--trace` automatically).
- The testbench's top module is found automatically; use `--tb-top` if the file has several top-level modules.
- `.v` files work too, as designs or testbenches (Yosys reads `.sv` files as SystemVerilog and `.v` files as Verilog).
- Yosys's SystemVerilog reader handles `logic`, `always_ff`/`always_comb`, enums, packed structs and packed arrays. It does not accept unpacked array ports, `import pkg::*` or concurrent assertions in the design, so keep those out of the synthesizable RTL (`pkg::NAME` works).

See `full_adder/adder_tb_selfcheck.sv` for an example.

### Options

`everything.py` (also accepted by `invoke_ai.py`):

| Option | Meaning | Default |
|---|---|---|
| `-d`, `--design` | Design file(s), in compile order | `full_adder/adder.sv` |
| `-t`, `--tb` | Testbench file | `full_adder/adder_tb_selfcheck.sv` |
| `--top` | Design top module | `full_adder` |
| `--tb-top` | Testbench top module | found automatically |
| `--gold` | Original design file(s) to prove equivalence against | off |
| `--project` | Project folder (file paths are relative to it) | folder of the script |
| `--pdk` | Folder containing `lib/` | `SKY130_lib` |
| `--period` | Clock period in ns | `10` |
| `--sdc` | Your own constraints file (set `--period` to match) | auto-generated |
| `--verilator` | Verilator command or full Linux path | `verilator` (or `VERILATOR_BIN`) |
| `--wsl-distro` | WSL distribution with Verilator and OpenSTA (Windows only) | `Ubuntu` (or `WSL_DISTRO`) |
| `--sta` | OpenSTA command or full Linux path | `sta` (or `STA_BIN`) |
| `--no-sta` | Skip timing analysis | off |
| `--no-gls` | Skip gate-level simulation | off |
| `--pass-marker` | Text the testbench must print | `TEST PASSED` |
| `--seed` | Simulation random seed (`0` = different every run) | `1` |
| `--sim-timeout` | Simulation time limit (s) | `30` |
| `--tool-timeout` | Time limit for other tools, including Verilator builds (s) | `300` |
| `--strict` | Treat lint and synthesis warnings as errors | off |

`invoke_ai.py` only:

| Option | Meaning | Default |
|---|---|---|
| `--goal` | `delay` or `area` | `delay` |
| `--rounds` | Number of Gemini attempts | `5` |
| `--tolerance` | How much (%) the other metric may get worse than the original | `5` |
| `--model` | Gemini model name | `gemini-4-hydrogen` (or `GEMINI_MODEL`) |

Exit codes: `0` passed, `1` design or testbench failed, `2` setup problem, `130` interrupted.

---

## Outputs

Each `everything.py` run creates `build/run_<random>/`:

| File | Content |
|---|---|
| `lint.log` | Verilator lint of the design files |
| `rtl_build.log`, `rtl_sim.log` | Verilator build and simulation of the RTL |
| `gate_build.log`, `gate_sim.log` | Verilator build and simulation of the synthesized netlist |
| `new.il`, `gold.il`, `*.json` | Elaborated designs used for the equivalence check |
| `equivalence.ys`, `equivalence.log` | The generated Yosys proof script and its result |
| `synthesis.ys`, `synthesis.log` | The generated SKY130 synthesis script and its log |
| `netlist.v`, `netlist.json` | Gate-level netlist using `sky130_fd_sc_hd__*` cells |
| `cell_models.v` | Verilog models of the used cells, generated from the Liberty file |
| `sta.tcl`, `timing.log` | OpenSTA script and critical-path report |
| `metrics.json` | Cells, flip-flops, area (µm²), worst slack and delay (ns), equivalence status |

Verilator's compiled objects go to a temporary Linux folder (`/tmp/rtlflow_*`) that is deleted after each run: GNU make cannot build in folders whose path contains spaces, and inside WSL a Linux folder is much faster than `/mnt/c`.

Each `invoke_ai.py` session creates `build/opt_<random>/` with `round_<n>/` (each candidate), `best/` (best proven code) and `report.json` (original and best metrics plus every round's outcome and Gemini's explanation).

---

## Case study: 1-bit full adder

```systemverilog
assign sum  = a ^ b ^ cin;
assign cout = (a & b) | (cin & (a ^ b));
```

| Stage | Result |
|---|---|
| Generic Yosys synthesis (`updated_synth.py`) | 5 cells: 3 × `$_NAND_`, 2 × `$_XOR_` |
| SKY130 mapping (`everything.py`) | 2 cells: `sky130_fd_sc_hd__xor3_1` (sum) + `sky130_fd_sc_hd__maj3_1` (cout) |
| Area | 33.7824 µm² |
| Critical path | `cin → xor3_1 → sum`, 0.4231 ns (slack 9.5769 ns at 10 ns; 0.7769 ns at 1.2 ns) |

**AI session (`gemini-4-hydrogen`, goal = delay, 5 rounds, run with the earlier Icarus flow)** — full log in [`achievements/log(ai_optimization).txt`](<achievements/log(ai_optimization).txt>):

| Round | Gemini's idea | Outcome |
|---|---|---|
| 1 | "Already optimal (xor3 + maj3)", no change | Rejected: no change proposed |
| 2 | `cout` as majority sum-of-products | Proven equivalent, not faster |
| 3 | `{cout, sum} = a + b + cin` | Proven equivalent, not faster |
| 4 | Majority form again | Proven equivalent, not faster |
| 5 | `sum` rebuilt from the carry with NAND/NOR logic | Proven equivalent, not faster |

All four rewrites were formally proven equivalent and mapped back to the same two cells, because Yosys/ABC restructures small logic into the same optimal mapping. The agent correctly kept the original. The full adder is the smoke test of the flow; larger designs (multi-bit adders, multipliers, ALUs, FSMs) are where architecture-level rewrites can pay off.

---

## Limitations and roadmap

- [ ] Benchmarks on larger designs (8–32-bit adders, multipliers, ALU, FIFO, FSMs) with a before/after table
- [ ] Sequential equivalence that allows state renaming and re-encoding (miter + reset + PDR as a fallback)
- [ ] Timing-driven technology mapping for the delay goal (`abc -D <period>`)
- [ ] Give Gemini the full history of tried ideas and the critical-path report, not only the last result
- [ ] More realistic STA: input slew / driving cells, hold checks, multiple corners, power reporting
- [ ] Option to use a local LLM, so proprietary RTL never leaves the machine

Notes:

- The sequential proof matches registers by name, so optimizations that rename, retime or re-encode registers are rejected by design.
- Gate-level simulation uses zero-delay cell models generated from the Liberty file, because Verilator cannot compile the PDK's own cell models (they use UDP tables). Timing is checked by OpenSTA, not by simulation.
- Verilator is 2-state, so X-propagation problems are not simulated; random initial values catch missing resets instead.

---

## Project history

The flow was built up step by step; the earlier scripts are kept for reference:

1. `compile.py` — compile a Verilog file with Icarus through PowerShell.
2. `compile+verify.py` — compile design + testbench and run the simulation.
3. `full_synth.py` — add Yosys generic synthesis and a statistics report.
4. `updated_synth.py` — rewrite without PowerShell: per-run build folders, timeouts, pass/fail detection, latch and warning checks, gate-level simulation.
5. `everything.py` — add SKY130 technology mapping, formal equivalence checking and OpenSTA timing.
6. `invoke_ai.py` — add the Gemini optimization agent on top.
7. Move to SystemVerilog and Verilator: lint stage, Verilator RTL and gate-level simulation, Liberty-derived cell models, native Linux support.

---

## Acknowledgements

- [Verilator](https://github.com/verilator/verilator) — lint and simulation
- [Yosys](https://github.com/YosysHQ/yosys) and [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) — synthesis and formal equivalence
- [OpenSTA](https://github.com/parallaxsw/OpenSTA) — static timing analysis
- [Icarus Verilog](https://github.com/steveicarus/iverilog) — simulation in the earlier scripts
- [SkyWater SKY130 PDK](https://github.com/google/skywater-pdk) — `sky130_fd_sc_hd` standard-cell library (Apache 2.0)
- [Google Gemini API](https://ai.google.dev/) — RTL suggestions
