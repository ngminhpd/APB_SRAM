`timescale 1ns/1ps

module tb_apb_sram;

    localparam integer DEPTH = 64;
    localparam [31:0] BASE_ADDR = 32'h0000_0000;
    localparam [31:0] LAST_ADDR = BASE_ADDR + (DEPTH * 4) - 4;

    reg PCLK;
    reg PRESETn;
    reg [31:0] PADDR;
    reg PSEL;
    reg PENABLE;
    reg PWRITE;
    reg [31:0] PWDATA;

    wire [31:0] PRDATA;
    wire PREADY;
    wire PSLVERR;

    integer errors;
    integer i;

    reg [31:0] expected [0:DEPTH-1];
    reg [31:0] read_data;
    reg read_error;

    apb_sram_top #(
        .DATA_WIDTH(32),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(6),
        .BASE_ADDR(BASE_ADDR)
    ) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    initial begin
        PCLK = 1'b0;
    end

    always #10 PCLK = ~PCLK;

    task apb_idle;
        begin
            PADDR   = 32'b0;
            PSEL    = 1'b0;
            PENABLE = 1'b0;
            PWRITE  = 1'b0;
            PWDATA  = 32'b0;
        end
    endtask

    task apb_write;
        input [31:0] addr;
        input [31:0] data;
        input expected_error;

        integer timeout;

        begin
            // APB setup phase
            @(negedge PCLK);

            PADDR   = addr;
            PWDATA  = data;
            PWRITE  = 1'b1;
            PSEL    = 1'b1;
            PENABLE = 1'b0;

            // APB access phase
            @(negedge PCLK);

            PENABLE = 1'b1;

            // Allow combinational outputs to settle
            #1;

            timeout = 0;

            while (!PREADY && timeout < 10) begin
                @(negedge PCLK);
                #1;
                timeout = timeout + 1;
            end

            if (!PREADY) begin
                $display(
                    "ERROR: write timeout at address %h",
                    addr
                );

                errors = errors + 1;
            end
            else if (PSLVERR !== expected_error) begin
                $display(
                    "ERROR: write error mismatch addr=%h got=%b expected=%b",
                    addr,
                    PSLVERR,
                    expected_error
                );

                errors = errors + 1;
            end
            else begin
                if (expected_error) begin
                    $display(
                        "PASS: invalid write rejected addr=%h",
                        addr
                    );
                end
                else begin
                    $display(
                        "PASS: write addr=%h data=%h",
                        addr,
                        data
                    );
                end
            end

            // End transaction
            @(negedge PCLK);
            apb_idle();

            // Allow controller to return to IDLE
            @(negedge PCLK);
        end
    endtask

    task apb_read;
        input [31:0] addr;
        input expected_error;

        output [31:0] data;
        output got_error;

        integer timeout;

        begin
            // APB setup phase
            @(negedge PCLK);

            PADDR   = addr;
            PWDATA  = 32'b0;
            PWRITE  = 1'b0;
            PSEL    = 1'b1;
            PENABLE = 1'b0;

            // APB access phase
            @(negedge PCLK);

            PENABLE = 1'b1;

            // Allow combinational outputs to settle
            #1;

            timeout = 0;

            while (!PREADY && timeout < 10) begin
                @(negedge PCLK);
                #1;
                timeout = timeout + 1;
            end

            data      = PRDATA;
            got_error = PSLVERR;

            if (!PREADY) begin
                $display(
                    "ERROR: read timeout at address %h",
                    addr
                );

                errors = errors + 1;
            end
            else if (PSLVERR !== expected_error) begin
                $display(
                    "ERROR: read error mismatch addr=%h got=%b expected=%b",
                    addr,
                    PSLVERR,
                    expected_error
                );

                errors = errors + 1;
            end
            else begin
                if (expected_error) begin
                    $display(
                        "PASS: invalid read rejected addr=%h",
                        addr
                    );
                end
            end

            // End transaction
            @(negedge PCLK);
            apb_idle();

            // Allow controller to return to IDLE
            @(negedge PCLK);
        end
    endtask

    task check_read;
        input [31:0] addr;
        input [31:0] expected_data;

        begin
            apb_read(
                addr,
                1'b0,
                read_data,
                read_error
            );

            if (read_error) begin
                $display(
                    "ERROR: unexpected PSLVERR during read addr=%h",
                    addr
                );

                errors = errors + 1;
            end
            else if (read_data !== expected_data) begin
                $display(
                    "ERROR: read mismatch addr=%h got=%h expected=%h",
                    addr,
                    read_data,
                    expected_data
                );

                errors = errors + 1;
            end
            else begin
                $display(
                    "PASS: read addr=%h data=%h",
                    addr,
                    read_data
                );
            end
        end
    endtask

    initial begin
        $dumpfile("build/apb_sram.vcd");
        $dumpvars(0, tb_apb_sram);

        errors = 0;

        apb_idle();

        // Reset
        PRESETn = 1'b0;

        repeat (3) @(negedge PCLK);

        PRESETn = 1'b1;

        repeat (2) @(negedge PCLK);

        $display("");
        $display("========================================");
        $display("TEST 1: BASIC ADDRESS ZERO");
        $display("========================================");

        apb_write(
            BASE_ADDR,
            32'h1234_5678,
            1'b0
        );

        check_read(
            BASE_ADDR,
            32'h1234_5678
        );

        $display("");
        $display("========================================");
        $display("TEST 2: LAST VALID ADDRESS");
        $display("========================================");

        apb_write(
            LAST_ADDR,
            32'hCAFE_BABE,
            1'b0
        );

        check_read(
            LAST_ADDR,
            32'hCAFE_BABE
        );

        $display("");
        $display("========================================");
        $display("TEST 3: OVERWRITE");
        $display("========================================");

        apb_write(
            BASE_ADDR + 4,
            32'hAAAA_5555,
            1'b0
        );

        apb_write(
            BASE_ADDR + 4,
            32'h0BAD_F00D,
            1'b0
        );

        check_read(
            BASE_ADDR + 4,
            32'h0BAD_F00D
        );

        $display("");
        $display("========================================");
        $display("TEST 4: MULTIPLE WRITE/READ PATTERNS");
        $display("========================================");

        for (i = 0; i < 16; i = i + 1) begin
            expected[i] =
                32'hA500_0000 ^
                (i * 32'h0101_0101);

            apb_write(
                BASE_ADDR + i * 4,
                expected[i],
                1'b0
            );
        end

        for (i = 0; i < 16; i = i + 1) begin
            check_read(
                BASE_ADDR + i * 4,
                expected[i]
            );
        end

        $display("");
        $display("========================================");
        $display("TEST 5: MISALIGNED ADDRESS");
        $display("========================================");

        apb_write(
            BASE_ADDR + 2,
            32'hDEAD_BEEF,
            1'b1
        );

        apb_read(
            BASE_ADDR + 2,
            1'b1,
            read_data,
            read_error
        );

        $display("");
        $display("========================================");
        $display("TEST 6: OUT-OF-RANGE ADDRESS");
        $display("========================================");

        apb_write(
            BASE_ADDR + DEPTH * 4,
            32'hDEAD_BEEF,
            1'b1
        );

        apb_read(
            BASE_ADDR + DEPTH * 4,
            1'b1,
            read_data,
            read_error
        );

        $display("");
        $display("========================================");
        $display("TEST 7: INVALID WRITE MUST NOT CORRUPT");
        $display("========================================");

        check_read(
            BASE_ADDR,
            expected[0]
        );

        $display("");
        $display("========================================");
        $display("FINAL RESULT");
        $display("========================================");

        if (errors == 0) begin
            $display("ALL TESTS PASSED");
        end
        else begin
            $display(
                "TESTS FAILED: %0d error(s)",
                errors
            );
        end

        #20;
        $finish;
    end

endmodule
