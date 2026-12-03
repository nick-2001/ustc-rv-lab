// SPDX-License-Identifier: Apache-2.0
// 算术逻辑单元。op 由译码级给出，含义见 rv_pkg::alu_op_e。
// TODO: 按 op 计算 y。
`default_nettype none

module alu
  import rv_pkg::*;
(
  input  word_t   a,
  input  word_t   b,
  input  alu_op_e op,
  output word_t   y
);
  always_comb begin
    case (op)
      ALU_ADD:  y = '0; // a + b
      ALU_SUB:  y = '0; // a - b
      ALU_AND:  y = '0; // a & b
      ALU_OR:   y = '0; // a | b
      ALU_XOR:  y = '0; // a ^ b
      ALU_SLT:  y = '0; // $signed(a) < $signed(b)
      ALU_SLTU: y = '0; // a < b
      ALU_SLL:  y = '0; // a << b[4:0]
      ALU_SRL:  y = '0; // a >> b[4:0]
      ALU_SRA:  y = '0; // $signed(a) >>> b[4:0]
      default:  y = '0;
    endcase
  end
endmodule

`default_nettype wire
