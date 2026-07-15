`timescale 1ns/1ps

module apb_sram_top #(
    parameter integer DATA_WIDTH = 32,
    parameter integer DEPTH = 64,
    parameter integer ADDR_WIDTH = 6,
    parameter [31:0] BASE_ADDR = 32'h0000_0000
) (
    input  wire                    PCLK,
    input  wire                    PRESETn,
    input  wire [31:0]             PADDR,
    input  wire                    PSEL,
    input  wire                    PENABLE,
    input  wire                    PWRITE,
    input  wire [DATA_WIDTH-1:0]   PWDATA,
    output wire [DATA_WIDTH-1:0]   PRDATA,
    output wire                    PREADY,
    output wire                    PSLVERR
);

    wire                    sram_cs;
    wire                    sram_we;
    wire [ADDR_WIDTH-1:0]   sram_addr;
    wire [DATA_WIDTH-1:0]   sram_wdata;
    wire [DATA_WIDTH-1:0]   sram_rdata;

    apb_sram_ctrl #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .BASE_ADDR(BASE_ADDR)
    ) u_ctrl (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .sram_cs(sram_cs),
        .sram_we(sram_we),
        .sram_addr(sram_addr),
        .sram_wdata(sram_wdata),
        .sram_rdata(sram_rdata)
    );

    sram_1rw_sync #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_sram (
        .clk(PCLK),
        .cs(sram_cs),
        .we(sram_we),
        .addr(sram_addr),
        .wdata(sram_wdata),
        .rdata(sram_rdata)
    );

endmodule
