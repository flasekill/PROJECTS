module rv32i_decoder import rv32i_pkg::*; (
  input  logic [XLEN-1:0] inst,
  output ctrl_t           ctrl
);

  logic [6:0] opcode;
  logic [2:0] funct3;
  logic [6:0] funct7;

  assign opcode = inst[6:0];
  assign funct3 = inst[14:12];
  assign funct7 = inst[31:25];

  always_comb begin
    ctrl = CTRL_NOP;

    case (opcode)
      // ----------------------------------------------------------------------
      // U-Type: LUI, AUIPC
      // ----------------------------------------------------------------------
      OP_LUI: begin
        ctrl.imm_type = IMM_U;
        ctrl.op_b_sel = OP_B_IMM;
        ctrl.alu_op   = ALU_PASS_B; // Bypasses adder carry chain
        ctrl.wb_sel   = WB_ALU;
        ctrl.reg_we   = 1'b1;
      end

      OP_AUIPC: begin
        ctrl.imm_type = IMM_U;
        ctrl.op_a_sel = OP_A_PC;
        ctrl.op_b_sel = OP_B_IMM;
        ctrl.alu_op   = ALU_ADD;
        ctrl.wb_sel   = WB_ALU;
        ctrl.reg_we   = 1'b1;
      end

      // ----------------------------------------------------------------------
      // Jumps: JAL (J-Type), JALR (I-Type)
      // ----------------------------------------------------------------------
      OP_JAL: begin
        ctrl.imm_type = IMM_J;
        ctrl.op_a_sel = OP_A_PC;
        ctrl.op_b_sel = OP_B_IMM;
        ctrl.alu_op   = ALU_ADD;  // Computes jump target PC + imm
        ctrl.jump_op  = JMP_JAL;
        ctrl.wb_sel   = WB_PC4;   // Writes return address PC + 4 to rd
        ctrl.reg_we   = 1'b1;
      end

      OP_JALR: begin
        if (funct3 == 3'b000) begin
          ctrl.imm_type = IMM_I;
          ctrl.op_a_sel = OP_A_RS1;
          ctrl.op_b_sel = OP_B_IMM;
          ctrl.alu_op   = ALU_ADD; // Target LSB cleared in Next-PC logic
          ctrl.jump_op  = JMP_JALR;
          ctrl.wb_sel   = WB_PC4;
          ctrl.reg_we   = 1'b1;
          ctrl.uses_rs1 = 1'b1;
        end else begin
          ctrl.illegal  = 1'b1;
        end
      end

      // ----------------------------------------------------------------------
      // B-Type: Conditional Branches
      // ----------------------------------------------------------------------
      OP_BRANCH: begin
        ctrl.imm_type = IMM_B;
        ctrl.op_a_sel = OP_A_PC;
        ctrl.op_b_sel = OP_B_IMM;
        ctrl.alu_op   = ALU_ADD;  // Computes target PC + imm in parallel
        ctrl.uses_rs1 = 1'b1;
        ctrl.uses_rs2 = 1'b1;

        case (funct3)
          F3_BEQ:  ctrl.branch_op = BR_EQ;
          F3_BNE:  ctrl.branch_op = BR_NE;
          F3_BLT:  ctrl.branch_op = BR_LT;
          F3_BGE:  ctrl.branch_op = BR_GE;
          F3_BLTU: ctrl.branch_op = BR_LTU;
          F3_BGEU: ctrl.branch_op = BR_GEU;
          default: begin
            ctrl         = CTRL_NOP;
            ctrl.illegal = 1'b1;
          end
        endcase
      end

      // ----------------------------------------------------------------------
      // I-Type: Loads (LB, LH, LW, LBU, LHU)
      // ----------------------------------------------------------------------
      OP_LOAD: begin
        ctrl.imm_type = IMM_I;
        ctrl.op_a_sel = OP_A_RS1;
        ctrl.op_b_sel = OP_B_IMM;
        ctrl.alu_op   = ALU_ADD;
        ctrl.wb_sel   = WB_MEM;
        ctrl.mem_re   = 1'b1;
        ctrl.reg_we   = 1'b1;
        ctrl.uses_rs1 = 1'b1;

        case (funct3)
          F3_LB:  begin ctrl.mem_size = MEM_BYTE; ctrl.mem_unsigned = 1'b0; end
          F3_LH:  begin ctrl.mem_size = MEM_HALF; ctrl.mem_unsigned = 1'b0; end
          F3_LW:  begin ctrl.mem_size = MEM_WORD; ctrl.mem_unsigned = 1'b0; end
          F3_LBU: begin ctrl.mem_size = MEM_BYTE; ctrl.mem_unsigned = 1'b1; end
          F3_LHU: begin ctrl.mem_size = MEM_HALF; ctrl.mem_unsigned = 1'b1; end
          default: begin
            ctrl         = CTRL_NOP;
            ctrl.illegal = 1'b1;
          end
        endcase
      end

      // ----------------------------------------------------------------------
      // S-Type: Stores (SB, SH, SW)
      // ----------------------------------------------------------------------
      OP_STORE: begin
        ctrl.imm_type = IMM_S;
        ctrl.op_a_sel = OP_A_RS1;
        ctrl.op_b_sel = OP_B_IMM;
        ctrl.alu_op   = ALU_ADD;
        ctrl.mem_we   = 1'b1;
        ctrl.uses_rs1 = 1'b1;
        ctrl.uses_rs2 = 1'b1;

        case (funct3)
          F3_SB: ctrl.mem_size = MEM_BYTE;
          F3_SH: ctrl.mem_size = MEM_HALF;
          F3_SW: ctrl.mem_size = MEM_WORD;
          default: begin
            ctrl         = CTRL_NOP;
            ctrl.illegal = 1'b1;
          end
        endcase
      end

      // ----------------------------------------------------------------------
      // I-Type: Register-Immediate ALU Operations
      // ----------------------------------------------------------------------
      OP_IMM: begin
        ctrl.imm_type = IMM_I;
        ctrl.op_a_sel = OP_A_RS1;
        ctrl.op_b_sel = OP_B_IMM;
        ctrl.wb_sel   = WB_ALU;
        ctrl.reg_we   = 1'b1;
        ctrl.uses_rs1 = 1'b1;

        case (funct3)
          F3_ADD_SUB: ctrl.alu_op = ALU_ADD;  // funct7 holds immediate bits here
          F3_SLT:     ctrl.alu_op = ALU_SLT;
          F3_SLTU:    ctrl.alu_op = ALU_SLTU;
          F3_XOR:     ctrl.alu_op = ALU_XOR;
          F3_OR:      ctrl.alu_op = ALU_OR;
          F3_AND:     ctrl.alu_op = ALU_AND;

          F3_SLL: begin
            if (funct7 == F7_BASE) begin
              ctrl.alu_op = ALU_SLL;
            end else begin
              ctrl         = CTRL_NOP;
              ctrl.illegal = 1'b1;
            end
          end

          F3_SRL_SRA: begin
            if      (funct7 == F7_BASE) ctrl.alu_op = ALU_SRL;
            else if (funct7 == F7_ALT)  ctrl.alu_op = ALU_SRA;
            else begin
              ctrl         = CTRL_NOP;
              ctrl.illegal = 1'b1;
            end
          end

          default: begin
            ctrl         = CTRL_NOP;
            ctrl.illegal = 1'b1;
          end
        endcase
      end

      // ----------------------------------------------------------------------
      // R-Type: Register-Register ALU Operations
      // ----------------------------------------------------------------------
      OP_REG: begin
        if ((funct7 == F7_BASE) ||
            ((funct7 == F7_ALT) && ((funct3 == F3_ADD_SUB) || (funct3 == F3_SRL_SRA)))) begin
          ctrl.imm_type = IMM_NONE;
          ctrl.op_a_sel = OP_A_RS1;
          ctrl.op_b_sel = OP_B_RS2;
          ctrl.wb_sel   = WB_ALU;
          ctrl.reg_we   = 1'b1;
          ctrl.uses_rs1 = 1'b1;
          ctrl.uses_rs2 = 1'b1;

          case (funct3)
            F3_ADD_SUB: ctrl.alu_op = (funct7 == F7_ALT) ? ALU_SUB : ALU_ADD;
            F3_SLL:     ctrl.alu_op = ALU_SLL;
            F3_SLT:     ctrl.alu_op = ALU_SLT;
            F3_SLTU:    ctrl.alu_op = ALU_SLTU;
            F3_XOR:     ctrl.alu_op = ALU_XOR;
            F3_SRL_SRA: ctrl.alu_op = (funct7 == F7_ALT) ? ALU_SRA : ALU_SRL;
            F3_OR:      ctrl.alu_op = ALU_OR;
            F3_AND:     ctrl.alu_op = ALU_AND;
            default: begin
              ctrl         = CTRL_NOP;
              ctrl.illegal = 1'b1;
            end
          endcase
        end else begin
          ctrl.illegal = 1'b1; // Rejects M-ext (funct7=1) and reserved encodings
        end
      end

      // ----------------------------------------------------------------------
      // MISC-MEM: FENCE (treated as NOP in single-core in-order RV32I)
      // ----------------------------------------------------------------------
      OP_MISC_MEM: begin
        if (funct3 == 3'b000) begin
          ctrl = CTRL_NOP;
        end else begin
          ctrl.illegal = 1'b1;
        end
      end

      // ----------------------------------------------------------------------
      // SYSTEM: ECALL, EBREAK (simulation halt hooks)
      // ----------------------------------------------------------------------
      OP_SYSTEM: begin
        if      (inst == ECALL_INST)  ctrl.is_ecall  = 1'b1;
        else if (inst == EBREAK_INST) ctrl.is_ebreak = 1'b1;
        else                          ctrl.illegal   = 1'b1;
      end

      default: begin
        ctrl         = CTRL_NOP;
        ctrl.illegal = 1'b1;
      end
    endcase
  end

endmodule : rv32i_decoder
