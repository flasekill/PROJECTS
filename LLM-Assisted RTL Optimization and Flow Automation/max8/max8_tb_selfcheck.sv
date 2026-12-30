`timescale 1ns/1ps

// Self-checking testbench for max8 (SystemVerilog, works with Verilator).
// Corner cases (all equal, maximum in every position) plus 20,000 random
// vectors, compared with a reference maximum computed in the testbench.
// The inputs are a PACKED array on purpose: Verilator 5.020 does not pass writes
// to elements of an unpacked array (logic [7:0] d [8]) through to module ports.

module tb_max8;
    logic [7:0][7:0] d;     // d[k] is input value k
    logic [7:0]      max;
    logic [7:0]      expected;
    int              errors = 0;

    max8 dut (.d0(d[0]), .d1(d[1]), .d2(d[2]), .d3(d[3]),
              .d4(d[4]), .d5(d[5]), .d6(d[6]), .d7(d[7]), .max(max));

    task automatic check();
        #100;
        expected = d[0];
        for (int k = 1; k < 8; k++)
            if (d[k] > expected) expected = d[k];
        if (max !== expected) begin
            errors++;
            if (errors <= 10)
                $display("ERROR: inputs %h -> got %h, expected %h", d, max, expected);
        end
    endtask

    initial begin
        d = '0;      check();   // all equal
        d = '1;      check();
        for (int i = 0; i < 8; i++) begin          // maximum in each position
            for (int k = 0; k < 8; k++) d[k] = 8'h10 + 8'(k);
            d[i] = 8'hF0;
            check();
        end
        repeat (20000) begin                       // random vectors
            for (int k = 0; k < 8; k++) d[k] = 8'($urandom);
            check();
        end

        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
