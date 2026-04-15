module apb_slave (
	input clk,
	input rst_n,
	input psel,
	input penable,
	input pwrite,
	output wr_en,
	output rd_en,
	output reg pready
);

assign wr_en = penable & psel & pwrite & pready;
assign rd_en = penable & psel & ~pwrite & pready;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n)
		pready <= 1'b0;
	else if (psel && ~penable)
		pready <= 1'b0;
	else
		pready <= 1'b1;
end

endmodule
