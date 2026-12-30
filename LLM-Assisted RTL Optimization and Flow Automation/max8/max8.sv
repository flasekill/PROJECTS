// Maximum of eight 8-bit unsigned values, written as a linear chain.
// Each stage compares the next input with the running maximum, so the
// critical path goes through 7 comparator + multiplexer stages in series.

module max8 (
    input  wire [7:0] d0,
    input  wire [7:0] d1,
    input  wire [7:0] d2,
    input  wire [7:0] d3,
    input  wire [7:0] d4,
    input  wire [7:0] d5,
    input  wire [7:0] d6,
    input  wire [7:0] d7,
    output wire [7:0] max
);
    wire [7:0] m1, m2, m3, m4, m5, m6;

    assign m1  = (d1 > d0) ? d1 : d0;
    assign m2  = (d2 > m1) ? d2 : m1;
    assign m3  = (d3 > m2) ? d3 : m2;
    assign m4  = (d4 > m3) ? d4 : m3;
    assign m5  = (d5 > m4) ? d5 : m4;
    assign m6  = (d6 > m5) ? d6 : m5;
    assign max = (d7 > m6) ? d7 : m6;
endmodule
