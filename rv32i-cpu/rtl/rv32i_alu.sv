module rv32i_alu import rv32i_pkg::*; (
  input  logic [XLEN-1:0] a,
  input  logic [XLEN-1:0] b,
  input  alu_op_e         alu_op,
  output logic [XLEN-1:0] result
);

  localparam int SHAMT_W = $clog2(XLEN); // shamt -> shift amount

  logic               is_sub;
  logic [XLEN-1:0]    add_b;
  logic [XLEN:0]      add_full;       
  logic [XLEN-1:0]    add_res;
  logic               sub_carry_out;  
  logic               sub_neg;        
  logic               sub_ovf;        
  logic               slt_res;
  logic               sltu_res;
  logic [SHAMT_W-1:0] shamt;

  assign is_sub        = (alu_op == ALU_SUB) ||
                         (alu_op == ALU_SLT) ||
                         (alu_op == ALU_SLTU);

  assign add_b         = is_sub ? ~b : b;
  assign add_full      = {1'b0, a} + {1'b0, add_b} + {{XLEN{1'b0}}, is_sub};
  assign add_res       = add_full[XLEN-1:0];
  assign sub_carry_out = add_full[XLEN];
  assign sub_neg       = add_res[XLEN-1];

  assign sub_ovf       = (a[XLEN-1] ^ b[XLEN-1]) & (a[XLEN-1] ^ sub_neg);

  assign slt_res       = sub_neg ^ sub_ovf; 
  assign sltu_res      = ~sub_carry_out;    

  assign shamt         = b[SHAMT_W-1:0];

  always_comb begin
    unique case (alu_op)
      ALU_ADD,
      ALU_SUB:    result = add_res;
      ALU_SLT:    result = {{(XLEN-1){1'b0}}, slt_res};
      ALU_SLTU:   result = {{(XLEN-1){1'b0}}, sltu_res};
      ALU_XOR:    result = a ^ b;
      ALU_OR:     result = a | b;
      ALU_AND:    result = a & b;
      ALU_SLL:    result = a << shamt;
      ALU_SRL:    result = a >> shamt;
      ALU_SRA:    result = unsigned'($signed(a) >>> shamt);
      ALU_PASS_B: result = b;
      default:    result = 'x;
    endcase
  end

endmodule : rv32i_alu
