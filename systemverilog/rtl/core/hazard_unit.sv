// SPDX-License-Identifier: Apache-2.0
// 数据冒险。跳转的 redirect 在 EX 产生，由 rv_core 并入 flush。
//
// TODO:
//   load-use：EX 是 load，且 ID 的 rs1/rs2 等于该 rd -> stall_if、bubble_ex
//   前递：EX 的源寄存器命中 MEM 或 WB 的写回 -> fwd_*_sel
// 默认不暂停、不插入气泡、不前递，取指可以一直空转。
`default_nettype none

module hazard_unit
  import rv_pkg::*;
(
  input  if_id_t   if_id,
  input  id_ex_t   id_ex,
  input  ex_mem_t  ex_mem,
  input  mem_wb_t  mem_wb,
  output logic     stall_if,
  output logic     bubble_ex,
  output fwd_sel_e fwd_a_sel,
  output fwd_sel_e fwd_b_sel
);
  assign stall_if  = 1'b0;
  assign bubble_ex = 1'b0;
  assign fwd_a_sel = FWD_NONE;
  assign fwd_b_sel = FWD_NONE;
endmodule

`default_nettype wire
