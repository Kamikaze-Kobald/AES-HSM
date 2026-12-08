module aes_keyexpansion(
    input wire [127:0] key,
    output wire [127:0] rkeys [0:10]
);
    assign rkeys[0] = key;

    wire [31:0] s1;
    wire [31:0] r1;
    wire [31:0] c1;

    aes_rotword rot1(.in(rkeys[0][31:0]), .out(r1));
    aes_subword sub1(.in(r1), .out(s1));
    aes_rcon con1(.round(1), .out(c1));

    wire [31:0] n10;
    wire [31:0] n11;
    wire [31:0] n12;
    wire [31:0] n13;

    assign n10 = rkeys[0][31:0] ^ s1 ^ c1;
    assign n11 = rkeys[0][63:32] ^ n10;
    assign n12 = rkeys[0][95:64] ^ n11;
    assign n13 = rkeys[0][127:96] ^ n12;

    assign rkeys[1] = {n13, n12, n11, n10};

    wire [31:0] s2;
    wire [31:0] r2;
    wire [31:0] c2;

    aes_rotword rot2(.in(rkeys[1][31:0]), .out(r2));
    aes_subword sub2(.in(r2), .out(s2));
    aes_rcon con2(.round(2), .out(c2));

    wire [31:0] n20;
    wire [31:0] n21;
    wire [31:0] n22;
    wire [31:0] n23;

    assign n20 = rkeys[1][31:0] ^ s2 ^ c2;
    assign n21 = rkeys[1][63:32] ^ n20;
    assign n22 = rkeys[1][95:64] ^ n21;
    assign n23 = rkeys[1][127:96] ^ n22;

    assign rkeys[2] = {n23, n22, n21, n20};

    wire [31:0] s3;
    wire [31:0] r3;
    wire [31:0] c3;

    aes_rotword rot3(.in(rkeys[2][31:0]), .out(r3));
    aes_subword sub3(.in(r3), .out(s3));
    aes_rcon con3(.round(3), .out(c3));

    wire [31:0] n30;
    wire [31:0] n31;
    wire [31:0] n32;
    wire [31:0] n33;

    assign n30 = rkeys[2][31:0] ^ s3 ^ c3;
    assign n31 = rkeys[2][63:32] ^ n30;
    assign n32 = rkeys[2][95:64] ^ n31;
    assign n33 = rkeys[2][127:96] ^ n32;

    assign rkeys[3] = {n33, n32, n31, n30};

    wire [31:0] s4;
    wire [31:0] r4;
    wire [31:0] c4;

    aes_rotword rot4(.in(rkeys[3][31:0]), .out(r4));
    aes_subword sub4(.in(r4), .out(s4));
    aes_rcon con4(.round(4), .out(c4));

    wire [31:0] n40;
    wire [31:0] n41;
    wire [31:0] n42;
    wire [31:0] n43;

    assign n40 = rkeys[3][31:0] ^ s4 ^ c4;
    assign n41 = rkeys[3][63:32] ^ n40;
    assign n42 = rkeys[3][95:64] ^ n41;
    assign n43 = rkeys[3][127:96] ^ n42;

    assign rkeys[4] = {n43, n42, n41, n40};

    wire [31:0] s5;
    wire [31:0] r5;
    wire [31:0] c5;

    aes_rotword rot5(.in(rkeys[4][31:0]), .out(r5));
    aes_subword sub5(.in(r5), .out(s5));
    aes_rcon con5(.round(5), .out(c5));

    wire [31:0] n50;
    wire [31:0] n51;
    wire [31:0] n52;
    wire [31:0] n53;

    assign n50 = rkeys[4][31:0] ^ s5 ^ c5;
    assign n51 = rkeys[4][63:32] ^ n50;
    assign n52 = rkeys[4][95:64] ^ n51;
    assign n53 = rkeys[4][127:96] ^ n52;

    assign rkeys[5] = {n53, n52, n51, n50};

    wire [31:0] s6;
    wire [31:0] r6;
    wire [31:0] c6;

    aes_rotword rot6(.in(rkeys[5][31:0]), .out(r6));
    aes_subword sub6(.in(r6), .out(s6));
    aes_rcon con6(.round(6), .out(c6));

    wire [31:0] n60;
    wire [31:0] n61;
    wire [31:0] n62;
    wire [31:0] n63;

    assign n60 = rkeys[5][31:0] ^ s6 ^ c6;
    assign n61 = rkeys[5][63:32] ^ n60;
    assign n62 = rkeys[5][95:64] ^ n61;
    assign n63 = rkeys[5][127:96] ^ n62;

    assign rkeys[6] = {n63, n62, n61, n60};

    wire [31:0] s7;
    wire [31:0] r7;
    wire [31:0] c7;

    aes_rotword rot7(.in(rkeys[6][31:0]), .out(r7));
    aes_subword sub7(.in(r7), .out(s7));
    aes_rcon con7(.round(7), .out(c7));

    wire [31:0] n70;
    wire [31:0] n71;
    wire [31:0] n72;
    wire [31:0] n73;

    assign n70 = rkeys[6][31:0] ^ s7 ^ c7;
    assign n71 = rkeys[6][63:32] ^ n70;
    assign n72 = rkeys[6][95:64] ^ n71;
    assign n73 = rkeys[6][127:96] ^ n72;

    assign rkeys[7] = {n73, n72, n71, n70};

    wire [31:0] s8;
    wire [31:0] r8;
    wire [31:0] c8;

    aes_rotword rot8(.in(rkeys[7][31:0]), .out(r8));
    aes_subword sub8(.in(r8), .out(s8));
    aes_rcon con8(.round(8), .out(c8));

    wire [31:0] n80;
    wire [31:0] n81;
    wire [31:0] n82;
    wire [31:0] n83;

    assign n80 = rkeys[7][31:0] ^ s8 ^ c8;
    assign n81 = rkeys[7][63:32] ^ n80;
    assign n82 = rkeys[7][95:64] ^ n81;
    assign n83 = rkeys[7][127:96] ^ n82;

    assign rkeys[8] = {n83, n82, n81, n80};

    wire [31:0] s9;
    wire [31:0] r9;
    wire [31:0] c9;

    aes_rotword rot9(.in(rkeys[8][31:0]), .out(r9));
    aes_subword sub9(.in(r9), .out(s9));
    aes_rcon con9(.round(9), .out(c9));

    wire [31:0] n90;
    wire [31:0] n91;
    wire [31:0] n92;
    wire [31:0] n93;

    assign n90 = rkeys[8][31:0] ^ s9 ^ c9;
    assign n91 = rkeys[8][63:32] ^ n90;
    assign n92 = rkeys[8][95:64] ^ n91;
    assign n93 = rkeys[8][127:96] ^ n92;

    assign rkeys[9] = {n93, n92, n91, n90};

    wire [31:0] s10;
    wire [31:0] r10;
    wire [31:0] c10;

    aes_rotword rot10(.in(rkeys[9][31:0]), .out(r10));
    aes_subword sub10(.in(r10), .out(s10));
    aes_rcon con10(.round(10), .out(c10));

    wire [31:0] n100;
    wire [31:0] n101;
    wire [31:0] n102;
    wire [31:0] n103;

    assign n100 = rkeys[9][31:0] ^ s10 ^ c10;
    assign n101 = rkeys[9][63:32] ^ n100;
    assign n102 = rkeys[9][95:64] ^ n101;
    assign n103 = rkeys[9][127:96] ^ n102;

    assign rkeys[10] = {n103, n102, n101, n100};

endmodule