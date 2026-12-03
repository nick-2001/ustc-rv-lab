// SPDX-License-Identifier: Apache-2.0
// 32 项整数寄存器。x0 恒为 0。
// 写在时钟沿提交，同周期的读若命中写地址则旁路写数据（WB 与 ID 同拍）。
`default_nettype none

module regfile
  import rv_pkg::*;
(
  input  logic      clk,
  input  logic      rst_n,
  input  reg_addr_t raddr1,
  input  reg_addr_t raddr2,
  output word_t     rdata1,
  output word_t     rdata2,
  input  logic      we,
  input  reg_addr_t waddr,
  input  word_t     wdata
);
  word_t regs [0:31];

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      regs <= '{default: '0};
    end else if (we && (waddr != '0)) begin
      regs[waddr] <= wdata;
    end
  end

  always_comb begin
    if (raddr1 == '0)
      rdata1 = '0;
    else if (we && (waddr == raddr1))
      rdata1 = wdata;
    else
      rdata1 = regs[raddr1];

    if (raddr2 == '0)
      rdata2 = '0;
    else if (we && (waddr == raddr2))
      rdata2 = wdata;
    else
      rdata2 = regs[raddr2];
  end
endmodule

`default_nettype wire
