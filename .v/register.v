module register (
	input clk,
	input rst_n,

	input wr_en,
	input rd_en,
	input [11:0] paddr,
	input [31:0] pwdata,
	output wire [31:0] prdata,
	output wire pslverr,
	
	input [63:0] cnt_val,
	output reg [31:0] tdr0,
	output reg [31:0] tdr1,

	input [3:0] pstrb,
	output reg timer_en,
	output reg div_en,
	output reg [3:0] div_val,
	output reg halt_req,
	input halt_ack,

	output  tim_int
);

wire timer_en_pre;
wire tcr_sel;
wire div_en_pre;
wire [3:0] div_val_pre;
reg [31:0] prdata_pre;
wire [31:0] tcr;
wire pslverr_tcr;
wire div_val_pre0;
wire timer_err1;
wire timer_err2;
wire timer_err3;


assign tcr_sel = (paddr[11:0] == 12'h0) && wr_en;
assign timer_en_pre = (tcr_sel & pstrb[0]) ? pwdata[0] : timer_en;
assign div_en_pre = (tcr_sel & ~timer_en & pstrb[0]) ? pwdata[1] : div_en;
assign div_val_pre0 = tcr_sel & ~timer_en & pstrb[1] & (pwdata[11:8] < 4'b1001);
assign div_val_pre = div_val_pre0 ? pwdata[11:8] : div_val;

assign timer_err1 =  timer_en & (pwdata[1] != div_en) & (tcr_sel & pstrb[0]);
assign timer_err2 = (timer_en & ~(pwdata[11:8] < 4'b1001)) & (tcr_sel & pstrb[1]);
assign timer_err3 = (~timer_en & (pwdata[11:8] != div_val)) & (tcr_sel & pstrb[1]);
assign pslverr_tcr = timer_err1 | timer_err2 | timer_err3; 

assign tcr = {20'b0, div_val, 6'b0, div_en, timer_en}; 

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		timer_en <= 1'b0;
		div_en <= 1'b0;
		div_val <= 4'b0001;
	end else  begin
		timer_en <= timer_en_pre;
		div_en <= div_en_pre;
		div_val <= div_val_pre;
	end
end



wire tdr0_sel;
wire [31:0] tdr0_pre;

wire tdr1_sel;
wire [31:0] tdr1_pre;
reg timer_en_d;
wire timer_en_HtoL;

assign tdr0_sel = (paddr[11:0] == 12'h4) & wr_en;
assign tdr0_pre[7:0] = (tdr0_sel & pstrb[0]) ? pwdata[7:0] : tdr0[7:0];
assign tdr0_pre[15:8] = (tdr0_sel & pstrb[1]) ? pwdata[15:8] : tdr0[15:8];
assign tdr0_pre[23:16] = (tdr0_sel & pstrb[2]) ? pwdata[23:16] : tdr0[23:16];
assign tdr0_pre[31:24] = (tdr0_sel & pstrb[3]) ? pwdata[31:24] : tdr0[31:24];

assign tdr1_sel = (paddr[11:0] == 12'h8) & wr_en;
assign tdr1_pre = (tdr1_sel & pstrb[0]) ? pwdata : tdr1;

assign timer_en_HtoL = timer_en_d & ~timer_en;
wire timer_en_LtoH;
assign timer_en_LtoH = ~timer_en & timer_en;
always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		timer_en_d <= 1'b0;
	else
		timer_en_d <= timer_en;
end

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		tdr0 <= 32'h0;
	else if (timer_en_HtoL)
		tdr0 <= 32'h0;
	else if (tdr0_sel )
		tdr0 <= tdr0_pre ;
	else if (timer_en & ~timer_en_LtoH)
		tdr0 <= cnt_val[31:0] ;
end

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		tdr1 <= 32'h0;
	else if (timer_en_HtoL)
		tdr1 <= 32'h0;
	else if (tdr1_sel  )
		tdr1 <= tdr1_pre ;
	else if (timer_en & ~timer_en_LtoH)
		tdr1 <= cnt_val[63:32];
end

reg [31:0] tcmp0;
wire tcmp0_sel;
wire [31:0] tcmp0_pre;

assign tcmp0_sel = (paddr[11:0] == 12'hC) & wr_en;
assign tcmp0_pre = (tcmp0_sel & pstrb[0]) ? pwdata : tcmp0;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) 
		tcmp0 <= 32'hffff_ffff;
	else if (tcmp0_sel)
		tcmp0 <= tcmp0_pre;
	else if (timer_en)
		tcmp0 <= cnt_val[63:32];
end

reg [31:0] tcmp1;
wire tcmp1_sel;
wire [31:0] tcmp1_pre;

assign tcmp1_sel = (paddr[11:0] == 12'h10) & wr_en;
assign tcmp1_pre = (tcmp1_sel & pstrb[0]) ? pwdata : tcmp1;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) 
		tcmp1 <= 32'hffff_ffff;
	else if (tcmp1_sel)
		tcmp1 <= tcmp1_pre;
	else if (timer_en)
		tcmp1 <= cnt_val[63:32];
end

reg int_en;
wire tier_sel;
wire int_en_pre;

assign tier_sel = (paddr[11:0] == 12'h14) & wr_en;
assign int_en_pre = (tier_sel & pstrb[0]) ? pwdata[0] : int_en;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) 
		int_en <= 1'b0;
	else
		int_en <= int_en_pre;
end

reg int_st;
wire tisr_sel;
wire tisr_clr;

assign tisr_sel = (paddr[11:0] == 12'h18) & wr_en & pstrb[0];
assign tisr_clr = (tisr_sel & pwdata[0]);

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		int_st <= 1'b0;
	else if (tisr_clr)
		int_st <= 1'b0;
	else if (cnt_val[63:0] == {tcmp1, tcmp0})
		int_st <= 1'b1;
end


wire thcsr_sel;

assign thcsr_sel = ((paddr[11:0] == 12'h1C) & wr_en & pstrb[0]);

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		halt_req <= 1'b0;
	else if (thcsr_sel) 
		halt_req <= pwdata[0];
end

always @(*) begin
	prdata_pre = 32'h0;
	if (rd_en) begin
		case (paddr)
			12'h0: prdata_pre = tcr;
			12'h04: prdata_pre = tdr0;
			12'h08: prdata_pre = tdr1;
			12'hC: prdata_pre = tcmp0;
			12'h10: prdata_pre = tcmp1;
			12'h14: prdata_pre = {31'b0, int_en};
			12'h18: prdata_pre = {31'b0, int_st};
			12'h1C: prdata_pre = {30'b0, halt_ack, halt_req};
			default: prdata_pre = 32'h0;
		endcase
	end
end

assign prdata = prdata_pre;
assign tim_int = int_en & int_st;
assign pslverr = pslverr_tcr ;
endmodule  
