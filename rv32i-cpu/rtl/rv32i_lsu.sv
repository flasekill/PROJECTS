module rv32i_lsu import rv32i_pkg::*; (
  input  logic [XLEN-1:0]   addr,       
  input  logic [XLEN-1:0]   store_data,   
  input  mem_size_e         mem_size,     
  input  logic              mem_unsigned, 
  input  logic              mem_re,
  input  logic              mem_we,

  output logic [XLEN-1:0]   dmem_addr,    
  output logic              dmem_re,     
  output logic              dmem_we,      
  output logic [STRB_W-1:0] dmem_wstrb,   
  output logic [XLEN-1:0]   dmem_wdata,  
  input  logic [XLEN-1:0]   dmem_rdata,   

  output logic [XLEN-1:0]   load_data,    
  output logic              misaligned   
);

  logic [1:0]  addr_lo;
  logic        size_misaligned;
  logic [7:0]  byte_val;
  logic [15:0] half_val;

  assign dmem_addr = {addr[XLEN-1:2], 2'b00};
  assign addr_lo   = addr[1:0];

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

  always_comb begin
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


  assign dmem_we = |dmem_wstrb;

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
