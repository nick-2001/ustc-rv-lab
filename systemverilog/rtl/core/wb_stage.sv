// SPDX-License-Identifier: Apache-2.0
// 写回级。在 ALU 结果、存储器数据、PC+4 之间选择，并驱动寄存器堆写口。
`default_nettype none

module wb_stage
  import rv_pkg::*;
(
  input  mem_wb_t    mem_wb,
  output logic       we,
  output reg_addr_t  rd,
  output word_t      wd
);
  assign we = mem_wb.valid & mem_wb.reg_write;
  assign rd = mem_wb.rd;
  assign wd = wb_result(mem_wb.wb_sel, mem_wb.alu_result, mem_wb.mem_rdata, mem_wb.pc);
endmodule

`default_nettype wire
