//-----------------------------------------------------------------------------
// File:    rv32i_branch_unit.sv
// Purpose: Combinational RV32I branch comparator (BEQ, BNE, BLT, BGE, BLTU,
//          BGEU) plus next-PC redirect and JALR target bit-0 masking.
// Notes:   Toolflow target is Verilator + Yosys + OpenSTA on WSL.
//          Uses MSB-biasing (XOR with is_signed) to share ONE 32-bit unsigned
//          comparator across both signed (BLT/BGE) and unsigned (BLTU/BGEU)
//          branches, while keeping EQ/NE on a fast parallel XNOR-AND tree.
//-----------------------------------------------------------------------------

module rv32i_branch_unit import rv32i_pkg::*; (
  // Raw register values (single-cycle) or post-forwarding rs1/rs2 (pipeline EX)
  input  logic [XLEN-1:0] rs1_data,
  input  logic [XLEN-1:0] rs2_data,
  input  branch_op_e      branch_op,
  input  jump_op_e        jump_op,
  input  logic [XLEN-1:0] alu_result,   // Target address from ALU (PC+imm or rs1+imm)

  output logic            branch_taken, // 1 only when a conditional branch is taken
  output logic            pc_redirect,  // 1 for taken branch, JAL, or JALR
  output logic [XLEN-1:0] target_pc     // Aligned next PC (bit 0 forced to 0 on JALR)
);

  logic            is_signed;
  logic            is_jalr;
  logic [XLEN-1:0] rs1_key;
  logic [XLEN-1:0] rs2_key;
  logic            eq_res;
  logic            lt_res;

  // --------------------------------------------------------------------------
  // Shared Signed / Unsigned Less-Than Comparator + Parallel Equality Tree
  // --------------------------------------------------------------------------
  // Flipping bit 31 shifts signed two's-complement values from [-2^31, 2^31-1]
  // monotonically onto [0, 2^32-1], so a single 32-bit unsigned '<' serves
  // BLT, BGE, BLTU, and BGEU without a second comparator or overflow flag.
  assign is_signed = (branch_op == BR_LT) || (branch_op == BR_GE);
  assign rs1_key   = {is_signed ^ rs1_data[XLEN-1], rs1_data[XLEN-2:0]};
  assign rs2_key   = {is_signed ^ rs2_data[XLEN-1], rs2_data[XLEN-2:0]};

  assign eq_res    = (rs1_data == rs2_data); // Balanced XNOR-AND tree (fast path)
  assign lt_res    = (rs1_key < rs2_key);    // Single shared 32-bit comparator

  // --------------------------------------------------------------------------
  // Branch Condition Resolution
  // --------------------------------------------------------------------------
  always_comb begin
    case (branch_op)
      BR_EQ:   branch_taken =  eq_res;
      BR_NE:   branch_taken = ~eq_res;
      BR_LT:   branch_taken =  lt_res;
      BR_GE:   branch_taken = ~lt_res;
      BR_LTU:  branch_taken =  lt_res;
      BR_GEU:  branch_taken = ~lt_res;
      default: branch_taken = 1'b0; // BR_NONE and unused encoding
    endcase
  end

  // --------------------------------------------------------------------------
  // Next-PC Redirect & JALR Target Alignment (RV32I Spec Section 2.5)
  // --------------------------------------------------------------------------
  assign is_jalr     = (jump_op == JMP_JALR);
  assign pc_redirect = branch_taken || (jump_op != JMP_NONE);

  // JALR clears target LSB per spec: (rs1 + imm) & ~32'h1
  // JAL and branches already have imm[0] == 1'b0 from rv32i_imm_gen
  assign target_pc   = {alu_result[XLEN-1:1], is_jalr ? 1'b0 : alu_result[0]};

endmodule : rv32i_branch_unit