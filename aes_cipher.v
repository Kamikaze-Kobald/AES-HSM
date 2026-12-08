`timescale 1ns / 1ps

//Encrypts. Not very optimized yet.

module aes_cipher(
    input wire enable,
    input wire clk,
    input wire rst,
    input wire [127:0] key,
    input wire [127:0] in,
    output wire [127:0] out,
    output reg done //High when dout is ready
);

    //0: Initial ARK
    //1-9: Rounds 1 thru 9
    //10: SB, SR, ARK

    reg [3:0] state;
    reg [127:0] current; //Here's one of my accumulators. This one accumulates each change in the block over the course of the 11 steps.
    wire [127:0] shifted;
    wire [127:0] mixed;
    wire [127:0] subbed;
    wire [1407:0] rkeys;

    assign out = current;

    aes_keyexpansion exp(.key(key), .rout(rkeys));

    aes_subbytes sub(.b_in(current), .b_out(subbed));
    aes_shiftrows sft(.b_in(subbed), .b_out(shifted));
    aes_mixcolumns mix(.b_in(shifted), .b_out(mixed));

    initial begin
        state <= 0;
        done <= 0;
    end
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= 0;
            current <= 128'b0;
            done <= 0;
        end
        else case (state)
            0: begin
                done <= 0;
                if (enable) begin
                    state <= 1;
                    current <= key ^ in; //Having AddRoundKey() as a separate module felt unnecessary.
                end
            end
            1, 2, 3, 4, 5, 6, 7, 8, 9: begin //Main steps
                state <= state + 1;
                current <= mixed ^ rkeys[state * 128+:128];
            end
            10: begin
                state <= 0;
                current <= shifted ^ rkeys[state * 128+:128];
                done <= 1;
            end
            default: begin
                state <= 0;
                done <= 0;
            end
        endcase
    end
endmodule