# LLM-Assisted RTL Optimization and Flow Automation (Gemini + Verilator + Yosys + SKY130)

**Author:** Aditya Harsh Pathak, M.Tech (Microelectronics & VLSI), IIITDM Kancheepuram

A one-command RTL flow (lint, simulation, synthesis, gate-level simulation, timing) and an AI agent that asks **Google Gemini** to rewrite SystemVerilog for better **delay** or **area**. A rewrite is kept **only if open-source EDA tools show it is correct and measure it as better**.

> **The LLM proposes, the tools decide.**

---

## Results at a glance

All timing and area numbers are **pre-layout** on SkyWater SKY130 (`sky130_fd_sc_hd`, typical corner).

| Design | What was done | Delay | Area | Cells |
|---|---|---|---|---|
| `max8` original | Baseline | 8.28 ns | 1,969 µm² | 278 |
| `max8` AI-optimized | Gemini rewrite, proven equivalent | **1.76 ns (4.7× faster)** | 3,328 µm² (+69%) | 526 |
| RV32I single-cycle | RTL flow | 9.20 ns (about 109 MHz) | 65,613 µm² | 5,724 |
| RV32I 5-stage pipeline | RTL flow | 8.73 ns (about 115 MHz) | 81,847 µm² | 8,006 |

---

## Highlights

- **Complete RTL-to-netlist flow** (`everything.py`): lint → RTL simulation → elaboration → equivalence check → SKY130 synthesis → gate-level simulation → static timing analysis → `metrics.json`.
- **AI optimization loop** (`invoke_ai.py`): Gemini proposes code, the flow verifies and measures it, and the result or tool error is fed back in the next round.
- **Formal safety net**: a SAT-based proof for combinational logic, or a k-step induction proof for sequential logic.
- **Guardrails on AI output**: schema-constrained JSON replies, a whitelist of file names, and a block on newly added constructs that can make simulation and synthesis disagree.
- **Model fallback**: if a Gemini model is busy, out of quota or too slow, the next one is tried.
- **Timing-aware synthesis**: high-fanout nets are buffered and gates are resized.
- **Original files are never modified.** Each run gets its own `build/` folder.

---

## How it works

```mermaid
flowchart TD
    A["Original RTL + self-checking testbench"] --> B["Baseline run of everything.py"]
    B --> C{"Round n of N"}
    C --> D["Prompt Gemini: rules + metrics + best RTL + last feedback"]
    D --> E["JSON reply: explanation + changed files"]
    E --> F{"Guardrail checks"}
    F -- rejected --> C
    F -- ok --> G["everything.py on candidate, reference = original RTL"]
    G -- "a stage failed (log fed back)" --> C
    G -- "proven equivalent" --> H{"Better on the goal and within limits?"}
    H -- no --> C
    H -- yes --> I["Becomes the new best"]
    I --> C
    C -- "all rounds done" --> J["build/opt_*/best + report.json"]
```

---

## Project 1: AI optimization of `max8`

`max8` is a combinational block that returns the largest of eight unsigned 8-bit inputs.

| Step | Delay | Area | Cells | Outcome |
|---|---|---|---|---|
| Original | 8.28 ns | 1,969 µm² | 278 | Baseline |
| Round 1 | 4.12 ns | 2,091 µm² | 286 | Accepted |
| Round 2 | 2.06 ns | 4,760 µm² | 743 | Accepted |
| Round 3 | — | — | — | **Rejected:** testbench found 9,676 errors |
| Round 4 | **1.76 ns** | 3,328 µm² | 526 | Accepted (best) |
| Round 5 | — | — | — | Not run: model unavailable (HTTP 503) |

**What this shows**

- Round 3 was a wrong design, and the flow caught it in simulation before it could be accepted.
- Every accepted design was formally proven equivalent to the original.
- There is a clear area/delay trade-off: round 1 is **2× faster for only 6% more area**, while round 4 is 4.7× faster for 69% more area.
- With `--goal delay`, area is not limited unless `--tolerance` is given.

```powershell
py invoke_ai.py -d max8/max8.sv -t max8/max8_tb_selfcheck.sv --top max8 --goal delay
```

---

## Project 2: RV32I RISC-V processor

Two cores in SystemVerilog that share one package, ALU, decoder, immediate generator, load/store unit, branch unit and register file.

### Architecture

| | Single-cycle | 5-stage pipeline |
|---|---|---|
| Stages | 1 | IF, ID, EX, MEM, WB |
| Data hazards | None | EX/MEM and MEM/WB forwarding, 1-cycle load-use stall |
| Control hazards | None | Predict not taken, 2-cycle flush on taken branches and jumps |
| Register file | Normal read | Write-back bypass |
| Memory interface | Separate instruction and data ports, external memories | Same |

### Verification

- **Single-cycle:** self-checking testbench with directed tests and 20,000 random instructions, run in RTL simulation. It reads the register file hierarchically, so gate-level simulation is skipped (`--no-gls`).
- **Pipeline:** a reference model in the testbench predicts, cycle by cycle, what must retire and what must appear on the data bus. It ran 102 programs and 23,639 instructions.
- The pipeline testbench uses only top-level ports. Gate-level simulation passed on the netlist produced before buffering was added.

### Synthesis results

| | Single-cycle | 5-stage pipeline |
|---|---|---|
| Delay before buffering | 16.98 ns | 19.96 ns |
| Delay after buffering and sizing | 9.20 ns | 8.73 ns |
| Area before → after | 61,346 → 65,613 µm² | 76,618 → 81,847 µm² |
| Cells after | 5,724 | 8,006 |
| Slack at 10 ns | +0.80 ns | +1.27 ns |

**Debugging story:** the pipeline first failed timing at 19.96 ns. The report showed three small gates taking about 18 ns, a sign of very high fanout. Adding buffering and gate sizing to the ABC step reduced critical-path delay by 56% for the pipeline and 46% for the single-cycle core, at about 7% more area.

### Engineering trade-off

The pipeline's clock is only about 5% faster than the single-cycle core's. On the random test programs its CPI is about 1.15, so with this timing model it is **not** faster per instruction.

The timing run does not include memory access time. With real memories, the single-cycle core must fit instruction fetch and data access into one clock, while the pipeline places them in different stages. Balancing the pipeline stages is the next step.

### Run it

```powershell
# Single-cycle
py everything.py `
  -d riscv/rtl/rv32i_pkg.sv riscv/rtl/rv32i_alu.sv riscv/rtl/rv32i_branch_unit.sv riscv/rtl/rv32i_decoder.sv riscv/rtl/rv32i_imm_gen.sv riscv/rtl/rv32i_lsu.sv riscv/rtl/rv32i_regfile.sv riscv/rtl/rv32i_single_cycle_top.sv `
  -t riscv/tb/rv32i_single_cycle_top_tb_selfcheck.sv `
  --top rv32i_single_cycle_top `
  --no-gls

# 5-stage pipeline
py everything.py `
  -d riscv_pipe/rtl/rv32i_pkg.sv riscv_pipe/rtl/rv32i_alu.sv riscv_pipe/rtl/rv32i_branch_unit.sv riscv_pipe/rtl/rv32i_decoder.sv riscv_pipe/rtl/rv32i_hazard_unit.sv riscv_pipe/rtl/rv32i_imm_gen.sv riscv_pipe/rtl/rv32i_lsu.sv riscv_pipe/rtl/rv32i_regfile.sv riscv_pipe/rtl/rv32i_pipe_top.sv `
  -t riscv_pipe/tb/rv32i_pipe_top_tb_selfcheck.sv `
  --top rv32i_pipe_top
```

---

## Requirements

| Tool | Used for |
|---|---|
| Windows 10/11 with WSL, or Linux | Host. On Windows, Verilator and OpenSTA run inside WSL |
| Python 3.10+ | Running the scripts |
| [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) with Yosys 0.67 or newer | Synthesis and equivalence (`read_slang` is used for SystemVerilog). Set `OSS_CAD_SUITE` if it is not in the default folder |
| Verilator 5.0 or newer, `make`, `g++` | Lint and simulation |
| [OpenSTA](https://github.com/parallaxsw/OpenSTA) | Static timing analysis |
| SKY130 Liberty file in `SKY130_lib/lib/` | Synthesis, timing and gate-level cell models |
| `google-genai` package and a Gemini API key | AI agent only |

```powershell
py -m pip install -U google-genai
setx GEMINI_API_KEY "your-key"   # then open a new terminal
```

---

## Testbench rules

- Print `TEST PASSED` only after every check has succeeded.
- On failure, print a line starting with `ERROR:`, `FAIL` or `MISMATCH`.
- Call `$finish`, and do not `` `include `` the design file.
- For gate-level simulation, use only top-level ports and do not override the top module's parameters.

---

## Options

`-d`, `-t` and `--top` are required.

| Option | Meaning | Default |
|---|---|---|
| `-d`, `--design` | Design files, packages first | required |
| `-t`, `--tb` | Testbench file | required |
| `--top` | Design top module | required |
| `--gold` | Original design to prove equivalence against | off |
| `--period` | Clock period in ns | `10` |
| `--sdc` | Your own timing constraints | auto-generated |
| `--no-gls` / `--no-sta` | Skip gate-level simulation / timing | off |
| `--strict` | Treat warnings as errors | off |
| `--sim-timeout` / `--tool-timeout` | Time limits in seconds | `30` / `300` |

`invoke_ai.py` only:

| Option | Meaning | Default |
|---|---|---|
| `--goal` | `delay` or `area` | `delay` |
| `--rounds` | Number of attempts | `5` |
| `--tolerance` | Allowed worsening (%) of the other metric | no limit for delay, `5` for area |
| `--model` | Model to try first | `gemini-helium`, then `gemini-4-hydrogen`, `gemini-3.8-flash` |
| `--thinking` | `low`, `medium` or `high` | `medium` |
| `--gemini-timeout` | Seconds to wait for one reply | `300` |

Run `py everything.py -h` or `py invoke_ai.py -h` for the full list. Exit codes: `0` passed, `1` design or testbench failed, `2` setup problem, `130` interrupted.

---

## Outputs

- `build/run_*`: logs, the synthesized netlist (`netlist.v`), the timing report (`timing.log`) and `metrics.json`.
- `build/opt_*`: each round's code, the best code and `report.json`.

---

## Limitations and next steps

**Flow**

- Timing is pre-layout with an ideal clock and no wire delay, and checks setup only (no hold).
- No SRAM mapping, so memories inside a design become flip-flops.
- The sequential equivalence proof matches registers by name, so retiming and state re-encoding are rejected.
- Designs sent to the AI leave your machine, so do not use proprietary RTL on a free tier.

**Processor**

- No CSRs, interrupts or exceptions. `ECALL`, `EBREAK` and illegal instructions only raise a flag.
- Misaligned jump targets are not detected, and `FENCE` is a no-op.
- Memories must respond in the same cycle.

**Next**

- Run the official `riscv-tests` and compiled C programs.
- Rerun gate-level simulation on the latest netlists.
- Add branch prediction and balance the pipeline stages.

---

## Acknowledgements

[Verilator](https://github.com/verilator/verilator), [Yosys](https://github.com/YosysHQ/yosys), [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build), [OpenSTA](https://github.com/parallaxsw/OpenSTA), the [SkyWater SKY130 PDK](https://github.com/google/skywater-pdk) (Apache 2.0) and the [Google Gemini API](https://ai.google.dev/).
