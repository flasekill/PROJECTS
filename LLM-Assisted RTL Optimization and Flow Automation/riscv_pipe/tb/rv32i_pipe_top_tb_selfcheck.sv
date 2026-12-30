//-----------------------------------------------------------------------------
// Self-checking testbench for rv32i_pipe_top (5-stage RV32I pipeline).
//
// Before each program runs, a reference model (iss) executes it and records,
// for every instruction, the exact cycle it must retire and what it must do on
// the data bus. The DUT is then checked against that record on EVERY cycle, so
// wrong forwarding, a missing or extra stall, and a bad flush all show up.
// Registers are checked by storing x1..x31 at the end of each program.
//
// Only top-level ports are used, so the same file works for gate-level sim.
//-----------------------------------------------------------------------------
module tb_rv32i_pipe_top;

  localparam int          IMEM_WORDS = 1024;
  localparam int          DMEM_WORDS = 256;        // 1 KB
  localparam int          MAX_INSTR  = 1024;
  localparam int          RANDOM_PROGRAMS = 100;
  localparam int          RANDOM_ITEMS    = 150;
  localparam logic [31:0] NOP = 32'h0000_0013;

  logic        clk = 1'b0;
  logic        rst_n = 1'b0;
  logic [31:0] imem_addr, imem_rdata;
  logic [31:0] dmem_addr, dmem_wdata, dmem_rdata;
  logic [3:0]  dmem_wstrb;
  logic        dmem_re, dmem_we;
  logic        ecall, ebreak, illegal_inst, misaligned, retired;

  always #5 clk = ~clk;

  rv32i_pipe_top dut (
    .clk (clk), .rst_n (rst_n),
    .imem_addr (imem_addr), .imem_rdata (imem_rdata),
    .dmem_addr (dmem_addr), .dmem_re (dmem_re), .dmem_we (dmem_we),
    .dmem_wstrb (dmem_wstrb), .dmem_wdata (dmem_wdata), .dmem_rdata (dmem_rdata),
    .ecall (ecall), .ebreak (ebreak), .illegal_inst (illegal_inst),
    .misaligned (misaligned), .retired (retired)
  );

  logic [31:0] imem [0:IMEM_WORDS-1];
  logic [31:0] dmem [0:DMEM_WORDS-1];
  logic [31:0] rmem [0:DMEM_WORDS-1];             // reference data memory

  assign imem_rdata = imem[imem_addr[11:2]];
  assign dmem_rdata = dmem[dmem_addr[9:2]];

  // Expected behaviour of each executed instruction, in program order
  int          n;
  int          ret_cyc [0:MAX_INSTR-1];
  logic        e_ecall [0:MAX_INSTR-1];
  logic        e_ebreak[0:MAX_INSTR-1];
  logic        e_ill   [0:MAX_INSTR-1];
  logic        e_mis   [0:MAX_INSTR-1];
  logic        e_re    [0:MAX_INSTR-1];
  logic [3:0]  e_strb  [0:MAX_INSTR-1];
  logic [31:0] e_addr  [0:MAX_INSTR-1];
  logic [31:0] e_wdata [0:MAX_INSTR-1];
  logic [31:0] e_pc    [0:MAX_INSTR-1];

  int    prog_len;
  int    total_retired = 0, total_stalls = 0, total_redirects = 0;
  int    total_mis = 0, total_illegal = 0, programs = 0;
  string test_name;

  // --------------------------------------------------------------------------
  // Instruction encoders
  // --------------------------------------------------------------------------
  function automatic logic [31:0] enc_r(input logic [6:0] f7, input int rs2, input int rs1,
                                        input logic [2:0] f3, input int rd);
    return {f7, 5'(rs2), 5'(rs1), f3, 5'(rd), 7'h33};
  endfunction

  function automatic logic [31:0] enc_i(input int imm, input int rs1, input logic [2:0] f3,
                                        input int rd, input logic [6:0] op);
    return {12'(imm), 5'(rs1), f3, 5'(rd), op};
  endfunction

  function automatic logic [31:0] enc_s(input int imm, input int rs2, input int rs1,
                                        input logic [2:0] f3);
    logic [11:0] v;
    v = 12'(imm);
    return {v[11:5], 5'(rs2), 5'(rs1), f3, v[4:0], 7'h23};
  endfunction

  function automatic logic [31:0] enc_b(input int imm, input int rs2, input int rs1,
                                        input logic [2:0] f3);
    logic [12:0] v;
    v = 13'(imm);
    return {v[12], v[10:5], 5'(rs2), 5'(rs1), f3, v[4:1], v[11], 7'h63};
  endfunction

  function automatic logic [31:0] enc_u(input int imm20, input int rd, input logic [6:0] op);
    return {20'(imm20), 5'(rd), op};
  endfunction

  function automatic logic [31:0] enc_j(input int imm, input int rd);
    logic [20:0] v;
    v = 21'(imm);
    return {v[20], v[10:1], v[11], v[19:12], 5'(rd), 7'h6F};
  endfunction

  function automatic logic [31:0] addi(input int rd, input int rs1, input int imm);
    return enc_i(imm, rs1, 3'b000, rd, 7'h13);
  endfunction

  function automatic logic [31:0] lw(input int rd, input int imm, input int rs1);
    return enc_i(imm, rs1, 3'b010, rd, 7'h03);
  endfunction

  function automatic logic [31:0] add(input int rd, input int rs1, input int rs2);
    return enc_r(7'h00, rs2, rs1, 3'b000, rd);
  endfunction

  function automatic void emit(input logic [31:0] instr);
    imem[prog_len] = instr;
    prog_len++;
  endfunction

  // --------------------------------------------------------------------------
  // Reference model: runs the program and fills the expected-behaviour arrays
  // --------------------------------------------------------------------------
  task automatic iss();
    logic [31:0] r [0:31];
    logic [31:0] pc, next_pc, ins, a, b, opb, v, addr, word, imm_i, imm_s, imm_b, imm_j;
    logic [6:0]  op, f7;
    logic [2:0]  f3;
    int          rd, rs1, rs2, load_rd, sh;
    logic        wr, uses1, uses2, ill, redirect, prev_redirect, stall, alt, taken, done;

    for (int i = 0; i < 32; i++) r[i] = '0;
    pc = '0; n = 0; load_rd = 0; prev_redirect = 1'b0; done = 1'b0;

    while (!done) begin
      if (n >= MAX_INSTR || pc >= 32'(4 * IMEM_WORDS)) begin
        $display("MISMATCH testbench problem: program %s did not reach ECALL", test_name);
        $finish;
      end
      ins = imem[pc[11:2]];
      op  = ins[6:0];  f3 = ins[14:12];  f7 = ins[31:25];
      rd  = int'(ins[11:7]);  rs1 = int'(ins[19:15]);  rs2 = int'(ins[24:20]);
      a = r[rs1];  b = r[rs2];
      imm_i = {{20{ins[31]}}, ins[31:20]};
      imm_s = {{20{ins[31]}}, ins[31:25], ins[11:7]};
      imm_b = {{19{ins[31]}}, ins[31], ins[7], ins[30:25], ins[11:8], 1'b0};
      imm_j = {{11{ins[31]}}, ins[31], ins[19:12], ins[20], ins[30:21], 1'b0};

      next_pc = pc + 32'd4;
      v = '0; addr = '0; wr = 1'b0; uses1 = 1'b0; uses2 = 1'b0;
      ill = 1'b0; redirect = 1'b0;
      e_pc[n] = pc;
      e_ecall[n] = 1'b0; e_ebreak[n] = 1'b0; e_mis[n] = 1'b0;
      e_re[n] = 1'b0; e_strb[n] = '0; e_addr[n] = '0; e_wdata[n] = '0;

      case (op)
        7'h37: begin v = {ins[31:12], 12'b0};      wr = 1'b1; end          // LUI
        7'h17: begin v = pc + {ins[31:12], 12'b0}; wr = 1'b1; end          // AUIPC
        7'h6F: begin v = pc + 32'd4; wr = 1'b1; next_pc = pc + imm_j; redirect = 1'b1; end
        7'h67: begin
          if (f3 == 3'b000) begin
            v = pc + 32'd4; wr = 1'b1; uses1 = 1'b1; redirect = 1'b1;
            next_pc = (a + imm_i) & 32'hFFFF_FFFE;
          end else ill = 1'b1;
        end
        7'h63: begin
          taken = 1'b0;
          case (f3)
            3'b000: taken = (a == b);
            3'b001: taken = (a != b);
            3'b100: taken = ($signed(a) <  $signed(b));
            3'b101: taken = ($signed(a) >= $signed(b));
            3'b110: taken = (a <  b);
            3'b111: taken = (a >= b);
            default: ill = 1'b1;
          endcase
          if (!ill) begin
            uses1 = 1'b1; uses2 = 1'b1;
            if (taken) begin next_pc = pc + imm_b; redirect = 1'b1; end
          end
        end
        7'h03: begin
          if (f3 == 3'b011 || f3 == 3'b110 || f3 == 3'b111) ill = 1'b1;
          else begin
            uses1 = 1'b1;
            addr  = a + imm_i;
            e_mis[n] = (f3[1:0] == 2'b01 && addr[0]) || (f3[1:0] == 2'b10 && addr[1:0] != 2'b00);
            if (!e_mis[n]) begin
              e_re[n]   = 1'b1;
              e_addr[n] = {addr[31:2], 2'b00};
              word = rmem[addr[9:2]] >> {addr[1:0], 3'b000};
              case (f3)
                3'b000:  v = {{24{word[7]}},  word[7:0]};
                3'b001:  v = {{16{word[15]}}, word[15:0]};
                3'b100:  v = {24'b0, word[7:0]};
                3'b101:  v = {16'b0, word[15:0]};
                default: v = word;
              endcase
              wr = 1'b1;
            end
          end
        end
        7'h23: begin
          if (f3 > 3'b010) ill = 1'b1;
          else begin
            uses1 = 1'b1; uses2 = 1'b1;
            addr  = a + imm_s;
            e_mis[n] = (f3 == 3'b001 && addr[0]) || (f3 == 3'b010 && addr[1:0] != 2'b00);
            if (!e_mis[n]) begin
              case (f3)
                3'b000:  e_strb[n] = 4'b0001 << addr[1:0];
                3'b001:  e_strb[n] = 4'b0011 << addr[1:0];
                default: e_strb[n] = 4'b1111;
              endcase
              e_addr[n]  = {addr[31:2], 2'b00};
              e_wdata[n] = b << {addr[1:0], 3'b000};
              for (int i = 0; i < 4; i++) begin
                if (e_strb[n][i]) rmem[addr[9:2]][8*i +: 8] = e_wdata[n][8*i +: 8];
              end
            end
          end
        end
        7'h13, 7'h33: begin
          if (op == 7'h33) begin
            ill = !(f7 == 7'h00 || (f7 == 7'h20 && (f3 == 3'b000 || f3 == 3'b101)));
          end else begin
            ill = (f3 == 3'b001 && f7 != 7'h00) ||
                  (f3 == 3'b101 && f7 != 7'h00 && f7 != 7'h20);
          end
          if (!ill) begin
            uses1 = 1'b1; uses2 = (op == 7'h33); wr = 1'b1;
            opb = (op == 7'h33) ? b : imm_i;
            sh  = int'(opb[4:0]);
            alt = ins[30];
            case (f3)
              3'b000: v = (op == 7'h33 && alt) ? a - opb : a + opb;
              3'b001: v = a << sh;
              3'b010: v = {31'b0, $signed(a) < $signed(opb)};
              3'b011: v = {31'b0, a < opb};
              3'b100: v = a ^ opb;
              3'b101: begin
                if (alt) v = 32'($signed(a) >>> sh);
                else     v = a >> sh;
              end
              3'b110: v = a | opb;
              default: v = a & opb;
            endcase
          end
        end
        7'h0F: ill = (f3 != 3'b000);                                       // FENCE
        7'h73: begin
          if      (ins == 32'h0000_0073) begin e_ecall[n] = 1'b1; done = 1'b1; end
          else if (ins == 32'h0010_0073) e_ebreak[n] = 1'b1;
          else                           ill = 1'b1;
        end
        default: ill = 1'b1;
      endcase

      e_ill[n] = ill;
      if (wr && rd != 0) r[rd] = v;

      // Timing: 4 cycles to fill the pipe, +1 load-use stall, +2 after a taken branch or jump
      stall = (load_rd != 0) && ((uses1 && rs1 == load_rd) || (uses2 && rs2 == load_rd));
      if (n == 0) ret_cyc[n] = 4;
      else        ret_cyc[n] = ret_cyc[n-1] + 1 + (prev_redirect ? 2 : 0) + (stall ? 1 : 0);

      total_stalls    += stall ? 1 : 0;
      total_redirects += redirect ? 1 : 0;
      total_mis       += e_mis[n] ? 1 : 0;
      total_illegal   += ill ? 1 : 0;

      load_rd       = (op == 7'h03 && !ill) ? rd : 0;
      prev_redirect = redirect;
      pc            = next_pc;
      n++;
    end
  endtask

  // --------------------------------------------------------------------------
  // Cycle-by-cycle checker
  // --------------------------------------------------------------------------
  task automatic check(input string what, input logic [31:0] got, input logic [31:0] exp,
                       input int cyc, input int idx);
    if (got !== exp) begin
      $display("MISMATCH %s: program %s, cycle %0d, instruction #%0d (pc=%h instr=%h): got %h, expected %h",
               what, test_name, cyc, idx, e_pc[idx], imem[e_pc[idx][11:2]], got, exp);
      $finish;
    end
  endtask

  task automatic check_idle_in_reset();
    if ({dmem_re, dmem_we, dmem_wstrb, ecall, ebreak, illegal_inst, misaligned, retired} !== '0
        || imem_addr !== 32'h0) begin
      $display("MISMATCH outputs not idle during reset: program %s, imem_addr=%h", test_name, imem_addr);
      $finish;
    end
  endtask

  // Start of a new program: hold reset, clear code, randomize data memory
  task automatic begin_program(input string name);
    @(negedge clk);
    rst_n = 1'b0;
    test_name = name;
    prog_len  = 0;
    for (int i = 0; i < IMEM_WORDS; i++) imem[i] = NOP;
    for (int i = 0; i < DMEM_WORDS; i++) begin
      dmem[i] = $urandom;
      rmem[i] = dmem[i];
    end
    emit(addi(31, 0, 'h100));                     // x31 = data base, never rewritten
  endtask

  task automatic run_program();
    int          w, m, cyc;
    logic        wb, mem;
    logic [3:0]  strb;
    logic [31:0] mask;

    for (int i = 1; i < 32; i++) emit(enc_s('h300 + 4*i, i, 0, 3'b010));   // dump registers
    emit(32'h0000_0073);                                                   // ECALL
    iss();

    repeat (3) @(negedge clk);
    check_idle_in_reset();
    rst_n = 1'b1;

    w = 0; cyc = 0;
    while (w < n) begin
      @(negedge clk);
      cyc++;

      wb = (ret_cyc[w] == cyc);                   // instruction w is in WB
      check("retired", 32'(retired), 32'(wb), cyc, w);
      check("ecall",   32'(ecall),        32'(wb && e_ecall[w]),  cyc, w);
      check("ebreak",  32'(ebreak),       32'(wb && e_ebreak[w]), cyc, w);
      check("illegal", 32'(illegal_inst), 32'(wb && e_ill[w]),    cyc, w);

      m   = wb ? w + 1 : w;                       // candidate for the MEM stage
      mem = 1'b0;
      if (m < n) mem = (ret_cyc[m] == cyc + 1);
      if (!mem) m = w;                            // bubble: all bus activity must be off
      strb = mem ? e_strb[m] : 4'b0000;

      check("misaligned", 32'(misaligned), 32'(mem && e_mis[m]), cyc, m);
      check("dmem_re",    32'(dmem_re),    32'(mem && e_re[m]),  cyc, m);
      check("dmem_we",    32'(dmem_we),    32'(strb != 4'b0000), cyc, m);
      check("dmem_wstrb", 32'(dmem_wstrb), 32'(strb),            cyc, m);
      if (mem && (e_re[m] || strb != 4'b0000)) check("dmem_addr", dmem_addr, e_addr[m], cyc, m);

      if (strb != 4'b0000) begin
        mask = {{8{strb[3]}}, {8{strb[2]}}, {8{strb[1]}}, {8{strb[0]}}};
        check("dmem_wdata", dmem_wdata & mask, e_wdata[m] & mask, cyc, m);
        dmem[dmem_addr[9:2]] = (dmem[dmem_addr[9:2]] & ~mask) | (dmem_wdata & mask);
      end

      if (wb) w++;
    end

    total_retired += n;
    programs++;
    rst_n = 1'b0;
  endtask

  // --------------------------------------------------------------------------
  // Directed program: each block targets one pipeline mechanism
  // --------------------------------------------------------------------------
  task automatic directed_program();
    logic [2:0] bf3 [0:5];
    bf3 = '{3'b000, 3'b001, 3'b100, 3'b101, 3'b110, 3'b111};
    begin_program("directed");

    // Forwarding from EX/MEM and MEM/WB, WB bypass, newest value wins
    emit(addi(1, 0, 5));
    emit(add(2, 1, 1));
    emit(add(3, 1, 2));
    emit(add(4, 1, 3));
    emit(addi(5, 0, 1));
    emit(addi(5, 5, 1));
    emit(add(6, 5, 5));
    emit(enc_r(7'h20, 1, 6, 3'b000, 7));          // SUB

    // x0 is never written or forwarded
    emit(addi(0, 0, 99));
    emit(add(8, 0, 0));
    emit(lw(0, 0, 31));
    emit(add(9, 0, 0));

    // Load-use on rs1 and rs2, load then store, forwarded store data and address
    emit(lw(10, 0, 31));
    emit(add(11, 10, 1));
    emit(lw(12, 4, 31));
    emit(add(13, 1, 12));
    emit(lw(14, 8, 31));
    emit(enc_s(12, 14, 31, 3'b010));
    emit(addi(15, 31, 16));
    emit(enc_s(0, 15, 15, 3'b010));
    emit(lw(16, 0, 15));
    emit(enc_b(8, 0, 16, 3'b001));                // branch on a just-loaded value
    emit(addi(17, 0, 1));

    // Signed and unsigned corner values through all shifts and compares
    emit(enc_u('h80000, 18, 7'h37));              // LUI x18, 0x80000
    emit(addi(19, 0, -1));
    emit(enc_i('h401, 18, 3'b101, 20, 7'h13));    // SRAI
    emit(enc_i(31, 18, 3'b101, 21, 7'h13));       // SRLI
    emit(enc_i(31, 19, 3'b001, 22, 7'h13));       // SLLI
    emit(enc_r(7'h20, 19, 18, 3'b101, 23));       // SRA
    emit(enc_r(7'h00, 19, 18, 3'b010, 24));       // SLT
    emit(enc_r(7'h00, 19, 18, 3'b011, 25));       // SLTU
    emit(enc_u(1, 26, 7'h17));                    // AUIPC

    // Every branch, taken and not taken: the skipped stores must be flushed
    for (int i = 0; i < 6; i++) begin
      emit(enc_b(12, 19, 18, bf3[i]));
      emit(enc_s(32 + 4*i, 19, 31, 3'b010));
      emit(addi(27, 27, 1));
      emit(enc_b(12, 18, 19, bf3[i]));
      emit(enc_s(64 + 4*i, 18, 31, 3'b010));
      emit(addi(27, 27, 1));
      emit(enc_b(12, 19, 19, bf3[i]));
      emit(enc_s(96 + 4*i, 19, 31, 3'b010));
      emit(addi(27, 27, 1));
    end

    // JAL and JALR: link forwarding, forwarded base register, bit 0 cleared
    emit(enc_j(8, 28));
    emit(addi(27, 27, 100));                      // flushed
    emit(add(29, 28, 28));
    emit(enc_u(0, 30, 7'h17));                    // AUIPC x30, 0
    emit(enc_i(13, 30, 3'b000, 30, 7'h67));       // JALR x30, 13(x30) -> +12
    emit(addi(27, 27, 100));                      // flushed
    emit(add(29, 30, 29));

    // Byte/half accesses at every offset, then misaligned ones
    for (int i = 0; i < 4; i++) begin
      emit(enc_s(128 + i, 19, 31, 3'b000));       // SB
      emit(enc_i(128 + i, 31, 3'b000, 1, 7'h03)); // LB
      emit(enc_i(132 + i, 31, 3'b100, 2, 7'h03)); // LBU
    end
    emit(enc_s(136, 19, 31, 3'b001));             // SH
    emit(enc_s(138, 18, 31, 3'b001));
    emit(enc_i(136, 31, 3'b001, 3, 7'h03));       // LH
    emit(enc_i(138, 31, 3'b101, 4, 7'h03));       // LHU
    emit(enc_i(137, 31, 3'b001, 5, 7'h03));       // misaligned LH
    emit(add(6, 5, 5));                           // x5 must be unchanged
    emit(lw(7, 142, 31));                         // misaligned LW
    emit(enc_s(141, 19, 31, 3'b001));             // misaligned SH
    emit(enc_s(146, 19, 31, 3'b010));             // misaligned SW

    // FENCE, EBREAK and illegal encodings must not change state
    emit(32'h0000_000F);
    emit(32'h0010_0073);
    emit(32'hFFFF_FFFF);
    emit(enc_r(7'h01, 1, 2, 3'b000, 3));          // MUL is not in RV32I
    emit(enc_i(0, 31, 3'b011, 4, 7'h03));         // bad load size
    emit(enc_b(8, 0, 0, 3'b010));                 // bad branch: must not jump
    emit(addi(27, 27, 1));

    run_program();
  endtask

  // --------------------------------------------------------------------------
  // Random programs (forward branches only, so they always end)
  // --------------------------------------------------------------------------
  function automatic int rand_reg();              // small pool = many hazards
    if ($urandom_range(9) < 8) return int'($urandom_range(7));
    return int'($urandom_range(30));
  endfunction

  function automatic int rand_offset(input logic [1:0] size);
    int off;
    off = int'($urandom_range(511)) - 256;
    if ($urandom_range(9) != 0) begin             // mostly aligned
      if (size == 2'b01) off = off & ~1;
      if (size == 2'b10) off = off & ~3;
    end
    return off;
  endfunction

  function automatic logic [31:0] rand_alu();
    logic [2:0] f3;
    logic [6:0] f7;
    int         imm;
    f3 = 3'($urandom);
    f7 = ((f3 == 3'b000 || f3 == 3'b101) && $urandom_range(1) == 1) ? 7'h20 : 7'h00;
    if ($urandom_range(1) == 1) return enc_r(f7, rand_reg(), rand_reg(), f3, rand_reg());
    imm = int'($urandom);
    if (f3 == 3'b001) imm = int'($urandom_range(31));
    if (f3 == 3'b101) imm = int'($urandom_range(31)) + ($urandom_range(1) == 1 ? 'h400 : 0);
    return enc_i(imm, rand_reg(), f3, rand_reg(), 7'h13);
  endfunction

  function automatic logic [31:0] rand_mem(input int base, input int off_adjust);
    logic [2:0] f3;
    int         off;
    if ($urandom_range(1) == 1) begin             // load
      case ($urandom_range(4))
        0: f3 = 3'b000;
        1: f3 = 3'b001;
        2: f3 = 3'b010;
        3: f3 = 3'b100;
        default: f3 = 3'b101;
      endcase
      off = rand_offset(f3[1:0]) - off_adjust;
      return enc_i(off, base, f3, rand_reg(), 7'h03);
    end
    f3  = 3'($urandom_range(2));                  // store
    off = rand_offset(f3[1:0]) - off_adjust;
    return enc_s(off, rand_reg(), base, f3);
  endfunction

  task automatic random_program(input int num);
    int         kind  [0:RANDOM_ITEMS-1];
    int         start [0:RANDOM_ITEMS];
    int         dest, offset, pos, ra, adj;
    logic [2:0] f3;

    begin_program($sformatf("random_%0d", num));
    for (int i = 1; i < 31; i++) begin            // random starting registers
      emit(enc_u(int'($urandom), i, 7'h37));
      emit(addi(i, i, int'($urandom)));
    end

    // Pass 1: choose item kinds and record where each item starts
    pos = prog_len;
    for (int i = 0; i < RANDOM_ITEMS; i++) begin
      kind[i]  = int'($urandom_range(99));
      start[i] = pos;
      pos += (kind[i] >= 80 && kind[i] < 92) ? 2 : 1;   // address+access and AUIPC+JALR pairs
    end
    start[RANDOM_ITEMS] = pos;

    // Pass 2: emit code; jumps only land on the start of a later item
    for (int i = 0; i < RANDOM_ITEMS; i++) begin
      dest = i + 1 + int'($urandom_range(3));
      if (dest > RANDOM_ITEMS) dest = RANDOM_ITEMS;
      offset = 4 * (start[dest] - start[i]);
      ra = 1 + int'($urandom_range(6));

      if (kind[i] < 40)      emit(rand_alu());
      else if (kind[i] < 62) emit(rand_mem(31, 0));
      else if (kind[i] < 72) begin                              // branch
        f3 = 3'($urandom);
        if (f3 == 3'b010 || f3 == 3'b011) f3 = f3 ^ 3'b010;
        emit(enc_b(offset, rand_reg(), rand_reg(), f3));
      end
      else if (kind[i] < 76) emit(enc_j(offset, rand_reg()));   // JAL
      else if (kind[i] < 80) emit(enc_u(int'($urandom), rand_reg(),
                                        $urandom_range(1) == 1 ? 7'h37 : 7'h17));
      else if (kind[i] < 88) begin                              // computed address
        adj = int'($urandom_range(64)) - 32;
        adj = adj * 4;
        emit(addi(ra, 31, adj));
        emit(rand_mem(ra, adj));
      end
      else if (kind[i] < 92) begin                              // AUIPC + JALR
        emit(enc_u(0, ra, 7'h17));
        emit(enc_i(offset + int'($urandom_range(1)), ra, 3'b000, rand_reg(), 7'h67));
      end
      else if (kind[i] < 94) emit(32'h0000_000F);               // FENCE
      else if (kind[i] < 96) emit(32'h0010_0073);               // EBREAK
      else if (kind[i] < 98) emit(enc_r(7'h01, rand_reg(), rand_reg(), 3'($urandom), rand_reg()));
      else                   emit(32'hFFFF_FFFF);
    end

    run_program();
  endtask

  // --------------------------------------------------------------------------
  // Test sequence
  // --------------------------------------------------------------------------
  initial begin
    directed_program();

    // Reset in the middle of execution, then every register must read zero
    begin_program("dirty_before_reset");
    for (int i = 1; i < 31; i++) emit(addi(i, 0, i));
    repeat (3) @(negedge clk);
    rst_n = 1'b1;
    repeat (25) @(negedge clk);
    begin_program("after_mid_run_reset");
    run_program();

    for (int p = 0; p < RANDOM_PROGRAMS; p++) random_program(p);

    $display("Programs: %0d, instructions checked: %0d", programs, total_retired);
    $display("Load-use stalls: %0d, taken branches/jumps: %0d, misaligned: %0d, illegal: %0d",
             total_stalls, total_redirects, total_mis, total_illegal);
    $display("TEST PASSED");
    $finish;
  end

endmodule
