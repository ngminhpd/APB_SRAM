`timescale 1ns/1ps

// TEMPLATE ONLY.
// Rename the instantiated macro and remap every pin to match the SRAM you obtain.
// Do not guess macro polarity, latency, or power pin names.
module sram_macro_wrapper #(
    parameter integer DATA_WIDTH = 32,
    parameter integer ADDR_WIDTH = 6
) (
    input  wire                    clk,
    input  wire                    cs,
    input  wire                    we,
    input  wire [ADDR_WIDTH-1:0]   addr,
    input  wire [DATA_WIDTH-1:0]   wdata,
    output wire [DATA_WIDTH-1:0]   rdata
);

    // Example only:
    //
    // my_generated_sram u_macro (
    //     .clk0  (clk),
    //     .csb0  (~cs),
    //     .web0  (~we),
    //     .addr0 (addr),
    //     .din0  (wdata),
    //     .dout0 (rdata)
    // );

    assign rdata = {DATA_WIDTH{1'b0}};

endmodule
