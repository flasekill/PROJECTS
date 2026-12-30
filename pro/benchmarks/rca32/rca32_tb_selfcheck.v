`timescale 1ns/1ps

// Self-checking testbench for rca32.
// Corner cases plus 20,000 random vectors, compared with a + b + cin.
// The wait between vectors is long (100 ns) on purpose: in gate-level simulation
// every SKY130 cell has a 1 ns unit delay, and a 32-bit ripple carry needs ~33 ns
// to settle. A short wait would make a correct netlist look wrong.

module tb_rca32;
    reg  [31:0] a, b;
    reg         cin;
    wire [31:0] sum;
    wire        cout;

    reg  [32:0] expected;
    integer     i, errors;

    rca32 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    task check;
        begin
            #100;
            expected = {1'b0, a} + {1'b0, b} + cin;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("ERROR: a=%h b=%h cin=%b -> got %h, expected %h",
                             a, b, cin, {cout, sum}, expected);
            end
        end
    endtask

    initial begin
        errors = 0;

        // Corner cases: zero, all ones, full carry propagation, alternating bits
        a = 32'h0000_0000; b = 32'h0000_0000; cin = 1'b0; check;
        a = 32'hFFFF_FFFF; b = 32'h0000_0000; cin = 1'b1; check;
        a = 32'hFFFF_FFFF; b = 32'hFFFF_FFFF; cin = 1'b1; check;
        a = 32'h7FFF_FFFF; b = 32'h0000_0001; cin = 1'b0; check;
        a = 32'hAAAA_AAAA; b = 32'h5555_5555; cin = 1'b1; check;
        a = 32'h8000_0000; b = 32'h8000_0000; cin = 1'b0; check;

        // Random vectors
        for (i = 0; i < 20000; i = i + 1) begin
            a = $random; b = $random; cin = $random;
            check;
        end

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
