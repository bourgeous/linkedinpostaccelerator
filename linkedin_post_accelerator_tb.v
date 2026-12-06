`timescale 1ns/1ns
`include "common_defines.v"
module linkedin_post_accelerator_tb();
    reg clk, nrst, ctrl_reg_valid;
    reg[`WORD] ctrl_reg_data, ctrl_reg_addr;

    reg[`WORD] ker_data, input_fmap_data, bias_data;
    wire[`WORD] ker_addr, input_fmap_addr, output_fmap_addr, bias_addr, output_fmap_data;
    wire output_fmap_valid;

    linkedin_post_accelerator LARP(
        .clk_i(clk),
        .nrst_i(nrst),
        .ctrl_reg_data_i(ctrl_reg_data),
        .ctrl_reg_addr_i(ctrl_reg_addr),
        .ctrl_reg_valid_i(ctrl_reg_valid),
        .kernel_addr_o(ker_addr),
        .kernel_data_i(ker_data),
        .input_fmap_addr_o(input_fmap_addr),
        .input_fmap_data_i(input_fmap_data),
        .bias_addr_o(bias_addr),
        .bias_data_i(bias_data),
        .output_fmap_addr_o(output_fmap_addr),
        .output_fmap_data_o(output_fmap_data),
        .output_fmap_valid_o(output_fmap_valid)
    );


    //1024 32 bit memory
    reg[`WORD] memory [0:1023];
    always @(posedge clk) begin
        if(output_fmap_valid)
            memory[output_fmap_addr[9:0]] <= output_fmap_data;
        
        ker_data <= memory[ker_addr[9:0]];
        input_fmap_data <= memory[input_fmap_addr[9:0]];
        bias_data <= memory[bias_addr[9:0]];
    end

    initial clk = 1;
	always #5 clk = ~clk;

    integer i, j, k;
    initial begin
        #5
        nrst = 0;
        //fmap
        for(i = 0; i < 9; i = i + 1) begin
            memory[i] = 1;
        end
        //ker
        for(j = 100; j < 104; j = j + 1) begin
            memory[j] = 1;
        end
        //bias
        for(k = 200; k < 204; k = k + 1) begin
            memory[k] = k + 1;
        end
        #10 
        nrst = 1;
        ctrl_reg_valid = 1;

        ctrl_reg_addr = `INPUT_FMAP_X_ADDR;
        ctrl_reg_data = 32'd3;
        #10

        ctrl_reg_addr = `INPUT_FMAP_Y_ADDR;
        ctrl_reg_data = 32'd3;
        #10

        ctrl_reg_addr = `INPUT_FMAP_BASE_ADDR;
        ctrl_reg_data = 32'd0;
        #10

        ctrl_reg_addr = `KERNEL_X_ADDR;
        ctrl_reg_data = 32'd2;
        #10

        ctrl_reg_addr = `KERNEL_Y_ADDR;
        ctrl_reg_data = 32'd2;
        #10

        ctrl_reg_addr = `KERNEL_BASE_ADDR;
        ctrl_reg_data = 32'd100;
        #10
        
        ctrl_reg_addr = `BIAS_BASE_ADDR;
        ctrl_reg_data = 32'd200;
        #10

        ctrl_reg_addr = `OUTPUT_FMAP_BASE_ADDR;
        ctrl_reg_data = 32'd300;
        #10
        ctrl_reg_addr = `ENABLE_ADDR;
        ctrl_reg_data = 32'd1;
        #10
        ctrl_reg_valid = 0;
    end

endmodule