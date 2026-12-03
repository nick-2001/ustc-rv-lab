// SPDX-License-Identifier: Apache-2.0
// 取指。PC 停在当前地址，直到 AXI 把这条指令送回来。
// 返回的那一拍若前端正停着，先放进一拍缓冲，避免应答被冲掉。
// TODO: redirect 时作废已经发出、尚未返回的读事务。
`default_nettype none

module if_stage
  import rv_pkg::*;
(
  input  logic   clk,
  input  logic   rst_n,
  input  logic   stall,
  input  logic   redirect,
  input  word_t  redirect_pc,
  input  word_t  imem_rdata,
  input  word_t  imem_raddr,
  input  logic   imem_rvalid,
  output logic   imem_req,
  output word_t  imem_addr,
  output word_t  dbg_pc,
  output if_id_t if_id_d
);
  word_t pc_q, pend_instr_q;
  logic  pend_q;

  wire hit   = imem_rvalid && (imem_raddr == pc_q);
  wire issue = (pend_q || hit) && !stall;

  assign imem_req      = ~pend_q;
  assign imem_addr     = pc_q;
  assign dbg_pc        = pc_q;
  assign if_id_d.valid = issue;
  assign if_id_d.pc    = pc_q;
  assign if_id_d.instr = pend_q ? pend_instr_q : imem_rdata;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      pc_q   <= RV_RESET_PC;
      pend_q <= 1'b0;
    end else if (redirect) begin
      pc_q   <= redirect_pc;
      pend_q <= 1'b0;
    end else if (issue) begin
      pc_q   <= pc_q + 32'd4;
      pend_q <= 1'b0;
    end else if (hit) begin
      pend_q       <= 1'b1;
      pend_instr_q <= imem_rdata;
    end
  end
endmodule

`default_nettype wire
