module counter (
	input clk,
	input rst_n,
	input timer_en,
	input cnt_en,
	input [31:0] tdr0,
	input [31:0] tdr1,
	output reg [63:0] cnt_val
);
reg timer_en_d;
wire timer_en_LtoH;
//always @(posedge clk or rst_n) begin
//	if (!rst_n) 
//		timer_en_d <= 1'b0;
//	else timer_en_d <= timer_en;
//end
assign timer_en_LtoH = ~timer_en_d & timer_en;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		cnt_val <= 64'd0;
		timer_en_d <= 1'b0;	
	end else begin
	timer_en_d <= timer_en;
		if (timer_en_LtoH) begin
			 cnt_val[31:0] <= tdr0;
		 	 cnt_val[63:32] <= tdr1;
		 end
		else if (cnt_en & timer_en)
			cnt_val <= cnt_val + 1'b1;
	end
end
endmodule
/*
*/
