`timescale 1ns/1ps

module apb_sram_ctrl #(
    parameter integer DATA_WIDTH = 32,
    parameter integer DEPTH      = 64,
    parameter integer ADDR_WIDTH = 6,
    parameter [31:0] BASE_ADDR   = 32'h0000_0000
) (
    input  wire                     PCLK,
    input  wire                     PRESETn,

    input  wire [31:0]              PADDR,
    input  wire                     PSEL,
    input  wire                     PENABLE,
    input  wire                     PWRITE,
    input  wire [DATA_WIDTH-1:0]    PWDATA,

    output reg  [DATA_WIDTH-1:0]    PRDATA,
    output reg                      PREADY,
    output reg                      PSLVERR,

    output reg                      sram_cs,
    output reg                      sram_we,
    output reg  [ADDR_WIDTH-1:0]    sram_addr,
    output reg  [DATA_WIDTH-1:0]    sram_wdata,
    input  wire [DATA_WIDTH-1:0]    sram_rdata
);

    localparam [1:0] ST_IDLE = 2'b00;
    localparam [1:0] ST_EXEC = 2'b01;
    localparam [1:0] ST_RESP = 2'b10;

    localparam [31:0] MEM_BYTES =
        DEPTH * (DATA_WIDTH / 8);

    reg [1:0] state;

    /*
     * Chỉ lưu word address mà SRAM thực sự sử dụng.
     * Không cần lưu toàn bộ địa chỉ APB 32 bit.
     */
    reg [ADDR_WIDTH-1:0] req_word_addr;

    reg                  req_write;
    reg [DATA_WIDTH-1:0] req_wdata;
    reg                  req_error;

    /*
     * Phép trừ unsigned hỗ trợ kiểm tra cả hai trường hợp:
     *
     * PADDR < BASE_ADDR:
     *     addr_offset bị underflow thành một số unsigned rất lớn,
     *     nên điều kiện addr_offset < MEM_BYTES sẽ sai.
     *
     * PADDR >= BASE_ADDR:
     *     addr_offset là offset bình thường trong vùng memory.
     */
    wire [31:0] addr_offset;

    assign addr_offset = PADDR - BASE_ADDR;

    wire addr_in_range;
    wire addr_aligned;
    wire setup_error;

    assign addr_in_range = (addr_offset < MEM_BYTES);
    assign addr_aligned  = (addr_offset[1:0] == 2'b00);

    assign setup_error = !(addr_in_range && addr_aligned);

    /*
     * FSM và request capture.
     */
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            state         <= ST_IDLE;
            req_word_addr <= {ADDR_WIDTH{1'b0}};
            req_write     <= 1'b0;
            req_wdata     <= {DATA_WIDTH{1'b0}};
            req_error     <= 1'b0;
        end
        else begin
            case (state)

                /*
                 * APB setup phase:
                 * PSEL = 1, PENABLE = 0.
                 */
                ST_IDLE: begin
                    if (PSEL && !PENABLE) begin
                        req_word_addr <=
                            addr_offset[ADDR_WIDTH+1:2];

                        req_write <= PWRITE;
                        req_wdata <= PWDATA;
                        req_error <= setup_error;

                        state <= ST_EXEC;
                    end
                end

                /*
                 * APB access phase.
                 */
                ST_EXEC: begin
                    if (!PSEL) begin
                        /*
                         * Master hủy transaction.
                         */
                        state <= ST_IDLE;
                    end
                    else if (PENABLE) begin
                        if (req_error) begin
                            /*
                             * Invalid access hoàn thành ngay
                             * với PSLVERR.
                             */
                            state <= ST_IDLE;
                        end
                        else if (req_write) begin
                            /*
                             * Write hoàn thành trong access cycle.
                             */
                            state <= ST_IDLE;
                        end
                        else begin
                            /*
                             * Synchronous SRAM read được launch
                             * tại cạnh clock này.
                             *
                             * Dữ liệu được trả ở ST_RESP.
                             */
                            state <= ST_RESP;
                        end
                    end
                end

                /*
                 * Trả dữ liệu read cho APB master.
                 */
                ST_RESP: begin
                    if (!PSEL) begin
                        state <= ST_IDLE;
                    end
                    else if (PENABLE) begin
                        state <= ST_IDLE;
                    end
                end

                default: begin
                    state <= ST_IDLE;
                end

            endcase
        end
    end

    /*
     * Combinational output logic.
     */
    always @* begin
        PRDATA  = {DATA_WIDTH{1'b0}};
        PREADY  = 1'b0;
        PSLVERR = 1'b0;

        sram_cs    = 1'b0;
        sram_we    = 1'b0;
        sram_addr  = req_word_addr;
        sram_wdata = req_wdata;

        case (state)

            ST_EXEC: begin
                if (PSEL && PENABLE) begin
                    if (req_error) begin
                        /*
                         * Invalid hoặc misaligned access.
                         */
                        PREADY  = 1'b1;
                        PSLVERR = 1'b1;
                    end
                    else begin
                        /*
                         * Launch SRAM operation.
                         */
                        sram_cs = 1'b1;
                        sram_we = req_write;

                        /*
                         * Write hoàn thành ngay.
                         *
                         * Read phải đợi ST_RESP vì SRAM
                         * có synchronous read latency.
                         */
                        if (req_write) begin
                            PREADY = 1'b1;
                        end
                    end
                end
            end

            ST_RESP: begin
                if (PSEL && PENABLE) begin
                    PRDATA  = sram_rdata;
                    PREADY  = 1'b1;
                    PSLVERR = 1'b0;
                end
            end

            default: begin
                /*
                 * Outputs giữ trạng thái inactive.
                 */
            end

        endcase
    end

endmodule
