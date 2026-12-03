// SPDX-License-Identifier: Apache-2.0
// 级间流水寄存器。flush 优先于 stall：冲刷时写入气泡，暂停时保持，否则采样。
`default_nettype none

module rv_pipe_reg #(
  parameter type T = logic
) (
  input  logic clk,
  input  logic rst_n,
  input  logic stall,
  input  logic flush,
  input  T     din,
  output T     dout
);
  T q;

  assign dout = q;

  always_ff @(posedge clk) begin
    if (!rst_n)
      q <= '0;
    else if (flush)
      q <= '0;
    else if (!stall)
      q <= din;
  end
endmodule

`default_nettype wire
