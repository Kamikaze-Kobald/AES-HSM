`timescale 1ns / 1ps

//Inverse matrix:
//0e 0b 0d 09 | b0
//09 0e 0b 0d | b1
//0d 09 0e 0b | b2
//0b 0d 09 0e | b3

module aes_invmixcolumns(
    input wire [127:0] b_in,
    output wire [127:0] b_out
);
    assign b_out = b_in; //Need to implement invmix later
endmodule
