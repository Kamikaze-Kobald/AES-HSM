`timescale 1ns / 1ps

//I stole this from the internet.

module uart_rx #(
    parameter integer CLK_FREQ = 100_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,
    input wire rx,

    output reg [7:0] data_out,
    output reg data_valid
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam integer HALF_BIT = CLKS_PER_BIT / 2;

    localparam integer COUNT_WIDTH =
        (CLKS_PER_BIT < 2) ? 1 : $clog2(CLKS_PER_BIT);

    localparam [1:0]
        IDLE      = 2'd0,
        START_BIT = 2'd1,
        DATA_BITS = 2'd2,
        STOP_BIT  = 2'd3;

    reg [1:0] state;

    reg rx_sync1;
    reg rx_sync2;

    reg [COUNT_WIDTH-1:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] rx_shift;

    // Synchronize asynchronous RX input.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end
        else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    // UART receive state machine.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state      <= IDLE;
            clk_count  <= 0;
            bit_index  <= 0;
            rx_shift   <= 0;
            data_out   <= 0;
            data_valid <= 0;
        end
        else begin

            // Default: one-clock-cycle pulse.
            data_valid <= 1'b0;

            case (state)

                IDLE: begin
                    clk_count <= 0;
                    bit_index <= 0;

                    if (rx_sync2 == 1'b0) begin
                        state <= START_BIT;
                    end
                end

                START_BIT: begin
                    if (clk_count == HALF_BIT - 1) begin
                        clk_count <= 0;

                        // Confirm that this is a valid start bit.
                        if (rx_sync2 == 1'b0) begin
                            state <= DATA_BITS;
                        end
                        else begin
                            state <= IDLE;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA_BITS: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;

                        rx_shift[bit_index] <= rx_sync2;

                        if (bit_index == 7) begin
                            bit_index <= 0;
                            state <= STOP_BIT;
                        end
                        else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP_BIT: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        state <= IDLE;

                        // Accept the received byte only if
                        // the stop bit is high.
                        if (rx_sync2 == 1'b1) begin
                            data_out <= rx_shift;
                            data_valid <= 1'b1;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    clk_count <= 0;
                    bit_index <= 0;
                end

            endcase
        end
    end

endmodule


module uart_tx #(
    parameter integer CLK_FREQ = 100_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,

    input wire tx_start,
    input wire [7:0] data_in,

    output reg tx,
    output reg tx_done
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    localparam integer COUNT_WIDTH =
        (CLKS_PER_BIT < 2) ? 1 : $clog2(CLKS_PER_BIT);

    localparam [2:0]
        IDLE      = 3'd0,
        START_BIT = 3'd1,
        DATA_BITS = 3'd2,
        STOP_BIT  = 3'd3,
        CLEANUP   = 3'd4;

    reg [2:0] state;
    reg [COUNT_WIDTH-1:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] tx_shift;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            tx        <= 1'b1;
            tx_done   <= 1'b0;
            clk_count <= 0;
            bit_index <= 0;
            tx_shift  <= 0;
        end
        else begin
            tx_done <= 1'b0;

            case (state)

                IDLE: begin
                    tx <= 1'b1;
                    clk_count <= 0;
                    bit_index <= 0;

                    if (tx_start) begin
                        tx_shift <= data_in;
                        tx <= 1'b0;
                        state <= START_BIT;
                    end
                end

                START_BIT: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        bit_index <= 0;

                        // Immediately begin the first data bit.
                        tx <= tx_shift[0];
                        state <= DATA_BITS;
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA_BITS: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;

                        if (bit_index == 7) begin
                            tx <= 1'b1;
                            state <= STOP_BIT;
                        end
                        else begin
                            bit_index <= bit_index + 1'b1;
                            tx_shift <= {1'b0, tx_shift[7:1]};
                            tx <= tx_shift[1];
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP_BIT: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        state <= CLEANUP;
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                CLEANUP: begin
                    tx <= 1'b1;
                    tx_done <= 1'b1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                    clk_count <= 0;
                    bit_index <= 0;
                end

            endcase
        end
    end

endmodule

