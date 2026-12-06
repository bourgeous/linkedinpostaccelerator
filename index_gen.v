`include "common_defines.v"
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

            kernel_addr_o <= kernel_base_addr_i + (curr_kernel_x * kernel_y_i) + curr_kernel_y; // row-major, kernel_y_i = kernel width
            //x y flop because of how matrix multiplication is done.
            input_fmap_addr_o <= input_fmap_base_addr_i + 
                    (curr_input_fmap_x + curr_input_fmap_y * input_fmap_x_i) + //actual base (row stride = fmap width)
                    (curr_kernel_y) + (curr_kernel_x * input_fmap_x_i); //offset from kernel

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