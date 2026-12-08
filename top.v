`timescale 1ns / 1ps

//Switches between reading input, running AES, and providing output.


module top(
    input wire clk,
    input wire rst,
    input wire rx,
    output wire tx
);
    reg [2:0] state;

    reg [127:0] block;
    reg [4:0] rx_count;
    reg [3:0] tx_count;

    reg op;
    reg aes_enable;
    reg tx_start;

    reg [7:0] tx_data;

    wire [7:0] rx_data;
    wire rx_valid;

    wire [127:0] oblock;
    wire aes_done;
    wire tx_done;

    uart_rx receiver (.clk(clk),
        .rst(rst),
        .rx(rx),
        .data_out(rx_data),
        .data_valid(rx_valid)
    );

    uart_tx transmitter (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data_in(tx_data),
        .tx(tx),
        .tx_done(tx_done)
    );

    aes_top aes (
        .operation(op),
        .enable(aes_enable),
        .rst(rst),
        .clk(clk),
        .iblock(block),
        .oblock(oblock),
        .done(aes_done)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state      <= 0;
            block      <= 128'd0;
            rx_count   <= 0;
            tx_count   <= 0;
            op          <= 0;
            aes_enable  <= 0;
            tx_start    <= 0;
            tx_data     <= 0;
        end
        else begin

            //Pulse
            aes_enable <= 0;
            tx_start   <= 0;

            case (state)

                //Read
                0: begin
                    if (rx_valid) begin

                        if (rx_count < 16) begin
                            block[127 - rx_count*8 -: 8]
                                <= rx_data;
                        end
                        else begin
                            op <= rx_data[0];
                        end

                        if (rx_count == 16) begin
                            rx_count <= 0;
                            state <= 1;
                        end
                        else begin
                            rx_count <= rx_count + 1;
                        end
                    end
                end

                // START AES
                1: begin
                    aes_enable <= 1;
                    state <= 2;
                end

                // WAIT FOR AES COMPLETION
                2: begin
                    if (aes_done) begin
                        tx_count <= 0;
                        state <= 3;
                    end
                end

                //Sytart tx
                3: begin
                    tx_data  <= oblock[127 - tx_count*8 -: 8];
                    tx_start <= 1'b1;
                    state    <= 4;
                end
                
                //Wait for send
                4: begin
                    if (tx_done) begin
                        if (tx_count == 15) begin
                            tx_count <= 0;
                            rx_count <= 0;
                            state <= 0;
                        end
                        else begin
                            tx_count <= tx_count + 1'b1;
                            state <= 3;
                        end
                    end
                end


                default: begin
                    state <= 0;
                    rx_count <= 0;
                    tx_count <= 0;
                end

            endcase
        end
    end

endmodule


//UART not yet implemented

/*module aes_top(
    input wire operation,
    input wire enable,
    input wire rst,
    input wire clk,
    input wire [127:0] iblock,
    output reg [127:0] oblock,
    output reg done
);*/