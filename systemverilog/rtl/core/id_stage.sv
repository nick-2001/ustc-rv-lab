// SPDX-License-Identifier: Apache-2.0
// 译码与读寄存器。气泡（valid=0）不向后传递有副作用的控制信号。
`default_nettype none

module id_stage
  import rv_pkg::*;
(
  input  logic      clk,
  input  logic      rst_n,
  input  if_id_t    if_id,
  input  logic      wb_we,
  input  reg_addr_t wb_rd,
  input  word_t     wb_wd,
  output id_ex_t    id_ex_d
);
  ctrl_t     ctrl;
  reg_addr_t rs1, rs2, rd;
  word_t     rs1_data, rs2_data, imm;

  decoder u_decoder (
    .instr(if_id.instr),
    .ctrl (ctrl),
    .rs1  (rs1),
    .rs2  (rs2),
    .rd   (rd)
  );

  imm_gen u_imm_gen (
    .instr(if_id.instr),
    .sel  (ctrl.imm_sel),
    .imm  (imm)
  );

  regfile u_regfile (
    .clk    (clk),
    .rst_n  (rst_n),
    .raddr1 (rs1),
    .raddr2 (rs2),
    .rdata1 (rs1_data),
    .rdata2 (rs2_data),
    .we     (wb_we),
    .waddr  (wb_rd),
    .wdata  (wb_wd)
  );

  always_comb begin
    id_ex_d         = '0;
    id_ex_d.valid   = if_id.valid;
    id_ex_d.pc      = if_id.pc;
    id_ex_d.imm     = imm;
    id_ex_d.rs1     = rs1;
    id_ex_d.rs2     = rs2;
    id_ex_d.rd      = rd;
    id_ex_d.rs1_data = rs1_data;
    id_ex_d.rs2_data = rs2_data;
    id_ex_d.funct3  = ctrl.funct3;
    id_ex_d.funct7  = ctrl.funct7;
    if (if_id.valid) begin
      id_ex_d.alu_op      = ctrl.alu_op;
      id_ex_d.alu_src_imm = ctrl.alu_src_imm;
      id_ex_d.mem_read    = ctrl.mem_read;
      id_ex_d.mem_write   = ctrl.mem_write;
      id_ex_d.reg_write   = ctrl.reg_write;
      id_ex_d.wb_sel      = ctrl.wb_sel;
      id_ex_d.branch      = ctrl.branch;
      id_ex_d.jal         = ctrl.jal;
      id_ex_d.jalr        = ctrl.jalr;
    end
  end
endmodule

`default_nettype wire
