module max8 (
    input  wire [7:0] d0, input wire [7:0] d1, input wire [7:0] d2, input wire [7:0] d3,
    input  wire [7:0] d4, input wire [7:0] d5, input wire [7:0] d6, input wire [7:0] d7,
    output wire [7:0] max
);
    wire [7:0] a01 = (d1 > d0) ? d1 : d0;
    wire [7:0] a23 = (d3 > d2) ? d3 : d2;
    wire [7:0] a45 = (d5 > d4) ? d5 : d4;
    wire [7:0] a67 = (d7 > d6) ? d7 : d6;
    wire [7:0] b0  = (a23 > a01) ? a23 : a01;
    wire [7:0] b1  = (a67 > a45) ? a67 : a45;
    assign max = (b1 > b0) ? b1 : b0;
endmodule
