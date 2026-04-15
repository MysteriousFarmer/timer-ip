module timer_top (
	input sys_clk,
	input sys_rst_n,
	input tim_psel,
	input tim_pwrite,
	input tim_penable,
	input [11:0] tim_paddr,
	input [31:0] tim_pwdata,
	input [3:0] tim_pstrb,
	output [31:0] tim_prdata,
	output tim_pready,
	output tim_pslverr,
	output tim_int,
	input dbg_mode
);
wire wr_en , rd_en;
wire timer_en, div_en;
wire [3:0] div_val;
wire halt_req, halt_ack;
wire cnt_en;
wire [31:0] tdr0;
wire [31:0] tdr1;
wire [63:0] cnt_val;

apb_slave u_apb_slave ( 
	.clk (sys_clk),
	.rst_n (sys_rst_n),
	.psel (tim_psel),
	.wr_en(wr_en),
	.pwrite(tim_pwrite),
	.rd_en(rd_en),
	.penable (tim_penable),
	.pready(tim_pready)
);

register u_register ( 
	.clk(sys_clk),
	.rst_n(sys_rst_n),
	.wr_en(wr_en),
	.rd_en(rd_en),
	.paddr(tim_paddr),
	.pwdata(tim_pwdata),
	.prdata(tim_prdata),
	.pslverr(tim_pslverr),
	.cnt_val(cnt_val),
	.tdr0(tdr0),
	.tdr1(tdr1),
	.pstrb(tim_pstrb),
	.timer_en(timer_en),
	.div_en(div_en),
	.div_val(div_val),
	.halt_req(halt_req),
	.halt_ack(halt_ack),
	.tim_int(tim_int)
);

counter_control u_cntr_ctrl (
	.clk(sys_clk),
	.rst_n(sys_rst_n),
	.timer_en(timer_en),
	.div_en(div_en),
	.div_val(div_val),
	.halt_req(halt_req),
	.dbg_mode(dbg_mode),
	.halt_ack(halt_ack),
	.cnt_en(cnt_en)
);

counter u_cnt (
	.clk(sys_clk),
	.rst_n(sys_rst_n),
	.timer_en(timer_en),
	.cnt_en(cnt_en),
	.tdr0(tdr0),
	.tdr1(tdr1),
	.cnt_val(cnt_val)
);

endmodule
