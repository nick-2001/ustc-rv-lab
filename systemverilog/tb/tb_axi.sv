// SPDX-License-Identifier: Apache-2.0
// 仲裁器和 SRAM 从设备的单拍读写自检，不经过核心。
`default_nettype none
`timescale 1ns/1ps

module tb_axi;
  import axi_pkg::*;

  localparam logic [31:0] NOP = 32'h0000_0013;

  logic      clk, rst_n;
  logic      i_req, i_rvalid, d_req, d_we, d_done;
  axi_strb_t d_be;
  axi_addr_t i_addr, i_raddr, d_addr;
  axi_data_t i_rdata, d_wdata, d_rdata;

  axi_if #(
    .ADDR_W(AXI_ADDR_W),
    .DATA_W(AXI_DATA_W),
    .ID_W  (AXI_ID_W)
  ) bus ();

  axi_arbiter u_bus (
    .clk      (clk),
    .rst_n    (rst_n),
    .i_req    (i_req),
    .i_addr   (i_addr),
    .i_rdata  (i_rdata),
    .i_raddr  (i_raddr),
    .i_rvalid (i_rvalid),
    .d_req    (d_req),
    .d_we     (d_we),
    .d_be     (d_be),
    .d_addr   (d_addr),
    .d_wdata  (d_wdata),
    .d_rdata  (d_rdata),
    .d_done   (d_done),
    .m_axi    (bus)
  );

  axi_sram u_sram (
    .clk   (clk),
    .rst_n (rst_n),
    .s_axi (bus)
  );

  initial clk = 1'b0;
  always #5 clk = ~clk;

  task automatic wait_d_done;
    int k;
    begin
      for (k = 0; k < 40; k++) begin
        @(posedge clk);
        #1;
        if (d_done)
          return;
      end
      $fatal(1, "data transaction timeout");
    end
  endtask

  task automatic wait_i_rvalid;
    int k;
    begin
      for (k = 0; k < 40; k++) begin
        @(posedge clk);
        #1;
        if (i_rvalid)
          return;
      end
      $fatal(1, "instruction transaction timeout");
    end
  endtask

  initial begin
    axi_data_t got;

    rst_n   = 1'b0;
    i_req   = 1'b0;
    i_addr  = '0;
    d_req   = 1'b0;
    d_we    = 1'b0;
    d_be    = '0;
    d_addr  = '0;
    d_wdata = '0;
    repeat (4) @(posedge clk);
    @(negedge clk);
    rst_n = 1'b1;

    d_req   = 1'b1;
    d_we    = 1'b1;
    d_be    = 4'hF;
    d_addr  = 32'h0000_0020;
    d_wdata = 32'h1122_3344;
    wait_d_done();
    d_req = 1'b0;

    d_req   = 1'b1;
    d_we    = 1'b1;
    d_be    = 4'b0001;
    d_addr  = 32'h0000_0020;
    d_wdata = 32'h0000_00AA;
    wait_d_done();
    d_req = 1'b0;

    d_req  = 1'b1;
    d_we   = 1'b0;
    d_be   = 4'h0;
    d_addr = 32'h0000_0020;
    wait_d_done();
    got   = d_rdata;
    d_req = 1'b0;
    if (got !== 32'h1122_33AA) begin
      $fatal(1, "AXI readback mismatch: %h", got);
    end

    i_req  = 1'b1;
    i_addr = 32'h0;
    wait_i_rvalid();
    if (i_raddr !== 32'h0 || i_rdata !== NOP) begin
      $fatal(1, "AXI instruction read mismatch: addr=%h data=%h", i_raddr, i_rdata);
    end
    i_req = 1'b0;

    $display("tb_axi: single-beat read/write ok");
    $finish;
  end
endmodule

`default_nettype wire
