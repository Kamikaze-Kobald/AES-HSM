`timescale 1ns / 1ps

//UART allows the board to communicate over a USB connection. This one's stolen from the internet.

module uart(
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,

    output wire tx,
    output wire [7:0] rx_data,
    output wire rx_valid
);

    wire baud_tick;
    wire baud16_tick;
    wire tx_busy;
    wire tx_done;

    baud_generator baud_inst (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    uart_tx tx_inst (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    uart_rx rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(tx),
        .baud16_tick(baud16_tick),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );
endmodule

module uart_tx( //Transmitter
    input wire clk,
    input wire rst,
    input wire baud_tick,
    input wire tx_start,
    input wire [7:0] tx_data,

    output reg tx,
    output reg tx_busy,
    output reg tx_done
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_count;

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            state <= IDLE;
            tx <= 1'b1;
            tx_busy <= 1'b0;
            tx_done <= 1'b0;
            shift_reg <= 0;
            bit_count <= 0;
        end

        else begin

            tx_done <= 1'b0;

            case(state)

                IDLE: begin
                    tx <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start) begin
                        shift_reg <= tx_data;
                        state <= START;
                        tx_busy <= 1'b1;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        tx <= 1'b0;
                        state <= DATA;
                        bit_count <= 0;
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        tx <= shift_reg[0];
                        shift_reg <= shift_reg >> 1;

                        if (bit_count == 7)
                            state <= STOP;
                        else
                            bit_count <= bit_count + 1;
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx <= 1'b1;
                        state <= IDLE;
                        tx_busy <= 1'b0;
                        tx_done <= 1'b1;
                    end
                end

            endcase
        end
    end
endmodule

module uart_rx( //Receiver
    input wire clk,
    input wire rst,
    input wire rx,
    input wire baud16_tick,

    output reg [7:0] rx_data,
    output reg rx_valid
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    reg [3:0] sample_count;
    reg [2:0] bit_count;

    reg [7:0] shift_reg;

    // Synchronize asynchronous RX input
    reg rx_sync1, rx_sync2;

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

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            state <= IDLE;
            sample_count <= 0;
            bit_count <= 0;
            shift_reg <= 0;
            rx_data <= 0;
            rx_valid <= 0;
        end

        else begin

            rx_valid <= 0;

            case(state)

                IDLE: begin
                    sample_count <= 0;

                    if (!rx_sync2)
                        state <= START;
                end

                START: begin
                    if (baud16_tick) begin

                        if (sample_count == 7) begin
                            if (!rx_sync2) begin
                                state <= DATA;
                                sample_count <= 0;
                                bit_count <= 0;
                            end
                            else begin
                                state <= IDLE;
                            end
                        end
                        else
                            sample_count <= sample_count + 1;

                    end
                end

                DATA: begin
                    if (baud16_tick) begin

                        if (sample_count == 15) begin
                            sample_count <= 0;

                            shift_reg <= {
                                rx_sync2,
                                shift_reg[7:1]
                            };

                            if (bit_count == 7)
                                state <= STOP;
                            else
                                bit_count <= bit_count + 1;
                        end
                        else
                            sample_count <= sample_count + 1;

                    end
                end

                STOP: begin
                    if (baud16_tick) begin

                        if (sample_count == 15) begin
                            rx_data <= shift_reg;
                            rx_valid <= rx_sync2;
                            state <= IDLE;
                            sample_count <= 0;
                        end
                        else
                            sample_count <= sample_count + 1;

                    end
                end

            endcase
        end
    end
endmodule

module baud_generator( //Timing
    input wire clk,
    input wire rst,
    output reg baud_tick
);

    parameter CLK_FREQ = 50000000;
    parameter BAUD_RATE = 9600;

    localparam BAUD_COUNT = CLK_FREQ / BAUD_RATE;

    reg [31:0] counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;
            baud_tick <= 0;
        end
        else begin
            if (counter == BAUD_COUNT - 1) begin
                counter <= 0;
                baud_tick <= 1;
            end
            else begin
                counter <= counter + 1;
                baud_tick <= 0;
            end
        end
    end

endmodule