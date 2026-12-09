`include "common_defines.v"
`define OPTIMIZED
`ifdef OPTIMIZED
module index_gen(
    input wire clk_i,
    input wire nrst_i,
    input wire enable_i,
    input wire[`WORD] input_fmap_x_i,   // fmap width
    input wire[`WORD] input_fmap_y_i,   // fmap height
    input wire[`WORD] input_fmap_base_addr_i,
    input wire[`WORD] kernel_x_i,       // kernel height
    input wire[`WORD] kernel_y_i,       // kernel width
    input wire[`WORD] kernel_base_addr_i,
    input wire[`WORD] bias_base_addr_i,
    input wire[`WORD] output_fmap_base_addr_i,

    output reg[`WORD] input_fmap_addr_o,
    output reg[`WORD] kernel_addr_o,
    output reg[`WORD] output_fmap_addr_o,
    output reg[`WORD] bias_addr_o,
    output reg ker_done_o,   
    output reg fmap_done_o,  
    output reg valid_o       
);
    // keeps track of top left corner of fmap
    reg[`WORD] curr_input_fmap_x, curr_input_fmap_y;
    //keep track of convolution
    reg[`WORD] curr_kernel_x, curr_kernel_y;

    // stage-1 copies of the terms that are not multiplied
    reg[`WORD] kernel_y_d, fmap_x_d;
    reg ker_done_d, fmap_done_d, valid_d;

    wire[`WORD] fmap_rightmost_x = curr_input_fmap_x + kernel_y_i;
    wire[`WORD] fmap_bottom_y = curr_input_fmap_y + kernel_x_i;

    wire[`WORD] next_kernel_x = curr_kernel_x + 1;
    wire[`WORD] next_kernel_y = curr_kernel_y + 1;
    wire[`WORD] next_input_fmap_x = curr_input_fmap_x + 1;
    wire[`WORD] next_input_fmap_y = curr_input_fmap_y + 1;

    wire ker_done = (next_kernel_x == kernel_x_i) & (next_kernel_y == kernel_y_i);
    wire fmap_done = ker_done & (fmap_rightmost_x == input_fmap_x_i) & (fmap_bottom_y == input_fmap_y_i);

    wire [2*`WORD_WIDTH-1:0] ker_mult_full, fmap_mult_1_full, fmap_mult_2_full;
    wire [`WORD] ker_mult    = ker_mult_full[`WORD];
    wire [`WORD] fmap_mult_1 = fmap_mult_1_full[`WORD];
    wire [`WORD] fmap_mult_2 = fmap_mult_2_full[`WORD];

    two_cycle_mult kernel_delay_mult(
        .clk_i(clk_i), .nrst_i(nrst_i),
        .a_i(curr_kernel_x), .b_i(kernel_y_i), .prod_o(ker_mult_full));

    two_cycle_mult fmap_delay_mult_1(
        .clk_i(clk_i), .nrst_i(nrst_i),
        .a_i(curr_input_fmap_y), .b_i(input_fmap_x_i), .prod_o(fmap_mult_1_full));

    two_cycle_mult fmap_delay_mult_2(
        .clk_i(clk_i), .nrst_i(nrst_i),
        .a_i(curr_kernel_x), .b_i(input_fmap_x_i), .prod_o(fmap_mult_2_full));

    always @(posedge clk_i) begin
        if(~nrst_i)begin
            curr_input_fmap_x <= 0;
            curr_input_fmap_y <= 0;
            curr_kernel_x <= 0;
            curr_kernel_y <= 0;
            kernel_y_d <= 0;
            fmap_x_d <= 0;
            ker_done_d <= 0;
            fmap_done_d <= 0;
            valid_d <= 0;
            input_fmap_addr_o <= input_fmap_base_addr_i;
            kernel_addr_o <= kernel_base_addr_i;
            output_fmap_addr_o <= output_fmap_base_addr_i;
            bias_addr_o <= bias_base_addr_i;
            ker_done_o <= 0;
            fmap_done_o <= 0;
            valid_o <= 0;
        end 
        else if(enable_i) begin
            kernel_y_d <= curr_kernel_y;
            fmap_x_d <= curr_input_fmap_x;
            ker_done_d <= ker_done;
            fmap_done_d <= fmap_done;
            valid_d <= 1'b1;

            kernel_addr_o <= kernel_base_addr_i + ker_mult + kernel_y_d;
            input_fmap_addr_o <= input_fmap_base_addr_i + 
                    (fmap_x_d + fmap_mult_1) +   // window top-left
                    (kernel_y_d + fmap_mult_2);  // offset inside the window
            ker_done_o <= ker_done_d;
            fmap_done_o <= fmap_done_d;
            valid_o <= valid_d;

            // output / bias address: hold the window's address while ker_done_o is
            // high (its last-element cycle), then step to the next window.
            if(ker_done_o) begin
                output_fmap_addr_o <= output_fmap_addr_o + 1;
                bias_addr_o <= bias_addr_o + 1;
            end

            curr_kernel_y <= next_kernel_y;
            if(next_kernel_y == kernel_y_i) begin
                curr_kernel_y <= 0;
                curr_kernel_x <= next_kernel_x;
                if(next_kernel_x == kernel_x_i)
                    curr_kernel_x <= 0;
            end

            //handle when kernel is done
            if(ker_done)begin
                curr_input_fmap_x <= next_input_fmap_x;
                if(fmap_rightmost_x == input_fmap_x_i) begin
                    curr_input_fmap_x <= 0;
                    curr_input_fmap_y <= next_input_fmap_y;
                    if(fmap_bottom_y == input_fmap_y_i)
                        curr_input_fmap_y <= 0;
                end
            end
        end
    end
endmodule
`else
module index_gen(
    input wire clk_i,
    input wire nrst_i,
    input wire enable_i,
    input wire[`WORD] input_fmap_x_i,
    input wire[`WORD] input_fmap_y_i,
    input wire[`WORD] input_fmap_base_addr_i,
    input wire[`WORD] kernel_x_i,
    input wire[`WORD] kernel_y_i,
    input wire[`WORD] kernel_base_addr_i,
    input wire[`WORD] bias_base_addr_i,
    input wire[`WORD] output_fmap_base_addr_i,

    output reg[`WORD] input_fmap_addr_o,
    output reg[`WORD] kernel_addr_o,
    output reg[`WORD] output_fmap_addr_o,
    output reg[`WORD] bias_addr_o,
    output reg ker_done_o,
    output reg fmap_done_o

);
    // keeps track of top left corner of fmap
    reg[`WORD] curr_input_fmap_x, curr_input_fmap_y;
    //keep track of convolution
    reg[`WORD] curr_kernel_x, curr_kernel_y;

    reg[`WORD] output_fmap_addr_delay, bias_addr_delay;
    //bottom left of fmap
    wire[`WORD] fmap_rightmost_x = curr_input_fmap_x + kernel_y_i;
    wire[`WORD] fmap_bottom_y = curr_input_fmap_y + kernel_x_i;

    wire[`WORD] next_kernel_x = curr_kernel_x + 1;
    wire[`WORD] next_kernel_y = curr_kernel_y + 1;

    wire[`WORD] next_input_fmap_x = curr_input_fmap_x + 1;
    wire[`WORD] next_input_fmap_y = curr_input_fmap_y + 1;


    wire ker_done = (next_kernel_x == kernel_x_i) & (next_kernel_y == kernel_y_i);
    wire fmap_done = ker_done & (fmap_rightmost_x == input_fmap_x_i) & (fmap_bottom_y == input_fmap_y_i);
    wire [31:0] ker_mult, fmap_mult_1, fmap_mult_2;

    two_cycle_mult kernel_delay_mult(
        .clk_i(clk_i),
        .nrst_i(nrst_i),
        .a_i(curr_kernel_x),
        .b_i(kernel_y_i),
        .prod_o(ker_mult)
    ); 

    two_cycle_mult fmap_delay_mult_1(
        .clk_i(clk_i),
        .nrst_i(nrst_i),
        .a_i(curr_input_fmap_y),
        .b_i(input_fmap_x_i),
        .prod_o(fmap_mult_1)
    ); 

    two_cycle_mult fmap_delay_mult_2(
        .clk_i(clk_i),
        .nrst_i(nrst_i),
        .a_i(curr_kernel_x),
        .b_i(input_fmap_x_i),
        .prod_o(fmap_mult_2)
    ); 


    always @(posedge clk_i) begin
        if(~nrst_i)begin
            curr_input_fmap_x <= 0;
            curr_input_fmap_y <= 0;
            curr_kernel_x <= 0;
            curr_kernel_y <= 0;
            input_fmap_addr_o <= input_fmap_base_addr_i;
            kernel_addr_o <= kernel_base_addr_i;
            output_fmap_addr_o <= output_fmap_base_addr_i;
            output_fmap_addr_delay <= output_fmap_base_addr_i;
            bias_addr_o <= bias_base_addr_i;
            bias_addr_delay <= bias_base_addr_i;
            ker_done_o <= 0;
            fmap_done_o <= 0;
        end 
        else if(enable_i) begin
            output_fmap_addr_o <= output_fmap_addr_delay;
            bias_addr_o <= bias_addr_delay;
            ker_done_o <= ker_done;
            fmap_done_o <= fmap_done;
            //get next kernel weight, should increment along y axis
            //unless at edge of kernel, then increment x. Then, if at edge of x reset both to 0

            curr_kernel_y <= next_kernel_y;
            if(next_kernel_y == kernel_y_i) begin
                curr_kernel_y <= 0;
                curr_kernel_x <= next_kernel_x;
                if(next_kernel_x == kernel_x_i) begin
                    curr_kernel_x <= 0;
                    output_fmap_addr_delay <= output_fmap_addr_o + 1;
                    bias_addr_delay <= bias_addr_o + 1;
                end
            end

            kernel_addr_o <= kernel_base_addr_i + (ker_mult) + curr_kernel_y; // row-major, kernel_y_i = kernel width
            
            //x y flop because of how matrix multiplication is done.
            input_fmap_addr_o <= input_fmap_base_addr_i + 
                    (curr_input_fmap_x + fmap_mult_1) + //actual base (row stride = fmap width)
                    (curr_kernel_y) + (fmap_mult_2); //offset from kernel

            if(ker_done)begin
                //get new input fmap, should increment along x axis
                //unless at edge of kernel, then increment y.
                curr_input_fmap_x <= next_input_fmap_x;
                if(fmap_rightmost_x == input_fmap_x_i) begin
                    curr_input_fmap_x <= 0;
                    curr_input_fmap_y <= next_input_fmap_y;
                    if(fmap_bottom_y == input_fmap_y_i) begin
                        curr_input_fmap_y <= 0;
                    end
                end
            end
        end
    end
endmodule
`endif
