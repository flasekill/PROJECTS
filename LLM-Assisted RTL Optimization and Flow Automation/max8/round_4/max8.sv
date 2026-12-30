
module max8 (
    input wire [7:0] d0,
    input wire [7:0] d1,
    input wire [7:0] d2,
    input wire [7:0] d3,
    input wire [7:0] d4,
    input wire [7:0] d5,
    input wire [7:0] d6,
    input wire [7:0] d7,

    output wire [7:0] max
);

    // Intermediate maximum values
    wire [7:0] m1, m2, m3, m4, m5, m6;
    wire [7:0] l1, l2, l3, l4, l5;

    // Comparison signals
    wire gt10, gt20, gt30, gt40, gt50, gt60, gt70;
    wire gt21, gt31, gt41, gt51, gt61, gt71;
    wire gt32, gt42, gt52, gt62, gt72;
    wire gt43, gt53, gt63, gt73;
    wire gt54, gt64, gt74;
    wire gt65, gt75;
    wire gt76;

    // Selection signals
    wire sel0, sel1, sel2, sel3;
    wire sel4, sel5, sel6, sel7;

    wire [7:0] sel_na, sel_nb;

    // 8-bit greater-than comparator
    function automatic logic cmp_gt8 (
        input logic [7:0] a,
        input logic [7:0] b
    );

        logic [7:0] gt1, ge1;
        logic [3:0] g2;
        logic [3:1] e2;
        logic [1:0] g4;
        logic e4_hi;

        begin
            gt1 = a & ~b;
            ge1 = a | ~b;

            // Compare 2-bit groups
            g2[0] = gt1[1] | (ge1[1] & gt1[0]);
            g2[1] = gt1[3] | (ge1[3] & gt1[2]);
            e2[1] = ge1[3] & ge1[2];

            g2[2] = gt1[5] | (ge1[5] & gt1[4]);
            e2[2] = ge1[5] & ge1[4];

            g2[3] = gt1[7] | (ge1[7] & gt1[6]);
            e2[3] = ge1[7] & ge1[6];

            // Compare 4-bit groups
            g4[0] = g2[1] | (e2[1] & g2[0]);
            g4[1] = g2[3] | (e2[3] & g2[2]);

            e4_hi = e2[3] & e2[2];

            // Final comparison result
            cmp_gt8 = g4[1] | (e4_hi & g4[0]);
        end

    endfunction


    // ------------------------------------------------
    // Conventional maximum comparison chain
    // ------------------------------------------------

    assign m1 = (d1 > d0) ? d1 : d0;
    assign m2 = (d2 > m1) ? d2 : m1;
    assign m3 = (d3 > m2) ? d3 : m2;
    assign m4 = (d4 > m3) ? d4 : m3;
    assign m5 = (d5 > m4) ? d5 : m4;
    assign m6 = (d6 > m5) ? d6 : m5;


    // Additional pairwise maximum comparisons
    assign l1 = (d3 > d2) ? d3 : d2;
    assign l2 = (d5 > d4) ? d5 : d4;
    assign l3 = (d7 > d6) ? d7 : d6;

    assign l4 = (l1 > m1) ? l1 : m1;
    assign l5 = (l3 > l2) ? l3 : l2;


    // ------------------------------------------------
    // Pairwise comparisons using cmp_gt8
    // ------------------------------------------------

    // Compare against d0
    assign gt10 = cmp_gt8(d1, d0);
    assign gt20 = cmp_gt8(d2, d0);
    assign gt30 = cmp_gt8(d3, d0);
    assign gt40 = cmp_gt8(d4, d0);
    assign gt50 = cmp_gt8(d5, d0);
    assign gt60 = cmp_gt8(d6, d0);
    assign gt70 = cmp_gt8(d7, d0);

    // Compare against d1
    assign gt21 = cmp_gt8(d2, d1);
    assign gt31 = cmp_gt8(d3, d1);
    assign gt41 = cmp_gt8(d4, d1);
    assign gt51 = cmp_gt8(d5, d1);
    assign gt61 = cmp_gt8(d6, d1);
    assign gt71 = cmp_gt8(d7, d1);

    // Compare against d2
    assign gt32 = cmp_gt8(d3, d2);
    assign gt42 = cmp_gt8(d4, d2);
    assign gt52 = cmp_gt8(d5, d2);
    assign gt62 = cmp_gt8(d6, d2);
    assign gt72 = cmp_gt8(d7, d2);

    // Compare against d3
    assign gt43 = cmp_gt8(d4, d3);
    assign gt53 = cmp_gt8(d5, d3);
    assign gt63 = cmp_gt8(d6, d3);
    assign gt73 = cmp_gt8(d7, d3);

    // Compare against d4
    assign gt54 = cmp_gt8(d5, d4);
    assign gt64 = cmp_gt8(d6, d4);
    assign gt74 = cmp_gt8(d7, d4);

    // Compare against d5
    assign gt65 = cmp_gt8(d6, d5);
    assign gt75 = cmp_gt8(d7, d5);

    // Compare against d6
    assign gt76 = cmp_gt8(d7, d6);


    // ------------------------------------------------
    // Selection logic
    // ------------------------------------------------

    assign sel_na[0] = ~(~gt10 & ~gt20 & ~gt30 & ~gt40);
    assign sel_nb[0] = ~(~gt50 & ~gt60 & ~gt70);

    assign sel_na[1] = ~(gt10 & ~gt21 & ~gt31 & ~gt41);
    assign sel_nb[1] = ~(~gt51 & ~gt61 & ~gt71);

    assign sel_na[2] = ~(gt20 & gt21 & ~gt32 & ~gt42);
    assign sel_nb[2] = ~(~gt52 & ~gt62 & ~gt72);

    assign sel_na[3] = ~(gt30 & gt31 & gt32 & ~gt43);
    assign sel_nb[3] = ~(~gt53 & ~gt63 & ~gt73);

    assign sel_na[4] = ~(gt40 & gt41 & gt42 & gt43);
    assign sel_nb[4] = ~(~gt54 & ~gt64 & ~gt74);

    assign sel_na[5] = ~(gt50 & gt51 & gt52 & gt53);
    assign sel_nb[5] = ~(gt54 & ~gt65 & ~gt75);

    assign sel_na[6] = ~(gt60 & gt61 & gt62 & gt63);
    assign sel_nb[6] = ~(gt64 & gt65 & ~gt76);

    assign sel_na[7] = ~(gt70 & gt71 & gt72 & gt73);
    assign sel_nb[7] = ~(gt74 & gt75 & gt76);


    // ------------------------------------------------
    // Final selection signals
    // ------------------------------------------------

    assign sel0 = ~(sel_na[0] | sel_nb[0]);
    assign sel1 = ~(sel_na[1] | sel_nb[1]);
    assign sel2 = ~(sel_na[2] | sel_nb[2]);
    assign sel3 = ~(sel_na[3] | sel_nb[3]);
    assign sel4 = ~(sel_na[4] | sel_nb[4]);
    assign sel5 = ~(sel_na[5] | sel_nb[5]);
    assign sel6 = ~(sel_na[6] | sel_nb[6]);
    assign sel7 = ~(sel_na[7] | sel_nb[7]);


    // ------------------------------------------------
    // Output logic
    // ------------------------------------------------

    // MSB
    assign max[7] =
        d0[7] | d1[7] | d2[7] | d3[7] |
        d4[7] | d5[7] | d6[7] | d7[7];

    // Remaining bits
    genvar b;

    generate
        for (b = 0; b < 7; b = b + 1) begin : gen_max_bits

            assign max[b] =
                ~(sel_na[0] | sel_nb[0] | ~d0[b]) |
                ~(sel_na[1] | sel_nb[1] | ~d1[b]) |
                ~(sel_na[2] | sel_nb[2] | ~d2[b]) |
                ~(sel_na[3] | sel_nb[3] | ~d3[b]) |
                ~(sel_na[4] | sel_nb[4] | ~d4[b]) |
                ~(sel_na[5] | sel_nb[5] | ~d5[b]) |
                ~(sel_na[6] | sel_nb[6] | ~d6[b]) |
                ~(sel_na[7] | sel_nb[7] | ~d7[b]);

        end
    endgenerate

endmodule
