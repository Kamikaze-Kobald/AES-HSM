`timescale 1ns / 1ps

//Permutes columns via Galois-field polynomial operations, which are scary and complicated.
//Thankfully, these operations can be simplified to a xor-based matrix multiplication on each column:
// 2 3 1 1 | b0
// 1 2 3 1 | b1
// 1 1 2 3 | b2
// 3 1 1 2 | b3
//Which can be further reduced into combinational logic, as shown below. Multiplication is replaced by bitwise and, and addition is replaced by bitwise xor.

//This step is important for diffusion, ensuring each byte's final value is dependant on each other byte in the block and destroying patterns in the plaintext.

module aes_mixcolumns(
    input wire [127:0] b_in,
    output wire [127:0] b_out
);
    function [7:0] xtimes; //Didn't know functions were a thing in Verilog. Neat!
        input [7:0] a;
        xtimes = (a << 1) ^ (a[7] ? 8'h1b : 8'h00);
    endfunction
    
    function [31:0] mix;
        input [31:0] in;
        mix = {
            xtimes(in[31:24]) ^ xtimes(in[23:16]) ^ in[23:16] ^ in[15:8] ^ in[7:0],
            in[31:24] ^ xtimes(in[23:16]) ^ xtimes(in[15:8]) ^ in[15:8] ^ in[7:0],
            in[31:24] ^ in[23:16] ^ xtimes(in[15:8]) ^ xtimes(in[7:0]) ^ in[7:0],
            xtimes(in[31:24]) ^ in[31:24] ^ in[23:16] ^ in[15:8] ^ xtimes(in[7:0])
        };
    endfunction

    assign b_out[127:96] = mix(b_in[127:96]);
    assign b_out[95:64]  = mix(b_in[95:64]);
    assign b_out[63:32]  = mix(b_in[63:32]);
    assign b_out[31:0]   = mix(b_in[31:0]);
endmodule
