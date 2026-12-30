//-----------------------------------------------------------------------------
// File:    rv32i_alu.sv
// Purpose: Synthesizable 32-bit RV32I ALU with a single shared adder/subtractor
//          for ADD, SUB, SLT, and SLTU, plus ALU_PASS_B bypass for LUI.
// Notes:   Compile after rv32i_pkg.sv. No zero flag is exported because branch
//          comparisons live in a dedicated Branch Unit (freeing the ALU to
//          compute pc + imm in parallel inside the EX stage).
//-----------------------------------------------------------------------------

module rv32i_alu import rv32i_pkg::*; (
  input  logic [XLEN-1:0] op_a,
  input  logic [XLEN-1:0] op_b,
  input  alu_op_e         alu_op,
  output logic [XLEN-1:0] result
);

  localparam int SHAMT_W = $clog2(XLEN); // 5 bits for RV32I

  // Shared adder/subtractor signals
  logic               is_sub;
  logic [XLEN-1:0]    add_b;
  logic [XLEN:0]      add_full;       // 33-bit sum to capture unsigned carry-out
  logic [XLEN-1:0]    add_res;
  logic               sub_carry_out;  // 1 => no borrow (op_a >= op_b unsigned)
  logic               sub_neg;        // Sign bit (N) of (op_a - op_b)
  logic               sub_ovf;        // Signed overflow (V) of (op_a - op_b)
  logic               slt_res;
  logic               sltu_res;
  logic [SHAMT_W-1:0] shamt;

  // --------------------------------------------------------------------------
  // Single Shared Adder / Subtractor (ADD, SUB, SLT, SLTU)
  // --------------------------------------------------------------------------
  // A - B = A + (~B) + 1
  assign is_sub        = (alu_op == ALU_SUB) ||
                         (alu_op == ALU_SLT) ||
                         (alu_op == ALU_SLTU);

  assign add_b         = is_sub ? ~op_b : op_b;
  assign add_full      = {1'b0, op_a} + {1'b0, add_b} + {{XLEN{1'b0}}, is_sub};
  assign add_res       = add_full[XLEN-1:0];
  assign sub_carry_out = add_full[XLEN];
  assign sub_neg       = add_res[XLEN-1];

  // Signed subtraction overflow occurs when op_a and op_b have opposite signs
  // and the difference sign flips away from op_a's sign.
  assign sub_ovf       = (op_a[XLEN-1] ^ op_b[XLEN-1]) & (op_a[XLEN-1] ^ sub_neg);

  // Comparison results derived from subtraction flags (V, N, carry-out)
  assign slt_res       = sub_neg ^ sub_ovf; // Equivalent to (a[31]==b[31]) ? N : a[31]
  assign sltu_res      = ~sub_carry_out;    // Borrow == 1 means unsigned op_a < op_b

  // RV32I shifts use only the lower 5 bits of op_b (or imm[4:0] for SLLI/SRLI/SRAI)
  assign shamt         = op_b[SHAMT_W-1:0];

  // --------------------------------------------------------------------------
  // Output Multiplexer
  // --------------------------------------------------------------------------
  always_comb begin
    unique case (alu_op)
      ALU_ADD,
      ALU_SUB:    result = add_res;
      ALU_SLT:    result = {{(XLEN-1){1'b0}}, slt_res};
      ALU_SLTU:   result = {{(XLEN-1){1'b0}}, sltu_res};
      ALU_XOR:    result = op_a ^ op_b;
      ALU_OR:     result = op_a | op_b;
      ALU_AND:    result = op_a & op_b;
      ALU_SLL:    result = op_a << shamt;
      ALU_SRL:    result = op_a >> shamt;
      ALU_SRA:    result = unsigned'($signed(op_a) >>> shamt);
      ALU_PASS_B: result = op_b;
      default:    result = 'x; // Flags bad opcodes in 4-state sim; don't-care in synth
    endcase
  end

endmodule : rv32i_alu