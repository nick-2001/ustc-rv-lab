// SPDX-License-Identifier: Apache-2.0
// 按 RISC-V 指令格式拼接立即数并符号扩展。移位量仍取低 5 位，由 ALU 自己截。
`default_nettype none

module imm_gen
  import rv_pkg::*;
(
  input  word_t    instr,
  input  imm_sel_e sel,
  output word_t    imm
);
  always_comb begin
    case (sel)
      IMM_I:   imm = {{20{instr[31]}}, instr[31:20]};
      IMM_S:   imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
      IMM_B:   imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
      IMM_U:   imm = {instr[31:12], 12'b0};
      IMM_J:   imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
      default: imm = '0;
    endcase
  end
endmodule

`default_nettype wire
