//-----------------------------------------------------------------------------
// File:    rv32i_lsu.sv
// Purpose: Combinational RV32I Load/Store Unit (little-endian, 32-bit word-
//          wide data memory interface). Handles:
//            - SB/SH/SW lane shifting and dmem_wstrb[3:0] byte-enable masking
//            - LB/LH/LW/LBU/LHU byte/halfword extraction & sign/zero extension
//            - Natural alignment check (suppresses dmem_re/dmem_we if bad)
// Notes:   Toolflow target is Verilator + Yosys + OpenSTA on WSL.
//          Uses explicit case muxing instead of variable shifts so Yosys maps
//          cleanly to compact 2:1 / 4:1 mux cells with predictable STA depth.
//-----------------------------------------------------------------------------

module rv32i_lsu import rv32i_pkg::*; (
  // Core-side inputs (EX in single-cycle; EX/MEM pipeline reg in 5-stage core)
  input  logic [XLEN-1:0]   addr,         // Byte address (alu_result)
  input  logic [XLEN-1:0]   store_data,   // Raw rs2 data (post-fwd in pipeline)
  input  mem_size_e         mem_size,     // MEM_BYTE, MEM_HALF, MEM_WORD
  input  logic              mem_unsigned, // 1 for LBU / LHU
  input  logic              mem_re,
  input  logic              mem_we,

  // Data memory boundary (word-aligned 32-bit little-endian interface)
  output logic [XLEN-1:0]   dmem_addr,    // Word-aligned address ({addr[31:2], 2'b00})
  output logic              dmem_re,      // Qualified read enable (0 if misaligned)
  output logic              dmem_we,      // Qualified write enable (0 if misaligned)
  output logic [STRB_W-1:0] dmem_wstrb,   // Per-byte write strobes [3:0]
  output logic [XLEN-1:0]   dmem_wdata,   // Lane-aligned store data
  input  logic [XLEN-1:0]   dmem_rdata,   // Raw 32-bit word from data memory

  // Core-side outputs
  output logic [XLEN-1:0]   load_data,    // Extracted + sign/zero-extended result
  output logic              misaligned    // 1 if active access breaks alignment
);

  logic [1:0]  addr_lo;
  logic        size_misaligned;
  logic [7:0]  byte_val;
  logic [15:0] half_val;

  // Word-align the external memory address; addr_lo drives internal lane muxes
  assign dmem_addr = {addr[XLEN-1:2], 2'b00};
  assign addr_lo   = addr[1:0];

  // --------------------------------------------------------------------------
  // Natural Alignment Check (RV32I: halfword on 2B, word on 4B boundaries)
  // --------------------------------------------------------------------------
  always_comb begin
    case (mem_size)
      MEM_BYTE: size_misaligned = 1'b0;
      MEM_HALF: size_misaligned = addr_lo[0];
      MEM_WORD: size_misaligned = (addr_lo != 2'b00);
      default:  size_misaligned = 1'b1; // Rejects reserved funct3[1:0] == 2'b11
    endcase
  end

  assign misaligned = (mem_re || mem_we) && size_misaligned;
  assign dmem_re    = mem_re && !size_misaligned;

  // --------------------------------------------------------------------------
  // Store Path: Byte / Halfword / Word Lane Shifting & dmem_wstrb Generation
  // --------------------------------------------------------------------------
  always_comb begin
    // Default keeps inactive cycles zeroed (clean waveforms, lower toggling)
    dmem_wstrb = '0;
    dmem_wdata = '0;

    if (mem_we && !size_misaligned) begin
      case (mem_size)
        MEM_BYTE: begin
          case (addr_lo)
            2'b00: begin dmem_wstrb = 4'b0001; dmem_wdata = {24'b0, store_data[7:0]}; end
            2'b01: begin dmem_wstrb = 4'b0010; dmem_wdata = {16'b0, store_data[7:0], 8'b0}; end
            2'b10: begin dmem_wstrb = 4'b0100; dmem_wdata = {8'b0,  store_data[7:0], 16'b0}; end
            2'b11: begin dmem_wstrb = 4'b1000; dmem_wdata = {store_data[7:0], 24'b0}; end
            default: begin dmem_wstrb = 4'b0000; dmem_wdata = '0; end
          endcase
        end

        MEM_HALF: begin
          if (addr_lo[1]) begin
            dmem_wstrb = 4'b1100;
            dmem_wdata = {store_data[15:0], 16'b0};
          end else begin
            dmem_wstrb = 4'b0011;
            dmem_wdata = {16'b0, store_data[15:0]};
          end
        end

        MEM_WORD: begin
          dmem_wstrb = 4'b1111;
          dmem_wdata = store_data;
        end

        default: begin
          dmem_wstrb = 4'b0000;
          dmem_wdata = '0;
        end
      endcase
    end
  end

  // Guaranteed low whenever dmem_wstrb == 4'b0000 (inactive or misaligned)
  assign dmem_we = |dmem_wstrb;

  // --------------------------------------------------------------------------
  // Load Path: Lane Extraction & Sign / Zero Extension
  // --------------------------------------------------------------------------
  always_comb begin
    case (addr_lo)
      2'b00:   byte_val = dmem_rdata[7:0];
      2'b01:   byte_val = dmem_rdata[15:8];
      2'b10:   byte_val = dmem_rdata[23:16];
      2'b11:   byte_val = dmem_rdata[31:24];
      default: byte_val = 8'b0;
    endcase
  end

  assign half_val = addr_lo[1] ? dmem_rdata[31:16] : dmem_rdata[15:0];

  // Intentionally ungated by mem_re to keep the DMEM -> WB/MEM_WB critical
  // path shallow; reg_we + wb_sel control whether load_data is committed.
  always_comb begin
    case (mem_size)
      MEM_BYTE: load_data = mem_unsigned ? {24'b0, byte_val}
                                         : {{24{byte_val[7]}}, byte_val};
      MEM_HALF: load_data = mem_unsigned ? {16'b0, half_val}
                                         : {{16{half_val[15]}}, half_val};
      MEM_WORD: load_data = dmem_rdata;
      default:  load_data = '0;
    endcase
  end

endmodule : rv32i_lsu