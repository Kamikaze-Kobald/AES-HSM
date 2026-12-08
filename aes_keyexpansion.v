`timescale 1ns / 1ps

//A unique key generated from the original for each round of encryption.

module aes_keyexpansion(
    input wire [127:0] key,
    input wire clk,
    input wire enable,
    input wire rst,
    output wire [127:0] out
);
    reg [127:0] current = 0; //Current key.
    reg [3:0] round = 0; //Current round. 0 means use original key.
    
    wire [31:0] s;
    wire [31:0] r;
    wire [31:0] c;

    aes_rotword rot(.in(current[31:0]), .out(r));
    aes_subword sub(.in(r), .out(s));
    aes_rcon con(.round(round + 1'b1), .out(c));
    
    wire [31:0] n0; //Intermediate for new val.
    wire [31:0] n1;
    wire [31:0] n2;
    wire [31:0] n3;
    
    assign n0 = current[31:0] ^ s ^ c;
    assign n1 = current[63:32] ^ n0;
    assign n2 = current[95:64] ^ n1;
    assign n3 = current[127:96] ^ n2;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            current <= key;
            round <= 0;
        end
        else if (round < 10 && (enable || round > 0)) begin //Enable is pulsed
            round <= round + 1'b1;
            current <= {n3, n2, n1, n0};
        end
    end
    
    assign out = current;
endmodule