module register (
	input clk,
	input rst_n,

	input wr_en,
	input rd_en,
	input cnt_en,
	input [11:0] paddr,
	input [31:0] pwdata,
	output wire [31:0] prdata,
	output wire pslverr,
	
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
wire pslverr_tcr;
wire div_val_pre0;
wire timer_err1;
wire timer_err2;
wire timer_err3;


assign tcr_sel = (paddr[11:0] == 12'h0) & wr_en;
assign timer_en_pre = (tcr_sel & pstrb[0]) & ~pslverr_tcr ? pwdata[0] : timer_en;
assign div_en_pre = (tcr_sel & ~timer_en & pstrb[0]) & ~pslverr_tcr ? pwdata[1] : div_en;
assign div_val_pre0 = tcr_sel & ~timer_en & pstrb[1] & (pwdata[11:8] < 4'b1001) & ~pslverr_tcr;
assign div_val_pre = div_val_pre0 ? pwdata[11:8] : div_val;

assign timer_err1 =  timer_en & tcr_sel & pstrb[0] & (pwdata[1] != div_en);
assign timer_err2 = (timer_en & tcr_sel & pstrb[1] & (pwdata[11:8] != div_val));
assign timer_err3 =  (pwdata[11:8] > 4'd8) & (tcr_sel & pstrb[1]);
assign pslverr_tcr =  (timer_err1 | timer_err2 | timer_err3); 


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
reg [63:0] cnt_val;
assign tdr0_sel = (paddr[11:0] == 12'h4) & wr_en;
assign tdr0_pre[7:0] = (tdr0_sel & pstrb[0]) ? pwdata[7:0] : cnt_val[7:0];
assign tdr0_pre[15:8] = (tdr0_sel & pstrb[1]) ? pwdata[15:8] : cnt_val[15:8];
assign tdr0_pre[23:16] = (tdr0_sel & pstrb[2]) ? pwdata[23:16] : cnt_val[23:16];
assign tdr0_pre[31:24] = (tdr0_sel & pstrb[3]) ? pwdata[31:24] : cnt_val[31:24];

assign tdr1_sel = (paddr[11:0] == 12'h8) & wr_en;
assign tdr1_pre[7:0] = (tdr1_sel & pstrb[0]) ? pwdata[7:0] : cnt_val[39:32];
assign tdr1_pre[15:8] = (tdr1_sel & pstrb[1]) ? pwdata[15:8] : cnt_val[47:40];
assign tdr1_pre[23:16] = (tdr1_sel & pstrb[2]) ? pwdata[23:16] : cnt_val[55:48];
assign tdr1_pre[31:24] = (tdr1_sel & pstrb[3]) ? pwdata[31:24] : cnt_val[63:56];


reg timer_en_d;
wire timer_en_HtoL = timer_en_d & ~timer_en;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		timer_en_d <= 1'b0;
	else timer_en_d <= timer_en;
end
always @(posedge clk or negedge rst_n) begin
	if (!rst_n) 
		cnt_val <= 64'd0;
	else begin
		if (timer_en_HtoL & !timer_en) begin
			cnt_val <= 64'd0;
		end 
		else if (tdr0_sel | tdr1_sel) begin
			cnt_val <= {tdr1_pre, tdr0_pre};
		end
		else if (timer_en && cnt_en) begin
			cnt_val <= cnt_val + 64'd1;
		end
	end
end

wire [31:0] tcmp0;
reg [31:0] tcmp0_reg;
wire tcmp0_sel;
wire [31:0] tcmp0_pre;

wire [31:0] tcmp1;
reg [31:0] tcmp1_reg;
wire tcmp1_sel;
wire [31:0] tcmp1_pre;

assign tcmp0_sel = (paddr[11:0] == 12'hC) & wr_en;
assign tcmp1_sel = (paddr[11:0] == 12'h10) & wr_en;

assign tcmp0_pre[7:0] = (tcmp0_sel & pstrb[0]) ? pwdata[7:0] : tcmp0[7:0];
assign tcmp0_pre[15:8] = (tcmp0_sel & pstrb[1]) ? pwdata[15:8] : tcmp0[15:8];
assign tcmp0_pre[23:16] = (tcmp0_sel & pstrb[2]) ? pwdata[23:16] : tcmp0[23:16];
assign tcmp0_pre[31:24] = (tcmp0_sel & pstrb[3]) ? pwdata[31:24] : tcmp0[31:24];

assign tcmp1_pre[7:0] = (tcmp1_sel & pstrb[0]) ? pwdata[7:0] : tcmp1[7:0];
assign tcmp1_pre[15:8] = (tcmp1_sel & pstrb[1]) ? pwdata[15:8] : tcmp1[15:8];
assign tcmp1_pre[23:16] = (tcmp1_sel & pstrb[2]) ? pwdata[23:16] : tcmp1[23:16];
assign tcmp1_pre[31:24] = (tcmp1_sel & pstrb[3]) ? pwdata[31:24] : tcmp1[31:24];

assign tcmp0 = tcmp0_reg;
assign tcmp1 = tcmp1_reg;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) 
		tcmp0_reg <= 32'hffff_ffff;
	else if (tcmp0_sel)
		tcmp0_reg <= tcmp0_pre;
end


always @(posedge clk or negedge rst_n) begin
	if (!rst_n) 
		tcmp1_reg <= 32'hffff_ffff;
	else if (tcmp1_sel)
		tcmp1_reg <= tcmp1_pre;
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

assign tisr_sel = (paddr[11:0] == 12'h18) & wr_en;
assign tisr_clr = (tisr_sel & (pstrb[0]) & pwdata[0]);
wire cmp = (cnt_val  == {tcmp1, tcmp0}) ;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		int_st <= 1'b0;
	else if (tisr_clr)
		int_st <= 1'b0;
	else if (cmp) 
		int_st <= 1'b1;
	else
		int_st <= int_st;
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
			12'h0: prdata_pre = {20'b0, div_val, 6'b0, div_en, timer_en}; 
			12'h04: prdata_pre = cnt_val[31:0];
			12'h08: prdata_pre =cnt_val[63:32];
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
