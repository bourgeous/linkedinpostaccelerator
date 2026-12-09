`include "common_defines.v"
`ifdef OPTIMIZED
module mac32(acc, CLK, RST, EN, clear_acc, a, b);
	input CLK, RST, EN, clear_acc;
	input signed[31:0] a, b;
	output reg signed[63:0] acc;

	reg signed[63:0] ab_r;
	reg en_r, clr_r;

	always @(posedge CLK or negedge RST) begin
		if(!RST) begin
			ab_r  <= 64'd0;
			en_r  <= 1'b0;
			clr_r <= 1'b0;
		end
		else begin
			ab_r  <= a * b;
			en_r  <= EN;
			clr_r <= clear_acc;
		end
	end

	always @(posedge CLK or negedge RST) begin
		if(!RST)
			acc <= 64'd0;
		else if(clr_r)
			acc <= en_r ? ab_r : 64'd0;
		else if(en_r)
			acc <= acc + ab_r;
	end
endmodule
`else
module mac32(acc, CLK, RST, EN, clear_acc, a, b);
	input CLK, RST, EN, clear_acc;
	input signed[31:0] a, b;
	output reg signed[63:0] acc;

	wire signed[63:0] ab;
	assign ab = a * b;

	always @(posedge CLK or negedge RST) begin
		if(!RST)
			acc <= 64'd0;
		else if(clear_acc) begin
			acc <= 64'd0;
			if(EN)
				acc <= ab;
		end
		else if(EN)
			acc <= acc + ab;
	end
endmodule
`endif
