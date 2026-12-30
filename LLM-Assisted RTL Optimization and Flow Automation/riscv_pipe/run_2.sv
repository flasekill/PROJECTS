--no-gls -> no gate level simulation

PS C:\Users\ADITYA\Desktop\PROJECT\ai agent\rtl_optimizer_sv_update> py everything.py `
>>   -d riscv_pipe/rtl/rv32i_pkg.sv riscv_pipe/rtl/rv32i_alu.sv riscv_pipe/rtl/rv32i_branch_unit.sv riscv_pipe/rtl/rv32i_decoder.sv riscv_pipe/rtl/rv32i_hazard_unit.sv riscv_pipe/rtl/rv32i_imm_gen.sv riscv_pipe/rtl/rv32i_lsu.sv riscv_pipe/rtl/rv32i_regfile.sv riscv_pipe/rtl/rv32i_pipe_top.sv `
>>   -t riscv_pipe/tb/rv32i_pipe_top_tb_selfcheck.sv `
>>   --top rv32i_pipe_top `
>>

== Lint (Verilator) ==
  %Warning-EOFNEWLINE: riscv_pipe/rtl/rv32i_hazard_unit.sv:73:30: Missing newline at end of file (POSIX 3.206).
  %Warning-EOFNEWLINE: riscv_pipe/rtl/rv32i_pipe_top.sv:290:27: Missing newline at end of file (POSIX 3.206).

== RTL simulation (Verilator) ==
Programs: 102, instructions checked: 23639
Load-use stalls: 144, taken branches/jumps: 1660, misaligned: 163, illegal: 509
TEST PASSED
- riscv_pipe/tb/rv32i_pipe_top_tb_selfcheck.sv:588: Verilog $finish
- S i m u l a t i o n   R e p o r t: Verilator 5.054 2026-11-01
- Verilator: $finish at 278us; walltime 0.032 s; speed 8.812 ms/s
- Verilator: cpu 0.032 s on 1 threads; allocated 4 MB

== SKY130 synthesis ==

== Gate-level simulation (Verilator) ==
Programs: 102, instructions checked: 23639
Load-use stalls: 144, taken branches/jumps: 1660, misaligned: 163, illegal: 509
TEST PASSED
- riscv_pipe/tb/rv32i_pipe_top_tb_selfcheck.sv:588: Verilog $finish
- S i m u l a t i o n   R e p o r t: Verilator 5.054 2026-11-01
- Verilator: $finish at 278us; walltime 0.251 s; speed 1.110 ms/s
- Verilator: cpu 0.251 s on 1 threads; allocated 5 MB

== Timing analysis ==
... 13 earlier lines omitted ...
   0.3976    1.2782 ^ _06525_/X (sky130_fd_sc_hd__clkbuf_1)
   0.3974    1.6757 ^ _06536_/X (sky130_fd_sc_hd__clkbuf_1)
   0.4183    2.0940 ^ _06547_/X (sky130_fd_sc_hd__clkbuf_1)
   0.2646    2.3585 ^ _06558_/Y (sky130_fd_sc_hd__mux2i_1)
   0.0535    2.4120 v _06569_/Y (sky130_fd_sc_hd__nor2_1)
   0.3724    2.7845 ^ _06802_/Y (sky130_fd_sc_hd__a211oi_1)
   0.1540    2.9385 ^ _12627_/Y (sky130_fd_sc_hd__xnor2_1)
   0.1735    3.1120 ^ _12628_/X (sky130_fd_sc_hd__and3_1)
   0.0543    3.1663 v _12631_/Y (sky130_fd_sc_hd__nand3_1)
   0.2703    3.4366 v _12632_/X (sky130_fd_sc_hd__or2_2)
   0.1749    3.6115 v _12639_/Y (sky130_fd_sc_hd__nand4b_1)
   0.2358    3.8473 ^ _12657_/Y (sky130_fd_sc_hd__nor3_1)
   0.1237    3.9710 v _12679_/Y (sky130_fd_sc_hd__o2111ai_1)
   0.3222    4.2931 v _12680_/X (sky130_fd_sc_hd__or3_1)
   0.2459    4.5390 ^ _12684_/Y (sky130_fd_sc_hd__a311oi_1)
   0.1531    4.6920 v _12685_/Y (sky130_fd_sc_hd__nand4_1)
   0.2044    4.8964 ^ _12686_/Y (sky130_fd_sc_hd__nand2_1)
   0.1045    5.0010 v _06346_/Y (sky130_fd_sc_hd__nand2_1)
   2.7154    7.7163 ^ _06810_/Y (sky130_fd_sc_hd__nor2_1)
   0.3703    8.0866 v _06837_/Y (sky130_fd_sc_hd__nand2_1)
   0.2890    8.3756 v _06864_/X (sky130_fd_sc_hd__clkbuf_1)
   0.1833    8.5589 v _06865_/X (sky130_fd_sc_hd__clkbuf_1)
   0.1057    8.6646 ^ _06878_/Y (sky130_fd_sc_hd__nor2_1)
   0.0000    8.6646 ^ _13796_/D (sky130_fd_sc_hd__dfxtp_1)
             8.6646   data arrival time

  10.0000   10.0000   clock c0 (rise edge)
   0.0000   10.0000   clock network delay (ideal)
   0.0000   10.0000   clock reconvergence pessimism
            10.0000 ^ _13796_/CLK (sky130_fd_sc_hd__dfxtp_1)
  -0.0657    9.9344   library setup time
             9.9344   data required time
-------------------------------------------------------------
             9.9344   data required time
            -8.6646   data arrival time
-------------------------------------------------------------
             1.2697   slack (MET)


worst slack max 1.2697

PASS - cells 8006, area 81847.248 um2, delay 8.7303 ns, equivalence not checked
Outputs: C:\Users\ADITYA\Desktop\PROJECT\ai agent\rtl_optimizer_sv_update\build\run_60ny1_f8