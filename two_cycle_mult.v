module two_cycle_mult #(parameter WIDTH = 32)
(
    input  wire clk_i,
    input  wire nrst_i,
    input  wire[WIDTH-1:0] a_i,
    input  wire[WIDTH-1:0] b_i,
    output reg[2*WIDTH-1:0] prod_o
);
    always@(posedge clk_i) begin
        if(!nrst_i)
            prod_o <= 0;
        else
            prod_o <= a_i * b_i;
    end
endmodule