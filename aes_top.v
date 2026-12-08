`timescale 1ns / 1ps

//Operation is true when encrypting, false when decrypting.

module aes_top(
    input wire operation,
    input wire enable,
    input wire rst,
    input wire clk,
    input wire [127:0] iblock,
    output reg [127:0] oblock,
    output reg done
);
    reg state;
    reg [127:0] key = 0;
    
    wire [127:0] cipherblock;
    wire [127:0] invblock;

    wire cipher_rst; //Reset for cipher and invcipher.
    assign cipher_rst = rst | !state;
    
    wire cipherdone, invdone;

    aes_cipher encrypt(.rst(cipher_rst), .clk(clk), .key(key), .enable(enable), .done(cipherdone), .in(iblock), .out(cipherblock));
    aes_invcipher decrypt(.rst(cipher_rst), .clk(clk), .key(key), .enable(enable), .done(invdone), .in(iblock), .out(invblock));

    initial begin
        state = 0;
        oblock <= 0;
        done <= 1;
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= 0;
            oblock <= 0;
            done <= 1;
        end
        else if (state) begin //Working
            done <= 0;
            if ((operation & cipherdone) | (!operation & invdone)) begin
                done <= 1;
                state <= 0;
                oblock <= operation ? cipherblock : invblock;
            end
        end
        else begin //Idle
            done <= 1;
            if (enable) begin
                state <= 1;
                
            end
        end
    end
endmodule
