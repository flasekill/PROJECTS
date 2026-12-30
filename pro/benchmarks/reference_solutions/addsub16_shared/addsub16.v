module addsub16 (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        sub,
    output wire [15:0] y
);
    assign y = a + (b ^ {16{sub}}) + {15'b0, sub};
endmodule
