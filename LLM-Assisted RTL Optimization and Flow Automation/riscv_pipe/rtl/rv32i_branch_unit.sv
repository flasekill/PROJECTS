module rv32i_branch_unit import rv32i_pkg::*; (
  input  logic [XLEN-1:0] rs1_data,
  input  logic [XLEN-1:0] rs2_data,
  input  branch_op_e      branch_op,
  input  jump_op_e        jump_op,
  input  logic [XLEN-1:0] alu_result,   

  output logic            branch_taken, 
  output logic            pc_redirect,  
  output logic [XLEN-1:0] target_pc    
);

  logic            is_signed;
  logic            is_jalr;
  logic [XLEN-1:0] rs1_key;
  logic [XLEN-1:0] rs2_key;
  logic            eq_res;
  logic            lt_res;

  assign is_signed = (branch_op == BR_LT) || (branch_op == BR_GE);
  assign rs1_key   = {is_signed ^ rs1_data[XLEN-1], rs1_data[XLEN-2:0]};
  assign rs2_key   = {is_signed ^ rs2_data[XLEN-1], rs2_data[XLEN-2:0]};

  assign eq_res    = (rs1_data == rs2_data);
  assign lt_res    = (rs1_key < rs2_key);   
  always_comb begin
    case (branch_op)
      BR_EQ:   branch_taken =  eq_res;
      BR_NE:   branch_taken = ~eq_res;
      BR_LT:   branch_taken =  lt_res;
      BR_GE:   branch_taken = ~lt_res;
      BR_LTU:  branch_taken =  lt_res;
      BR_GEU:  branch_taken = ~lt_res;
      default: branch_taken = 1'b0; 
    endcase
  end

  assign is_jalr     = (jump_op == JMP_JALR);
  assign pc_redirect = branch_taken || (jump_op != JMP_NONE);

  assign target_pc   = {alu_result[XLEN-1:1], is_jalr ? 1'b0 : alu_result[0]};

endmodule : rv32i_branch_unit
