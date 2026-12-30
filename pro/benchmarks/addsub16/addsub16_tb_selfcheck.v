`timescale 1ns/1ps

// Self-checking testbench for addsub16.
// Corner cases plus 20,000 random vectors for both operations.

module tb_addsub16;
    reg  [15:0] a, b;
    reg         sub;
    wire [15:0] y;

    reg  [15:0] expected;
    integer     i, errors;

    addsub16 dut (.a(a), .b(b), .sub(sub), .y(y));

    task check;
        begin
            #100;
            expected = sub ? (a - b) : (a + b);
            if (y !== expected) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("ERROR: a=%h b=%h sub=%b -> got %h, expected %h",
                             a, b, sub, y, expected);
            end
        end
    endtask

    initial begin
        errors = 0;

        a = 16'h0000; b = 16'h0000; sub = 1'b0; check;
        a = 16'h0000; b = 16'h0001; sub = 1'b1; check;
        a = 16'hFFFF; b = 16'h0001; sub = 1'b0; check;
        a = 16'h8000; b = 16'h7FFF; sub = 1'b1; check;
        a = 16'hAAAA; b = 16'h5555; sub = 1'b1; check;

        for (i = 0; i < 20000; i = i + 1) begin
            a = $random; b = $random; sub = $random;
            check;
        end

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
