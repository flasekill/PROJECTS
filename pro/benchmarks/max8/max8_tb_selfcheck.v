`timescale 1ns/1ps

// Self-checking testbench for max8.
// Corner cases (all equal, maximum in every position) plus 20,000 random
// vectors, compared with a reference maximum computed in the testbench.
// 100 ns between vectors leaves time for gate-level unit delays to settle.

module tb_max8;
    reg  [7:0] d [0:7];
    wire [7:0] max;

    reg  [7:0] expected;
    integer    i, k, errors;

    max8 dut (.d0(d[0]), .d1(d[1]), .d2(d[2]), .d3(d[3]),
              .d4(d[4]), .d5(d[5]), .d6(d[6]), .d7(d[7]), .max(max));

    task check;
        begin
            #100;
            expected = d[0];
            for (k = 1; k < 8; k = k + 1)
                if (d[k] > expected) expected = d[k];
            if (max !== expected) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("ERROR: inputs %h %h %h %h %h %h %h %h -> got %h, expected %h",
                             d[0], d[1], d[2], d[3], d[4], d[5], d[6], d[7], max, expected);
            end
        end
    endtask

    initial begin
        errors = 0;

        // All equal
        for (k = 0; k < 8; k = k + 1) d[k] = 8'h00;
        check;
        for (k = 0; k < 8; k = k + 1) d[k] = 8'hFF;
        check;

        // The maximum in each position, the others smaller
        for (i = 0; i < 8; i = i + 1) begin
            for (k = 0; k < 8; k = k + 1) d[k] = 8'h10 + k;
            d[i] = 8'hF0;
            check;
        end

        // Random vectors
        for (i = 0; i < 20000; i = i + 1) begin
            for (k = 0; k < 8; k = k + 1) d[k] = $random;
            check;
        end

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
