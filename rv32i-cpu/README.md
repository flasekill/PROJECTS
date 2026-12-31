# RV32I RISC-V Processor: Single-Cycle and 5-Stage Pipelined

**Author:** Aditya Harsh Pathak, M.Tech (Microelectronics & VLSI), IIITDM Kancheepuram

Two RV32I cores in SystemVerilog built from shared modules, verified with self-checking testbenches and synthesized to SkyWater SKY130 standard cells.

---

## Results

Pre-layout, `sky130_fd_sc_hd`, typical corner.

| | Single-cycle | 5-stage pipeline |
|---|---|---|
| Critical path delay | 9.20 ns | 8.73 ns |
| Maximum frequency | about 109 MHz | about 115 MHz |
| Area | 65,613 µm² | 81,847 µm² |
| Cells | 5,724 | 8,006 |
| Slack at 10 ns | +0.80 ns | +1.27 ns |

---

## Features

- RV32I base integer instructions: arithmetic, logic, shifts, compares, `LUI`, `AUIPC`, all loads and stores, all branches, `JAL`, `JALR`
- `FENCE` runs as a no-op; `ECALL`, `EBREAK` and illegal instructions raise flags
- Misaligned loads and stores are detected and have no side effects
- Separate instruction and data memory ports (Harvard style)
- Synchronous, active-low reset; the program starts at address `0x00000000`

---

## Pipeline

```mermaid
flowchart LR
    IF["IF<br/>PC, fetch"] --> ID["ID<br/>decode, registers"]
    ID --> EX["EX<br/>ALU, branch"]
    EX --> MEM["MEM<br/>load/store"]
    MEM --> WB["WB<br/>write back"]
    MEM -. forward .-> EX
    WB -. forward .-> EX
    EX -. redirect and flush .-> IF
```

| Hazard | Handling | Cost |
|---|---|---|
| Result needed by a following instruction | Forwarding from EX/MEM and MEM/WB | None |
| Register read while it is being written | Register file write-back bypass | None |
| Load followed by a use of its result | Stall and insert a bubble | 1 cycle |
| Taken branch or jump | Predict not taken, flush IF/ID and ID/EX | 2 cycles |

---

## Modules

| File | Function |
|---|---|
| `rv32i_pkg.sv` | Shared constants, enums, control bundle and pipeline register types |
| `rv32i_decoder.sv` | Instruction to control signals, illegal instruction detection |
| `rv32i_imm_gen.sv` | I, S, B, U and J immediate generation |
| `rv32i_regfile.sv` | 32 × 32 registers, two read ports, one write port, `x0` always zero |
| `rv32i_alu.sv` | Arithmetic, logic, shifts and compares with a shared adder |
| `rv32i_branch_unit.sv` | Branch comparison and next-PC target |
| `rv32i_lsu.sv` | Byte lanes, write strobes, load sign extension, alignment check |
| `rv32i_hazard_unit.sv` | Forwarding, stall and flush control (pipeline only) |
| `rv32i_single_cycle_top.sv` | Single-cycle core |
| `rv32i_pipe_top.sv` | 5-stage pipelined core |

---

## Interface

| Signal | Direction | Meaning |
|---|---|---|
| `clk`, `rst_n` | in | Clock and reset |
| `imem_addr` / `imem_rdata` | out / in | Instruction fetch |
| `dmem_addr`, `dmem_re`, `dmem_we` | out | Data address and access type |
| `dmem_wstrb`, `dmem_wdata` | out | Byte strobes and store data |
| `dmem_rdata` | in | Load data |
| `ecall`, `ebreak`, `illegal_inst`, `misaligned` | out | Status flags |
| `retired` | out | An instruction completed (pipeline only) |

Both memories must return read data in the same cycle.

---

## Verification

| | Single-cycle | Pipeline |
|---|---|---|
| Method | Directed tests and 20,000 random instructions | Cycle-accurate reference model in the testbench |
| Coverage | Register contents and data bus | 102 programs, 23,639 instructions, including stalls, flushes, misaligned and illegal cases |
| RTL simulation | Passed | Passed |
| Gate-level simulation | Not run (testbench reads internal registers) | Passed on the netlist produced before buffering was added |

---

## Synthesis notes

The first synthesis results missed timing badly because a few small gates were driving very large loads. Adding fanout buffering and gate sizing to the ABC step fixed it.

| | Delay before | Delay after | Area change |
|---|---|---|---|
| Single-cycle | 16.98 ns | 9.20 ns (−46%) | +7% |
| Pipeline | 19.96 ns | 8.73 ns (−56%) | +7% |

**Trade-off:** the pipeline's clock is only about 5% faster. With a CPI of about 1.15 on the random test programs, it is not faster per instruction in this timing model. The model excludes memory access time, which would penalize the single-cycle core more, because it must fetch and access data in one clock.

---

## How to run

The commands use the [RTL flow](#requirements) script `everything.py`. Run them from the folder that contains it. The single-cycle files are in `riscv/`, and the pipeline files are in `riscv_pipe/`.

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

## Requirements

- Python 3.10 or newer
- OSS CAD Suite with Yosys 0.67 or newer
- Verilator 5.0 or newer and OpenSTA (inside WSL on Windows)
- SKY130 Liberty file in `SKY130_lib/lib/`

---

## Limitations and future work

- No CSRs, interrupts, exceptions or traps
- Misaligned branch and jump targets are not detected
- No M or C extensions, caches or memory handshake
- Timing is pre-layout, with no wire delay or hold check

Planned: official `riscv-tests` and compiled C programs, gate-level simulation of the latest netlist, branch prediction and better stage balancing.
