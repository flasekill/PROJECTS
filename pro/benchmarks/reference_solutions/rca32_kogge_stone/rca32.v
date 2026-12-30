// Kogge-Stone parallel-prefix adder
module rca32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        cin,
    output wire [31:0] sum,
    output wire        cout
);
    wire [31:0] p = a ^ b;
    wire [31:0] g = a & b;
    wire [31:0] g0 = {g[31:1], g[0] | (p[0] & cin)};
    wire [31:0] p0 = p;
    wire [31:0] g1, p1, g2, p2, g3, p3, g4, p4, g5, p5;
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : lvl
            if (i >= 1)  begin : s1 assign g1[i] = g0[i] | (p0[i] & g0[i-1]);   assign p1[i] = p0[i] & p0[i-1];   end
            else         begin : t1 assign g1[i] = g0[i]; assign p1[i] = p0[i]; end
            if (i >= 2)  begin : s2 assign g2[i] = g1[i] | (p1[i] & g1[i-2]);   assign p2[i] = p1[i] & p1[i-2];   end
            else         begin : t2 assign g2[i] = g1[i]; assign p2[i] = p1[i]; end
            if (i >= 4)  begin : s3 assign g3[i] = g2[i] | (p2[i] & g2[i-4]);   assign p3[i] = p2[i] & p2[i-4];   end
            else         begin : t3 assign g3[i] = g2[i]; assign p3[i] = p2[i]; end
            if (i >= 8)  begin : s4 assign g4[i] = g3[i] | (p3[i] & g3[i-8]);   assign p4[i] = p3[i] & p3[i-8];   end
            else         begin : t4 assign g4[i] = g3[i]; assign p4[i] = p3[i]; end
            if (i >= 16) begin : s5 assign g5[i] = g4[i] | (p4[i] & g4[i-16]);  assign p5[i] = p4[i] & p4[i-16];  end
            else         begin : t5 assign g5[i] = g4[i]; assign p5[i] = p4[i]; end
        end
    endgenerate
    wire [32:0] c = {g5, cin};
    assign sum  = p ^ c[31:0];
    assign cout = c[32];
endmodule
