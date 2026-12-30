//-----------------------------------------------------------------------------
// File:    rv32i_regfile.sv
// Purpose: 32x32 RV32I integer register file with hardwired x0, 1 synchronous
//          write port, 2 combinational read ports, and optional WB-to-ID
//          internal write-first bypass.
// Notes:   Toolflow target is Verilator + Yosys + OpenSTA on WSL.
//          Reset convention: synchronous active-low rst_n (use consistently
//          across all sequential blocks in this project).
//          Instantiate with:
//            - .WB_BYPASS(1'b0) in rv32i_single_cycle_top (avoids comb loop!)
//            - .WB_BYPASS(1'b1) in rv32i_pipe_top (same-cycle WB -> ID fwd)
//-----------------------------------------------------------------------------

module rv32i_regfile import rv32i_pkg::*; #(
  parameter bit WB_BYPASS = 1'b0
) (
  input  logic                  clk,
  input  logic                  rst_n,

  // Read ports (combinational / asynchronous)
  input  logic [REG_ADDR_W-1:0] rs1_addr,
  input  logic [REG_ADDR_W-1:0] rs2_addr,
  output logic [XLEN-1:0]       rs1_data,
  output logic [XLEN-1:0]       rs2_data,

  // Write port (synchronous on posedge clk)
  input  logic                  rd_we,
  input  logic [REG_ADDR_W-1:0] rd_addr,
  input  logic [XLEN-1:0]       rd_data
);

  // 0..31 indexing matches 5-bit addresses cleanly across Verilator/Yosys/sv2v.
  // regs[0] is reset to 0 and never written, so Yosys opt_dff removes its 32 FFs.
  logic [XLEN-1:0] regs [REG_COUNT];

  // --------------------------------------------------------------------------
  // Synchronous Write Port (active-low sync reset; x0 writes suppressed)
  // --------------------------------------------------------------------------
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      for (int i = 0; i < REG_COUNT; i++) begin
        regs[i] <= '0;
      end
    end else if (rd_we && (rd_addr != '0)) begin
      regs[rd_addr] <= rd_data;
    end
  end

  // --------------------------------------------------------------------------
  // Combinational Read Ports (with optional WB-to-ID bypass)
  // --------------------------------------------------------------------------
  generate
    if (WB_BYPASS) begin : gen_wb_bypass
      always_comb begin
        // Check x0 first so an active write to x0 can never bypass non-zero data
        if (rs1_addr == '0) begin
          rs1_data = '0;
        end else if (rd_we && (rd_addr == rs1_addr)) begin
          rs1_data = rd_data;
        end else begin
          rs1_data = regs[rs1_addr];
        end

        if (rs2_addr == '0) begin
          rs2_data = '0;
        end else if (rd_we && (rd_addr == rs2_addr)) begin
          rs2_data = rd_data;
        end else begin
          rs2_data = regs[rs2_addr];
        end
      end
    end else begin : gen_no_bypass
      always_comb begin
        rs1_data = (rs1_addr == '0) ? '0 : regs[rs1_addr];
        rs2_data = (rs2_addr == '0) ? '0 : regs[rs2_addr];
      end
    end
  endgenerate

endmodule : rv32i_regfile