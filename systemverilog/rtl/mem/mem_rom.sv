// SPDX-License-Identifier: Apache-2.0
// 指令存储器，组合读。字节寻址，按字对齐取指。
// INIT_FILE 为每行一条指令的十六进制文本，低地址在前；留空则填 NOP。
`default_nettype none

module mem_rom
  import rv_pkg::*;
#(
  parameter int    DEPTH     = 1024,
  parameter string INIT_FILE = ""
) (
  input  word_t addr,
  output word_t rdata
);
  localparam int IDX_W = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
  word_t mem [0:DEPTH-1];
  logic [IDX_W-1:0] widx;

  assign widx  = addr[2 +: IDX_W];
  assign rdata = mem[widx];

  initial begin
    for (int i = 0; i < DEPTH; i++)
      mem[i] = RV_NOP;
    if (INIT_FILE != "")
      $readmemh(INIT_FILE, mem);
  end
endmodule

`default_nettype wire
