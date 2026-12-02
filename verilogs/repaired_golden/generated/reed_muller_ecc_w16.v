// Repaired Systematic Reed-Muller RM(2,5) codec for DATA_WIDTH=16 (N=32, d_min=8, t=3)
// Architecture: 1-cycle Systematic G=[I|P^T] Encoder + Reed (1954) Majority-Logic Peeling Decoder
// Regenerate: /usr/bin/python3 src/generate_rm_repaired_verilog.py

module reed_muller_ecc_w16 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [15:0]    data_in,
    input  wire [31:0]    codeword_in,
    output reg  [31:0]    codeword_out,
    output reg  [15:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    // Combinational Systematic Encoder: {parity_out, data_in}
    wire [15:0] parity_out;
    assign parity_out[0] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6];
    assign parity_out[1] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[7] ^ data_in[8] ^ data_in[9];
    assign parity_out[2] = data_in[0] ^ data_in[1] ^ data_in[4] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[10];
    assign parity_out[3] = data_in[0] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[9] ^ data_in[10];
    assign parity_out[4] = data_in[0] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10];
    assign parity_out[5] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[11] ^ data_in[12] ^ data_in[13];
    assign parity_out[6] = data_in[0] ^ data_in[1] ^ data_in[4] ^ data_in[5] ^ data_in[11] ^ data_in[12] ^ data_in[14];
    assign parity_out[7] = data_in[0] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[11] ^ data_in[13] ^ data_in[14];
    assign parity_out[8] = data_in[0] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[12] ^ data_in[13] ^ data_in[14];
    assign parity_out[9] = data_in[0] ^ data_in[1] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[12] ^ data_in[15];
    assign parity_out[10] = data_in[0] ^ data_in[2] ^ data_in[7] ^ data_in[9] ^ data_in[11] ^ data_in[13] ^ data_in[15];
    assign parity_out[11] = data_in[0] ^ data_in[3] ^ data_in[8] ^ data_in[9] ^ data_in[12] ^ data_in[13] ^ data_in[15];
    assign parity_out[12] = data_in[0] ^ data_in[4] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[14] ^ data_in[15];
    assign parity_out[13] = data_in[0] ^ data_in[5] ^ data_in[8] ^ data_in[10] ^ data_in[12] ^ data_in[14] ^ data_in[15];
    assign parity_out[14] = data_in[0] ^ data_in[6] ^ data_in[9] ^ data_in[10] ^ data_in[13] ^ data_in[14] ^ data_in[15];
    assign parity_out[15] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[15];

    // Permute systematic codeword_in to standard RM hypercube coordinates 0..N-1
    wire [31:0] rx_std;
    assign rx_std[0] = codeword_in[0];
    assign rx_std[1] = codeword_in[1];
    assign rx_std[2] = codeword_in[2];
    assign rx_std[3] = codeword_in[3];
    assign rx_std[4] = codeword_in[4];
    assign rx_std[5] = codeword_in[5];
    assign rx_std[6] = codeword_in[6];
    assign rx_std[8] = codeword_in[7];
    assign rx_std[9] = codeword_in[8];
    assign rx_std[10] = codeword_in[9];
    assign rx_std[12] = codeword_in[10];
    assign rx_std[16] = codeword_in[11];
    assign rx_std[17] = codeword_in[12];
    assign rx_std[18] = codeword_in[13];
    assign rx_std[20] = codeword_in[14];
    assign rx_std[24] = codeword_in[15];
    assign rx_std[7] = codeword_in[16];
    assign rx_std[11] = codeword_in[17];
    assign rx_std[13] = codeword_in[18];
    assign rx_std[14] = codeword_in[19];
    assign rx_std[15] = codeword_in[20];
    assign rx_std[19] = codeword_in[21];
    assign rx_std[21] = codeword_in[22];
    assign rx_std[22] = codeword_in[23];
    assign rx_std[23] = codeword_in[24];
    assign rx_std[25] = codeword_in[25];
    assign rx_std[26] = codeword_in[26];
    assign rx_std[27] = codeword_in[27];
    assign rx_std[28] = codeword_in[28];
    assign rx_std[29] = codeword_in[29];
    assign rx_std[30] = codeword_in[30];
    assign rx_std[31] = codeword_in[31];

    // Reed Majority-Logic Peeling across degrees 2 down to 0
    wire [31:0] work_2 = rx_std;
    // --- Degree 2: 10 monomial(s), 8 disjoint checksums each (vote > 4) ---
    wire chk_m6_0 = work_2[0] ^ work_2[1] ^ work_2[2] ^ work_2[3];
    wire chk_m6_1 = work_2[4] ^ work_2[5] ^ work_2[6] ^ work_2[7];
    wire chk_m6_2 = work_2[8] ^ work_2[9] ^ work_2[10] ^ work_2[11];
    wire chk_m6_3 = work_2[12] ^ work_2[13] ^ work_2[14] ^ work_2[15];
    wire chk_m6_4 = work_2[16] ^ work_2[17] ^ work_2[18] ^ work_2[19];
    wire chk_m6_5 = work_2[20] ^ work_2[21] ^ work_2[22] ^ work_2[23];
    wire chk_m6_6 = work_2[24] ^ work_2[25] ^ work_2[26] ^ work_2[27];
    wire chk_m6_7 = work_2[28] ^ work_2[29] ^ work_2[30] ^ work_2[31];
    wire [3:0] sum_m6 = {3'd0, chk_m6_0} + {3'd0, chk_m6_1} + {3'd0, chk_m6_2} + {3'd0, chk_m6_3} + {3'd0, chk_m6_4} + {3'd0, chk_m6_5} + {3'd0, chk_m6_6} + {3'd0, chk_m6_7};
    wire vote_m6 = (sum_m6 > 4'd4);
    wire chk_m7_0 = work_2[0] ^ work_2[1] ^ work_2[4] ^ work_2[5];
    wire chk_m7_1 = work_2[2] ^ work_2[3] ^ work_2[6] ^ work_2[7];
    wire chk_m7_2 = work_2[8] ^ work_2[9] ^ work_2[12] ^ work_2[13];
    wire chk_m7_3 = work_2[10] ^ work_2[11] ^ work_2[14] ^ work_2[15];
    wire chk_m7_4 = work_2[16] ^ work_2[17] ^ work_2[20] ^ work_2[21];
    wire chk_m7_5 = work_2[18] ^ work_2[19] ^ work_2[22] ^ work_2[23];
    wire chk_m7_6 = work_2[24] ^ work_2[25] ^ work_2[28] ^ work_2[29];
    wire chk_m7_7 = work_2[26] ^ work_2[27] ^ work_2[30] ^ work_2[31];
    wire [3:0] sum_m7 = {3'd0, chk_m7_0} + {3'd0, chk_m7_1} + {3'd0, chk_m7_2} + {3'd0, chk_m7_3} + {3'd0, chk_m7_4} + {3'd0, chk_m7_5} + {3'd0, chk_m7_6} + {3'd0, chk_m7_7};
    wire vote_m7 = (sum_m7 > 4'd4);
    wire chk_m8_0 = work_2[0] ^ work_2[2] ^ work_2[4] ^ work_2[6];
    wire chk_m8_1 = work_2[1] ^ work_2[3] ^ work_2[5] ^ work_2[7];
    wire chk_m8_2 = work_2[8] ^ work_2[10] ^ work_2[12] ^ work_2[14];
    wire chk_m8_3 = work_2[9] ^ work_2[11] ^ work_2[13] ^ work_2[15];
    wire chk_m8_4 = work_2[16] ^ work_2[18] ^ work_2[20] ^ work_2[22];
    wire chk_m8_5 = work_2[17] ^ work_2[19] ^ work_2[21] ^ work_2[23];
    wire chk_m8_6 = work_2[24] ^ work_2[26] ^ work_2[28] ^ work_2[30];
    wire chk_m8_7 = work_2[25] ^ work_2[27] ^ work_2[29] ^ work_2[31];
    wire [3:0] sum_m8 = {3'd0, chk_m8_0} + {3'd0, chk_m8_1} + {3'd0, chk_m8_2} + {3'd0, chk_m8_3} + {3'd0, chk_m8_4} + {3'd0, chk_m8_5} + {3'd0, chk_m8_6} + {3'd0, chk_m8_7};
    wire vote_m8 = (sum_m8 > 4'd4);
    wire chk_m9_0 = work_2[0] ^ work_2[1] ^ work_2[8] ^ work_2[9];
    wire chk_m9_1 = work_2[2] ^ work_2[3] ^ work_2[10] ^ work_2[11];
    wire chk_m9_2 = work_2[4] ^ work_2[5] ^ work_2[12] ^ work_2[13];
    wire chk_m9_3 = work_2[6] ^ work_2[7] ^ work_2[14] ^ work_2[15];
    wire chk_m9_4 = work_2[16] ^ work_2[17] ^ work_2[24] ^ work_2[25];
    wire chk_m9_5 = work_2[18] ^ work_2[19] ^ work_2[26] ^ work_2[27];
    wire chk_m9_6 = work_2[20] ^ work_2[21] ^ work_2[28] ^ work_2[29];
    wire chk_m9_7 = work_2[22] ^ work_2[23] ^ work_2[30] ^ work_2[31];
    wire [3:0] sum_m9 = {3'd0, chk_m9_0} + {3'd0, chk_m9_1} + {3'd0, chk_m9_2} + {3'd0, chk_m9_3} + {3'd0, chk_m9_4} + {3'd0, chk_m9_5} + {3'd0, chk_m9_6} + {3'd0, chk_m9_7};
    wire vote_m9 = (sum_m9 > 4'd4);
    wire chk_m10_0 = work_2[0] ^ work_2[2] ^ work_2[8] ^ work_2[10];
    wire chk_m10_1 = work_2[1] ^ work_2[3] ^ work_2[9] ^ work_2[11];
    wire chk_m10_2 = work_2[4] ^ work_2[6] ^ work_2[12] ^ work_2[14];
    wire chk_m10_3 = work_2[5] ^ work_2[7] ^ work_2[13] ^ work_2[15];
    wire chk_m10_4 = work_2[16] ^ work_2[18] ^ work_2[24] ^ work_2[26];
    wire chk_m10_5 = work_2[17] ^ work_2[19] ^ work_2[25] ^ work_2[27];
    wire chk_m10_6 = work_2[20] ^ work_2[22] ^ work_2[28] ^ work_2[30];
    wire chk_m10_7 = work_2[21] ^ work_2[23] ^ work_2[29] ^ work_2[31];
    wire [3:0] sum_m10 = {3'd0, chk_m10_0} + {3'd0, chk_m10_1} + {3'd0, chk_m10_2} + {3'd0, chk_m10_3} + {3'd0, chk_m10_4} + {3'd0, chk_m10_5} + {3'd0, chk_m10_6} + {3'd0, chk_m10_7};
    wire vote_m10 = (sum_m10 > 4'd4);
    wire chk_m11_0 = work_2[0] ^ work_2[4] ^ work_2[8] ^ work_2[12];
    wire chk_m11_1 = work_2[1] ^ work_2[5] ^ work_2[9] ^ work_2[13];
    wire chk_m11_2 = work_2[2] ^ work_2[6] ^ work_2[10] ^ work_2[14];
    wire chk_m11_3 = work_2[3] ^ work_2[7] ^ work_2[11] ^ work_2[15];
    wire chk_m11_4 = work_2[16] ^ work_2[20] ^ work_2[24] ^ work_2[28];
    wire chk_m11_5 = work_2[17] ^ work_2[21] ^ work_2[25] ^ work_2[29];
    wire chk_m11_6 = work_2[18] ^ work_2[22] ^ work_2[26] ^ work_2[30];
    wire chk_m11_7 = work_2[19] ^ work_2[23] ^ work_2[27] ^ work_2[31];
    wire [3:0] sum_m11 = {3'd0, chk_m11_0} + {3'd0, chk_m11_1} + {3'd0, chk_m11_2} + {3'd0, chk_m11_3} + {3'd0, chk_m11_4} + {3'd0, chk_m11_5} + {3'd0, chk_m11_6} + {3'd0, chk_m11_7};
    wire vote_m11 = (sum_m11 > 4'd4);
    wire chk_m12_0 = work_2[0] ^ work_2[1] ^ work_2[16] ^ work_2[17];
    wire chk_m12_1 = work_2[2] ^ work_2[3] ^ work_2[18] ^ work_2[19];
    wire chk_m12_2 = work_2[4] ^ work_2[5] ^ work_2[20] ^ work_2[21];
    wire chk_m12_3 = work_2[6] ^ work_2[7] ^ work_2[22] ^ work_2[23];
    wire chk_m12_4 = work_2[8] ^ work_2[9] ^ work_2[24] ^ work_2[25];
    wire chk_m12_5 = work_2[10] ^ work_2[11] ^ work_2[26] ^ work_2[27];
    wire chk_m12_6 = work_2[12] ^ work_2[13] ^ work_2[28] ^ work_2[29];
    wire chk_m12_7 = work_2[14] ^ work_2[15] ^ work_2[30] ^ work_2[31];
    wire [3:0] sum_m12 = {3'd0, chk_m12_0} + {3'd0, chk_m12_1} + {3'd0, chk_m12_2} + {3'd0, chk_m12_3} + {3'd0, chk_m12_4} + {3'd0, chk_m12_5} + {3'd0, chk_m12_6} + {3'd0, chk_m12_7};
    wire vote_m12 = (sum_m12 > 4'd4);
    wire chk_m13_0 = work_2[0] ^ work_2[2] ^ work_2[16] ^ work_2[18];
    wire chk_m13_1 = work_2[1] ^ work_2[3] ^ work_2[17] ^ work_2[19];
    wire chk_m13_2 = work_2[4] ^ work_2[6] ^ work_2[20] ^ work_2[22];
    wire chk_m13_3 = work_2[5] ^ work_2[7] ^ work_2[21] ^ work_2[23];
    wire chk_m13_4 = work_2[8] ^ work_2[10] ^ work_2[24] ^ work_2[26];
    wire chk_m13_5 = work_2[9] ^ work_2[11] ^ work_2[25] ^ work_2[27];
    wire chk_m13_6 = work_2[12] ^ work_2[14] ^ work_2[28] ^ work_2[30];
    wire chk_m13_7 = work_2[13] ^ work_2[15] ^ work_2[29] ^ work_2[31];
    wire [3:0] sum_m13 = {3'd0, chk_m13_0} + {3'd0, chk_m13_1} + {3'd0, chk_m13_2} + {3'd0, chk_m13_3} + {3'd0, chk_m13_4} + {3'd0, chk_m13_5} + {3'd0, chk_m13_6} + {3'd0, chk_m13_7};
    wire vote_m13 = (sum_m13 > 4'd4);
    wire chk_m14_0 = work_2[0] ^ work_2[4] ^ work_2[16] ^ work_2[20];
    wire chk_m14_1 = work_2[1] ^ work_2[5] ^ work_2[17] ^ work_2[21];
    wire chk_m14_2 = work_2[2] ^ work_2[6] ^ work_2[18] ^ work_2[22];
    wire chk_m14_3 = work_2[3] ^ work_2[7] ^ work_2[19] ^ work_2[23];
    wire chk_m14_4 = work_2[8] ^ work_2[12] ^ work_2[24] ^ work_2[28];
    wire chk_m14_5 = work_2[9] ^ work_2[13] ^ work_2[25] ^ work_2[29];
    wire chk_m14_6 = work_2[10] ^ work_2[14] ^ work_2[26] ^ work_2[30];
    wire chk_m14_7 = work_2[11] ^ work_2[15] ^ work_2[27] ^ work_2[31];
    wire [3:0] sum_m14 = {3'd0, chk_m14_0} + {3'd0, chk_m14_1} + {3'd0, chk_m14_2} + {3'd0, chk_m14_3} + {3'd0, chk_m14_4} + {3'd0, chk_m14_5} + {3'd0, chk_m14_6} + {3'd0, chk_m14_7};
    wire vote_m14 = (sum_m14 > 4'd4);
    wire chk_m15_0 = work_2[0] ^ work_2[8] ^ work_2[16] ^ work_2[24];
    wire chk_m15_1 = work_2[1] ^ work_2[9] ^ work_2[17] ^ work_2[25];
    wire chk_m15_2 = work_2[2] ^ work_2[10] ^ work_2[18] ^ work_2[26];
    wire chk_m15_3 = work_2[3] ^ work_2[11] ^ work_2[19] ^ work_2[27];
    wire chk_m15_4 = work_2[4] ^ work_2[12] ^ work_2[20] ^ work_2[28];
    wire chk_m15_5 = work_2[5] ^ work_2[13] ^ work_2[21] ^ work_2[29];
    wire chk_m15_6 = work_2[6] ^ work_2[14] ^ work_2[22] ^ work_2[30];
    wire chk_m15_7 = work_2[7] ^ work_2[15] ^ work_2[23] ^ work_2[31];
    wire [3:0] sum_m15 = {3'd0, chk_m15_0} + {3'd0, chk_m15_1} + {3'd0, chk_m15_2} + {3'd0, chk_m15_3} + {3'd0, chk_m15_4} + {3'd0, chk_m15_5} + {3'd0, chk_m15_6} + {3'd0, chk_m15_7};
    wire vote_m15 = (sum_m15 > 4'd4);
    wire [31:0] work_1;
    assign work_1[0] = work_2[0];
    assign work_1[1] = work_2[1];
    assign work_1[2] = work_2[2];
    assign work_1[3] = work_2[3] ^ vote_m6;
    assign work_1[4] = work_2[4];
    assign work_1[5] = work_2[5] ^ vote_m7;
    assign work_1[6] = work_2[6] ^ vote_m8;
    assign work_1[7] = work_2[7] ^ vote_m6 ^ vote_m7 ^ vote_m8;
    assign work_1[8] = work_2[8];
    assign work_1[9] = work_2[9] ^ vote_m9;
    assign work_1[10] = work_2[10] ^ vote_m10;
    assign work_1[11] = work_2[11] ^ vote_m6 ^ vote_m9 ^ vote_m10;
    assign work_1[12] = work_2[12] ^ vote_m11;
    assign work_1[13] = work_2[13] ^ vote_m7 ^ vote_m9 ^ vote_m11;
    assign work_1[14] = work_2[14] ^ vote_m8 ^ vote_m10 ^ vote_m11;
    assign work_1[15] = work_2[15] ^ vote_m6 ^ vote_m7 ^ vote_m8 ^ vote_m9 ^ vote_m10 ^ vote_m11;
    assign work_1[16] = work_2[16];
    assign work_1[17] = work_2[17] ^ vote_m12;
    assign work_1[18] = work_2[18] ^ vote_m13;
    assign work_1[19] = work_2[19] ^ vote_m6 ^ vote_m12 ^ vote_m13;
    assign work_1[20] = work_2[20] ^ vote_m14;
    assign work_1[21] = work_2[21] ^ vote_m7 ^ vote_m12 ^ vote_m14;
    assign work_1[22] = work_2[22] ^ vote_m8 ^ vote_m13 ^ vote_m14;
    assign work_1[23] = work_2[23] ^ vote_m6 ^ vote_m7 ^ vote_m8 ^ vote_m12 ^ vote_m13 ^ vote_m14;
    assign work_1[24] = work_2[24] ^ vote_m15;
    assign work_1[25] = work_2[25] ^ vote_m9 ^ vote_m12 ^ vote_m15;
    assign work_1[26] = work_2[26] ^ vote_m10 ^ vote_m13 ^ vote_m15;
    assign work_1[27] = work_2[27] ^ vote_m6 ^ vote_m9 ^ vote_m10 ^ vote_m12 ^ vote_m13 ^ vote_m15;
    assign work_1[28] = work_2[28] ^ vote_m11 ^ vote_m14 ^ vote_m15;
    assign work_1[29] = work_2[29] ^ vote_m7 ^ vote_m9 ^ vote_m11 ^ vote_m12 ^ vote_m14 ^ vote_m15;
    assign work_1[30] = work_2[30] ^ vote_m8 ^ vote_m10 ^ vote_m11 ^ vote_m13 ^ vote_m14 ^ vote_m15;
    assign work_1[31] = work_2[31] ^ vote_m6 ^ vote_m7 ^ vote_m8 ^ vote_m9 ^ vote_m10 ^ vote_m11 ^ vote_m12 ^ vote_m13 ^ vote_m14 ^ vote_m15;

    // --- Degree 1: 5 monomial(s), 16 disjoint checksums each (vote > 8) ---
    wire chk_m1_0 = work_1[0] ^ work_1[1];
    wire chk_m1_1 = work_1[2] ^ work_1[3];
    wire chk_m1_2 = work_1[4] ^ work_1[5];
    wire chk_m1_3 = work_1[6] ^ work_1[7];
    wire chk_m1_4 = work_1[8] ^ work_1[9];
    wire chk_m1_5 = work_1[10] ^ work_1[11];
    wire chk_m1_6 = work_1[12] ^ work_1[13];
    wire chk_m1_7 = work_1[14] ^ work_1[15];
    wire chk_m1_8 = work_1[16] ^ work_1[17];
    wire chk_m1_9 = work_1[18] ^ work_1[19];
    wire chk_m1_10 = work_1[20] ^ work_1[21];
    wire chk_m1_11 = work_1[22] ^ work_1[23];
    wire chk_m1_12 = work_1[24] ^ work_1[25];
    wire chk_m1_13 = work_1[26] ^ work_1[27];
    wire chk_m1_14 = work_1[28] ^ work_1[29];
    wire chk_m1_15 = work_1[30] ^ work_1[31];
    wire [4:0] sum_m1 = {4'd0, chk_m1_0} + {4'd0, chk_m1_1} + {4'd0, chk_m1_2} + {4'd0, chk_m1_3} + {4'd0, chk_m1_4} + {4'd0, chk_m1_5} + {4'd0, chk_m1_6} + {4'd0, chk_m1_7} + {4'd0, chk_m1_8} + {4'd0, chk_m1_9} + {4'd0, chk_m1_10} + {4'd0, chk_m1_11} + {4'd0, chk_m1_12} + {4'd0, chk_m1_13} + {4'd0, chk_m1_14} + {4'd0, chk_m1_15};
    wire vote_m1 = (sum_m1 > 5'd8);
    wire chk_m2_0 = work_1[0] ^ work_1[2];
    wire chk_m2_1 = work_1[1] ^ work_1[3];
    wire chk_m2_2 = work_1[4] ^ work_1[6];
    wire chk_m2_3 = work_1[5] ^ work_1[7];
    wire chk_m2_4 = work_1[8] ^ work_1[10];
    wire chk_m2_5 = work_1[9] ^ work_1[11];
    wire chk_m2_6 = work_1[12] ^ work_1[14];
    wire chk_m2_7 = work_1[13] ^ work_1[15];
    wire chk_m2_8 = work_1[16] ^ work_1[18];
    wire chk_m2_9 = work_1[17] ^ work_1[19];
    wire chk_m2_10 = work_1[20] ^ work_1[22];
    wire chk_m2_11 = work_1[21] ^ work_1[23];
    wire chk_m2_12 = work_1[24] ^ work_1[26];
    wire chk_m2_13 = work_1[25] ^ work_1[27];
    wire chk_m2_14 = work_1[28] ^ work_1[30];
    wire chk_m2_15 = work_1[29] ^ work_1[31];
    wire [4:0] sum_m2 = {4'd0, chk_m2_0} + {4'd0, chk_m2_1} + {4'd0, chk_m2_2} + {4'd0, chk_m2_3} + {4'd0, chk_m2_4} + {4'd0, chk_m2_5} + {4'd0, chk_m2_6} + {4'd0, chk_m2_7} + {4'd0, chk_m2_8} + {4'd0, chk_m2_9} + {4'd0, chk_m2_10} + {4'd0, chk_m2_11} + {4'd0, chk_m2_12} + {4'd0, chk_m2_13} + {4'd0, chk_m2_14} + {4'd0, chk_m2_15};
    wire vote_m2 = (sum_m2 > 5'd8);
    wire chk_m3_0 = work_1[0] ^ work_1[4];
    wire chk_m3_1 = work_1[1] ^ work_1[5];
    wire chk_m3_2 = work_1[2] ^ work_1[6];
    wire chk_m3_3 = work_1[3] ^ work_1[7];
    wire chk_m3_4 = work_1[8] ^ work_1[12];
    wire chk_m3_5 = work_1[9] ^ work_1[13];
    wire chk_m3_6 = work_1[10] ^ work_1[14];
    wire chk_m3_7 = work_1[11] ^ work_1[15];
    wire chk_m3_8 = work_1[16] ^ work_1[20];
    wire chk_m3_9 = work_1[17] ^ work_1[21];
    wire chk_m3_10 = work_1[18] ^ work_1[22];
    wire chk_m3_11 = work_1[19] ^ work_1[23];
    wire chk_m3_12 = work_1[24] ^ work_1[28];
    wire chk_m3_13 = work_1[25] ^ work_1[29];
    wire chk_m3_14 = work_1[26] ^ work_1[30];
    wire chk_m3_15 = work_1[27] ^ work_1[31];
    wire [4:0] sum_m3 = {4'd0, chk_m3_0} + {4'd0, chk_m3_1} + {4'd0, chk_m3_2} + {4'd0, chk_m3_3} + {4'd0, chk_m3_4} + {4'd0, chk_m3_5} + {4'd0, chk_m3_6} + {4'd0, chk_m3_7} + {4'd0, chk_m3_8} + {4'd0, chk_m3_9} + {4'd0, chk_m3_10} + {4'd0, chk_m3_11} + {4'd0, chk_m3_12} + {4'd0, chk_m3_13} + {4'd0, chk_m3_14} + {4'd0, chk_m3_15};
    wire vote_m3 = (sum_m3 > 5'd8);
    wire chk_m4_0 = work_1[0] ^ work_1[8];
    wire chk_m4_1 = work_1[1] ^ work_1[9];
    wire chk_m4_2 = work_1[2] ^ work_1[10];
    wire chk_m4_3 = work_1[3] ^ work_1[11];
    wire chk_m4_4 = work_1[4] ^ work_1[12];
    wire chk_m4_5 = work_1[5] ^ work_1[13];
    wire chk_m4_6 = work_1[6] ^ work_1[14];
    wire chk_m4_7 = work_1[7] ^ work_1[15];
    wire chk_m4_8 = work_1[16] ^ work_1[24];
    wire chk_m4_9 = work_1[17] ^ work_1[25];
    wire chk_m4_10 = work_1[18] ^ work_1[26];
    wire chk_m4_11 = work_1[19] ^ work_1[27];
    wire chk_m4_12 = work_1[20] ^ work_1[28];
    wire chk_m4_13 = work_1[21] ^ work_1[29];
    wire chk_m4_14 = work_1[22] ^ work_1[30];
    wire chk_m4_15 = work_1[23] ^ work_1[31];
    wire [4:0] sum_m4 = {4'd0, chk_m4_0} + {4'd0, chk_m4_1} + {4'd0, chk_m4_2} + {4'd0, chk_m4_3} + {4'd0, chk_m4_4} + {4'd0, chk_m4_5} + {4'd0, chk_m4_6} + {4'd0, chk_m4_7} + {4'd0, chk_m4_8} + {4'd0, chk_m4_9} + {4'd0, chk_m4_10} + {4'd0, chk_m4_11} + {4'd0, chk_m4_12} + {4'd0, chk_m4_13} + {4'd0, chk_m4_14} + {4'd0, chk_m4_15};
    wire vote_m4 = (sum_m4 > 5'd8);
    wire chk_m5_0 = work_1[0] ^ work_1[16];
    wire chk_m5_1 = work_1[1] ^ work_1[17];
    wire chk_m5_2 = work_1[2] ^ work_1[18];
    wire chk_m5_3 = work_1[3] ^ work_1[19];
    wire chk_m5_4 = work_1[4] ^ work_1[20];
    wire chk_m5_5 = work_1[5] ^ work_1[21];
    wire chk_m5_6 = work_1[6] ^ work_1[22];
    wire chk_m5_7 = work_1[7] ^ work_1[23];
    wire chk_m5_8 = work_1[8] ^ work_1[24];
    wire chk_m5_9 = work_1[9] ^ work_1[25];
    wire chk_m5_10 = work_1[10] ^ work_1[26];
    wire chk_m5_11 = work_1[11] ^ work_1[27];
    wire chk_m5_12 = work_1[12] ^ work_1[28];
    wire chk_m5_13 = work_1[13] ^ work_1[29];
    wire chk_m5_14 = work_1[14] ^ work_1[30];
    wire chk_m5_15 = work_1[15] ^ work_1[31];
    wire [4:0] sum_m5 = {4'd0, chk_m5_0} + {4'd0, chk_m5_1} + {4'd0, chk_m5_2} + {4'd0, chk_m5_3} + {4'd0, chk_m5_4} + {4'd0, chk_m5_5} + {4'd0, chk_m5_6} + {4'd0, chk_m5_7} + {4'd0, chk_m5_8} + {4'd0, chk_m5_9} + {4'd0, chk_m5_10} + {4'd0, chk_m5_11} + {4'd0, chk_m5_12} + {4'd0, chk_m5_13} + {4'd0, chk_m5_14} + {4'd0, chk_m5_15};
    wire vote_m5 = (sum_m5 > 5'd8);
    wire [31:0] work_0;
    assign work_0[0] = work_1[0];
    assign work_0[1] = work_1[1] ^ vote_m1;
    assign work_0[2] = work_1[2] ^ vote_m2;
    assign work_0[3] = work_1[3] ^ vote_m1 ^ vote_m2;
    assign work_0[4] = work_1[4] ^ vote_m3;
    assign work_0[5] = work_1[5] ^ vote_m1 ^ vote_m3;
    assign work_0[6] = work_1[6] ^ vote_m2 ^ vote_m3;
    assign work_0[7] = work_1[7] ^ vote_m1 ^ vote_m2 ^ vote_m3;
    assign work_0[8] = work_1[8] ^ vote_m4;
    assign work_0[9] = work_1[9] ^ vote_m1 ^ vote_m4;
    assign work_0[10] = work_1[10] ^ vote_m2 ^ vote_m4;
    assign work_0[11] = work_1[11] ^ vote_m1 ^ vote_m2 ^ vote_m4;
    assign work_0[12] = work_1[12] ^ vote_m3 ^ vote_m4;
    assign work_0[13] = work_1[13] ^ vote_m1 ^ vote_m3 ^ vote_m4;
    assign work_0[14] = work_1[14] ^ vote_m2 ^ vote_m3 ^ vote_m4;
    assign work_0[15] = work_1[15] ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m4;
    assign work_0[16] = work_1[16] ^ vote_m5;
    assign work_0[17] = work_1[17] ^ vote_m1 ^ vote_m5;
    assign work_0[18] = work_1[18] ^ vote_m2 ^ vote_m5;
    assign work_0[19] = work_1[19] ^ vote_m1 ^ vote_m2 ^ vote_m5;
    assign work_0[20] = work_1[20] ^ vote_m3 ^ vote_m5;
    assign work_0[21] = work_1[21] ^ vote_m1 ^ vote_m3 ^ vote_m5;
    assign work_0[22] = work_1[22] ^ vote_m2 ^ vote_m3 ^ vote_m5;
    assign work_0[23] = work_1[23] ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m5;
    assign work_0[24] = work_1[24] ^ vote_m4 ^ vote_m5;
    assign work_0[25] = work_1[25] ^ vote_m1 ^ vote_m4 ^ vote_m5;
    assign work_0[26] = work_1[26] ^ vote_m2 ^ vote_m4 ^ vote_m5;
    assign work_0[27] = work_1[27] ^ vote_m1 ^ vote_m2 ^ vote_m4 ^ vote_m5;
    assign work_0[28] = work_1[28] ^ vote_m3 ^ vote_m4 ^ vote_m5;
    assign work_0[29] = work_1[29] ^ vote_m1 ^ vote_m3 ^ vote_m4 ^ vote_m5;
    assign work_0[30] = work_1[30] ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m5;
    assign work_0[31] = work_1[31] ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m5;

    // --- Degree 0: 1 monomial(s), 32 disjoint checksums each (vote > 16) ---
    wire chk_m0_0 = work_0[0];
    wire chk_m0_1 = work_0[1];
    wire chk_m0_2 = work_0[2];
    wire chk_m0_3 = work_0[3];
    wire chk_m0_4 = work_0[4];
    wire chk_m0_5 = work_0[5];
    wire chk_m0_6 = work_0[6];
    wire chk_m0_7 = work_0[7];
    wire chk_m0_8 = work_0[8];
    wire chk_m0_9 = work_0[9];
    wire chk_m0_10 = work_0[10];
    wire chk_m0_11 = work_0[11];
    wire chk_m0_12 = work_0[12];
    wire chk_m0_13 = work_0[13];
    wire chk_m0_14 = work_0[14];
    wire chk_m0_15 = work_0[15];
    wire chk_m0_16 = work_0[16];
    wire chk_m0_17 = work_0[17];
    wire chk_m0_18 = work_0[18];
    wire chk_m0_19 = work_0[19];
    wire chk_m0_20 = work_0[20];
    wire chk_m0_21 = work_0[21];
    wire chk_m0_22 = work_0[22];
    wire chk_m0_23 = work_0[23];
    wire chk_m0_24 = work_0[24];
    wire chk_m0_25 = work_0[25];
    wire chk_m0_26 = work_0[26];
    wire chk_m0_27 = work_0[27];
    wire chk_m0_28 = work_0[28];
    wire chk_m0_29 = work_0[29];
    wire chk_m0_30 = work_0[30];
    wire chk_m0_31 = work_0[31];
    wire [5:0] sum_m0 = {5'd0, chk_m0_0} + {5'd0, chk_m0_1} + {5'd0, chk_m0_2} + {5'd0, chk_m0_3} + {5'd0, chk_m0_4} + {5'd0, chk_m0_5} + {5'd0, chk_m0_6} + {5'd0, chk_m0_7} + {5'd0, chk_m0_8} + {5'd0, chk_m0_9} + {5'd0, chk_m0_10} + {5'd0, chk_m0_11} + {5'd0, chk_m0_12} + {5'd0, chk_m0_13} + {5'd0, chk_m0_14} + {5'd0, chk_m0_15} + {5'd0, chk_m0_16} + {5'd0, chk_m0_17} + {5'd0, chk_m0_18} + {5'd0, chk_m0_19} + {5'd0, chk_m0_20} + {5'd0, chk_m0_21} + {5'd0, chk_m0_22} + {5'd0, chk_m0_23} + {5'd0, chk_m0_24} + {5'd0, chk_m0_25} + {5'd0, chk_m0_26} + {5'd0, chk_m0_27} + {5'd0, chk_m0_28} + {5'd0, chk_m0_29} + {5'd0, chk_m0_30} + {5'd0, chk_m0_31};
    wire vote_m0 = (sum_m0 > 6'd16);

    // Re-encode decoded RM monomials and map back to systematic ordering
    wire [31:0] reenc_sys;
    assign reenc_sys[0] = vote_m0;
    assign reenc_sys[1] = vote_m1 ^ vote_m0;
    assign reenc_sys[2] = vote_m2 ^ vote_m0;
    assign reenc_sys[3] = vote_m6 ^ vote_m1 ^ vote_m2 ^ vote_m0;
    assign reenc_sys[4] = vote_m3 ^ vote_m0;
    assign reenc_sys[5] = vote_m7 ^ vote_m1 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[6] = vote_m8 ^ vote_m2 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[7] = vote_m4 ^ vote_m0;
    assign reenc_sys[8] = vote_m9 ^ vote_m1 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[9] = vote_m10 ^ vote_m2 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[10] = vote_m11 ^ vote_m3 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[11] = vote_m5 ^ vote_m0;
    assign reenc_sys[12] = vote_m12 ^ vote_m1 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[13] = vote_m13 ^ vote_m2 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[14] = vote_m14 ^ vote_m3 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[15] = vote_m15 ^ vote_m4 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[16] = vote_m6 ^ vote_m7 ^ vote_m8 ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[17] = vote_m6 ^ vote_m9 ^ vote_m10 ^ vote_m1 ^ vote_m2 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[18] = vote_m7 ^ vote_m9 ^ vote_m11 ^ vote_m1 ^ vote_m3 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[19] = vote_m8 ^ vote_m10 ^ vote_m11 ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[20] = vote_m6 ^ vote_m7 ^ vote_m8 ^ vote_m9 ^ vote_m10 ^ vote_m11 ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[21] = vote_m6 ^ vote_m12 ^ vote_m13 ^ vote_m1 ^ vote_m2 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[22] = vote_m7 ^ vote_m12 ^ vote_m14 ^ vote_m1 ^ vote_m3 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[23] = vote_m8 ^ vote_m13 ^ vote_m14 ^ vote_m2 ^ vote_m3 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[24] = vote_m6 ^ vote_m7 ^ vote_m8 ^ vote_m12 ^ vote_m13 ^ vote_m14 ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[25] = vote_m9 ^ vote_m12 ^ vote_m15 ^ vote_m1 ^ vote_m4 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[26] = vote_m10 ^ vote_m13 ^ vote_m15 ^ vote_m2 ^ vote_m4 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[27] = vote_m6 ^ vote_m9 ^ vote_m10 ^ vote_m12 ^ vote_m13 ^ vote_m15 ^ vote_m1 ^ vote_m2 ^ vote_m4 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[28] = vote_m11 ^ vote_m14 ^ vote_m15 ^ vote_m3 ^ vote_m4 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[29] = vote_m7 ^ vote_m9 ^ vote_m11 ^ vote_m12 ^ vote_m14 ^ vote_m15 ^ vote_m1 ^ vote_m3 ^ vote_m4 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[30] = vote_m8 ^ vote_m10 ^ vote_m11 ^ vote_m13 ^ vote_m14 ^ vote_m15 ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m5 ^ vote_m0;
    assign reenc_sys[31] = vote_m6 ^ vote_m7 ^ vote_m8 ^ vote_m9 ^ vote_m10 ^ vote_m11 ^ vote_m12 ^ vote_m13 ^ vote_m14 ^ vote_m15 ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m5 ^ vote_m0;

    function automatic [5:0] calc_popcount;
        input [31:0] v;
        integer idx;
        reg [5:0] acc;
        begin
            acc = 6'd0;
            for (idx = 0; idx < 32; idx = idx + 1) begin
                acc = acc + {{5{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction

    wire [31:0] err_diff = reenc_sys ^ codeword_in;
    wire [5:0] err_weight = calc_popcount(err_diff);
    wire err_det_comb  = (err_diff != 32'b0);
    wire err_corr_comb = err_det_comb && (err_weight <= 6'd3);
    wire [15:0] dec_data_comb = err_corr_comb ? reenc_sys[15:0] : codeword_in[15:0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            codeword_out    <= 32'b0;
            data_out        <= 16'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                codeword_out    <= {parity_out, data_in};
                data_out        <= 16'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (decode_en) begin
                codeword_out    <= 32'b0;
                data_out        <= dec_data_comb;
                error_detected  <= err_det_comb;
                error_corrected <= err_corr_comb;
                valid_out       <= 1'b1;
            end
        end
    end
endmodule
