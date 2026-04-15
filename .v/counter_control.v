module counter_control (
	input clk, rst_n,
	input timer_en,
	input div_en,
	input [3:0] div_val,
	input halt_req,
	input dbg_mode,
	output halt_ack,
	output cnt_en
);

wire [7:0] limit_val;
wire [7:0] int_cnt_pre;
reg [7:0] int_cnt;
wire cnt_en_pre;
wire int_cnt_sel;

assign limit_val = (div_en) ? 8'b1 << div_val : 8'b1;
assign int_cnt_sel = ~timer_en | ~div_en | (int_cnt == limit_val); 
assign halt_ack = halt_req & dbg_mode;
assign int_cnt_pre = int_cnt_sel ? 8'h1 : halt_ack? int_cnt : int_cnt + 1'b1;

assign cnt_en_pre = timer_en & ~div_en |
		    div_en & (div_val == 4'b0) & timer_en |
		    div_en & (div_val != 4'b0) & timer_en & (int_cnt == limit_val);
assign cnt_en = cnt_en_pre & !halt_ack;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		int_cnt <= 8'b1;
	else if (halt_ack)
		int_cnt <= int_cnt;
	else
		int_cnt <= int_cnt_pre;
end
endmodule
