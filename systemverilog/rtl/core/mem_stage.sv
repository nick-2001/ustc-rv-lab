// SPDX-License-Identifier: Apache-2.0
// 访存级。请求经 AXI 返回，dmem_done 为 1 的那一拍数据才有效。
// TODO: 按 funct3 生成字节使能，并在写回前做 lb/lh/lbu/lhu 的对齐与扩展。
`default_nettype none

module mem_stage
  import rv_pkg::*;
(
  input  ex_mem_t      ex_mem,
  input  word_t        dmem_rdata,
  output logic         dmem_req,
  output logic         dmem_we,
  output logic [3:0]   dmem_be,
  output word_t        dmem_addr,
  output word_t        dmem_wdata,
  output mem_wb_t      mem_wb_d
);
  assign dmem_req   = ex_mem.valid & (ex_mem.mem_read | ex_mem.mem_write);
  assign dmem_we    = ex_mem.valid & ex_mem.mem_write;
  assign dmem_be    = 4'hF;
  assign dmem_addr  = ex_mem.alu_result;
  assign dmem_wdata = ex_mem.rs2_data;

  always_comb begin
    mem_wb_d           = '0;
    mem_wb_d.valid     = ex_mem.valid;
    mem_wb_d.pc        = ex_mem.pc;
    mem_wb_d.alu_result = ex_mem.alu_result;
    mem_wb_d.mem_rdata = dmem_rdata;
    mem_wb_d.rd        = ex_mem.rd;
    mem_wb_d.wb_sel    = ex_mem.wb_sel;
    mem_wb_d.reg_write = ex_mem.valid & ex_mem.reg_write;
  end
endmodule

`default_nettype wire
