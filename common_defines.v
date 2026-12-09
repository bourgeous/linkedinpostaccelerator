
`define WORD_WIDTH 32
`define WORD 31:0

`define BASE_ADDR               32'h0
`define ENABLE_ADDR             `BASE_ADDR
`define INPUT_FMAP_X_ADDR       `ENABLE_ADDR + 4
`define INPUT_FMAP_Y_ADDR       `INPUT_FMAP_X_ADDR + 4
`define INPUT_FMAP_BASE_ADDR    `INPUT_FMAP_Y_ADDR + 4
`define KERNEL_X_ADDR           `INPUT_FMAP_BASE_ADDR + 4
`define KERNEL_Y_ADDR           `KERNEL_X_ADDR + 4
`define KERNEL_BASE_ADDR        `KERNEL_Y_ADDR + 4
`define BIAS_BASE_ADDR          `KERNEL_BASE_ADDR + 4
`define OUTPUT_FMAP_BASE_ADDR   `BIAS_BASE_ADDR + 4

`define OPTIMIZED 1