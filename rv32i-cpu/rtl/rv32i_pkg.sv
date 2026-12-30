//-----------------------------------------------------------------------------
// File:    rv32i_pkg.sv
// Purpose: Shared types, RV32I ISA constants, control bundles, and pipeline
//          stage structs for single-cycle and 5-stage pipelined RV32I cores.
// Note:    Compile this file first in Vivado / Verilator / synthesis scripts.
//-----------------------------------------------------------------------------

package rv32i_pkg;

  // --------------------------------------------------------------------------
  // Architectural Parameters
  // --------------------------------------------------------------------------
  localparam int XLEN       = 32;
  localparam int REG_COUNT  = 32;
  localparam int REG_ADDR_W = $clog2(REG_COUNT); // 5
  localparam int BYTE_W     = 8;
  localparam int STRB_W     = XLEN / BYTE_W;     // 4

  localparam logic [XLEN-1:0] RESET_PC    = 32'h0000_0000;
  /* verilator lint_off UNUSEDPARAM */
  localparam logic [XLEN-1:0] NOP_INST    = 32'h0000_0013; // ADDI x0, x0, 0
  /* verilator lint_on UNUSEDPARAM */
  localparam logic [XLEN-1:0] ECALL_INST  = 32'h0000_0073;
  localparam logic [XLEN-1:0] EBREAK_INST = 32'h0010_0073;

  // --------------------------------------------------------------------------
  // RV32I Base Opcodes (inst[6:0])
  // --------------------------------------------------------------------------
  typedef enum logic [6:0] {
    OP_LOAD     = 7'b000_0011, // LB, LH, LW, LBU, LHU
    OP_MISC_MEM = 7'b000_1111, // FENCE (treated as NOP initially)
    OP_IMM      = 7'b001_0011, // ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI
    OP_AUIPC    = 7'b001_0111, // AUIPC
    OP_STORE    = 7'b010_0011, // SB, SH, SW
    OP_REG      = 7'b011_0011, // ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND
    OP_LUI      = 7'b011_0111, // LUI
    OP_BRANCH   = 7'b110_0011, // BEQ, BNE, BLT, BGE, BLTU, BGEU
    OP_JALR     = 7'b110_0111, // JALR
    OP_JAL      = 7'b110_1111, // JAL
    OP_SYSTEM   = 7'b111_0011  // ECALL, EBREAK
  } opcode_e;

  // --------------------------------------------------------------------------
  // funct3 / funct7 Field Constants
  // --------------------------------------------------------------------------
  // ALU (OP_REG / OP_IMM)
  localparam logic [2:0] F3_ADD_SUB = 3'b000;
  localparam logic [2:0] F3_SLL     = 3'b001;
  localparam logic [2:0] F3_SLT     = 3'b010;
  localparam logic [2:0] F3_SLTU    = 3'b011;
  localparam logic [2:0] F3_XOR     = 3'b100;
  localparam logic [2:0] F3_SRL_SRA = 3'b101;
  localparam logic [2:0] F3_OR      = 3'b110;
  localparam logic [2:0] F3_AND     = 3'b111;

  localparam logic [6:0] F7_BASE    = 7'b000_0000;
  localparam logic [6:0] F7_ALT     = 7'b010_0000; // SUB, SRA, SRAI

  // Branches (OP_BRANCH)
  localparam logic [2:0] F3_BEQ     = 3'b000;
  localparam logic [2:0] F3_BNE     = 3'b001;
  localparam logic [2:0] F3_BLT     = 3'b100;
  localparam logic [2:0] F3_BGE     = 3'b101;
  localparam logic [2:0] F3_BLTU    = 3'b110;
  localparam logic [2:0] F3_BGEU    = 3'b111;

  // Loads (OP_LOAD)
  localparam logic [2:0] F3_LB      = 3'b000;
  localparam logic [2:0] F3_LH      = 3'b001;
  localparam logic [2:0] F3_LW      = 3'b010;
  localparam logic [2:0] F3_LBU     = 3'b100;
  localparam logic [2:0] F3_LHU     = 3'b101;

  // Stores (OP_STORE)
  localparam logic [2:0] F3_SB      = 3'b000;
  localparam logic [2:0] F3_SH      = 3'b001;
  localparam logic [2:0] F3_SW      = 3'b010;

  // System (OP_SYSTEM)
  /* verilator lint_off UNUSEDPARAM */
  localparam logic [2:0] F3_PRIV    = 3'b000;
  /* verilator lint_on UNUSEDPARAM */

  // --------------------------------------------------------------------------
  // Datapath & Control Enumerations (4-state logic)
  // --------------------------------------------------------------------------
  // Aligned to {funct7[5], funct3} to minimize decoder logic.
  typedef enum logic [3:0] {
    ALU_ADD    = 4'b0000,
    ALU_SLL    = 4'b0001,
    ALU_SLT    = 4'b0010,
    ALU_SLTU   = 4'b0011,
    ALU_XOR    = 4'b0100,
    ALU_SRL    = 4'b0101,
    ALU_OR     = 4'b0110,
    ALU_AND    = 4'b0111,
    ALU_SUB    = 4'b1000,
    ALU_SRA    = 4'b1101,
    ALU_PASS_B = 4'b1111  // Used by LUI: bypasses adder carry chain
  } alu_op_e;

  typedef enum logic [2:0] {
    IMM_NONE = 3'd0,
    IMM_I    = 3'd1,
    IMM_S    = 3'd2,
    IMM_B    = 3'd3,
    IMM_U    = 3'd4,
    IMM_J    = 3'd5
  } imm_type_e;

  // 2:1 operand muxes keep critical-path mux depth shallow for STA.
  typedef enum logic {
    OP_A_RS1 = 1'b0,
    OP_A_PC  = 1'b1
  } op_a_sel_e;

  typedef enum logic {
    OP_B_RS2 = 1'b0,
    OP_B_IMM = 1'b1
  } op_b_sel_e;

  typedef enum logic [1:0] {
    WB_ALU = 2'd0,
    WB_MEM = 2'd1,
    WB_PC4 = 2'd2
  } wb_sel_e;

  // Note: Encoded separately from raw funct3 so BR_NONE (0) never collides with BEQ.
  typedef enum logic [2:0] {
    BR_NONE = 3'd0,
    BR_EQ   = 3'd1,
    BR_NE   = 3'd2,
    BR_LT   = 3'd3,
    BR_GE   = 3'd4,
    BR_LTU  = 3'd5,
    BR_GEU  = 3'd6
  } branch_op_e;

  typedef enum logic [1:0] {
    JMP_NONE = 2'd0,
    JMP_JAL  = 2'd1,
    JMP_JALR = 2'd2
  } jump_op_e;

  // Aligned directly to funct3[1:0] for loads and stores.
  typedef enum logic [1:0] {
    MEM_BYTE = 2'b00, // LB / LBU / SB
    MEM_HALF = 2'b01, // LH / LHU / SH
    MEM_WORD = 2'b10  // LW / SW
  } mem_size_e;

  // EX-stage operand forwarding selection
  typedef enum logic [1:0] {
    FWD_NONE   = 2'd0, // Use ID/EX register value
    FWD_EX_MEM = 2'd1, // Higher priority: forward from EX/MEM
    FWD_MEM_WB = 2'd2  // Lower priority: forward from MEM/WB
  } fwd_sel_e;

  // --------------------------------------------------------------------------
  // Decoded Control Bundle (reused by both single-cycle and pipelined cores)
  // --------------------------------------------------------------------------
  typedef struct packed {
    alu_op_e    alu_op;
    imm_type_e  imm_type;
    op_a_sel_e  op_a_sel;
    op_b_sel_e  op_b_sel;
    wb_sel_e    wb_sel;
    branch_op_e branch_op;
    jump_op_e   jump_op;
    mem_size_e  mem_size;
    logic       mem_unsigned; // 1 for LBU / LHU (matches funct3[2])
    logic       mem_re;
    logic       mem_we;
    logic       reg_we;
    logic       uses_rs1;     // Prevents false load-use stalls on LUI/AUIPC/JAL
    logic       uses_rs2;     // Prevents false load-use stalls on I-type ops
    logic       is_ecall;
    logic       is_ebreak;
    logic       illegal;
  } ctrl_t;

  // Safe inactive control bundle for NOPs, resets, and flushes
  localparam ctrl_t CTRL_NOP = '{
    alu_op       : ALU_ADD,
    imm_type     : IMM_NONE,
    op_a_sel     : OP_A_RS1,
    op_b_sel     : OP_B_RS2,
    wb_sel       : WB_ALU,
    branch_op    : BR_NONE,
    jump_op      : JMP_NONE,
    mem_size     : MEM_BYTE,
    mem_unsigned : 1'b0,
    mem_re       : 1'b0,
    mem_we       : 1'b0,
    reg_we       : 1'b0,
    uses_rs1     : 1'b0,
    uses_rs2     : 1'b0,
    is_ecall     : 1'b0,
    is_ebreak    : 1'b0,
    illegal      : 1'b0
  };

  // --------------------------------------------------------------------------
  // Pipeline Stage Registers
  // --------------------------------------------------------------------------
  typedef struct packed {
    logic            valid;
    logic [XLEN-1:0] pc;
    logic [XLEN-1:0] pc_plus4;
    logic [XLEN-1:0] inst;
  } if_id_t;

  typedef struct packed {
    logic                  valid;
    logic [XLEN-1:0]       pc;
    logic [XLEN-1:0]       pc_plus4;
    logic [XLEN-1:0]       rs1_data;
    logic [XLEN-1:0]       rs2_data;
    logic [XLEN-1:0]       imm;
    logic [REG_ADDR_W-1:0] rs1_addr;
    logic [REG_ADDR_W-1:0] rs2_addr;
    logic [REG_ADDR_W-1:0] rd_addr;
    ctrl_t                 ctrl;
  } id_ex_t;

  typedef struct packed {
    logic                  valid;
    logic [XLEN-1:0]       pc_plus4;
    logic [XLEN-1:0]       alu_result; // Also drives DMEM address
    logic [XLEN-1:0]       store_data; // Post-forwarding rs2 value for SB/SH/SW
    logic [REG_ADDR_W-1:0] rd_addr;
    wb_sel_e               wb_sel;
    mem_size_e             mem_size;
    logic                  mem_unsigned;
    logic                  mem_re;
    logic                  mem_we;
    logic                  reg_we;
    logic                  is_ecall;
    logic                  is_ebreak;
    logic                  illegal;
  } ex_mem_t;

  typedef struct packed {
    logic                  valid;
    logic [XLEN-1:0]       pc_plus4;
    logic [XLEN-1:0]       alu_result;
    logic [XLEN-1:0]       mem_rdata;  // Aligned/extended load data from LSU
    logic [REG_ADDR_W-1:0] rd_addr;
    wb_sel_e               wb_sel;
    logic                  reg_we;
    logic                  is_ecall;
    logic                  is_ebreak;
    logic                  illegal;
  } mem_wb_t;

endpackage : rv32i_pkg
