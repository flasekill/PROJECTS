//-----------------------------------------------------------------------------
// File:    rv32i_hazard_unit.sv
// Purpose: Combinational hazard detection and forwarding control for the
//          5-stage RV32I pipeline:
//            - EX operand forwarding (EX/MEM priority over MEM/WB, x0-guarded)
//            - 1-cycle load-use interlock stall (IF & ID freeze + EX bubble)
//            - Control-hazard flush (branch / JAL / JALR resolved in EX)
// Notes:   Toolflow target is Verilator 5.x + Yosys + OpenSTA on WSL.
//          WB -> ID same-cycle forwarding lives inside rv32i_regfile
//          (WB_BYPASS = 1'b1), not here.
//-----------------------------------------------------------------------------

module rv32i_hazard_unit import rv32i_pkg::*; (
  // ID stage (consumer currently in IF/ID, checked for load-use stalls)
  input  logic                  id_valid,
  input  logic [REG_ADDR_W-1:0] id_rs1_addr,
  input  logic [REG_ADDR_W-1:0] id_rs2_addr,
  input  logic                  id_uses_rs1,
  input  logic                  id_uses_rs2,

  // EX stage (current instruction in ID/EX)
  input  logic                  ex_valid,
  input  logic [REG_ADDR_W-1:0] ex_rs1_addr,
  input  logic [REG_ADDR_W-1:0] ex_rs2_addr,
  input  logic                  ex_uses_rs1,
  input  logic                  ex_uses_rs2,
  input  logic [REG_ADDR_W-1:0] ex_rd_addr,
  input  logic                  ex_mem_re,
  input  logic                  ex_pc_redirect,

  // MEM stage (younger producer in EX/MEM)
  input  logic                  mem_valid,
  input  logic                  mem_reg_we,
  input  logic                  mem_mem_re,
  input  logic [REG_ADDR_W-1:0] mem_rd_addr,

  // WB stage (older producer in MEM/WB)
  input  logic                  wb_valid,
  input  logic                  wb_reg_we,
  input  logic [REG_ADDR_W-1:0] wb_rd_addr,

  // Forwarding mux selects for EX stage (drives rs1_fwd / rs2_fwd)
  output fwd_sel_e              fwd_a_sel,
  output fwd_sel_e              fwd_b_sel,

  // Pipeline stall and flush controls
  output logic                  stall_if,
  output logic                  stall_id,
  output logic                  flush_if_id,
  output logic                  flush_id_ex
);

  logic mem_fwd_en;
  logic wb_fwd_en;
  logic rs1_load_hazard;
  logic rs2_load_hazard;
  logic load_use_stall;

  // --------------------------------------------------------------------------
  // EX-Stage Data Forwarding (EX/MEM > MEM/WB > ID/EX register value)
  // --------------------------------------------------------------------------
  // Guard against x0 and never forward a load out of EX/MEM (its alu_result
  // holds a memory address, not load data).
  assign mem_fwd_en = mem_valid && mem_reg_we && !mem_mem_re && (mem_rd_addr != '0);
  assign wb_fwd_en  = wb_valid  && wb_reg_we  && (wb_rd_addr != '0);

  always_comb begin
    fwd_a_sel = FWD_NONE;
    if (ex_valid && ex_uses_rs1 && (ex_rs1_addr != '0)) begin
      if (mem_fwd_en && (mem_rd_addr == ex_rs1_addr)) begin
        fwd_a_sel = FWD_EX_MEM;
      end else if (wb_fwd_en && (wb_rd_addr == ex_rs1_addr)) begin
        fwd_a_sel = FWD_MEM_WB;
      end
    end

    fwd_b_sel = FWD_NONE;
    if (ex_valid && ex_uses_rs2 && (ex_rs2_addr != '0)) begin
      if (mem_fwd_en && (mem_rd_addr == ex_rs2_addr)) begin
        fwd_b_sel = FWD_EX_MEM;
      end else if (wb_fwd_en && (wb_rd_addr == ex_rs2_addr)) begin
        fwd_b_sel = FWD_MEM_WB;
      end
    end
  end

  // --------------------------------------------------------------------------
  // Load-Use Interlock (1-cycle stall when EX is a load feeding ID)
  // --------------------------------------------------------------------------
  assign rs1_load_hazard = id_uses_rs1 && (id_rs1_addr == ex_rd_addr);
  assign rs2_load_hazard = id_uses_rs2 && (id_rs2_addr == ex_rd_addr);

  assign load_use_stall  = id_valid &&
                           ex_valid &&
                           ex_mem_re &&
                           (ex_rd_addr != '0) &&
                           (rs1_load_hazard || rs2_load_hazard);

  // --------------------------------------------------------------------------
  // Stall & Flush Resolution (EX branch/jump redirect overrides stall)
  // --------------------------------------------------------------------------
  assign stall_if    = load_use_stall && !ex_pc_redirect;
  assign stall_id    = load_use_stall && !ex_pc_redirect;
  assign flush_if_id = ex_pc_redirect;
  assign flush_id_ex = ex_pc_redirect || load_use_stall;

endmodule : rv32i_hazard_unit