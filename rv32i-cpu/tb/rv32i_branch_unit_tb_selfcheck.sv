// Self-checking testbench for rv32i_branch_unit. Uses ports only (gate-level safe).
module tb_rv32i_branch_unit;
  logic [31:0] rs1_data, rs2_data, alu_result, target_pc;
  logic [2:0]  branch_op;
  logic [1:0]  jump_op;
  logic        branch_taken, pc_redirect;
  int          tests = 0;
  logic [31:0] corner [0:6];

  /* verilator lint_off ENUMVALUE */
  rv32i_branch_unit dut (
    .rs1_data(rs1_data), .rs2_data(rs2_data), .branch_op(branch_op), .jump_op(jump_op),
    .alu_result(alu_result), .branch_taken(branch_taken), .pc_redirect(pc_redirect),
    .target_pc(target_pc));
  /* verilator lint_on ENUMVALUE */

  task automatic apply(input logic [31:0] a, input logic [31:0] b, input logic [2:0] bop,
                       input logic [1:0] jop, input logic [31:0] alu);
    logic        taken, redirect;
    logic [31:0] target;
    rs1_data = a; rs2_data = b; branch_op = bop; jump_op = jop; alu_result = alu;
    #5;
    case (bop)
      3'd1:    taken = (a == b);                       // BEQ
      3'd2:    taken = (a != b);                       // BNE
      3'd3:    taken = ($signed(a) <  $signed(b));     // BLT
      3'd4:    taken = ($signed(a) >= $signed(b));     // BGE
      3'd5:    taken = (a <  b);                       // BLTU
      3'd6:    taken = (a >= b);                       // BGEU
      default: taken = 1'b0;
    endcase
    redirect = taken || (jop != 2'd0);
    target   = (jop == 2'd2) ? (alu & 32'hFFFF_FFFE) : alu;  // JALR clears bit 0
    tests++;
    if (branch_taken !== taken || pc_redirect !== redirect || target_pc !== target) begin
      $display("MISMATCH rs1=%h rs2=%h branch_op=%0d jump_op=%0d alu=%h: taken=%b/%b redirect=%b/%b target=%h/%h (got/expected)",
               a, b, bop, jop, alu, branch_taken, taken, pc_redirect, redirect, target_pc, target);
      $finish;
    end
  endtask

  initial begin
    corner = '{32'h0, 32'h1, 32'h2, 32'h7FFF_FFFF, 32'h8000_0000, 32'hFFFF_FFFE, 32'hFFFF_FFFF};
    for (int i = 0; i < 7; i++)
      for (int k = 0; k < 7; k++)
        for (int bop = 0; bop < 8; bop++)
          for (int jop = 0; jop < 3; jop++)
            apply(corner[i], corner[k], 3'(bop), 2'(jop), corner[(i + k) % 7]);

    for (int i = 0; i < 20000; i++) begin
      logic [31:0] a, b;
      a = $urandom;
      b = ($urandom_range(3) == 0) ? a : $urandom;     // make equal operands common
      apply(a, b, 3'($urandom), 2'($urandom_range(2)), $urandom);
    end
    $display("Vectors checked: %0d", tests);
    $display("TEST PASSED");
    $finish;
  end
endmodule
