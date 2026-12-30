`timescale 1ns/1ps

// Self-checking testbench for full_adder: all 8 input combinations.
// Prints "TEST PASSED" only if every check succeeds.
module tb_full_adder;
    logic       a, b, cin;
    logic       sum, cout;
    logic [1:0] expected;
    int         errors = 0;

    full_adder dut (.a, .b, .cin, .sum, .cout);

    initial begin
        $dumpfile("full_adder.vcd");
        $dumpvars(0, tb_full_adder);

        for (int i = 0; i < 8; i++) begin
            {a, b, cin} = 3'(i);
            #10;
            expected = a + b + cin;
            if ({cout, sum} !== expected) begin
                errors++;
                $display("ERROR at t=%0t: a=%b b=%b cin=%b -> got {cout,sum}=%b%b, expected %b",
                         $time, a, b, cin, cout, sum, expected);
            end else begin
                $display("ok: a=%b b=%b cin=%b -> cout=%b sum=%b", a, b, cin, cout, sum);
            end
        end

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
