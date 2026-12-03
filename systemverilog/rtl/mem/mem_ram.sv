// SPDX-License-Identifier: Apache-2.0
// 数据存储器仿真模型。小端，字节写使能，组合读、时钟沿写。
// 不按 FPGA Block RAM 模板书写，综合前再换成器件模板。
`default_nettype none

module mem_ram
  import rv_pkg::*;
#(
  parameter int DEPTH = 1024
) (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       we,
  input  logic [3:0] be,
  input  word_t      addr,
  input  word_t      wdata,
  output word_t      rdata
);
  localparam int IDX_W = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
  logic [7:0] bytes [0:DEPTH*4-1];
  logic [IDX_W-1:0] widx;
  logic [$clog2(DEPTH*4)-1:0] base;

  assign widx = addr[2 +: IDX_W];
  assign base = {widx, 2'b00};

  assign rdata = {
    bytes[base + 3],
    bytes[base + 2],
    bytes[base + 1],
    bytes[base + 0]
  };

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      for (int i = 0; i < DEPTH * 4; i++)
        bytes[i] <= '0;
    end else if (we) begin
      if (be[0]) bytes[base + 0] <= wdata[7:0];
      if (be[1]) bytes[base + 1] <= wdata[15:8];
      if (be[2]) bytes[base + 2] <= wdata[23:16];
      if (be[3]) bytes[base + 3] <= wdata[31:24];
    end
  end
endmodule

`default_nettype wire
