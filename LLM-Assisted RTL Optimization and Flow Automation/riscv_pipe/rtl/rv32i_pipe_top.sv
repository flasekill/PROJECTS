module rv32i_pipe_top import rv32i_pkg::*; (
  input  logic              clk,
  input  logic              rst_n,
  output logic [XLEN-1:0]   imem_addr,
  input  logic [XLEN-1:0]   imem_rdata,
  output logic [XLEN-1:0]   dmem_addr,
  output logic              dmem_re,
  output logic              dmem_we,
  output logic [STRB_W-1:0] dmem_wstrb,
  output logic [XLEN-1:0]   dmem_wdata,
  input  logic [XLEN-1:0]   dmem_rdata,
  output logic              ecall,
  output logic              ebreak,
  output logic              illegal_inst,
  output logic              misaligned,
  output logic              retired       
);

  logic [XLEN-1:0] pc_q;
  if_id_t          if_id_q;
  id_ex_t          id_ex_q;
  ex_mem_t         ex_mem_q;
  mem_wb_t         mem_wb_q;

  logic [XLEN-1:0]       if_pc_plus4;
  logic [XLEN-1:0]       pc_next;

  ctrl_t                 id_ctrl;
  logic [XLEN-1:0]       id_imm;
  logic [REG_ADDR_W-1:0] id_rs1_addr;
  logic [REG_ADDR_W-1:0] id_rs2_addr;
  logic [REG_ADDR_W-1:0] id_rd_addr;
  logic [XLEN-1:0]       id_rs1_data;
  logic [XLEN-1:0]       id_rs2_data;

  fwd_sel_e              fwd_a_sel;
  fwd_sel_e              fwd_b_sel;
  logic [XLEN-1:0]       ex_mem_fwd_data;
  logic [XLEN-1:0]       rs1_fwd;
  logic [XLEN-1:0]       rs2_fwd;
  logic [XLEN-1:0]       alu_a;
  logic [XLEN-1:0]       alu_b;
  logic [XLEN-1:0]       alu_result;
  logic                  branch_taken;
  logic                  pc_redirect_raw;
  logic                  ex_pc_redirect;
  logic [XLEN-1:0]       target_pc;

  logic                  stall_if;
  logic                  stall_id;
  logic                  flush_if_id;
  logic                  flush_id_ex;

  logic [XLEN-1:0]       load_data;
  logic                  lsu_misaligned;

  logic [XLEN-1:0]       wb_data;
  logic                  wb_reg_we;

  assign imem_addr   = pc_q;
  assign if_pc_plus4 = pc_q + 32'd4;
  assign pc_next     = ex_pc_redirect ? target_pc : if_pc_plus4;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      pc_q <= RESET_PC;
    end else if (!stall_if) begin
      pc_q <= pc_next;
    end
  end

  always_ff @(posedge clk) begin
    if (!rst_n || flush_if_id) begin
      if_id_q.valid <= 1'b0;
      if_id_q.inst  <= NOP_INST;
    end else if (!stall_id) begin
      if_id_q.valid    <= 1'b1;
      if_id_q.pc       <= pc_q;
      if_id_q.pc_plus4 <= if_pc_plus4;
      if_id_q.inst     <= imem_rdata;
    end
  end

  assign id_rs1_addr = if_id_q.inst[19:15];
  assign id_rs2_addr = if_id_q.inst[24:20];
  assign id_rd_addr  = if_id_q.inst[11:7];

  rv32i_decoder u_decoder (
    .inst (if_id_q.inst),
    .ctrl (id_ctrl)
  );

  rv32i_imm_gen u_imm_gen (
    .inst     (if_id_q.inst[XLEN-1:7]),
    .imm_type (id_ctrl.imm_type),
    .imm      (id_imm)
  );

  rv32i_regfile #(
    .WB_BYPASS (1'b1)
  ) u_regfile (
    .clk      (clk),
    .rst_n    (rst_n),
    .rs1_addr (id_rs1_addr),
    .rs2_addr (id_rs2_addr),
    .rs1_data (id_rs1_data),
    .rs2_data (id_rs2_data),
    .rd_we    (wb_reg_we),
    .rd_addr  (mem_wb_q.rd_addr),
    .rd_data  (wb_data)
  );

  always_ff @(posedge clk) begin
    if (!rst_n || flush_id_ex) begin
      id_ex_q.valid <= 1'b0;
      id_ex_q.ctrl  <= CTRL_NOP;
    end else begin
      id_ex_q.valid    <= if_id_q.valid;
      id_ex_q.pc       <= if_id_q.pc;
      id_ex_q.pc_plus4 <= if_id_q.pc_plus4;
      id_ex_q.rs1_data <= id_rs1_data;
      id_ex_q.rs2_data <= id_rs2_data;
      id_ex_q.imm      <= id_imm;
      id_ex_q.rs1_addr <= id_rs1_addr;
      id_ex_q.rs2_addr <= id_rs2_addr;
      id_ex_q.rd_addr  <= id_rd_addr;
      id_ex_q.ctrl     <= if_id_q.valid ? id_ctrl : CTRL_NOP;
    end
  end

  rv32i_hazard_unit u_hazard_unit (
    .id_valid       (if_id_q.valid),
    .id_rs1_addr    (id_rs1_addr),
    .id_rs2_addr    (id_rs2_addr),
    .id_uses_rs1    (id_ctrl.uses_rs1),
    .id_uses_rs2    (id_ctrl.uses_rs2),

    .ex_valid       (id_ex_q.valid),
    .ex_rs1_addr    (id_ex_q.rs1_addr),
    .ex_rs2_addr    (id_ex_q.rs2_addr),
    .ex_uses_rs1    (id_ex_q.ctrl.uses_rs1),
    .ex_uses_rs2    (id_ex_q.ctrl.uses_rs2),
    .ex_rd_addr     (id_ex_q.rd_addr),
    .ex_mem_re      (id_ex_q.ctrl.mem_re),
    .ex_pc_redirect (ex_pc_redirect),

    .mem_valid      (ex_mem_q.valid),
    .mem_reg_we     (ex_mem_q.reg_we),
    .mem_mem_re     (ex_mem_q.mem_re),
    .mem_rd_addr    (ex_mem_q.rd_addr),

    .wb_valid       (mem_wb_q.valid),
    .wb_reg_we      (mem_wb_q.reg_we),
    .wb_rd_addr     (mem_wb_q.rd_addr),

    .fwd_a_sel      (fwd_a_sel),
    .fwd_b_sel      (fwd_b_sel),
    .stall_if       (stall_if),
    .stall_id       (stall_id),
    .flush_if_id    (flush_if_id),
    .flush_id_ex    (flush_id_ex)
  );

  assign ex_mem_fwd_data = (ex_mem_q.wb_sel == WB_PC4) ? ex_mem_q.pc_plus4
                                                       : ex_mem_q.alu_result;

  always_comb begin
    case (fwd_a_sel)
      FWD_EX_MEM: rs1_fwd = ex_mem_fwd_data;
      FWD_MEM_WB: rs1_fwd = wb_data;
      default:    rs1_fwd = id_ex_q.rs1_data;
    endcase

    case (fwd_b_sel)
      FWD_EX_MEM: rs2_fwd = ex_mem_fwd_data;
      FWD_MEM_WB: rs2_fwd = wb_data;
      default:    rs2_fwd = id_ex_q.rs2_data;
    endcase
  end

  assign alu_a = (id_ex_q.ctrl.op_a_sel == OP_A_PC)  ? id_ex_q.pc  : rs1_fwd;
  assign alu_b = (id_ex_q.ctrl.op_b_sel == OP_B_IMM) ? id_ex_q.imm : rs2_fwd;

  rv32i_alu u_alu (
    .a      (alu_a),
    .b      (alu_b),
    .alu_op (id_ex_q.ctrl.alu_op),
    .result (alu_result)
  );

  rv32i_branch_unit u_branch_unit (
    .rs1_data     (rs1_fwd),
    .rs2_data     (rs2_fwd),
    .branch_op    (id_ex_q.ctrl.branch_op),
    .jump_op      (id_ex_q.ctrl.jump_op),
    .alu_result   (alu_result),
    .branch_taken (branch_taken),
    .pc_redirect  (pc_redirect_raw),
    .target_pc    (target_pc)
  );

  assign ex_pc_redirect = id_ex_q.valid && pc_redirect_raw;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      ex_mem_q.valid     <= 1'b0;
      ex_mem_q.mem_re    <= 1'b0;
      ex_mem_q.mem_we    <= 1'b0;
      ex_mem_q.reg_we    <= 1'b0;
      ex_mem_q.is_ecall  <= 1'b0;
      ex_mem_q.is_ebreak <= 1'b0;
      ex_mem_q.illegal   <= 1'b0;
    end else begin
      ex_mem_q.valid        <= id_ex_q.valid;
      ex_mem_q.pc_plus4     <= id_ex_q.pc_plus4;
      ex_mem_q.alu_result   <= alu_result;
      ex_mem_q.store_data   <= rs2_fwd; 
      ex_mem_q.rd_addr      <= id_ex_q.rd_addr;
      ex_mem_q.wb_sel       <= id_ex_q.ctrl.wb_sel;
      ex_mem_q.mem_size     <= id_ex_q.ctrl.mem_size;
      ex_mem_q.mem_unsigned <= id_ex_q.ctrl.mem_unsigned;
      ex_mem_q.mem_re       <= id_ex_q.valid && id_ex_q.ctrl.mem_re;
      ex_mem_q.mem_we       <= id_ex_q.valid && id_ex_q.ctrl.mem_we;
      ex_mem_q.reg_we       <= id_ex_q.valid && id_ex_q.ctrl.reg_we;
      ex_mem_q.is_ecall     <= id_ex_q.valid && id_ex_q.ctrl.is_ecall;
      ex_mem_q.is_ebreak    <= id_ex_q.valid && id_ex_q.ctrl.is_ebreak;
      ex_mem_q.illegal      <= id_ex_q.valid && id_ex_q.ctrl.illegal;
    end
  end

  rv32i_lsu u_lsu (
    .addr         (ex_mem_q.alu_result),
    .store_data   (ex_mem_q.store_data),
    .mem_size     (ex_mem_q.mem_size),
    .mem_unsigned (ex_mem_q.mem_unsigned),
    .mem_re       (ex_mem_q.valid && ex_mem_q.mem_re),
    .mem_we       (ex_mem_q.valid && ex_mem_q.mem_we),
    .dmem_addr    (dmem_addr),
    .dmem_re      (dmem_re),
    .dmem_we      (dmem_we),
    .dmem_wstrb   (dmem_wstrb),
    .dmem_wdata   (dmem_wdata),
    .dmem_rdata   (dmem_rdata),
    .load_data    (load_data),
    .misaligned   (lsu_misaligned)
  );

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      mem_wb_q.valid     <= 1'b0;
      mem_wb_q.reg_we    <= 1'b0;
      mem_wb_q.is_ecall  <= 1'b0;
      mem_wb_q.is_ebreak <= 1'b0;
      mem_wb_q.illegal   <= 1'b0;
    end else begin
      mem_wb_q.valid      <= ex_mem_q.valid;
      mem_wb_q.pc_plus4   <= ex_mem_q.pc_plus4;
      mem_wb_q.alu_result <= ex_mem_q.alu_result;
      mem_wb_q.mem_rdata  <= load_data;
      mem_wb_q.rd_addr    <= ex_mem_q.rd_addr;
      mem_wb_q.wb_sel     <= ex_mem_q.wb_sel;
      mem_wb_q.reg_we     <= ex_mem_q.valid && ex_mem_q.reg_we &&
                             !(ex_mem_q.mem_re && lsu_misaligned);
      mem_wb_q.is_ecall   <= ex_mem_q.valid && ex_mem_q.is_ecall;
      mem_wb_q.is_ebreak  <= ex_mem_q.valid && ex_mem_q.is_ebreak;
      mem_wb_q.illegal    <= ex_mem_q.valid && ex_mem_q.illegal;
    end
  end

  always_comb begin
    case (mem_wb_q.wb_sel)
      WB_ALU:  wb_data = mem_wb_q.alu_result;
      WB_MEM:  wb_data = mem_wb_q.mem_rdata;
      WB_PC4:  wb_data = mem_wb_q.pc_plus4;
      default: wb_data = '0;
    endcase
  end

  assign wb_reg_we = mem_wb_q.valid && mem_wb_q.reg_we;

  assign ecall        = mem_wb_q.valid && mem_wb_q.is_ecall;
  assign ebreak       = mem_wb_q.valid && mem_wb_q.is_ebreak;
  assign illegal_inst = mem_wb_q.valid && mem_wb_q.illegal;
  assign misaligned   = ex_mem_q.valid && lsu_misaligned;
  assign retired      = mem_wb_q.valid;

  logic _unused_pipe;
  assign _unused_pipe = &{1'b0, id_ex_q.ctrl.imm_type, branch_taken};

endmodule : rv32i_pipe_top