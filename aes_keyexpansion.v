//Need to fix illegally packed wire

module aes_keyexpansion(
    input wire [127:0] key,
    output wire [1407:0] rout
);
    assign rout[127:0] = key;

    wire [31:0] r1;
    wire [31:0] s1;
    wire [31:0] c1;
    wire [31:0] n1_0;
    wire [31:0] n1_1;
    wire [31:0] n1_2;
    wire [31:0] n1_3;

    aes_rotword rot1(.in(rout[96 +: 32]), .out(r1));
    aes_subword sub1(.in(r1), .out(s1));
    aes_rcon con1(.round(4'd1), .out(c1));

    assign n1_0 = rout[0 +: 32] ^ s1 ^ c1;
    assign n1_1 = rout[32 +: 32] ^ n1_0;
    assign n1_2 = rout[64 +: 32] ^ n1_1;
    assign n1_3 = rout[96 +: 32] ^ n1_2;

    assign rout[128 +: 128] = {n1_3, n1_2, n1_1, n1_0};

    wire [31:0] r2;
    wire [31:0] s2;
    wire [31:0] c2;
    wire [31:0] n2_0;
    wire [31:0] n2_1;
    wire [31:0] n2_2;
    wire [31:0] n2_3;

    aes_rotword rot2(.in(rout[224 +: 32]), .out(r2));
    aes_subword sub2(.in(r2), .out(s2));
    aes_rcon con2(.round(4'd2), .out(c2));

    assign n2_0 = rout[128 +: 32] ^ s2 ^ c2;
    assign n2_1 = rout[160 +: 32] ^ n2_0;
    assign n2_2 = rout[192 +: 32] ^ n2_1;
    assign n2_3 = rout[224 +: 32] ^ n2_2;

    assign rout[256 +: 128] = {n2_3, n2_2, n2_1, n2_0};

    wire [31:0] r3;
    wire [31:0] s3;
    wire [31:0] c3;
    wire [31:0] n3_0;
    wire [31:0] n3_1;
    wire [31:0] n3_2;
    wire [31:0] n3_3;

    aes_rotword rot3(.in(rout[352 +: 32]), .out(r3));
    aes_subword sub3(.in(r3), .out(s3));
    aes_rcon con3(.round(4'd3), .out(c3));

    assign n3_0 = rout[256 +: 32] ^ s3 ^ c3;
    assign n3_1 = rout[288 +: 32] ^ n3_0;
    assign n3_2 = rout[320 +: 32] ^ n3_1;
    assign n3_3 = rout[352 +: 32] ^ n3_2;

    assign rout[384 +: 128] = {n3_3, n3_2, n3_1, n3_0};

    wire [31:0] r4;
    wire [31:0] s4;
    wire [31:0] c4;
    wire [31:0] n4_0;
    wire [31:0] n4_1;
    wire [31:0] n4_2;
    wire [31:0] n4_3;

    aes_rotword rot4(.in(rout[480 +: 32]), .out(r4));
    aes_subword sub4(.in(r4), .out(s4));
    aes_rcon con4(.round(4'd4), .out(c4));

    assign n4_0 = rout[384 +: 32] ^ s4 ^ c4;
    assign n4_1 = rout[416 +: 32] ^ n4_0;
    assign n4_2 = rout[448 +: 32] ^ n4_1;
    assign n4_3 = rout[480 +: 32] ^ n4_2;

    assign rout[512 +: 128] = {n4_3, n4_2, n4_1, n4_0};

    wire [31:0] r5;
    wire [31:0] s5;
    wire [31:0] c5;
    wire [31:0] n5_0;
    wire [31:0] n5_1;
    wire [31:0] n5_2;
    wire [31:0] n5_3;

    aes_rotword rot5(.in(rout[608 +: 32]), .out(r5));
    aes_subword sub5(.in(r5), .out(s5));
    aes_rcon con5(.round(4'd5), .out(c5));

    assign n5_0 = rout[512 +: 32] ^ s5 ^ c5;
    assign n5_1 = rout[544 +: 32] ^ n5_0;
    assign n5_2 = rout[576 +: 32] ^ n5_1;
    assign n5_3 = rout[608 +: 32] ^ n5_2;

    assign rout[640 +: 128] = {n5_3, n5_2, n5_1, n5_0};

    wire [31:0] r6;
    wire [31:0] s6;
    wire [31:0] c6;
    wire [31:0] n6_0;
    wire [31:0] n6_1;
    wire [31:0] n6_2;
    wire [31:0] n6_3;

    aes_rotword rot6(.in(rout[736 +: 32]), .out(r6));
    aes_subword sub6(.in(r6), .out(s6));
    aes_rcon con6(.round(4'd6), .out(c6));

    assign n6_0 = rout[640 +: 32] ^ s6 ^ c6;
    assign n6_1 = rout[672 +: 32] ^ n6_0;
    assign n6_2 = rout[704 +: 32] ^ n6_1;
    assign n6_3 = rout[736 +: 32] ^ n6_2;

    assign rout[768 +: 128] = {n6_3, n6_2, n6_1, n6_0};

    wire [31:0] r7;
    wire [31:0] s7;
    wire [31:0] c7;
    wire [31:0] n7_0;
    wire [31:0] n7_1;
    wire [31:0] n7_2;
    wire [31:0] n7_3;

    aes_rotword rot7(.in(rout[864 +: 32]), .out(r7));
    aes_subword sub7(.in(r7), .out(s7));
    aes_rcon con7(.round(4'd7), .out(c7));

    assign n7_0 = rout[768 +: 32] ^ s7 ^ c7;
    assign n7_1 = rout[800 +: 32] ^ n7_0;
    assign n7_2 = rout[832 +: 32] ^ n7_1;
    assign n7_3 = rout[864 +: 32] ^ n7_2;

    assign rout[896 +: 128] = {n7_3, n7_2, n7_1, n7_0};

    wire [31:0] r8;
    wire [31:0] s8;
    wire [31:0] c8;
    wire [31:0] n8_0;
    wire [31:0] n8_1;
    wire [31:0] n8_2;
    wire [31:0] n8_3;

    aes_rotword rot8(.in(rout[992 +: 32]), .out(r8));
    aes_subword sub8(.in(r8), .out(s8));
    aes_rcon con8(.round(4'd8), .out(c8));

    assign n8_0 = rout[896 +: 32] ^ s8 ^ c8;
    assign n8_1 = rout[928 +: 32] ^ n8_0;
    assign n8_2 = rout[960 +: 32] ^ n8_1;
    assign n8_3 = rout[992 +: 32] ^ n8_2;

    assign rout[1024 +: 128] = {n8_3, n8_2, n8_1, n8_0};

    wire [31:0] r9;
    wire [31:0] s9;
    wire [31:0] c9;
    wire [31:0] n9_0;
    wire [31:0] n9_1;
    wire [31:0] n9_2;
    wire [31:0] n9_3;

    aes_rotword rot9(.in(rout[1120 +: 32]), .out(r9));
    aes_subword sub9(.in(r9), .out(s9));
    aes_rcon con9(.round(4'd9), .out(c9));

    assign n9_0 = rout[1024 +: 32] ^ s9 ^ c9;
    assign n9_1 = rout[1056 +: 32] ^ n9_0;
    assign n9_2 = rout[1088 +: 32] ^ n9_1;
    assign n9_3 = rout[1120 +: 32] ^ n9_2;

    assign rout[1152 +: 128] = {n9_3, n9_2, n9_1, n9_0};

    wire [31:0] r10;
    wire [31:0] s10;
    wire [31:0] c10;
    wire [31:0] n10_0;
    wire [31:0] n10_1;
    wire [31:0] n10_2;
    wire [31:0] n10_3;

    aes_rotword rot10(.in(rout[1248 +: 32]), .out(r10));
    aes_subword sub10(.in(r10), .out(s10));
    aes_rcon con10(.round(4'd10), .out(c10));

    assign n10_0 = rout[1152 +: 32] ^ s10 ^ c10;
    assign n10_1 = rout[1184 +: 32] ^ n10_0;
    assign n10_2 = rout[1216 +: 32] ^ n10_1;
    assign n10_3 = rout[1248 +: 32] ^ n10_2;

    assign rout[1280 +: 128] = {n10_3, n10_2, n10_1, n10_0};
endmodule

/*
    wire [31:0] r{i};
    wire [31:0] s{i};
    wire [31:0] c{i};
    wire [31:0] n{i}_0;
    wire [31:0] n{i}_1;
    wire [31:0] n{i}_2;
    wire [31:0] n{i}_3;

    aes_rotword rot{i}(.in(rout[{(i-1)*128 + 96} +: 32]), .out(r{i}));
    aes_subword sub{i}(.in(r{i}), .out(s{i}));
    aes_rcon con{i}(.round(4'd{i}), .out(c{i}));

    assign n{i}_0 = rout[{(i-1)*128} +: 32] ^ s{i} ^ c{i};
    assign n{i}_1 = rout[{(i-1)*128 + 32} +: 32] ^ n{i}_0;
    assign n{i}_2 = rout[{(i-1)*128 + 64} +: 32] ^ n{i}_1;
    assign n{i}_3 = rout[{(i-1)*128 + 96} +: 32] ^ n{i}_2;

    assign rout[{i*128} +: 128] = {n{i}_3, n{i}_2, n{i}_1, n{i}_0};
*/