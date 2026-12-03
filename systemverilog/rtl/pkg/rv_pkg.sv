// SPDX-License-Identifier: Apache-2.0
// RV32I 五级流水线的公共类型与编码。
// 本版骨架只覆盖整数基本指令；乘除、CSR 与异常后续再加。
`default_nettype none

package rv_pkg;
  localparam int XLEN = 32;
  localparam int ILEN = 32;

  typedef logic [XLEN-1:0] word_t;
  typedef logic [4:0]      reg_addr_t;

  localparam word_t RV_RESET_PC = 32'h0000_0000;
  localparam word_t RV_NOP      = 32'h0000_0013; // addi x0, x0, 0

  localparam logic [6:0]
    OPC_LOAD   = 7'b0000011,
    OPC_STORE  = 7'b0100011,
    OPC_BRANCH = 7'b1100011,
    OPC_JALR   = 7'b1100111,
    OPC_JAL    = 7'b1101111,
    OPC_OPIMM  = 7'b0010011,
    OPC_OP     = 7'b0110011,
    OPC_LUI    = 7'b0110111,
    OPC_AUIPC  = 7'b0010111,
    OPC_SYSTEM = 7'b1110011;

  // funct3 在不同 opcode 下复用同一编码，名字按指令类分开，便于译码时对照。
  localparam logic [2:0]
    F3_ADD_SUB = 3'b000,
    F3_SLL     = 3'b001,
    F3_SLT     = 3'b010,
    F3_SLTU    = 3'b011,
    F3_XOR     = 3'b100,
    F3_SR      = 3'b101,
    F3_OR      = 3'b110,
    F3_AND     = 3'b111,
    F3_BEQ     = 3'b000,
    F3_BNE     = 3'b001,
    F3_BLT     = 3'b100,
    F3_BGE     = 3'b101,
    F3_BLTU    = 3'b110,
    F3_BGEU    = 3'b111,
    F3_LB      = 3'b000,
    F3_LH      = 3'b001,
    F3_LW      = 3'b010,
    F3_LBU     = 3'b100,
    F3_LHU     = 3'b101,
    F3_SB      = 3'b000,
    F3_SH      = 3'b001,
    F3_SW      = 3'b010;

  localparam logic [6:0]
    F7_BASE = 7'b0000000,
    F7_ALT  = 7'b0100000; // SUB / SRA

  typedef enum logic [3:0] {
    ALU_ADD  = 4'd0,
    ALU_SUB  = 4'd1,
    ALU_AND  = 4'd2,
    ALU_OR   = 4'd3,
    ALU_XOR  = 4'd4,
    ALU_SLT  = 4'd5,
    ALU_SLTU = 4'd6,
    ALU_SLL  = 4'd7,
    ALU_SRL  = 4'd8,
    ALU_SRA  = 4'd9
  } alu_op_e;

  typedef enum logic [1:0] {
    WB_ALU = 2'd0,
    WB_MEM = 2'd1,
    WB_PC4 = 2'd2
  } wb_sel_e;

  typedef enum logic [2:0] {
    IMM_I = 3'd0,
    IMM_S = 3'd1,
    IMM_B = 3'd2,
    IMM_U = 3'd3,
    IMM_J = 3'd4
  } imm_sel_e;

  typedef enum logic [1:0] {
    FWD_NONE = 2'd0,
    FWD_MEM  = 2'd1, // 来自 EX/MEM，即正处在 MEM 级的指令
    FWD_WB   = 2'd2
  } fwd_sel_e;

  typedef struct packed {
    logic [6:0] funct7;
    logic [2:0] funct3;
    alu_op_e    alu_op;
    imm_sel_e   imm_sel;
    wb_sel_e    wb_sel;
    logic       alu_src_imm;
    logic       mem_read;
    logic       mem_write;
    logic       reg_write;
    logic       branch;
    logic       jal;
    logic       jalr;
  } ctrl_t;

  typedef struct packed {
    logic  valid;
    word_t pc;
    word_t instr;
  } if_id_t;

  typedef struct packed {
    logic       valid;
    word_t      pc;
    word_t      imm;
    word_t      rs1_data;
    word_t      rs2_data;
    reg_addr_t  rs1;
    reg_addr_t  rs2;
    reg_addr_t  rd;
    logic [2:0] funct3;
    logic [6:0] funct7;
    alu_op_e    alu_op;
    logic       alu_src_imm;
    logic       mem_read;
    logic       mem_write;
    logic       reg_write;
    wb_sel_e    wb_sel;
    logic       branch;
    logic       jal;
    logic       jalr;
  } id_ex_t;

  typedef struct packed {
    logic       valid;
    word_t      pc;
    word_t      alu_result;
    word_t      rs2_data;
    reg_addr_t  rd;
    logic [2:0] funct3;
    logic       mem_read;
    logic       mem_write;
    logic       reg_write;
    wb_sel_e    wb_sel;
  } ex_mem_t;

  typedef struct packed {
    logic      valid;
    word_t     pc;
    word_t     alu_result;
    word_t     mem_rdata;
    reg_addr_t rd;
    logic      reg_write;
    wb_sel_e   wb_sel;
  } mem_wb_t;

  function automatic word_t wb_result(
    input wb_sel_e sel,
    input word_t   alu,
    input word_t   mem,
    input word_t   pc
  );
    case (sel)
      WB_MEM:  wb_result = mem;
      WB_PC4:  wb_result = pc + 32'd4;
      default: wb_result = alu;
    endcase
  endfunction
endpackage

`default_nettype wire
