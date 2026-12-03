// SPDX-License-Identifier: Apache-2.0
// 核心经 AXI 仲裁器访问同一块存储。取指和数据共用从 0 开始的地址空间。
`default_nettype none

module rv_soc
  import rv_pkg::*;
  import axi_pkg::*;
#(
  parameter int    MEM_DEPTH = 1024,
  parameter string IMEM_FILE = ""
) (
  input  logic  clk,
  input  logic  rst_n,
  output word_t dbg_pc
);
  logic        imem_req, imem_rvalid;
  logic        dmem_req, dmem_we, dmem_done;
  logic [3:0]  dmem_be;
  word_t       imem_addr, imem_rdata, imem_raddr;
  word_t       dmem_addr, dmem_wdata, dmem_rdata;

  axi_if #(
    .ADDR_W(AXI_ADDR_W),
    .DATA_W(AXI_DATA_W),
    .ID_W  (AXI_ID_W)
  ) mem_bus ();

  rv_core u_core (
    .clk         (clk),
    .rst_n       (rst_n),
    .imem_req    (imem_req),
    .imem_addr   (imem_addr),
    .imem_rdata  (imem_rdata),
    .imem_raddr  (imem_raddr),
    .imem_rvalid (imem_rvalid),
    .dmem_req    (dmem_req),
    .dmem_we     (dmem_we),
    .dmem_be     (dmem_be),
    .dmem_addr   (dmem_addr),
    .dmem_wdata  (dmem_wdata),
    .dmem_rdata  (dmem_rdata),
    .dmem_done   (dmem_done),
    .dbg_pc      (dbg_pc)
  );

  axi_arbiter u_bus (
    .clk      (clk),
    .rst_n    (rst_n),
    .i_req    (imem_req),
    .i_addr   (imem_addr),
    .i_rdata  (imem_rdata),
    .i_raddr  (imem_raddr),
    .i_rvalid (imem_rvalid),
    .d_req    (dmem_req),
    .d_we     (dmem_we),
    .d_be     (dmem_be),
    .d_addr   (dmem_addr),
    .d_wdata  (dmem_wdata),
    .d_rdata  (dmem_rdata),
    .d_done   (dmem_done),
    .m_axi    (mem_bus)
  );

  axi_sram #(
    .DEPTH     (MEM_DEPTH),
    .INIT_FILE (IMEM_FILE)
  ) u_sram (
    .clk   (clk),
    .rst_n (rst_n),
    .s_axi (mem_bus)
  );
endmodule

`default_nettype wire
