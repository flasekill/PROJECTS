// 16-bit adder/subtractor written with two separate arithmetic units.
// sub = 0: y = a + b      sub = 1: y = a - b
// Both an adder and a subtractor are built, and a multiplexer picks one,
// which wastes area.

module addsub16 (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        sub,
    output wire [15:0] y
);
    wire [15:0] sum  = a + b;
    wire [15:0] diff = a - b;

    assign y = sub ? diff : sum;
endmodule
