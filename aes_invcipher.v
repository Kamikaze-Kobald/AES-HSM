`timescale 1ns / 1ps

//aes_cipher, but inverted!

module aes_invcipher(
    input wire enable,
    input wire clk,
    input wire rst,
    input wire [127:0] key,
    input wire [127:0] in,
    output wire [127:0] out,
    output reg done
);

    //ARK
    //Do 9x
        //ISR
        //ISB
        //ARK
        //IMC
    //ISR
    //ISB
    //ARK
    
    reg [3:0] state;
    reg [127:0] current;
    wire [127:0] shifted;
    wire [127:0] mixed;
    wire [127:0] subbed;
    wire [1407:0] rkeys;
    wire [127:0] rkeyed;

    assign out = current;
    assign rkeyed = subbed ^ rkeys[(10 - state) * 128+:128];

    aes_keyexpansion exp(.key(key), .rout(rkeys));

    aes_invshiftrows sft(.b_in(current), .b_out(shifted));
    aes_invsubbytes sub(.b_in(shifted), .b_out(subbed));
    
    
    aes_invmixcolumns mix(.b_in(rkeyed), .b_out(mixed));

    initial begin
        state <= 0;
        done <= 0;
    end
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            current <= 128'b0;
            state <= 0;
            done <= 0;
        end
        else case (state)
            0: begin
                done <= 0;
                if (enable) begin
                    state <= 1;
                    current <= rkeys[1280+:128] ^ in;
                end
            end
            1, 2, 3, 4, 5, 6, 7, 8, 9: begin
                state <= state + 1;
                current <= mixed;
            end
            10: begin
                state <= 0;
                current <= rkeyed;
                done <= 1;
            end
            default: begin
                state <= 0;
                done <= 0;
            end
        endcase
    end
endmodule