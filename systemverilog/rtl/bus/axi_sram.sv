// SPDX-License-Identifier: Apache-2.0
// AXI 从设备存储器。小端，支持字节选通。
// 只完成单拍：看到 rlast/wlast 就结束这次事务。len 非 0 的连续拍留作后续。
`default_nettype none

module axi_sram
  import axi_pkg::*;
#(
  parameter int    DEPTH     = 1024,
  parameter logic [31:0] INIT_WORD = 32'h0000_0013,
  parameter string INIT_FILE = ""
) (
  input  logic  clk,
  input  logic  rst_n,
  axi_if.slave  s_axi
);
  localparam int IDX_W = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
  axi_data_t mem [0:DEPTH-1];

  axi_addr_t rd_addr_q, wr_addr_q;
  axi_id_t   rid_q, bid_q;
  logic      r_busy, w_busy;

  wire [IDX_W-1:0] rd_idx = rd_addr_q[2 +: IDX_W];
  wire [IDX_W-1:0] wr_idx = wr_addr_q[2 +: IDX_W];
  wire rd_accept = s_axi.arvalid && s_axi.arready;
  wire wr_accept = s_axi.awvalid && s_axi.awready;
  wire wr_beat   = s_axi.wvalid && s_axi.wready && s_axi.wlast;

  assign s_axi.arready = ~r_busy && ~s_axi.rvalid;
  assign s_axi.awready = ~w_busy && ~s_axi.bvalid;
  assign s_axi.wready  = w_busy;
  assign s_axi.rid     = rid_q;
  assign s_axi.rdata   = mem[rd_idx];
  assign s_axi.rresp   = AXI_RESP_OKAY;
  assign s_axi.rlast   = s_axi.rvalid;
  assign s_axi.bid     = bid_q;
  assign s_axi.bresp   = AXI_RESP_OKAY;

  initial begin
    for (int i = 0; i < DEPTH; i++)
      mem[i] = INIT_WORD;
    if (INIT_FILE != "")
      $readmemh(INIT_FILE, mem);
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      s_axi.rvalid <= 1'b0;
      s_axi.bvalid <= 1'b0;
      r_busy       <= 1'b0;
      w_busy       <= 1'b0;
      rd_addr_q    <= '0;
      wr_addr_q    <= '0;
      rid_q        <= '0;
      bid_q        <= '0;
    end else begin
      if (rd_accept) begin
        rd_addr_q    <= s_axi.araddr;
        rid_q        <= s_axi.arid;
        r_busy       <= 1'b1;
        s_axi.rvalid <= 1'b1;
      end else if (s_axi.rvalid && s_axi.rready) begin
        r_busy       <= 1'b0;
        s_axi.rvalid <= 1'b0;
      end

      if (wr_accept) begin
        wr_addr_q <= s_axi.awaddr;
        bid_q     <= s_axi.awid;
        w_busy    <= 1'b1;
      end else if (wr_beat) begin
        if (s_axi.wstrb[0]) mem[wr_idx][7:0]   <= s_axi.wdata[7:0];
        if (s_axi.wstrb[1]) mem[wr_idx][15:8]  <= s_axi.wdata[15:8];
        if (s_axi.wstrb[2]) mem[wr_idx][23:16] <= s_axi.wdata[23:16];
        if (s_axi.wstrb[3]) mem[wr_idx][31:24] <= s_axi.wdata[31:24];
        w_busy       <= 1'b0;
        s_axi.bvalid <= 1'b1;
      end else if (s_axi.bvalid && s_axi.bready) begin
        s_axi.bvalid <= 1'b0;
      end
    end
  end
endmodule

`default_nettype wire
