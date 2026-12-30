// Self-checking testbench for rv32i_imm_gen. Uses ports only (gate-level safe).
module tb_rv32i_imm_gen;
  logic [31:7] inst;
  logic [2:0]  imm_type;
  logic [31:0] imm;
  int          tests = 0;

  /* verilator lint_off ENUMVALUE */
  rv32i_imm_gen dut (.inst(inst), .imm_type(imm_type), .imm(imm));
  /* verilator lint_on ENUMVALUE */

  task automatic apply(input logic [31:7] bits, input logic [2:0] t);
    logic [31:0] full, exp_imm;
    logic [11:0] s;
    logic [12:0] b;
    logic [20:0] j;
    inst = bits; imm_type = t;
    #5;
    full = {bits, 7'b0};
    s = {full[31:25], full[11:7]};
    b = {full[31], full[7], full[30:25], full[11:8], 1'b0};
    j = {full[31], full[19:12], full[20], full[30:21], 1'b0};
    case (t)
      3'd1:    exp_imm = 32'($signed(full[31:20]));    // I
      3'd2:    exp_imm = 32'($signed(s));              // S
      3'd3:    exp_imm = 32'($signed(b));              // B
      3'd4:    exp_imm = full & 32'hFFFF_F000;         // U
      3'd5:    exp_imm = 32'($signed(j));              // J
      default: exp_imm = 32'h0;
    endcase
    tests++;
    if (imm !== exp_imm) begin
      $display("MISMATCH imm_type=%0d inst[31:7]=%h: got %h, expected %h", t, bits, imm, exp_imm);
      $finish;
    end
  endtask

  initial begin
    for (int t = 0; t < 8; t++) begin
      apply('0, 3'(t));
      apply('1, 3'(t));
      for (int k = 7; k < 32; k++) begin               // walking one and walking zero
        apply(25'(32'h1 << (k - 7)), 3'(t));
        apply(~25'(32'h1 << (k - 7)), 3'(t));
      end
    end
    for (int i = 0; i < 20000; i++) apply(25'($urandom), 3'($urandom));
    $display("Vectors checked: %0d", tests);
    $display("TEST PASSED");
    $finish;
  end
endmodule
