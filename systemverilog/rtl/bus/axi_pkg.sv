// SPDX-License-Identifier: Apache-2.0
// 实验用 AXI4 子集：32 位地址、32 位数据。
// 不包含 cache、lock、prot、qos。突发只保留信号位，骨架事务是单拍 INCR。
`default_nettype none

package axi_pkg;
  localparam int AXI_ADDR_W = 32;
  localparam int AXI_DATA_W = 32;
  localparam int AXI_ID_W   = 4;
  localparam int AXI_STRB_W = AXI_DATA_W / 8;

  typedef logic [AXI_ADDR_W-1:0] axi_addr_t;
  typedef logic [AXI_DATA_W-1:0] axi_data_t;
  typedef logic [AXI_ID_W-1:0]   axi_id_t;
  typedef logic [AXI_STRB_W-1:0] axi_strb_t;

  localparam axi_id_t AXI_ID_INST = 4'd0;
  localparam axi_id_t AXI_ID_DATA = 4'd1;

  localparam logic [1:0]
    AXI_BURST_FIXED = 2'b00,
    AXI_BURST_INCR  = 2'b01,
    AXI_BURST_WRAP  = 2'b10;

  localparam logic [1:0]
    AXI_RESP_OKAY   = 2'b00,
    AXI_RESP_EXOKAY = 2'b01,
    AXI_RESP_SLVERR = 2'b10,
    AXI_RESP_DECERR = 2'b11;

  // size 是单拍字节数的对数。3'd2 表示 4 字节。
  localparam logic [2:0] AXI_SIZE_WORD = 3'd2;
endpackage

`default_nettype wire
