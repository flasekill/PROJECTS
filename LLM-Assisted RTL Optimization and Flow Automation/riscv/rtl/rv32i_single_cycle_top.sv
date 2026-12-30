module rv32i_single_cycle_top import rv32i_pkg::*; (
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
  output logic              misaligned
);

  logic [XLEN-1:0]       pc;
  logic [XLEN-1:0]       pc_plus4;
  logic [XLEN-1:0]       pc_next;
  logic [XLEN-1:0]       target_pc;
  logic                  pc_redirect;
  logic                  branch_taken;

  logic [XLEN-1:0]       inst;
  ctrl_t                 ctrl;
  logic [XLEN-1:0]       imm;

  logic [REG_ADDR_W-1:0] rs1_addr;
  logic [REG_ADDR_W-1:0] rs2_addr;
  logic [REG_ADDR_W-1:0] rd_addr;
  logic [XLEN-1:0]       rs1_data;
  logic [XLEN-1:0]       rs2_data;
  logic [XLEN-1:0]       wb_data;
  logic                  reg_we_qual;

  logic [XLEN-1:0]       alu_a;
  logic [XLEN-1:0]       alu_b;
  logic [XLEN-1:0]       alu_result;

  logic [XLEN-1:0]       load_data;
  logic                  lsu_misaligned;

  assign imem_addr = pc;
  assign inst      = imem_rdata;
  assign pc_plus4  = pc + 32'd4;
  assign pc_next   = pc_redirect ? target_pc : pc_plus4;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      pc <= RESET_PC;
    end else begin
      pc <= pc_next;
    end
  end
  assign rs1_addr = inst[19:15];
  assign rs2_addr = inst[24:20];
  assign rd_addr  = inst[11:7];

  rv32i_decoder u_decoder (
    .inst (inst),
    .ctrl (ctrl)
  );

  rv32i_imm_gen u_imm_gen (
    .inst     (inst[XLEN-1:7]),
    .imm_type (ctrl.imm_type),
    .imm      (imm)
  );

  assign reg_we_qual = ctrl.reg_we && !(ctrl.mem_re && lsu_misaligned);

  rv32i_regfile #(
    .WB_BYPASS (1'b0)
  ) u_regfile (
    .clk      (clk),
    .rst_n    (rst_n),
    .rs1_addr (rs1_addr),
    .rs2_addr (rs2_addr),
    .rs1_data (rs1_data),
    .rs2_data (rs2_data),
    .rd_we    (reg_we_qual),
    .rd_addr  (rd_addr),
    .rd_data  (wb_data)
  );

  assign alu_a = (ctrl.op_a_sel == OP_A_PC)  ? pc  : rs1_data;
  assign alu_b = (ctrl.op_b_sel == OP_B_IMM) ? imm : rs2_data;

  rv32i_alu u_alu (
    .a      (alu_a),
    .b      (alu_b),
    .alu_op (ctrl.alu_op),
    .result (alu_result)
  );

  rv32i_branch_unit u_branch_unit (
    .rs1_data     (rs1_data),
    .rs2_data     (rs2_data),
    .branch_op    (ctrl.branch_op),
    .jump_op      (ctrl.jump_op),
    .alu_result   (alu_result),
    .branch_taken (branch_taken),
    .pc_redirect  (pc_redirect),
    .target_pc    (target_pc)
  );

  rv32i_lsu u_lsu (
    .addr         (alu_result),
    .store_data   (rs2_data),
    .mem_size     (ctrl.mem_size),
    .mem_unsigned (ctrl.mem_unsigned),
    .mem_re       (ctrl.mem_re),
    .mem_we       (ctrl.mem_we),
    .dmem_addr    (dmem_addr),
    .dmem_re      (dmem_re),
    .dmem_we      (dmem_we),
    .dmem_wstrb   (dmem_wstrb),
    .dmem_wdata   (dmem_wdata),
    .dmem_rdata   (dmem_rdata),
    .load_data    (load_data),
    .misaligned   (lsu_misaligned)
  );

  always_comb begin
    case (ctrl.wb_sel)
      WB_ALU:  wb_data = alu_result;
      WB_MEM:  wb_data = load_data;
      WB_PC4:  wb_data = pc_plus4;
      default: wb_data = '0;
    endcase
  end

  assign ecall        = ctrl.is_ecall;
  assign ebreak       = ctrl.is_ebreak;
  assign illegal_inst = ctrl.illegal;
  assign misaligned   = lsu_misaligned;

  logic _unused_sc;
  assign _unused_sc = &{1'b0, ctrl.uses_rs1, ctrl.uses_rs2, branch_taken};

endmodule : rv32i_single_cycle_top
