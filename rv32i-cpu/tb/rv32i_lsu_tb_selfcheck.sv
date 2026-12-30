// Self-checking testbench for rv32i_lsu. Uses ports only (gate-level safe).
module tb_rv32i_lsu;
  logic [31:0] addr, store_data, dmem_addr, dmem_wdata, dmem_rdata, load_data;
  logic [1:0]  mem_size;
  logic [3:0]  dmem_wstrb;
  logic        mem_unsigned, mem_re, mem_we, dmem_re, dmem_we, misaligned;
  int          tests = 0;

  /* verilator lint_off ENUMVALUE */
  rv32i_lsu dut (
    .addr(addr), .store_data(store_data), .mem_size(mem_size), .mem_unsigned(mem_unsigned),
    .mem_re(mem_re), .mem_we(mem_we), .dmem_addr(dmem_addr), .dmem_re(dmem_re),
    .dmem_we(dmem_we), .dmem_wstrb(dmem_wstrb), .dmem_wdata(dmem_wdata),
    .dmem_rdata(dmem_rdata), .load_data(load_data), .misaligned(misaligned));
  /* verilator lint_on ENUMVALUE */

  task automatic verify();
    logic        bad, do_write;
    logic [3:0]  strb;
    logic [31:0] wdata, shifted, load;
    #5;
    bad = (mem_size == 2'd1 && addr[0]) || (mem_size == 2'd2 && addr[1:0] != 2'b00) ||
          (mem_size == 2'd3);
    do_write = mem_we && !bad;
    strb = 4'b0000; wdata = 32'h0;
    shifted = dmem_rdata >> {addr[1:0], 3'b000};
    case (mem_size)
      2'd0: begin
        if (do_write) begin
          strb  = 4'b0001 << addr[1:0];
          wdata = (store_data & 32'h0000_00FF) << {addr[1:0], 3'b000};
        end
        load = mem_unsigned ? (shifted & 32'h0000_00FF) : 32'($signed(shifted[7:0]));
      end
      2'd1: begin
        if (do_write) begin
          strb  = 4'b0011 << addr[1:0];
          wdata = (store_data & 32'h0000_FFFF) << {addr[1:0], 3'b000};
        end
        load = mem_unsigned ? (shifted & 32'h0000_FFFF) : 32'($signed(shifted[15:0]));
      end
      2'd2: begin
        if (do_write) begin strb = 4'b1111; wdata = store_data; end
        load = dmem_rdata;
      end
      default: load = 32'h0;
    endcase
    tests++;
    if (dmem_addr !== {addr[31:2], 2'b00} || misaligned !== ((mem_re || mem_we) && bad) ||
        dmem_re !== (mem_re && !bad) || dmem_we !== (strb != 4'b0000) ||
        dmem_wstrb !== strb || dmem_wdata !== wdata ||
        ((!bad || mem_size == 2'd3) && load_data !== load)) begin
      $display("MISMATCH addr=%h size=%0d unsigned=%b re=%b we=%b store=%h rdata=%h",
               addr, mem_size, mem_unsigned, mem_re, mem_we, store_data, dmem_rdata);
      $display("MISMATCH got strb=%b wdata=%h load=%h mis=%b; expected strb=%b wdata=%h load=%h",
               dmem_wstrb, dmem_wdata, load_data, misaligned, strb, wdata, load);
      $finish;
    end
  endtask

  initial begin
    for (int i = 0; i < 300; i++)
      for (int c = 0; c < 128; c++) begin   // every size/offset/unsigned/re/we combination
        {mem_size, mem_unsigned, mem_re, mem_we} = c[6:2];
        addr = {30'($urandom), c[1:0]};
        store_data = $urandom;
        dmem_rdata = $urandom;
        verify();
      end
    $display("Vectors checked: %0d", tests);
    $display("TEST PASSED");
    $finish;
  end
endmodule
