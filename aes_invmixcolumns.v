`timescale 1ns / 1ps

//Inverse matrix:
//0e 0b 0d 09 | b0
//09 0e 0b 0d | b1
//0d 09 0e 0b | b2
//0b 0d 09 0e | b3

//Unfortunately, the convenient shortcuts for the values of MixColumns() aren't here, so they must be constructed from the existing xTimes() values.

module aes_invmixcolumns(
    input wire [127:0] b_in,
    output wire [127:0] b_out
);

    function [7:0] xtimes;
        input [7:0] a;
        xtimes = (a << 1) ^ (a[7] ? 8'h1b : 8'h00);
    endfunction

    //09
    function [7:0] mul09;
        input [7:0] a;
        reg [7:0] a2, a4, a8;
        begin
            a2 = xtimes(a);
            a4 = xtimes(a2);
            a8 = xtimes(a4);
            mul09 = a8 ^ a;
        end
    endfunction

    //0b
    function [7:0] mul0b;
        input [7:0] a;
        reg [7:0] a2, a4, a8;
        begin
            a2 = xtimes(a);
            a4 = xtimes(a2);
            a8 = xtimes(a4);
            mul0b = a8 ^ a2 ^ a;
        end
    endfunction

    //0d
    function [7:0] mul0d;
        input [7:0] a;
        reg [7:0] a2, a4, a8;
        begin
            a2 = xtimes(a);
            a4 = xtimes(a2);
            a8 = xtimes(a4);
            mul0d = a8 ^ a4 ^ a;
        end
    endfunction

    //0e
    function [7:0] mul0e;
        input [7:0] a;
        reg [7:0] a2, a4, a8;
        begin
            a2 = xtimes(a);
            a4 = xtimes(a2);
            a8 = xtimes(a4);
            mul0e = a8 ^ a4 ^ a2;
        end
    endfunction

    function [31:0] invmix;
        input [31:0] in;
        begin
            invmix = {
                mul0b(in[7:0]) ^ mul0d(in[15:8]) ^ mul09(in[23:16]) ^ mul0e(in[31:24]), // Row 3
                mul0d(in[7:0]) ^ mul09(in[15:8]) ^ mul0e(in[23:16]) ^ mul0b(in[31:24]), // Row 2
                mul09(in[7:0]) ^ mul0e(in[15:8]) ^ mul0b(in[23:16]) ^ mul0d(in[31:24]), // Row 1
                mul0e(in[7:0]) ^ mul0b(in[15:8]) ^ mul0d(in[23:16]) ^ mul09(in[31:24])  // Row 0
            };
        end
    endfunction

    assign b_out[127:96] = invmix(b_in[127:96]);
    assign b_out[95:64]  = invmix(b_in[95:64]);
    assign b_out[63:32]  = invmix(b_in[63:32]);
    assign b_out[31:0]   = invmix(b_in[31:0]);

endmodule
