`timescale 1ns/1ps

// Synthesizable single-port, one-read/one-write synchronous SRAM model.
// This is used for Phase A. It will normally be inferred as registers and muxes,
// not as a dense SRAM bitcell macro.
module sram_1rw_sync #(
    parameter integer DATA_WIDTH = 32,
    parameter integer DEPTH = 64,
    parameter integer ADDR_WIDTH = 6
) (
    input  wire                     clk,
    input  wire                     cs,
    input  wire                     we,
    input  wire [ADDR_WIDTH-1:0]    addr,
    input  wire [DATA_WIDTH-1:0]    wdata,
    output reg  [DATA_WIDTH-1:0]    rdata
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    always @(posedge clk) begin
        if (cs) begin
            if (we) begin
                mem[addr] <= wdata;
            end else begin
                rdata <= mem[addr];
            end
        end
    end

endmodule
