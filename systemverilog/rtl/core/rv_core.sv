// SPDX-License-Identifier: Apache-2.0
// RV32I 五级流水线顶层。
//
//   IF -> IF/ID -> ID -> ID/EX -> EX -> EX/MEM -> MEM -> MEM/WB -> WB
//
// 级间寄存器集中在这里。跳转在 EX 解析：
//   冲刷 IF/ID（丢掉跳转后的两条错误取指中已经进 ID 的那条）
//   冲刷 ID/EX（不要让紧跟跳转的指令进入 EX）
//   正在 EX 的跳转本身本拍已经形成 ex_mem_d，不会被这次冲刷吃掉。
// load-use 只暂停 IF 与 IF/ID，并向 EX 插一个气泡。
// 取指应答没回来时 IF/ID 写气泡；数据事务没完成时整条流水线停住。
`default_nettype none

module rv_core
  import rv_pkg::*;
(
  input  logic       clk,
  input  logic       rst_n,
  output logic       imem_req,
  output word_t      imem_addr,
  input  word_t      imem_rdata,
  input  word_t      imem_raddr,
  input  logic       imem_rvalid,
  output logic       dmem_req,
  output logic       dmem_we,
  output logic [3:0] dmem_be,
  output word_t      dmem_addr,
  output word_t      dmem_wdata,
  input  word_t      dmem_rdata,
  input  logic       dmem_done,
  output word_t      dbg_pc
);
  if_id_t  if_id_d, if_id_q;
  id_ex_t  id_ex_d, id_ex_q;
  ex_mem_t ex_mem_d, ex_mem_q;
  mem_wb_t mem_wb_d, mem_wb_q;

  logic     stall_if, bubble_ex, redirect;
  logic     flush_id, flush_ex;
  fwd_sel_e fwd_a_sel, fwd_b_sel;
  word_t    redirect_pc;
  logic     wb_we;
  reg_addr_t wb_rd;
  word_t    wb_wd;
  word_t    mem_fwd_data;
  logic     mem_wait, front_stall;

  assign flush_id = redirect;
  assign flush_ex = redirect | bubble_ex;
  assign mem_wait = dmem_req & ~dmem_done;
  assign front_stall = stall_if | mem_wait;
  assign mem_fwd_data = wb_result(
    ex_mem_q.wb_sel, ex_mem_q.alu_result, dmem_rdata, ex_mem_q.pc
  );

  if_stage u_if (
    .clk         (clk),
    .rst_n       (rst_n),
    .stall       (front_stall),
    .redirect    (redirect),
    .redirect_pc (redirect_pc),
    .imem_rdata  (imem_rdata),
    .imem_raddr  (imem_raddr),
    .imem_rvalid (imem_rvalid),
    .imem_req    (imem_req),
    .imem_addr   (imem_addr),
    .dbg_pc      (dbg_pc),
    .if_id_d     (if_id_d)
  );

  rv_pipe_reg #(.T(if_id_t)) u_if_id (
    .clk   (clk),
    .rst_n (rst_n),
    .stall (front_stall),
    .flush (flush_id),
    .din   (if_id_d),
    .dout  (if_id_q)
  );

  id_stage u_id (
    .clk    (clk),
    .rst_n  (rst_n),
    .if_id  (if_id_q),
    .wb_we  (wb_we),
    .wb_rd  (wb_rd),
    .wb_wd  (wb_wd),
    .id_ex_d(id_ex_d)
  );

  rv_pipe_reg #(.T(id_ex_t)) u_id_ex (
    .clk   (clk),
    .rst_n (rst_n),
    .stall (mem_wait),
    .flush (flush_ex),
    .din   (id_ex_d),
    .dout  (id_ex_q)
  );

  ex_stage u_ex (
    .id_ex        (id_ex_q),
    .fwd_a_sel    (fwd_a_sel),
    .fwd_b_sel    (fwd_b_sel),
    .mem_fwd_data (mem_fwd_data),
    .wb_fwd_data  (wb_wd),
    .ex_mem_d     (ex_mem_d),
    .redirect     (redirect),
    .redirect_pc  (redirect_pc)
  );

  rv_pipe_reg #(.T(ex_mem_t)) u_ex_mem (
    .clk   (clk),
    .rst_n (rst_n),
    .stall (mem_wait),
    .flush (1'b0),
    .din   (ex_mem_d),
    .dout  (ex_mem_q)
  );

  mem_stage u_mem (
    .ex_mem     (ex_mem_q),
    .dmem_rdata (dmem_rdata),
    .dmem_req   (dmem_req),
    .dmem_we    (dmem_we),
    .dmem_be    (dmem_be),
    .dmem_addr  (dmem_addr),
    .dmem_wdata (dmem_wdata),
    .mem_wb_d   (mem_wb_d)
  );

  rv_pipe_reg #(.T(mem_wb_t)) u_mem_wb (
    .clk   (clk),
    .rst_n (rst_n),
    .stall (mem_wait),
    .flush (1'b0),
    .din   (mem_wb_d),
    .dout  (mem_wb_q)
  );

  wb_stage u_wb (
    .mem_wb (mem_wb_q),
    .we     (wb_we),
    .rd     (wb_rd),
    .wd     (wb_wd)
  );

  hazard_unit u_hazard (
    .if_id     (if_id_q),
    .id_ex     (id_ex_q),
    .ex_mem    (ex_mem_q),
    .mem_wb    (mem_wb_q),
    .stall_if  (stall_if),
    .bubble_ex (bubble_ex),
    .fwd_a_sel (fwd_a_sel),
    .fwd_b_sel (fwd_b_sel)
  );
endmodule

`default_nettype wire
