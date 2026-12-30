// Self-checking testbench for rv32i_hazard_unit. Uses ports only (gate-level safe).
module tb_rv32i_hazard_unit;
  logic       id_valid, id_uses_rs1, id_uses_rs2;
  logic       ex_valid, ex_uses_rs1, ex_uses_rs2, ex_mem_re, ex_pc_redirect;
  logic       mem_valid, mem_reg_we, mem_mem_re, wb_valid, wb_reg_we;
  logic [4:0] id_rs1_addr, id_rs2_addr, ex_rs1_addr, ex_rs2_addr, ex_rd_addr;
  logic [4:0] mem_rd_addr, wb_rd_addr;
  logic [1:0] fwd_a_sel, fwd_b_sel;
  logic       stall_if, stall_id, flush_if_id, flush_id_ex;
  int         n_mem = 0, n_wb = 0, n_stall = 0, n_flush = 0;
  localparam int VECTORS = 100000;

  rv32i_hazard_unit dut (
    .id_valid(id_valid), .id_rs1_addr(id_rs1_addr), .id_rs2_addr(id_rs2_addr),
    .id_uses_rs1(id_uses_rs1), .id_uses_rs2(id_uses_rs2),
    .ex_valid(ex_valid), .ex_rs1_addr(ex_rs1_addr), .ex_rs2_addr(ex_rs2_addr),
    .ex_uses_rs1(ex_uses_rs1), .ex_uses_rs2(ex_uses_rs2), .ex_rd_addr(ex_rd_addr),
    .ex_mem_re(ex_mem_re), .ex_pc_redirect(ex_pc_redirect),
    .mem_valid(mem_valid), .mem_reg_we(mem_reg_we), .mem_mem_re(mem_mem_re),
    .mem_rd_addr(mem_rd_addr), .wb_valid(wb_valid), .wb_reg_we(wb_reg_we),
    .wb_rd_addr(wb_rd_addr), .fwd_a_sel(fwd_a_sel), .fwd_b_sel(fwd_b_sel),
    .stall_if(stall_if), .stall_id(stall_id), .flush_if_id(flush_if_id),
    .flush_id_ex(flush_id_ex));

  function automatic logic [4:0] rreg();               // small pool = many matches
    if ($urandom_range(9) < 8) return 5'($urandom_range(3));
    return 5'($urandom);
  endfunction

  function automatic logic likely();                   // 1 about 80% of the time
    return $urandom_range(9) < 8;
  endfunction

  function automatic logic [1:0] fwd(input logic [4:0] rs, input logic uses);
    if (!ex_valid || !uses || rs == 5'd0) return 2'd0;
    if (mem_valid && mem_reg_we && !mem_mem_re && mem_rd_addr == rs) return 2'd1;  // EX/MEM wins
    if (wb_valid && wb_reg_we && wb_rd_addr == rs) return 2'd2;                    // MEM/WB
    return 2'd0;
  endfunction

  initial begin
    for (int i = 0; i < VECTORS; i++) begin
      logic       load_use;
      logic [1:0] ea, eb;
      id_valid = likely(); ex_valid = likely(); mem_valid = likely(); wb_valid = likely();
      id_uses_rs1 = likely(); id_uses_rs2 = likely(); ex_uses_rs1 = likely(); ex_uses_rs2 = likely();
      mem_reg_we = likely(); wb_reg_we = likely();
      ex_mem_re = 1'($urandom); mem_mem_re = 1'($urandom);
      ex_pc_redirect = ($urandom_range(4) == 0);
      id_rs1_addr = rreg(); id_rs2_addr = rreg(); ex_rs1_addr = rreg(); ex_rs2_addr = rreg();
      ex_rd_addr = rreg(); mem_rd_addr = rreg(); wb_rd_addr = rreg();
      #5;
      ea = fwd(ex_rs1_addr, ex_uses_rs1);
      eb = fwd(ex_rs2_addr, ex_uses_rs2);
      load_use = id_valid && ex_valid && ex_mem_re && ex_rd_addr != 5'd0 &&
                 ((id_uses_rs1 && id_rs1_addr == ex_rd_addr) ||
                  (id_uses_rs2 && id_rs2_addr == ex_rd_addr));
      if (fwd_a_sel !== ea || fwd_b_sel !== eb ||
          stall_if !== (load_use && !ex_pc_redirect) || stall_id !== (load_use && !ex_pc_redirect) ||
          flush_if_id !== ex_pc_redirect || flush_id_ex !== (ex_pc_redirect || load_use)) begin
        $display("MISMATCH vector %0d: fwd_a=%0d/%0d fwd_b=%0d/%0d (got/expected)", i,
                 fwd_a_sel, ea, fwd_b_sel, eb);
        $display("MISMATCH load_use=%b redirect=%b got stall_if=%b stall_id=%b flush_if_id=%b flush_id_ex=%b",
                 load_use, ex_pc_redirect, stall_if, stall_id, flush_if_id, flush_id_ex);
        $finish;
      end
      if (ea == 2'd1 || eb == 2'd1) n_mem++;
      if (ea == 2'd2 || eb == 2'd2) n_wb++;
      if (load_use && !ex_pc_redirect) n_stall++;
      if (ex_pc_redirect) n_flush++;
    end
    $display("Vectors: %0d, MEM forwards: %0d, WB forwards: %0d, stalls: %0d, flushes: %0d",
             VECTORS, n_mem, n_wb, n_stall, n_flush);
    if (n_mem == 0 || n_wb == 0 || n_stall == 0 || n_flush == 0)
      $display("FAIL a hazard case was never exercised");
    else
      $display("TEST PASSED");
    $finish;
  end
endmodule
