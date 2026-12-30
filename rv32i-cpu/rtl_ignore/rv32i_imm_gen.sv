//-----------------------------------------------------------------------------
// File:    rv32i_imm_gen.sv
// Purpose: Combinational RV32I immediate generator / sign extender supporting
//          I, S, B, U, and J instruction formats (per Unprivileged Spec v20260120).
// Notes:   Toolflow target is Verilator + Yosys + OpenSTA on WSL.
//          Port is sliced [XLEN-1:7] so inst[6:0] (opcode) is excluded,
//          preventing UNUSEDSIGNAL warnings under Verilator -Wall while keeping
//          bit indices identical to the RISC-V spec ([31:7]).
//          Connect in top-level as: .inst(inst[31:7])
//-----------------------------------------------------------------------------

module rv32i_imm_gen import rv32i_pkg::*; (
  input  logic [XLEN-1:7] inst,
  input  imm_type_e       imm_type,
  output logic [XLEN-1:0] imm
);

  always_comb begin
    case (imm_type)
      // I-type (ADDI, SLTI, LB-LHU, JALR, shifts): imm[11:0] = inst[31:20]
      IMM_I: imm = {{20{inst[31]}}, inst[31:20]};

      // S-type (SB, SH, SW): imm[11:5]=inst[31:25], imm[4:0]=inst[11:7]
      IMM_S: imm = {{20{inst[31]}}, inst[31:25], inst[11:7]};

      // B-type (BEQ-BGEU): imm[12|10:5|4:1|11|0] -> 2-byte aligned offset
      IMM_B: imm = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};

      // U-type (LUI, AUIPC): upper 20 bits, lower 12 bits zeroed
      IMM_U: imm = {inst[31:12], 12'b0};

      // J-type (JAL): imm[20|19:12|11|10:1|0] -> 2-byte aligned offset
      IMM_J: imm = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};

      // IMM_NONE (R-type, FENCE, SYSTEM) and unused encodings
      default: imm = '0;
    endcase
  end

endmodule : rv32i_imm_gen