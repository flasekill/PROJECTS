// Self-checking testbench for rv32i_regfile,
// WB_BYPASS = 1 as used by the pipeline. Overrides a parameter, so run with --no-gls.
module tb_rv32i_regfile_bypass;
  logic        clk = 1'b0, rst_n = 1'b0, rd_we = 1'b0;
  logic [4:0]  rs1_addr = '0, rs2_addr = '0, rd_addr = '0;
  logic [31:0] rd_data = '0, rs1_data, rs2_data;
  logic [31:0] mirror [0:31];
  int          tests = 0;

  always #5 clk = ~clk;

  rv32i_regfile #(.WB_BYPASS(1'b1)) dut (
    .clk(clk), .rst_n(rst_n), .rs1_addr(rs1_addr), .rs2_addr(rs2_addr),
    .rs1_data(rs1_data), .rs2_data(rs2_data), .rd_we(rd_we), .rd_addr(rd_addr),
    .rd_data(rd_data));

  function automatic logic [31:0] expected(input logic [4:0] a);
    if (a == 5'd0) return 32'h0;
    if (rd_we && rd_addr == a) return rd_data;   // write-back bypass
    return mirror[a];
  endfunction

  task automatic check_reads();
    #1;
    tests++;
    if (rs1_data !== expected(rs1_addr) || rs2_data !== expected(rs2_addr)) begin
      $display("MISMATCH time %0t rs1=x%0d got %h expected %h, rs2=x%0d got %h expected %h",
               $time, rs1_addr, rs1_data, expected(rs1_addr), rs2_addr, rs2_data, expected(rs2_addr));
      $finish;
    end
  endtask

  // One clock cycle: drive on the falling edge, check, then let the rising edge write
  task automatic cycle(input logic rst, input logic we, input logic [4:0] wa,
                       input logic [31:0] wd, input logic [4:0] a1, input logic [4:0] a2);
    @(negedge clk);
    rst_n = rst; rd_we = we; rd_addr = wa; rd_data = wd; rs1_addr = a1; rs2_addr = a2;
    check_reads();                       // before the edge: reset and write not yet applied
    @(posedge clk);
    #1;
    if (!rst)                    for (int i = 0; i < 32; i++) mirror[i] = 32'h0;
    else if (we && wa != 5'd0)   mirror[wa] = wd;
  endtask

  task automatic read_all();
    for (int i = 0; i < 32; i++) cycle(1'b1, 1'b0, '0, '0, 5'(i), 5'(31 - i));
  endtask

  initial begin
    for (int i = 0; i < 32; i++) mirror[i] = 32'h0;
    repeat (3) @(posedge clk);           // synchronous reset
    read_all();                          // everything reads zero

    for (int i = 0; i < 32; i++)         // write and read back every register, including x0
      cycle(1'b1, 1'b1, 5'(i), $urandom, 5'(i), 5'(i));
    read_all();

    for (int i = 0; i < 20000; i++) begin
      logic       rst, we;
      logic [4:0] wa, a1, a2;
      rst = ($urandom_range(499) != 0);  // occasional reset
      we  = rst && ($urandom_range(3) != 0);
      wa  = 5'($urandom);
      a1  = ($urandom_range(2) == 0) ? wa : 5'($urandom);  // often read the register being written
      a2  = ($urandom_range(2) == 0) ? wa : 5'($urandom);
      cycle(rst, we, wa, $urandom, a1, a2);
    end
    read_all();
    $display("Cycles checked: %0d", tests);
    $display("TEST PASSED");
    $finish;
  end
endmodule
