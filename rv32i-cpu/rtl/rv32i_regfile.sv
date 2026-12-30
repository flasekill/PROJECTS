module rv32i_regfile import rv32i_pkg::*; #(
  parameter bit WB_BYPASS = 1'b0
) (
  input  logic                  clk,
  input  logic                  rst_n,

  input  logic [REG_ADDR_W-1:0] rs1_addr,
  input  logic [REG_ADDR_W-1:0] rs2_addr,
  output logic [XLEN-1:0]       rs1_data,
  output logic [XLEN-1:0]       rs2_data,

  input  logic                  rd_we,
  input  logic [REG_ADDR_W-1:0] rd_addr,
  input  logic [XLEN-1:0]       rd_data
);

  logic [XLEN-1:0] regs [REG_COUNT];

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      for (int i = 0; i < REG_COUNT; i++) begin
        regs[i] <= '0;
      end
    end else if (rd_we && (rd_addr != '0)) begin
      regs[rd_addr] <= rd_data;
    end
  end

  generate
    if (WB_BYPASS) begin : gen_wb_bypass
      always_comb begin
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
