# RV32I CPU (Single-Cycle & 5-Stage Pipelined)

Synthesizable SystemVerilog implementation of the **RISC-V RV32I Base Integer Instruction Set** (40 instructions), sharing a single modular datapath and control package across **two top-level cores**:

1. **`rv32i_single_cycle_top`** — Single-cycle RV32I processor
2. **`rv32i_pipe_top`** — 5-stage pipelined RV32I processor (`IF` → `ID` → `EX` → `MEM` → `WB`) with full data forwarding, register-file write-back bypass, load-use hazard stalling, and EX-stage branch/jump flushing

---

## Features

- **Full RV32I Base ISA** (`OP_LUI`, `OP_AUIPC`, `OP_JAL`, `OP_JALR`, `OP_BRANCH`, `OP_LOAD`, `OP_STORE`, `OP_IMM`, `OP_REG`, `OP_MISC_MEM`, `OP_SYSTEM`):
  - **Arithmetic & Logic (R-Type / I-Type):** `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`, `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI`
  - **Upper Immediates:** `LUI`, `AUIPC`
  - **Branches:** `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`
  - **Jumps:** `JAL`, `JALR` (target LSB cleared per spec)
  - **Loads:** `LB`, `LH`, `LW`, `LBU`, `LHU` (with sign/zero extension)
  - **Stores:** `SB`, `SH`, `SW` (with byte-lane strobes `dmem_wstrb`)
  - **Memory Ordering & System:** `FENCE` (treated as NOP), `ECALL`, `EBREAK` (status outputs / simulation halt hooks)
  - **Error Detection:** Flags `illegal_inst` for reserved/unsupported encodings (including M-extension `funct7 = 7'b000_0001`) and `misaligned` for unaligned halfword/word accesses (suppressing `dmem_re`, `dmem_we`, and load write-back).
- **Pipeline Hazard Handling (`rv32i_pipe_top`):**
  - `EX/MEM` → `EX` and `MEM/WB` → `EX` operand forwarding (`EX/MEM` takes priority; `x0` is never forwarded).
  - Return-address forwarding for `JAL`/`JALR` (`ex_mem_q.pc_plus4` selected whenever `ex_mem_q.wb_sel == WB_PC4`).
  - Parameterized register file write-back bypass (`WB_BYPASS = 1'b1` in pipeline, `1'b0` in single-cycle).
  - Single-cycle load-use stall (`stall_if`, `stall_id`, `flush_id_ex`) gated by `uses_rs1`/`uses_rs2` to avoid false stalls on `LUI`, `AUIPC`, `JAL`, and I-type immediates.
  - Branch/jump resolution in `EX` with 2-cycle flush (`flush_if_id`, `flush_id_ex`); redirects take priority over load-use stalls.
  - `retired` output pin pulses high when a valid instruction reaches `WB`.
- **Synthesis & Timing-Oriented Design:**
  - `ALU_PASS_B` keeps both ALU operand muxes strictly 2:1 (`op_a_sel_e`, `op_b_sel_e`) and bypasses the adder carry chain on `LUI`.
  - Control enum encodings mirror instruction bitfields (`alu_op_e` ↔ `{funct7[5], funct3}`, `mem_size_e` ↔ `funct3[1:0]`, `mem_unsigned` ↔ `funct3[2]`) to minimize decoder logic.
  - Shared 33-bit adder/subtractor for `ADD`, `SUB`, `SLT`, and `SLTU` in the ALU; single comparator with MSB XOR key for signed/unsigned branches.
  - Reset/flush clears only valid and control fields (`CTRL_NOP`, `reg_we`, `mem_re`, `mem_we`), leaving wide data registers reset-free to reduce fanout and area.

---

## Architecture Overview

### 5-Stage Pipeline (`rv32i_pipe_top`)

```text
  ┌─────┐    ┌───────┐    ┌────────┐    ┌───────┐    ┌─────┐
  │ IF  │───▶│  ID   │───▶│   EX   │───▶│  MEM  │───▶│ WB  │
  │ PC  │    │ Dec   │    │  ALU   │    │  LSU  │    │ Mux │
  │ IMEM│    │ ImmGen│    │ Branch │    │ DMEM  │    │     │
  │     │    │RegFile│◀───┼────────┼────┼───────┼────┘     │ (WB_BYPASS = 1)
  └─────┘    └───────┘    └────────┘    └───────┘
     ▲           ▲         ▲   ▲   │
     │ stall_if  │stall_id │   │   └─ ex_pc_redirect / flush_if_id / flush_id_ex
     └───────────┴─────────┴───┴───── rv32i_hazard_unit (FWD_EX_MEM, FWD_MEM_WB)
```

### Module Summary

| File | Description |
| :--- | :--- |
| `rtl/rv32i_pkg.sv` | Shared parameters (`XLEN=32`, `REG_COUNT=32`, `RESET_PC`), opcodes, `funct3`/`funct7` constants, control enums, `ctrl_t`, `CTRL_NOP`, and pipeline stage structs (`if_id_t`, `id_ex_t`, `ex_mem_t`, `mem_wb_t`). **Must be compiled first.** |
| `rtl/rv32i_decoder.sv` | Combinational RV32I instruction decoder producing `ctrl_t`, including `uses_rs1`, `uses_rs2`, `is_ecall`, `is_ebreak`, and `illegal`. |
| `rtl/rv32i_imm_gen.sv` | Immediate generator for `I`, `S`, `B`, `U`, and `J` instruction formats with sign/zero extension. |
| `rtl/rv32i_regfile.sv` | 32 × 32-bit register file (`x0` hardwired to `0`, synchronous write, combinational dual read) with parameter `WB_BYPASS`. |
| `rtl/rv32i_alu.sv` | Combinational ALU (`a`, `b`, `alu_op`, `result`) with unified adder/subtractor for `ADD`/`SUB`/`SLT`/`SLTU`, logic ops, shifts, and `ALU_PASS_B`. |
| `rtl/rv32i_branch_unit.sv` | Evaluates `BEQ`–`BGEU` using a shared signed/unsigned comparator, generates `pc_redirect` for taken branches/`JAL`/`JALR`, and clears target LSB on `JALR`. |
| `rtl/rv32i_lsu.sv` | Word-aligns `dmem_addr`, checks alignment, generates byte-lane `dmem_wstrb`/`dmem_wdata` for stores, and aligns/extends `load_data` for loads. |
| `rtl/rv32i_hazard_unit.sv` | Combinational forwarding (`EX/MEM` > `MEM/WB`), load-use stall detection, and EX-stage branch/jump flush control. |
| `rtl/rv32i_single_cycle_top.sv` | Single-cycle core top level (`WB_BYPASS = 0`). |
| `rtl/rv32i_pipe_top.sv` | 5-stage pipelined core top level (`WB_BYPASS = 1`) with `IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB` registers and `retired` output. |

### Top-Level Memory Interface

Both cores expose a simple separate instruction/data memory interface (no internal memories):

- **Instruction Memory:** `imem_addr[31:0]` (output), `imem_rdata[31:0]` (input)
- **Data Memory:** `dmem_addr[31:0]` (word-aligned output), `dmem_re`, `dmem_we`, `dmem_wstrb[3:0]`, `dmem_wdata[31:0]` (outputs), `dmem_rdata[31:0]` (input)
- **Status / Trap Signals:** `ecall`, `ebreak`, `illegal_inst`, `misaligned` (plus `retired` on `rv32i_pipe_top`)

> **Timing note:** In `rv32i_pipe_top`, `dmem_addr`, `dmem_re`, `dmem_we`, `dmem_wstrb`, and `dmem_wdata` are driven from `ex_mem_q` (MEM stage), and `dmem_rdata` is expected combinational/same-cycle for capture into `mem_wb_q`.

---

## Repository Structure

```text
rv32i-cpu/
├── rtl/                                     # Active synthesizable SystemVerilog RTL
│   ├── rv32i_pkg.sv
│   ├── rv32i_alu.sv
│   ├── rv32i_branch_unit.sv
│   ├── rv32i_decoder.sv
│   ├── rv32i_hazard_unit.sv
│   ├── rv32i_imm_gen.sv
│   ├── rv32i_lsu.sv
│   ├── rv32i_regfile.sv
│   ├── rv32i_single_cycle_top.sv
│   └── rv32i_pipe_top.sv
├── tb/                                      # Self-checking SystemVerilog testbenches
│   ├── rv32i_branch_unit_tb_selfcheck.sv
│   ├── rv32i_decoder_tb_selfcheck.sv        # Exhaustive: 131,072 opcode/funct3/funct7 combos
│   ├── rv32i_hazard_unit_tb_selfcheck.sv    # 100,000 randomized hazard/forwarding vectors
│   ├── rv32i_imm_gen_tb_selfcheck.sv
│   ├── rv32i_lsu_tb_selfcheck.sv
│   ├── rv32i_regfile_tb_selfcheck.sv        # WB_BYPASS = 0
│   ├── rv32i_regfile_bypass_tb_selfcheck.sv # WB_BYPASS = 1 (--no-gls)
│   ├── rv32i_single_cycle_top_tb_selfcheck.sv # Corner cases + 20,000 random instructions
│   └── run_commands.txt                     # Helper commands for external flow runner
├── docs/
│   ├── package_instructions.md              # Synthesis, STA, and simulator notes
│   ├── riscv-unprivileged.pdf               # RISC-V Unprivileged ISA specification
│   ├── rv32i_instructions.txt               # Quick reference for all 40 RV32I instructions
│   └── whats_in_alu.txt                     # Walkthrough notes for rv32i_alu.sv
├── schematics/
│   ├── alu_schematic.pdf / .sch
│   └── single_cycle_schematic.pdf
├── rtl_ignore/                              # Archived/older RTL drafts (do not compile)
├── important.txt                            # Project notes
└── README.md
```

> **Note:** Ignore `rtl_ignore/` when compiling or synthesizing — only compile files under `rtl/`.

---

## Verification & Simulation

### Simulator Compatibility

`rv32i_pkg.sv` uses `struct packed` and named assignment patterns (`'{...}`). Use **Vivado (`xsim` / `synth_design`)** or **Verilator 5.x**. Older Icarus Verilog builds have incomplete support for packed structs inside packages.

### Testbench Coverage

| Testbench | Target | Scope |
| :--- | :--- | :--- |
| `tb/rv32i_decoder_tb_selfcheck.sv` | `rv32i_decoder` | All `opcode`/`funct3`/`funct7` combinations (131,072 vectors); port-only / gate-level safe |
| `tb/rv32i_hazard_unit_tb_selfcheck.sv` | `rv32i_hazard_unit` | 100,000 randomized forwarding, load-use stall, and flush vectors; gate-level safe |
| `tb/rv32i_branch_unit_tb_selfcheck.sv` | `rv32i_branch_unit` | Corner values across all branch/jump ops and `JALR` LSB clearing; gate-level safe |
| `tb/rv32i_imm_gen_tb_selfcheck.sv` | `rv32i_imm_gen` | All immediate formats (`I`, `S`, `B`, `U`, `J`, `NONE`); gate-level safe |
| `tb/rv32i_lsu_tb_selfcheck.sv` | `rv32i_lsu` | Byte/half/word alignment, strobes, sign/zero extension, misalignment; gate-level safe |
| `tb/rv32i_regfile_tb_selfcheck.sv` | `rv32i_regfile` | Default mode (`WB_BYPASS = 0`), `x0` hardwiring, reset; gate-level safe |
| `tb/rv32i_regfile_bypass_tb_selfcheck.sv` | `rv32i_regfile` | Pipeline mode (`WB_BYPASS = 1`); overrides parameter (run with `--no-gls`) |
| `tb/rv32i_single_cycle_top_tb_selfcheck.sv` | `rv32i_single_cycle_top` | Full RV32I boundary suite + 20,000 randomized instructions against reference model |

### Running with Verilator 5.x

Compile `rtl/rv32i_pkg.sv` **first**. Example for the single-cycle top:

```bash
verilator --binary --timing -j 0 \
  rtl/rv32i_pkg.sv \
  rtl/rv32i_decoder.sv \
  rtl/rv32i_imm_gen.sv \
  rtl/rv32i_regfile.sv \
  rtl/rv32i_alu.sv \
  rtl/rv32i_branch_unit.sv \
  rtl/rv32i_lsu.sv \
  rtl/rv32i_single_cycle_top.sv \
  tb/rv32i_single_cycle_top_tb_selfcheck.sv \
  --top-module tb_rv32i_single_cycle_top \
  -o sim_sc && ./obj_dir/sim_sc
```

Example for a standalone unit testbench (e.g., `rv32i_hazard_unit`):

```bash
verilator --binary --timing -j 0 \
  rtl/rv32i_pkg.sv \
  rtl/rv32i_hazard_unit.sv \
  tb/rv32i_hazard_unit_tb_selfcheck.sv \
  --top-module tb_rv32i_hazard_unit \
  -o sim_hazard && ./obj_dir/sim_hazard
```

To lint `rv32i_pipe_top`:

```bash
verilator --lint-only -Wall \
  rtl/rv32i_pkg.sv \
  rtl/rv32i_decoder.sv \
  rtl/rv32i_imm_gen.sv \
  rtl/rv32i_regfile.sv \
  rtl/rv32i_alu.sv \
  rtl/rv32i_branch_unit.sv \
  rtl/rv32i_lsu.sv \
  rtl/rv32i_hazard_unit.sv \
  rtl/rv32i_pipe_top.sv \
  --top-module rv32i_pipe_top
```

### Running with Vivado (`xsim`)

Add all files in `rtl/` (with `rv32i_pkg.sv` compiled first) and the desired testbench from `tb/` as simulation sources, set the testbench module as the simulation top, and run Behavioral Simulation.

### Running with `everything.py`

See [`tb/run_commands.txt`](tb/run_commands.txt) for pre-written commands targeting the companion RTL flow runner (`everything.py`).

---

## Documentation & Schematics

- [`docs/package_instructions.md`](docs/package_instructions.md) — Key synthesis, STA, forwarding, and simulator notes
- [`docs/rv32i_instructions.txt`](docs/rv32i_instructions.txt) — Complete reference for all 40 RV32I base instructions
- [`docs/whats_in_alu.txt`](docs/whats_in_alu.txt) — Detailed notes on ALU design *(note: active RTL uses port names `a`/`b`)*
- [`docs/riscv-unprivileged.pdf`](docs/riscv-unprivileged.pdf) — Official RISC-V Unprivileged ISA Specification
- `schematics/alu_schematic.pdf` & `schematics/single_cycle_schematic.pdf` — Generated RTL schematics

---

## Current Status & Next Steps

- [x] Complete RV32I single-cycle core (`rv32i_single_cycle_top`) + self-checking randomized testbench
- [x] 5-stage pipelined core (`rv32i_pipe_top`) with forwarding, write-back bypass, load-use stalling, and branch/jump flush
- [x] Gate-level-safe unit testbenches for decoder, hazard unit, branch unit, imm gen, LSU, and register file
- [ ] Dedicated self-checking testbench for `rv32i_alu`
- [ ] Dedicated self-checking pipeline testbench (hazards, load-use stalls, `JAL`/`JALR` forwarding, branch flushes, and full RV32I program execution) for `rv32i_pipe_top`
- [ ] Optional: CSR / trap handling or RV32M extension
