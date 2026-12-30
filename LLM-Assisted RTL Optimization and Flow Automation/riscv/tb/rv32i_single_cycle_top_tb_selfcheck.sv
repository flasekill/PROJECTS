`timescale 1ns/1ps
module tb_rv32i_single_cycle_top;
    localparam logic [6:0] LOAD = 7'h03, FENCE = 7'h0F, OPIMM = 7'h13, AUIPC = 7'h17,
                           STORE = 7'h23, OPREG = 7'h33, LUI = 7'h37, BRANCH = 7'h63,
                           JALR = 7'h67, JAL = 7'h6F, SYSTEM = 7'h73;
    localparam logic [31:0] NOP = 32'h0000_0013;

    logic        clk, rst_n;
    logic [31:0] inst, rdata;
    logic [31:0] imem_addr, dmem_addr, dmem_wdata;
    logic [3:0]  dmem_wstrb;
    logic        dmem_re, dmem_we, ecall, ebreak, illegal_inst, misaligned;

    logic [31:0][31:0] xref;    
    logic [31:0]       pc;      
    int                errors = 0;

    rv32i_single_cycle_top dut (
        .clk(clk), .rst_n(rst_n),
        .imem_addr(imem_addr), .imem_rdata(inst),
        .dmem_addr(dmem_addr), .dmem_re(dmem_re), .dmem_we(dmem_we),
        .dmem_wstrb(dmem_wstrb), .dmem_wdata(dmem_wdata), .dmem_rdata(rdata),
        .ecall(ecall), .ebreak(ebreak),
        .illegal_inst(illegal_inst), .misaligned(misaligned));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic compare(input string what, input logic [31:0] got, input logic [31:0] want);
        if (got !== want) begin
            errors++;
            if (errors <= 10)
                $display("ERROR: %s, inst %h at pc %h -> got %h, expected %h",
                         what, inst, pc, got, want);
        end
    endtask

    task automatic check_regs();
        for (int k = 0; k < 32; k++)
            compare($sformatf("x%0d", k), dut.u_regfile.regs[k], xref[k]);
    endtask

    function automatic logic [31:0] alu_ref(input logic [2:0] f3, input logic alt,
                                            input logic [31:0] a, input logic [31:0] b);
        logic [31:0] r;
        case (f3)
            3'd0: r = alt ? a - b : a + b;
            3'd1: r = a << b[4:0];
            3'd2: r = {31'b0, $signed(a) < $signed(b)};
            3'd3: r = {31'b0, a < b};
            3'd4: r = a ^ b;
            3'd5: if (alt) r = $signed(a) >>> b[4:0];
                  else     r = a >> b[4:0];
            3'd6: r = a | b;
            default: r = a & b;
        endcase
        return r;
    endfunction

    task automatic check(input logic [31:0] i, input logic [31:0] mem);
        logic [6:0]  op, f7;
        logic [2:0]  f3;
        logic [4:0]  rd;
        logic [31:0] a, b, imm_i, imm_s, imm_b, imm_u, imm_j;
        logic [31:0] addr, shifted, result, next_pc, store;
        logic        wr, re, we, mis, bad, taken, is_ecall, is_ebreak;
        logic [3:0]  strb;

        @(negedge clk);
        inst  = i;
        rdata = mem;
        #1;

        op = i[6:0];  rd = i[11:7];  f3 = i[14:12];  f7 = i[31:25];
        a  = xref[i[19:15]];
        b  = xref[i[24:20]];
        imm_i = {{20{i[31]}}, i[31:20]};
        imm_s = {{20{i[31]}}, i[31:25], i[11:7]};
        imm_b = {{20{i[31]}}, i[7], i[30:25], i[11:8], 1'b0};
        imm_u = {i[31:12], 12'b0};
        imm_j = {{12{i[31]}}, i[19:12], i[20], i[30:21], 1'b0};

        wr = 0;  re = 0;  we = 0;  mis = 0;  bad = 0;  taken = 0;
        is_ecall = 0;  is_ebreak = 0;  strb = '0;
        result = '0;  addr = '0;  store = '0;  shifted = '0;
        next_pc = pc + 32'd4;

        case (op)
            LUI:   begin wr = 1; result = imm_u; end
            AUIPC: begin wr = 1; result = pc + imm_u; end
            JAL:   begin wr = 1; result = pc + 32'd4; next_pc = pc + imm_j; end
            JALR:
                if (f3 == 3'd0) begin
                    wr = 1;
                    result  = pc + 32'd4;
                    next_pc = (a + imm_i) & ~32'd1;
                end else bad = 1;
            BRANCH: begin
                case (f3)
                    3'd0: taken = (a == b);
                    3'd1: taken = (a != b);
                    3'd4: taken = ($signed(a) <  $signed(b));
                    3'd5: taken = ($signed(a) >= $signed(b));
                    3'd6: taken = (a <  b);
                    3'd7: taken = (a >= b);
                    default: bad = 1;
                endcase
                if (taken) next_pc = pc + imm_b;
            end
            LOAD: begin
                addr = a + imm_i;
                if (f3 == 3'd3 || f3 >= 3'd6) bad = 1;
                else begin
                    mis = (f3[1:0] == 2'd1 && addr[0]) || (f3[1:0] == 2'd2 && addr[1:0] != 2'd0);
                    re  = !mis;
                    wr  = !mis;
                    shifted = mem >> {addr[1:0], 3'b000};
                    case (f3)
                        3'd0:    result = {{24{shifted[7]}},  shifted[7:0]};
                        3'd1:    result = {{16{shifted[15]}}, shifted[15:0]};
                        3'd4:    result = {24'b0, shifted[7:0]};
                        3'd5:    result = {16'b0, shifted[15:0]};
                        default: result = mem;
                    endcase
                end
            end
            STORE: begin
                addr = a + imm_s;
                if (f3 > 3'd2) bad = 1;
                else begin
                    mis = (f3 == 3'd1 && addr[0]) || (f3 == 3'd2 && addr[1:0] != 2'd0);
                    we  = !mis;
                    if (we) begin
                        case (f3)
                            3'd0:    strb = 4'b0001 << addr[1:0];
                            3'd1:    strb = 4'b0011 << addr[1:0];
                            default: strb = 4'b1111;
                        endcase
                        store = b << {addr[1:0], 3'b000};
                    end
                end
            end
            OPIMM: begin
                if ((f3 == 3'd1 && f7 != 7'h00) || (f3 == 3'd5 && f7 != 7'h00 && f7 != 7'h20))
                    bad = 1;
                else begin
                    wr = 1;
                    result = alu_ref(f3, f3 == 3'd5 && f7[5], a, imm_i);
                end
            end
            OPREG: begin
                if (f7 == 7'h00 || (f7 == 7'h20 && (f3 == 3'd0 || f3 == 3'd5))) begin
                    wr = 1;
                    result = alu_ref(f3, f7[5], a, b);
                end else bad = 1;
            end
            FENCE:  bad = (f3 != 3'd0);
            SYSTEM:
                if      (i == 32'h0000_0073) is_ecall  = 1;
                else if (i == 32'h0010_0073) is_ebreak = 1;
                else                         bad = 1;
            default: bad = 1;
        endcase

        compare("imem_addr",    imem_addr,         pc);
        compare("dmem_re",      32'(dmem_re),      32'(re));
        compare("dmem_we",      32'(dmem_we),      32'(we));
        compare("dmem_wstrb",   32'(dmem_wstrb),   32'(strb));
        compare("misaligned",   32'(misaligned),   32'(mis));
        compare("illegal_inst", 32'(illegal_inst), 32'(bad));
        compare("ecall",        32'(ecall),        32'(is_ecall));
        compare("ebreak",       32'(ebreak),       32'(is_ebreak));
        if (re || we)
            compare("dmem_addr", dmem_addr, {addr[31:2], 2'b00});
        for (int k = 0; k < 4; k++)     // only the strobed bytes matter
            if (strb[k])
                compare("dmem_wdata byte", 32'(dmem_wdata[8*k +: 8]), 32'(store[8*k +: 8]));

        @(posedge clk);
        #1;
        if (wr && rd != 5'd0) xref[rd] = result;
        compare("next pc", imem_addr, next_pc);
        check_regs();
        pc = next_pc;
    endtask

    task automatic do_reset();
        @(negedge clk);
        rst_n = 1'b0;
        inst  = NOP;
        rdata = '0;
        repeat (2) @(posedge clk);
        #1;
        xref = '0;
        pc   = '0;
        compare("reset pc", imem_addr, pc);
        check_regs();
        rst_n = 1'b1;
    endtask

    function automatic logic [31:0] enc(input logic [6:0] f7, input logic [4:0] rs2,
                                        input logic [4:0] rs1, input logic [2:0] f3,
                                        input logic [4:0] rd, input logic [6:0] op);
        return {f7, rs2, rs1, f3, rd, op};
    endfunction

    task automatic random_check();
        logic [6:0]  f7, op;
        logic [2:0]  f3;
        logic [4:0]  rd, rs1, rs2;
        logic [31:0] i;

        rd  = 5'($urandom);
        rs1 = 5'($urandom);
        rs2 = ($urandom % 4 == 0) ? rs1 : 5'($urandom);   
        f3  = 3'($urandom);
        f7  = 7'($urandom);

        case ($urandom % 10)
            0: begin
                op = OPREG;
                f7 = ((f3 == 3'd0 || f3 == 3'd5) && ($urandom % 2 == 1)) ? 7'h20 : 7'h00;
            end
            1: begin
                op = OPIMM;
                if (f3 == 3'd1) f7 = 7'h00;
                if (f3 == 3'd5) f7 = ($urandom % 2 == 1) ? 7'h20 : 7'h00;
            end
            2:       op = LOAD;
            3:       op = STORE;
            4:       op = BRANCH;
            5:       op = JAL;
            6:       begin op = JALR; f3 = 3'd0; end
            7:       op = LUI;
            8:       op = AUIPC;
            default: op = 7'($urandom);    
        endcase

        i = enc(f7, rs2, rs1, f3, rd, op);
        check(i, $urandom);
    endtask

    initial begin
        logic [31:0] corner [5];
        logic [11:0] cimm [5];
        corner = '{32'h0000_0000, 32'h0000_0001, 32'hFFFF_FFFF, 32'h7FFF_FFFF, 32'h8000_0000};
        cimm   = '{12'h000, 12'h001, 12'hFFF, 12'h7FF, 12'h800};

        do_reset();

        // Load the boundary values into x1..x5
        for (int k = 0; k < 5; k++)
            check(enc(7'h00, 5'd0, 5'd0, 3'd2, 5'(k+1), LOAD), corner[k]);

        // Every ALU operation and branch on every pair of boundary values
        for (int p = 1; p <= 5; p++) begin
            for (int q = 1; q <= 5; q++) begin
                for (int f = 0; f < 8; f++) begin
                    check(enc(7'h00, 5'(q), 5'(p), 3'(f), 5'd10, OPREG), '0);
                    check(enc(7'h00, 5'(q), 5'(p), 3'(f), 5'd8, BRANCH), '0);
                end
                check(enc(7'h20, 5'(q), 5'(p), 3'd0, 5'd10, OPREG), '0);  
                check(enc(7'h20, 5'(q), 5'(p), 3'd5, 5'd10, OPREG), '0);   
            end
            for (int q = 0; q < 5; q++)                     
                for (int f = 0; f < 8; f++)
                    if (f != 1 && f != 5)
                        check({cimm[q], 5'(p), 3'(f), 5'd11, OPIMM}, '0);
            for (int s = 0; s < 32; s += 31) begin           
                check(enc(7'h00, 5'(s), 5'(p), 3'd1, 5'd12, OPIMM), '0);   
                check(enc(7'h00, 5'(s), 5'(p), 3'd5, 5'd12, OPIMM), '0);   
                check(enc(7'h20, 5'(s), 5'(p), 3'd5, 5'd12, OPIMM), '0);   
            end
        end

        check({12'h005, 5'd2, 3'd0, 5'd0, OPIMM}, '0);
        check({12'h000, 5'd0, 3'd2, 5'd0, LOAD}, 32'hDEAD_BEEF);

        for (int f = 0; f < 8; f++)
            for (int off = 0; off < 4; off++) begin
                check({12'(off), 5'd0, 3'(f), 5'd13, LOAD}, 32'h80F1_7F82);
                check(enc(7'h00, 5'd3, 5'd0, 3'(f), 5'(off), STORE), '0);
                check(enc(7'h00, 5'd4, 5'd0, 3'(f), 5'(off), STORE), '0);
            end

        check({20'hFFFFF, 5'd14, LUI}, '0);
        check({20'h00001, 5'd15, AUIPC}, '0);
        check(enc(7'h00, 5'd8, 5'd0, 3'd0, 5'd16, JAL), '0);       
        check({20'hFFDFF, 5'd17, JAL}, '0);                        
        check({12'h101, 5'd0, 3'd0, 5'd18, JALR}, '0);             
        check({12'h100, 5'd0, 3'd1, 5'd18, JALR}, '0);             
        check(32'h0000_000F, '0);                                
        check(32'h0000_0073, '0);                                 
        check(32'h0010_0073, '0);                                  
        check(32'h0000_0000, '0);
        check(32'hFFFF_FFFF, '0);
        check(enc(7'h01, 5'd2, 5'd1, 3'd0, 5'd19, OPREG), '0);    

        repeat (20000) random_check();                             

        do_reset();                                                

        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
