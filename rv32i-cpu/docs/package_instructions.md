Key Synthesis \& Pipeline Design Notes



***Shallow ALU operand muxes:*** 



Adding ALU\_PASS\_B for LUI keeps both operand muxes strictly 2:1 (op\_a\_sel\_e and op\_b\_sel\_e are 1-bit each) instead of 3:1, trimming logic depth on the EX critical path and bypassing the adder carry chain on LUI.



***Exact funct3 alignment:*** 



alu\_op\_e mirrors {funct7\[5], funct3}, mem\_size\_e mirrors funct3\[1:0], and mem\_unsigned mirrors funct3\[2], which minimizes decoder LUT/gate count.



***No false load-use stalls:*** 



Keeping uses\_rs1 and uses\_rs2 inside ctrl\_t prevents your hazard detector from stalling on LUI, AUIPC, JAL, or I-type immediates whose bit slices happen to match id\_ex.rd\_addr. Vivado automatically prunes unused struct fields (imm\_type, uses\_rs1, uses\_rs2) past Decode during synthesis.



***JAL/JALR forwarding gotcha:*** 



On EX/MEM forwarding, ex\_mem.alu\_result holds the jump target, not the return address—so your EX forwarding mux must select ex\_mem.pc\_plus4 whenever ex\_mem.wb\_sel == WB\_PC4.



***Reset optimization for STA:*** 



On reset or flush, clear only valid and control fields (CTRL\_NOP, reg\_we, mem\_re, mem\_we). Leaving wide data fields (pc, imm, rs1\_data, alu\_result) reset-free cuts flip-flop reset fanout and area.



***Simulator note:*** 



This package uses struct packed and named assignment patterns ('{...}), which compile cleanly in Vivado (xsim / synth\_design) and Verilator 5.x. Older Icarus Verilog builds have incomplete support for packed structs inside packages—stick to Vivado xsim or Verilator for compilation.

