// SPDX-License-Identifier: Apache-2.0
// 取指口、数据口到一条 AXI 主端口的仲裁器。
//
// 读、写各一台状态机，两台可以同时在途。读状态机里数据请求优先于取指。
// 当前每个事务只有一拍（len = 0，size = 4B，burst = INCR）。
// TODO: arlen/awlen 非 0 时连续传多拍；Cache 侧的 wlast 循环还没接。
`default_nettype none

module axi_arbiter
  import axi_pkg::*;
(
  input  logic      clk,
  input  logic      rst_n,

  input  logic      i_req,
  input  axi_addr_t i_addr,
  output axi_data_t i_rdata,
  output axi_addr_t i_raddr,
  output logic      i_rvalid,

  input  logic      d_req,
  input  logic      d_we,
  input  axi_strb_t d_be,
  input  axi_addr_t d_addr,
  input  axi_data_t d_wdata,
  output axi_data_t d_rdata,
  output logic      d_done,

  axi_if.master     m_axi
);
  typedef enum logic [1:0] {
    R_IDLE,
    R_AR,
    R_R
  } r_state_e;

  typedef enum logic [1:0] {
    W_IDLE,
    W_AW,
    W_W,
    W_B
  } w_state_e;

  r_state_e r_state, r_state_n;
  w_state_e w_state, w_state_n;

  axi_addr_t ar_addr_q, aw_addr_q;
  axi_id_t   ar_id_q;
  axi_data_t wdata_q;
  axi_strb_t wstrb_q;

  wire d_read   = d_req & ~d_we;
  wire d_write  = d_req &  d_we;
  wire r_fire   = (r_state == R_R) && m_axi.rvalid && m_axi.rlast && m_axi.rready;
  wire w_fire   = (w_state == W_B) && m_axi.bvalid && m_axi.bready;
  wire d_rvalid = r_fire && (ar_id_q == AXI_ID_DATA);

  assign i_rdata  = m_axi.rdata;
  assign i_raddr  = ar_addr_q;
  assign i_rvalid = r_fire && (ar_id_q == AXI_ID_INST);
  assign d_rdata  = m_axi.rdata;
  assign d_done   = d_rvalid || w_fire;

  always_comb begin
    r_state_n = r_state;
    case (r_state)
      R_IDLE: if (d_read || i_req) r_state_n = R_AR;
      R_AR:   if (m_axi.arready)   r_state_n = R_R;
      R_R:    if (r_fire)          r_state_n = R_IDLE;
      default:                     r_state_n = R_IDLE;
    endcase
  end

  always_comb begin
    w_state_n = w_state;
    case (w_state)
      W_IDLE: if (d_write)       w_state_n = W_AW;
      W_AW:   if (m_axi.awready) w_state_n = W_W;
      W_W:    if (m_axi.wready)  w_state_n = W_B;
      W_B:    if (w_fire)        w_state_n = W_IDLE;
      default:                   w_state_n = W_IDLE;
    endcase
  end

  always_comb begin
    m_axi.arid    = ar_id_q;
    m_axi.araddr  = ar_addr_q;
    m_axi.arlen   = 8'd0;
    m_axi.arsize  = AXI_SIZE_WORD;
    m_axi.arburst = AXI_BURST_INCR;
    m_axi.arvalid = (r_state == R_AR);
    m_axi.rready  = (r_state == R_R);

    m_axi.awid    = AXI_ID_DATA;
    m_axi.awaddr  = aw_addr_q;
    m_axi.awlen   = 8'd0;
    m_axi.awsize  = AXI_SIZE_WORD;
    m_axi.awburst = AXI_BURST_INCR;
    m_axi.awvalid = (w_state == W_AW);
    m_axi.wdata   = wdata_q;
    m_axi.wstrb   = wstrb_q;
    m_axi.wlast   = 1'b1;
    m_axi.wvalid  = (w_state == W_W);
    m_axi.bready  = (w_state == W_B);
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      r_state   <= R_IDLE;
      w_state   <= W_IDLE;
      ar_addr_q <= '0;
      aw_addr_q <= '0;
      ar_id_q   <= '0;
      wdata_q   <= '0;
      wstrb_q   <= '0;
    end else begin
      r_state <= r_state_n;
      w_state <= w_state_n;
      if (r_state == R_IDLE && r_state_n == R_AR) begin
        ar_addr_q <= d_read ? d_addr : i_addr;
        ar_id_q   <= d_read ? AXI_ID_DATA : AXI_ID_INST;
      end
      if (w_state == W_IDLE && w_state_n == W_AW) begin
        aw_addr_q <= d_addr;
        wdata_q   <= d_wdata;
        wstrb_q   <= d_be;
      end
    end
  end
endmodule

`default_nettype wire
