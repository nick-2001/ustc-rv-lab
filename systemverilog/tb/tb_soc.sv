// SPDX-License-Identifier: Apache-2.0
// 骨架自检：复位后取指走 AXI，PC 每次前进 4，中间可以停若干拍。
`default_nettype none
`timescale 1ns/1ps

module tb_soc;
  import rv_pkg::*;

  logic  clk;
  logic  rst_n;
  word_t dbg_pc;

  rv_soc dut (
    .clk    (clk),
    .rst_n  (rst_n),
    .dbg_pc (dbg_pc)
  );

  initial clk = 1'b0;
  always #5 clk = ~clk;

  initial begin
    int    steps;
    word_t prev;

    rst_n = 1'b0;
    repeat (4) @(posedge clk);
    @(negedge clk);
    rst_n = 1'b1;

    @(posedge clk);
    #1;
    prev  = dbg_pc;
    steps = 0;

    repeat (64) begin
      @(posedge clk);
      #1;
      if (dbg_pc != prev) begin
        if (dbg_pc !== prev + 32'd4) begin
          $fatal(1, "PC step is not +4: %h -> %h", prev, dbg_pc);
        end
        prev  = dbg_pc;
        steps = steps + 1;
      end
    end

    if (steps < 4) begin
      $fatal(1, "fetch made only %0d AXI steps, pc=%h", steps, dbg_pc);
    end
    $display("tb_soc: axi fetch scaffold ok, pc=%h steps=%0d", dbg_pc, steps);
    $finish;
  end
endmodule

`default_nettype wire
