// SPDX-License-Identifier: Apache-2.0
// 执行级：操作数前递、ALU、跳转目标。
// TODO: redirect / redirect_pc。分支条件、jal、jalr 解析前保持不跳转。
`default_nettype none

module ex_stage
  import rv_pkg::*;
(
  input  id_ex_t   id_ex,
  input  fwd_sel_e fwd_a_sel,
  input  fwd_sel_e fwd_b_sel,
  input  word_t    mem_fwd_data,
  input  word_t    wb_fwd_data,
  output ex_mem_t  ex_mem_d,
  output logic     redirect,
  output word_t    redirect_pc
);
  word_t alu_a, alu_b, rs2_fwd, alu_y;

  always_comb begin
    case (fwd_a_sel)
      FWD_MEM: alu_a = mem_fwd_data;
      FWD_WB:  alu_a = wb_fwd_data;
      default: alu_a = id_ex.rs1_data;
    endcase
    case (fwd_b_sel)
      FWD_MEM: rs2_fwd = mem_fwd_data;
      FWD_WB:  rs2_fwd = wb_fwd_data;
      default: rs2_fwd = id_ex.rs2_data;
    endcase
  end

  assign alu_b = id_ex.alu_src_imm ? id_ex.imm : rs2_fwd;

  alu u_alu (
    .a  (alu_a),
    .b  (alu_b),
    .op (id_ex.alu_op),
    .y  (alu_y)
  );

  // branch/jal: pc + imm    jalr: (rs1 + imm) 且最低位清零
  // TODO: redirect = id_ex.valid && (branch_taken || id_ex.jal || id_ex.jalr);
  word_t seq_target, jalr_target;
  assign seq_target  = id_ex.pc + id_ex.imm;
  assign jalr_target = (alu_a + id_ex.imm) & ~word_t'(32'd1);
  assign redirect    = 1'b0;
  assign redirect_pc = id_ex.jalr ? jalr_target : seq_target;

  always_comb begin
    ex_mem_d           = '0;
    ex_mem_d.valid     = id_ex.valid;
    ex_mem_d.pc        = id_ex.pc;
    ex_mem_d.alu_result = alu_y;
    ex_mem_d.rs2_data  = rs2_fwd;
    ex_mem_d.rd        = id_ex.rd;
    ex_mem_d.funct3    = id_ex.funct3;
    ex_mem_d.wb_sel    = id_ex.wb_sel;
    if (id_ex.valid) begin
      ex_mem_d.mem_read  = id_ex.mem_read;
      ex_mem_d.mem_write = id_ex.mem_write;
      ex_mem_d.reg_write = id_ex.reg_write;
    end
  end
endmodule

`default_nettype wire
