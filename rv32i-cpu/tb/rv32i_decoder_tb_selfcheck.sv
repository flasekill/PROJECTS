// Self-checking testbench for rv32i_decoder. Every opcode/funct3/funct7 combination is
// checked (131072 vectors). Uses ports only (gate-level safe).
module tb_rv32i_decoder;
  typedef struct packed {          // same field order as ctrl_t in rv32i_pkg
    logic [3:0] alu_op;
    logic [2:0] imm_type;
    logic       op_a_sel;
    logic       op_b_sel;
    logic [1:0] wb_sel;
    logic [2:0] branch_op;
    logic [1:0] jump_op;
    logic [1:0] mem_size;
    logic       mem_unsigned;
    logic       mem_re;
    logic       mem_we;
    logic       reg_we;
    logic       uses_rs1;
    logic       uses_rs2;
    logic       is_ecall;
    logic       is_ebreak;
    logic       illegal;
  } ctrl_s;

  logic [31:0] inst;
  logic [26:0] ctrl;
  int          tests = 0;

  rv32i_decoder dut (.inst(inst), .ctrl(ctrl));

  function automatic ctrl_s model(input logic [31:0] i);
    ctrl_s      c;
    logic [2:0] f3;
    logic [6:0] f7;
    logic       bad, alt;
    c = '0; bad = 1'b0;
    f3 = i[14:12]; f7 = i[31:25];
    case (i[6:0])
      7'h37: begin c.imm_type = 3'd4; c.op_b_sel = 1'b1; c.alu_op = 4'hF; c.reg_we = 1'b1; end   // LUI
      7'h17: begin c.imm_type = 3'd4; c.op_a_sel = 1'b1; c.op_b_sel = 1'b1; c.reg_we = 1'b1; end // AUIPC
      7'h6F: begin                                                                              // JAL
        c.imm_type = 3'd5; c.op_a_sel = 1'b1; c.op_b_sel = 1'b1;
        c.jump_op = 2'd1; c.wb_sel = 2'd2; c.reg_we = 1'b1;
      end
      7'h67: begin                                                                              // JALR
        if (f3 != 3'd0) bad = 1'b1;
        else begin
          c.imm_type = 3'd1; c.op_b_sel = 1'b1; c.jump_op = 2'd2;
          c.wb_sel = 2'd2; c.reg_we = 1'b1; c.uses_rs1 = 1'b1;
        end
      end
      7'h63: begin                                                                              // BRANCH
        c.imm_type = 3'd3; c.op_a_sel = 1'b1; c.op_b_sel = 1'b1;
        c.uses_rs1 = 1'b1; c.uses_rs2 = 1'b1;
        case (f3)
          3'd0:    c.branch_op = 3'd1;
          3'd1:    c.branch_op = 3'd2;
          3'd4:    c.branch_op = 3'd3;
          3'd5:    c.branch_op = 3'd4;
          3'd6:    c.branch_op = 3'd5;
          3'd7:    c.branch_op = 3'd6;
          default: bad = 1'b1;
        endcase
      end
      7'h03: begin                                                                              // LOAD
        c.imm_type = 3'd1; c.op_b_sel = 1'b1; c.wb_sel = 2'd1;
        c.mem_re = 1'b1; c.reg_we = 1'b1; c.uses_rs1 = 1'b1;
        c.mem_size = f3[1:0]; c.mem_unsigned = f3[2];
        bad = (f3 == 3'd3) || (f3 == 3'd6) || (f3 == 3'd7);
      end
      7'h23: begin                                                                              // STORE
        c.imm_type = 3'd2; c.op_b_sel = 1'b1; c.mem_we = 1'b1;
        c.uses_rs1 = 1'b1; c.uses_rs2 = 1'b1; c.mem_size = f3[1:0];
        bad = (f3 > 3'd2);
      end
      7'h13: begin                                                                              // OP-IMM
        c.imm_type = 3'd1; c.op_b_sel = 1'b1; c.reg_we = 1'b1; c.uses_rs1 = 1'b1;
        alt = (f3 == 3'd5) && (f7 == 7'h20);
        c.alu_op = {alt, f3};
        bad = (f3 == 3'd1 && f7 != 7'h00) || (f3 == 3'd5 && f7 != 7'h00 && f7 != 7'h20);
      end
      7'h33: begin                                                                              // OP
        c.reg_we = 1'b1; c.uses_rs1 = 1'b1; c.uses_rs2 = 1'b1;
        alt = (f7 == 7'h20);
        c.alu_op = {alt, f3};
        bad = !(f7 == 7'h00 || (alt && (f3 == 3'd0 || f3 == 3'd5)));
      end
      7'h0F: bad = (f3 != 3'd0);                                                                // FENCE
      7'h73: begin                                                                              // SYSTEM
        if      (i == 32'h0000_0073) c.is_ecall  = 1'b1;
        else if (i == 32'h0010_0073) c.is_ebreak = 1'b1;
        else                         bad = 1'b1;
      end
      default: bad = 1'b1;
    endcase
    if (bad) begin c = '0; c.illegal = 1'b1; end
    return c;
  endfunction

  task automatic apply(input logic [31:0] i);
    ctrl_s e;
    inst = i;
    #1;
    e = model(i);
    tests++;
    if (ctrl !== e) begin
      $display("MISMATCH inst=%h opcode=%h funct3=%0d funct7=%h: got ctrl=%b, expected %b",
               i, i[6:0], i[14:12], i[31:25], ctrl, e);
      $finish;
    end
  endtask

  initial begin
    for (int op = 0; op < 128; op++)
      for (int f3 = 0; f3 < 8; f3++)
        for (int f7 = 0; f7 < 128; f7++)
          apply({7'(f7), 10'($urandom), 3'(f3), 5'($urandom), 7'(op)});

    apply(32'h0000_0073);                               // ECALL
    apply(32'h0010_0073);                               // EBREAK
    for (int k = 0; k < 32; k++) begin                  // near misses of both
      apply(32'h0000_0073 ^ (32'h1 << k));
      apply(32'h0010_0073 ^ (32'h1 << k));
    end
    for (int k = 0; k < 20000; k++) apply($urandom);
    $display("Vectors checked: %0d", tests);
    $display("TEST PASSED");
    $finish;
  end
endmodule
