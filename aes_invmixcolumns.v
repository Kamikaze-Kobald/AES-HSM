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
    assign b_out[7:0] = (8'h0e & b_in[7:0]) ^ (8'h0b & b_in[15:8]) ^ (8'h0d & b_in[23:16]) ^ (8'h09 & b_in[31:24]);
    assign b_out[15:8] = (8'h09 & b_in[7:0]) ^ (8'h0e & b_in[15:8]) ^ (8'h0b & b_in[23:16]) ^ (8'h0d & b_in[31:24]);
    assign b_out[23:16] = (8'h0d & b_in[7:0]) ^ (8'h09 & b_in[15:8]) ^ (8'h0e & b_in[23:16]) ^ (8'h0b & b_in[31:24]);
    assign b_out[31:24] = (8'h0b & b_in[7:0]) ^ (8'h0d & b_in[15:8]) ^ (8'h09 & b_in[23:16]) ^ (8'h0e & b_in[31:24]);

    assign b_out[39:32] = (8'h0e & b_in[39:32]) ^ (8'h0b & b_in[47:40]) ^ (8'h0d & b_in[55:48]) ^ (8'h09 & b_in[63:56]);
    assign b_out[47:40] = (8'h09 & b_in[39:32]) ^ (8'h0e & b_in[47:40]) ^ (8'h0b & b_in[55:48]) ^ (8'h0d & b_in[63:56]);
    assign b_out[55:48] = (8'h0d & b_in[39:32]) ^ (8'h09 & b_in[47:40]) ^ (8'h0e & b_in[55:48]) ^ (8'h0b & b_in[63:56]);
    assign b_out[63:56] = (8'h0b & b_in[39:32]) ^ (8'h0d & b_in[47:40]) ^ (8'h09 & b_in[55:48]) ^ (8'h0e & b_in[63:56]);

    assign b_out[71:64] = (8'h0e & b_in[71:64]) ^ (8'h0b & b_in[79:72]) ^ (8'h0d & b_in[87:80]) ^ (8'h09 & b_in[95:88]);
    assign b_out[79:72] = (8'h09 & b_in[71:64]) ^ (8'h0e & b_in[79:72]) ^ (8'h0b & b_in[87:80]) ^ (8'h0d & b_in[95:88]);
    assign b_out[87:80] = (8'h0d & b_in[71:64]) ^ (8'h09 & b_in[79:72]) ^ (8'h0e & b_in[87:80]) ^ (8'h0b & b_in[95:88]);
    assign b_out[95:88] = (8'h0b & b_in[71:64]) ^ (8'h0d & b_in[79:72]) ^ (8'h09 & b_in[87:80]) ^ (8'h0e & b_in[95:88]);

    assign b_out[103:96] = (8'h0e & b_in[103:96]) ^ (8'h0b & b_in[111:104]) ^ (8'h0d & b_in[119:112]) ^ (8'h09 & b_in[127:120]);
    assign b_out[111:104] = (8'h09 & b_in[103:96]) ^ (8'h0e & b_in[111:104]) ^ (8'h0b & b_in[119:112]) ^ (8'h0d & b_in[127:120]);
    assign b_out[119:112] = (8'h0d & b_in[103:96]) ^ (8'h09 & b_in[111:104]) ^ (8'h0e & b_in[119:112]) ^ (8'h0b & b_in[127:120]);
    assign b_out[127:120] = (8'h0b & b_in[103:96]) ^ (8'h0d & b_in[111:104]) ^ (8'h09 & b_in[119:112]) ^ (8'h0e & b_in[127:120]);
endmodule
