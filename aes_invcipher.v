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
    wire [127:0] rkey;
    wire [127:0] rkeyed;

    assign out = current;
    assign rkeyed = subbed ^ rkey;

    aes_keyexpansion exp(.key(key), .clk(clk), .enable(enable), .rst(rst), .out(rkey)); //The key schedule is its own inverse!

    aes_invshiftrows sft(.b_in(current), .b_out(shifted));
    aes_invsubbytes sub(.b_in(shifted), .b_out(subbed));
    
    
    aes_invmixcolumns mix(.b_in(rkeyed), .b_out(mixed));

    initial begin
        state <= 0;
        done <= 0;
    end
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= 0;
            done <= 0;
        end
        else if (!state && enable) begin
            state <= 1;
            current <= key ^ in; //Having AddRoundKey() as a separate module felt unnecessary.
        end
        else if (state < 11) begin
            state <= state + 1;
            current <= mixed;
        end
        else if (state == 11) begin
            state <= 0;
            current <= rkeyed;
            done <= 1;
        end
        else begin
            state <= 0;
            done <= 0;
        end
    end
endmodule