// SPDX-License-Identifier: Apache-2.0
// 指令字段提取与控制信号。
//
// 当前控制信号全部为 0：不写寄存器、不访问数据存储器、不跳转。
// 立即数选择保持 IMM_I。按 opcode 填下表即可，funct3/funct7 -> alu_op 仍待补。
//
//   opcode   reg_write  alu_src_imm  mem_read  mem_write  branch  jal  jalr  wb_sel  imm_sel
//   LUI      1          -            0         0          0       0    0     WB_ALU  IMM_U
//   AUIPC    1          -            0         0          0       0    0     WB_ALU  IMM_U
//   JAL      1          -            0         0          0       1    0     WB_PC4  IMM_J
//   JALR     1          1            0         0          0       0    1     WB_PC4  IMM_I
//   BRANCH   0          0            0         0          1       0    0     WB_ALU  IMM_B
//   LOAD     1          1            1         0          0       0    0     WB_MEM  IMM_I
//   STORE    0          1            0         1          0       0    0     WB_ALU  IMM_S
//   OPIMM    1          1            0         0          0       0    0     WB_ALU  IMM_I
//   OP       1          0            0         0          0       0    0     WB_ALU  IMM_I
//   SYSTEM   先保持全 0，CSR / ecall 不在本版骨架内
`default_nettype none

module decoder
  import rv_pkg::*;
(
  input  word_t      instr,
  output ctrl_t      ctrl,
  output reg_addr_t  rs1,
  output reg_addr_t  rs2,
  output reg_addr_t  rd
);
  logic [6:0] opcode;

  assign opcode    = instr[6:0];
  assign rd        = instr[11:7];
  assign rs1       = instr[19:15];
  assign rs2       = instr[24:20];

  always_comb begin
    ctrl        = '0;
    ctrl.funct3 = instr[14:12];
    ctrl.funct7 = instr[31:25];
    ctrl.imm_sel = IMM_I;

    case (opcode)
      OPC_LUI, OPC_AUIPC, OPC_JAL, OPC_JALR, OPC_BRANCH,
      OPC_LOAD, OPC_STORE, OPC_OPIMM, OPC_OP, OPC_SYSTEM: begin
        // TODO: 按文件头的控制信号表填写 ctrl
      end
      default: begin
      end
    endcase
  end
endmodule

`default_nettype wire
