`timescale 1ns/1ns
`include "common_defines.v"
`ifdef OPTIMIZED
`timescale 1ns/1ns
// Self-checking. Conventions (as implemented in index_gen):
//   fmap_x = width, fmap_y = height, kernel_y = kernel width, kernel_x = kernel height
module linkedin_post_accelerator_tb();  // top-level name is used by -P overrides
    reg clk, nrst, ctrl_reg_valid;
    reg[`WORD] ctrl_reg_data, ctrl_reg_addr;

    reg[`WORD] ker_data, input_fmap_data, bias_data;
    wire[`WORD] ker_addr, input_fmap_addr, output_fmap_addr, bias_addr, output_fmap_data;
    wire output_fmap_valid;

    linkedin_post_accelerator LARP(
        .clk_i(clk), .nrst_i(nrst),
        .ctrl_reg_data_i(ctrl_reg_data), .ctrl_reg_addr_i(ctrl_reg_addr), .ctrl_reg_valid_i(ctrl_reg_valid),
        .kernel_addr_o(ker_addr), .kernel_data_i(ker_data),
        .input_fmap_addr_o(input_fmap_addr), .input_fmap_data_i(input_fmap_data),
        .bias_addr_o(bias_addr), .bias_data_i(bias_data),
        .output_fmap_addr_o(output_fmap_addr), .output_fmap_data_o(output_fmap_data),
        .output_fmap_valid_o(output_fmap_valid)
    );

    // external memory: 1-cycle read latency
    reg[`WORD] memory [0:1023];
    always @(posedge clk) begin
        if(output_fmap_valid)
            memory[output_fmap_addr[9:0]] <= output_fmap_data;
        ker_data        <= memory[ker_addr[9:0]];
        input_fmap_data <= memory[input_fmap_addr[9:0]];
        bias_data       <= memory[bias_addr[9:0]];
    end

    initial clk = 1;
    always #5 clk = ~clk;

    parameter W = 5, H = 4, KW = 3, KH = 2;            // 5x4 fmap, 3x2 kernel (non-square on purpose)
    localparam OW = W-KW+1, OH = H-KH+1, NOUT = OW*OH; // 3x3 = 9 outputs
    localparam FB = 0, KB = 100, BB = 200, OB = 300;

    integer i, oy, ox, m, n, errors, writes;
    reg signed [31:0] expected [0:NOUT-1];
    reg signed [63:0] sum;

    task wr(input [31:0] a, input [31:0] d);
    begin ctrl_reg_addr = a; ctrl_reg_data = d; @(negedge clk); end
    endtask

    // count writes into the output region
    initial writes = 0;
    always @(posedge clk) if(output_fmap_valid && output_fmap_addr >= OB && output_fmap_addr < OB+NOUT) writes = writes + 1;

    initial begin
        errors = 0;
        ctrl_reg_valid = 0; nrst = 0;
        for(i = 0; i < 1024; i = i + 1) memory[i] = 32'hDEAD_BEEF;
        for(i = 0; i < W*H;  i = i + 1) memory[FB+i] = ((i*7+3) % 11) - 5;   // distinct, some negative
        for(i = 0; i < KW*KH; i = i + 1) memory[KB+i] = ((i*3+1) % 7) - 3;   // distinct, some negative
        for(i = 0; i < NOUT; i = i + 1) memory[BB+i] = i*10 + 5;

        // golden model: O[oy][ox] = bias + sum I[oy+m][ox+n] * K[m][n]
        for(oy = 0; oy < OH; oy = oy + 1)
          for(ox = 0; ox < OW; ox = ox + 1) begin
            sum = $signed(memory[BB + oy*OW + ox]);
            for(m = 0; m < KH; m = m + 1)
              for(n = 0; n < KW; n = n + 1)
                sum = sum + $signed(memory[FB + (oy+m)*W + ox+n]) * $signed(memory[KB + m*KW + n]);
            expected[oy*OW+ox] = sum[31:0];
          end

        repeat(2) @(negedge clk);
        nrst = 1;
        @(negedge clk);
        ctrl_reg_valid = 1;
        wr(`INPUT_FMAP_X_ADDR, W);
        wr(`INPUT_FMAP_Y_ADDR, H);
        wr(`INPUT_FMAP_BASE_ADDR, FB);
        wr(`KERNEL_X_ADDR, KH);
        wr(`KERNEL_Y_ADDR, KW);
        wr(`KERNEL_BASE_ADDR, KB);
        wr(`BIAS_BASE_ADDR, BB);
        wr(`OUTPUT_FMAP_BASE_ADDR, OB);
        wr(`ENABLE_ADDR, 1);
        ctrl_reg_valid = 0;

        // one full pass = NOUT*KW*KH cycles + pipeline; stop before 2nd pass overwrites
        repeat(NOUT*KW*KH + 20) @(negedge clk);

        for(i = 0; i < NOUT; i = i + 1)
            if(memory[OB+i] !== expected[i]) begin
                $display("FAIL out[%0d] @%0d: expected %0d, got %0d", i, OB+i, expected[i], $signed(memory[OB+i]));
                errors = errors + 1;
            end
            else $display("ok   out[%0d] = %0d", i, $signed(memory[OB+i]));
        if(writes < NOUT) begin $display("FAIL: only %0d valid writes, expected >= %0d", writes, NOUT); errors = errors + 1; end

        if(errors == 0) $display("ALL PASS"); else $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
`else
// Self-checking. Conventions (as implemented in index_gen):
//   fmap_x = width, fmap_y = height, kernel_y = kernel width, kernel_x = kernel height
module linkedin_post_accelerator_tb();
    reg clk, nrst, ctrl_reg_valid;
    reg[`WORD] ctrl_reg_data, ctrl_reg_addr;

    reg[`WORD] ker_data, input_fmap_data, bias_data;
    wire[`WORD] ker_addr, input_fmap_addr, output_fmap_addr, bias_addr, output_fmap_data;
    wire output_fmap_valid;

    linkedin_post_accelerator LARP(
        .clk_i(clk), .nrst_i(nrst),
        .ctrl_reg_data_i(ctrl_reg_data), .ctrl_reg_addr_i(ctrl_reg_addr), .ctrl_reg_valid_i(ctrl_reg_valid),
        .kernel_addr_o(ker_addr), .kernel_data_i(ker_data),
        .input_fmap_addr_o(input_fmap_addr), .input_fmap_data_i(input_fmap_data),
        .bias_addr_o(bias_addr), .bias_data_i(bias_data),
        .output_fmap_addr_o(output_fmap_addr), .output_fmap_data_o(output_fmap_data),
        .output_fmap_valid_o(output_fmap_valid)
    );

    // external memory: 1-cycle read latency
    reg[`WORD] memory [0:1023];
    always @(posedge clk) begin
        if(output_fmap_valid)
            memory[output_fmap_addr[9:0]] <= output_fmap_data;
        ker_data        <= memory[ker_addr[9:0]];
        input_fmap_data <= memory[input_fmap_addr[9:0]];
        bias_data       <= memory[bias_addr[9:0]];
    end

    initial clk = 1;
    always #5 clk = ~clk;

    localparam W = 5, H = 4, KW = 3, KH = 2;           // 5x4 fmap, 3x2 kernel (non-square on purpose)
    localparam OW = W-KW+1, OH = H-KH+1, NOUT = OW*OH; // 3x3 = 9 outputs
    localparam FB = 0, KB = 100, BB = 200, OB = 300;

    integer i, oy, ox, m, n, errors, writes;
    reg signed [31:0] expected [0:NOUT-1];
    reg signed [63:0] sum;

    task wr(input [31:0] a, input [31:0] d);
        begin 
            ctrl_reg_addr = a; 
            ctrl_reg_data = d; 
            @(negedge clk); 
        end
    endtask

    // count writes into the output region
    initial writes = 0;
    always @(posedge clk) if(output_fmap_valid && output_fmap_addr >= OB && output_fmap_addr < OB+NOUT) writes = writes + 1;

    initial begin
        errors = 0;
        ctrl_reg_valid = 0; nrst = 0;
        for(i = 0; i < 1024; i = i + 1) memory[i] = 32'hDEAD_BEEF;
        for(i = 0; i < W*H;  i = i + 1) memory[FB+i] = ((i*7+3) % 11) - 5;   // distinct, some negative
        for(i = 0; i < KW*KH; i = i + 1) memory[KB+i] = ((i*3+1) % 7) - 3;   // distinct, some negative
        for(i = 0; i < NOUT; i = i + 1) memory[BB+i] = i*10 + 5;

        // golden model: O[oy][ox] = bias + sum I[oy+m][ox+n] * K[m][n]
        for(oy = 0; oy < OH; oy = oy + 1)
          for(ox = 0; ox < OW; ox = ox + 1) begin
            sum = $signed(memory[BB + oy*OW + ox]);
            for(m = 0; m < KH; m = m + 1)
              for(n = 0; n < KW; n = n + 1)
                sum = sum + $signed(memory[FB + (oy+m)*W + ox+n]) * $signed(memory[KB + m*KW + n]);
            expected[oy*OW+ox] = sum[31:0];
          end

        repeat(2) @(negedge clk);
        nrst = 1;
        @(negedge clk);
        ctrl_reg_valid = 1;
        wr(`INPUT_FMAP_X_ADDR, W);
        wr(`INPUT_FMAP_Y_ADDR, H);
        wr(`INPUT_FMAP_BASE_ADDR, FB);
        wr(`KERNEL_X_ADDR, KH);
        wr(`KERNEL_Y_ADDR, KW);
        wr(`KERNEL_BASE_ADDR, KB);
        wr(`BIAS_BASE_ADDR, BB);
        wr(`OUTPUT_FMAP_BASE_ADDR, OB);
        wr(`ENABLE_ADDR, 1);
        ctrl_reg_valid = 0;

        // one full pass = NOUT*KW*KH cycles + pipeline; stop before 2nd pass overwrites
        repeat(NOUT*KW*KH + 10) @(negedge clk);

        for(i = 0; i < NOUT; i = i + 1)
            if(memory[OB+i] !== expected[i]) begin
                $display("FAIL out[%0d] @%0d: expected %0d, got %0d", i, OB+i, expected[i], $signed(memory[OB+i]));
                errors = errors + 1;
            end
            else $display("ok   out[%0d] = %0d", i, $signed(memory[OB+i]));
        if(writes < NOUT) begin $display("FAIL: only %0d valid writes, expected >= %0d", writes, NOUT); errors = errors + 1; end

        if(errors == 0) $display("ALL PASS"); else $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
`endif
