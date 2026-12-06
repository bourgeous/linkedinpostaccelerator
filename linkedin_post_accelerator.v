`include "common_defines.v"
module linkedin_post_accelerator(
    input wire clk_i,
    input wire nrst_i,

    input wire[`WORD] ctrl_reg_data_i,
    input wire[`WORD] ctrl_reg_addr_i,
    input wire ctrl_reg_valid_i,

    output wire[`WORD] kernel_addr_o,
    input  wire[`WORD] kernel_data_i,

    output wire[`WORD] input_fmap_addr_o,
    input  wire[`WORD] input_fmap_data_i,

    output wire[`WORD] bias_addr_o,
    input  wire[`WORD] bias_data_i,

    output reg[`WORD] output_fmap_addr_o,
    output reg[`WORD] output_fmap_data_o,
    output reg output_fmap_valid_o
);

    reg[`WORD] enable_reg, input_fmap_x, input_fmap_y, input_fmap_base_addr, kernel_x, kernel_y, kernel_base_addr, bias_base_addr, output_fmap_base_addr;
    reg[`WORD] input_fmap_data, kernel_data, bias_data;
    reg[`WORD] bias_data_delay;

    reg[`WORD] output_fmap_addr_delay [0:2];
    reg[2:0] output_fmap_valid_delay;
    wire en = |enable_reg;

    wire ker_done, fmap_done;
    wire[`WORD] output_fmap_addr_req;
    index_gen idx_generator (
        .clk_i(clk_i),
        .nrst_i(nrst_i & en),
        .enable_i(en),
        .input_fmap_x_i(input_fmap_x),
        .input_fmap_y_i(input_fmap_y),
        .input_fmap_base_addr_i(input_fmap_base_addr),
        .kernel_x_i(kernel_x),
        .kernel_y_i(kernel_y),
        .kernel_base_addr_i(kernel_base_addr),
        .bias_base_addr_i(bias_base_addr),
        .output_fmap_base_addr_i(output_fmap_base_addr),

        .input_fmap_addr_o(input_fmap_addr_o),
        .kernel_addr_o(kernel_addr_o),
        .output_fmap_addr_o(output_fmap_addr_req),
        .bias_addr_o(bias_addr_o),
        .ker_done_o(ker_done),
        .fmap_done_o(fmap_done)
    );

    wire signed[63:0] mac_out;
    mac32 epic_mac (
        .acc(mac_out),
        .CLK(clk_i),
        .RST(nrst_i),
        .EN(en),
        .clear_acc(ker_done),
        .a(input_fmap_data),
        .b(kernel_data)
    );

    
    //DFFs on inputs/outputs
    always @(posedge clk_i) begin
        if(~nrst_i) begin
            input_fmap_data <= 0;
            kernel_data <= 0;
            bias_data <= 0;
            bias_data_delay <= 0;
            output_fmap_data_o <= 0;
            output_fmap_addr_delay[0] <= 0;
            output_fmap_addr_delay[1] <= 0;
            output_fmap_addr_delay[2] <= 0;
            output_fmap_valid_delay <= 0;
            output_fmap_valid_o <= 0;
        end
        else if (en) begin
            input_fmap_data <= input_fmap_data_i;
            kernel_data <= kernel_data_i;
            bias_data_delay <= bias_data_i;
            bias_data <= bias_data_delay;
            output_fmap_data_o <= bias_data + mac_out;

            output_fmap_addr_delay[0] <= output_fmap_addr_req;
            output_fmap_addr_delay[1] <= output_fmap_addr_delay[0];
            output_fmap_addr_delay[2] <= output_fmap_addr_delay[1];
            output_fmap_addr_o <= output_fmap_addr_delay[2];

            output_fmap_valid_delay[0] <= fmap_done;
            output_fmap_valid_delay[1] <= output_fmap_valid_delay[0];
            output_fmap_valid_delay[2] <= output_fmap_valid_delay[1];
            output_fmap_valid_o <= output_fmap_valid_delay[2];
        end
    end
    //control regs
    always @(posedge clk_i) begin
        if(~nrst_i) begin
            enable_reg <= 0;
            input_fmap_x <= 0;
            input_fmap_y <= 0;
            input_fmap_base_addr <= 0;
            kernel_x <= 0;
            kernel_y <= 0;
            kernel_base_addr <= 0;
            bias_base_addr <= 0;
            output_fmap_base_addr <= 0;
        end 
        else begin
            if(ctrl_reg_valid_i) begin
                case (ctrl_reg_addr_i)
                    `ENABLE_ADDR :          enable_reg <= ctrl_reg_data_i; 
                    `INPUT_FMAP_X_ADDR :    input_fmap_x <= ctrl_reg_data_i; 
                    `INPUT_FMAP_Y_ADDR :    input_fmap_y <= ctrl_reg_data_i; 
                    `INPUT_FMAP_BASE_ADDR : input_fmap_base_addr <= ctrl_reg_data_i; 
                    `KERNEL_X_ADDR :        kernel_x <= ctrl_reg_data_i; 
                    `KERNEL_Y_ADDR :        kernel_y <= ctrl_reg_data_i; 
                    `KERNEL_BASE_ADDR :     kernel_base_addr <= ctrl_reg_data_i; 
                    `BIAS_BASE_ADDR :       bias_base_addr <= ctrl_reg_data_i; 
                    `OUTPUT_FMAP_BASE_ADDR: output_fmap_base_addr <= ctrl_reg_data_i; 
                    default: ;//do nothing :)
                endcase
            end
        end
    end
endmodule