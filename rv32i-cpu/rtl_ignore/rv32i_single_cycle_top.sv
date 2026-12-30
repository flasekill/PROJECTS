//-----------------------------------------------------------------------------
// File:    rv32i_single_cycle_top.sv
// Purpose: Phase 1 baseline single-cycle RV32I core connecting all 7 shared
//          submodules with external Harvard IMEM/DMEM boundary ports.
//          Memories stay OUTSIDE this module so Yosys + OpenSTA measure pure
//          core logic area and timing paths.
// Notes:
//   - Memory contract: combinational (0-cycle) reads on imem_rdata and
//     dmem_rdata; synchronous writes on posedge clk in the external DMEM.
//   - Reset convention: synchronous active-low rst_n (matches rv32i_regfile).
//   - Connects to user-updated rv32i_alu operand ports .a and .b.
//   - Forces WB_BYPASS(1'b0) on rv32i_regfile to prevent combinational loops.
//   - Toolflow target: Verilator + Yosys (yosys-slang / sv2v) + OpenSTA on WSL.
//-----------------------------------------------------------------------------

module rv32i_single_cycle_top import rv32i_pkg::*; (
  input  logic              clk,
  input  logic              rst_n,

  // External Instruction Memory interface (combinational read)
  output logic [XLEN-1:0]   imem_addr,
  input  logic [XLEN-1:0]   imem_rdata,

  // External Data Memory interface (combinational read, sync write)
  output logic [XLEN-1:0]   dmem_addr,
  output logic              dmem_re,
  output logic              dmem_we,
  output logic [STRB_W-1:0] dmem_wstrb,
  output logic [XLEN-1:0]   dmem_wdata,
  input  logic [XLEN-1:0]   dmem_rdata,

  // Verification / halt status outputs (also keep flags live in Yosys)
  output logic              ecall,
  output logic              ebreak,
  output logic              illegal_inst,
  output logic              misaligned
);

  // --------------------------------------------------------------------------
  // Internal Datapath & Control Signals
  // --------------------------------------------------------------------------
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

  // --------------------------------------------------------------------------
  // Instruction Fetch (PC Register & Next-PC Mux)
  // --------------------------------------------------------------------------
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

  // Register address slices (fixed positions across RV32I formats)
  assign rs1_addr = inst[19:15];
  assign rs2_addr = inst[24:20];
  assign rd_addr  = inst[11:7];

  // --------------------------------------------------------------------------
  // Decode & Immediate Generation
  // --------------------------------------------------------------------------
  rv32i_decoder u_decoder (
    .inst (inst),
    .ctrl (ctrl)
  );

  rv32i_imm_gen u_imm_gen (
    .inst     (inst[XLEN-1:7]),
    .imm_type (ctrl.imm_type),
    .imm      (imm)
  );

  // --------------------------------------------------------------------------
  // Register File (WB_BYPASS = 0 avoids combinational loop in single-cycle)
  // --------------------------------------------------------------------------
  // Suppress rd write if a load fails natural alignment check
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

  // --------------------------------------------------------------------------
  // Execute: Operand Muxes & ALU (uses .a and .b ports)
  // --------------------------------------------------------------------------
  assign alu_a = (ctrl.op_a_sel == OP_A_PC)  ? pc  : rs1_data;
  assign alu_b = (ctrl.op_b_sel == OP_B_IMM) ? imm : rs2_data;

  rv32i_alu u_alu (
    .a      (alu_a),
    .b      (alu_b),
    .alu_op (ctrl.alu_op),
    .result (alu_result)
  );

  // --------------------------------------------------------------------------
  // Branch Comparator & Target Alignment (runs in parallel with ALU)
  // --------------------------------------------------------------------------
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

  // --------------------------------------------------------------------------
  // Load/Store Unit (External DMEM Boundary)
  // --------------------------------------------------------------------------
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

  // --------------------------------------------------------------------------
  // Writeback Mux
  // --------------------------------------------------------------------------
  always_comb begin
    case (ctrl.wb_sel)
      WB_ALU:  wb_data = alu_result;
      WB_MEM:  wb_data = load_data;
      WB_PC4:  wb_data = pc_plus4;
      default: wb_data = '0;
    endcase
  end

  // --------------------------------------------------------------------------
  // Status / Verification Outputs & Lint Sink
  // --------------------------------------------------------------------------
  assign ecall        = ctrl.is_ecall;
  assign ebreak       = ctrl.is_ebreak;
  assign illegal_inst = ctrl.illegal;
  assign misaligned   = lsu_misaligned;

  // Pipeline-only flags and branch_taken are intentionally unused in single-cycle
  logic _unused_sc;
  assign _unused_sc = &{1'b0, ctrl.uses_rs1, ctrl.uses_rs2, branch_taken};

endmodule : rv32i_single_cycle_top