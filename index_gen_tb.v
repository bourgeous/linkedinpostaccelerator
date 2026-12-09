`timescale 1ns/1ns
`include "common_defines.v"
`ifdef OPTIMIZED
`timescale 1ns/1ns
`include "common_defines.v"
module index_gen_tb;
    reg clk, nrst, enable;
    reg[`WORD] input_fmap_x, input_fmap_y, input_fmap_base;
    reg[`WORD] ker_x, ker_y, ker_base;
    reg[`WORD] bias_base;
    reg[`WORD] output_fmap_base;
    reg[`WORD] expected;

    wire[`WORD] input_fmap_addr_req;
    wire[`WORD] kernel_addr_req;
    wire[`WORD] output_fmap_addr_req;
    wire[`WORD] bias_addr_req;
    wire ker_done, fmap_done, valid;
    integer errors;


    index_gen DUT(
    .clk_i(clk),
    .nrst_i(nrst),
    .enable_i(enable),
    .input_fmap_x_i(input_fmap_x),
    .input_fmap_y_i(input_fmap_y),
    .input_fmap_base_addr_i(input_fmap_base),
    .kernel_x_i(ker_x),
    .kernel_y_i(ker_y),
    .kernel_base_addr_i(ker_base),
    .bias_base_addr_i(bias_base),
    .output_fmap_base_addr_i(output_fmap_base),

    .input_fmap_addr_o(input_fmap_addr_req),
    .kernel_addr_o(kernel_addr_req),
    .output_fmap_addr_o(output_fmap_addr_req),
    .bias_addr_o(bias_addr_req),
    .ker_done_o(ker_done),
    .fmap_done_o(fmap_done),
    .valid_o(valid)
    );


	initial clk = 1;
	always #5 clk = ~clk;

    initial begin
        errors = 0;
        #5;
        nrst = 0;
        enable = 0;

        input_fmap_x = 3;
        input_fmap_y = 3;
        input_fmap_base = 32'h1000;

        ker_x = 2;
        ker_y = 2;
        ker_base = 32'h2000;

        bias_base = 32'h3000;
        output_fmap_base = 32'h4000;

        #10
        enable = 1;
        nrst = 1;
        #10

        if(kernel_addr_req !== ker_base) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base, input_fmap_addr_req, $time);
        end
        #10 // element 0 is still on the bus (extra pipeline stage)
        if(kernel_addr_req !== ker_base) begin
            errors = errors + 1; $display("KER FAIL (startup repeat): expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base) begin
            errors = errors + 1; $display("FMAP FAIL (startup repeat): expected %0h, got %0h at %0t", input_fmap_base, input_fmap_addr_req, $time);
        end
        if(valid !== 1'b1) begin
            errors = errors + 1; $display("VALID FAIL: expected 1 at %0t", $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 1) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 1, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 3) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 3, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 4, input_fmap_addr_req, $time);
        end
        if(ker_done !== 1'b1) begin errors = errors + 1; $display("KER_DONE FAIL: expected 1 at %0t", $time); end
        if(output_fmap_addr_req !== output_fmap_base) begin
            errors = errors + 1; $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base, output_fmap_addr_req, $time);
        end
        #10;

        if(kernel_addr_req !== ker_base) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 1) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 1, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 2) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 2, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 4, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 5) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 5, input_fmap_addr_req, $time);
        end
        if(ker_done !== 1'b1) begin errors = errors + 1; $display("KER_DONE FAIL: expected 1 at %0t", $time); end
        if(output_fmap_addr_req !== output_fmap_base + 1) begin
            errors = errors + 1; $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base + 1, output_fmap_addr_req, $time);
        end
        #10;

        if(kernel_addr_req !== ker_base) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 3) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 3, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 4, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 6) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 6, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 7) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 7, input_fmap_addr_req, $time);
        end
        if(ker_done !== 1'b1) begin errors = errors + 1; $display("KER_DONE FAIL: expected 1 at %0t", $time); end
        if(output_fmap_addr_req !== output_fmap_base + 2) begin
            errors = errors + 1; $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base + 2, output_fmap_addr_req, $time);
        end
        #10;

        if(kernel_addr_req !== ker_base) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 4, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 5) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 5, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 7) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 7, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            errors = errors + 1; $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 8) begin
            errors = errors + 1; $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 8, input_fmap_addr_req, $time);
        end

        if(ker_done !== 1'b1) begin errors = errors + 1; $display("KER_DONE FAIL: expected 1 at %0t", $time); end
        if(fmap_done !== 1'b1) begin errors = errors + 1; $display("FMAP_DONE FAIL: expected 1 at %0t", $time); end
        if(output_fmap_addr_req !== output_fmap_base + 3) begin
            errors = errors + 1; $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base + 3, output_fmap_addr_req, $time);
        end
        #10;
        if(errors == 0) $display("index_gen_tb: ALL PASS"); else $display("index_gen_tb: %0d ERRORS", errors);
        $finish;
    end
endmodule
`else
module index_gen_tb;
    reg clk, nrst, enable;
    reg[`WORD] input_fmap_x, input_fmap_y, input_fmap_base;
    reg[`WORD] ker_x, ker_y, ker_base;
    reg[`WORD] bias_base;
    reg[`WORD] output_fmap_base;
    reg[`WORD] expected;

    wire[`WORD] input_fmap_addr_req;
    wire[`WORD] kernel_addr_req;
    wire[`WORD] output_fmap_addr_req;
    wire[`WORD] bias_addr_req;
    wire ker_done, fmap_done;


    index_gen DUT(
    .clk_i(clk),
    .nrst_i(nrst),
    .enable_i(enable),
    .input_fmap_x_i(input_fmap_x),
    .input_fmap_y_i(input_fmap_y),
    .input_fmap_base_addr_i(input_fmap_base),
    .kernel_x_i(ker_x),
    .kernel_y_i(ker_y),
    .kernel_base_addr_i(ker_base),
    .bias_base_addr_i(bias_base),
    .output_fmap_base_addr_i(output_fmap_base),

    .input_fmap_addr_o(input_fmap_addr_req),
    .kernel_addr_o(kernel_addr_req),
    .output_fmap_addr_o(output_fmap_addr_req),
    .bias_addr_o(bias_addr_req),
    .ker_done_o(ker_done),
    .fmap_done_o(fmap_done)
    );


	initial clk = 1;
	always #5 clk = ~clk;

    initial begin
        #5;
        nrst = 0;
        enable = 0;

        input_fmap_x = 3;
        input_fmap_y = 3;
        input_fmap_base = 32'h1000;

        ker_x = 2;
        ker_y = 2;
        ker_base = 32'h2000;

        bias_base = 32'h3000;
        output_fmap_base = 32'h4000;

        #10
        enable = 1;
        nrst = 1;
        #10

        if(kernel_addr_req !== ker_base) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 1) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 1, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 3) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 3, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 5, input_fmap_addr_req, $time);
        end
        if(output_fmap_addr_req !== output_fmap_base) begin
            $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base, output_fmap_addr_req, $time);
        end
        #10;

        if(kernel_addr_req !== ker_base) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 1) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 1, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 2) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 2, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 4, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 5) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 5, input_fmap_addr_req, $time);
        end
        if(output_fmap_addr_req !== output_fmap_base + 1) begin
            $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base + 1, output_fmap_addr_req, $time);
        end
        #10;

        if(kernel_addr_req !== ker_base) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 3) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 3, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 4, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 6) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 6, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 7) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 7, input_fmap_addr_req, $time);
        end
        if(output_fmap_addr_req !== output_fmap_base + 2) begin
            $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base + 2, output_fmap_addr_req, $time);
        end
        #10;

        if(kernel_addr_req !== ker_base) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 4) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 4, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 1) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 1, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 5) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 5, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 2) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 2, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 7) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 7, input_fmap_addr_req, $time);
        end
        #10

        if(kernel_addr_req !== ker_base + 3) begin
            $display("KER FAIL: expected %0h, got %0h at %0t", ker_base + 3, kernel_addr_req, $time);
        end
        if(input_fmap_addr_req !== input_fmap_base + 8) begin
            $display("FMAP FAIL: expected %0h, got %0h at %0t", input_fmap_base + 8, input_fmap_addr_req, $time);
        end

        if(output_fmap_addr_req !== output_fmap_base + 3) begin
            $display("O_FMAP FAIL: expected %0h, got %0h at %0t", output_fmap_base + 3, output_fmap_addr_req, $time);
        end
        #10;
    end
endmodule
`endif