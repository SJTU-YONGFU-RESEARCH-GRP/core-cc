// Repaired Polar(16,8) codec (d_min=4, bounded t=1)
// Construction: RM-ordered info set + 6-bit saturated Min-Sum SC + G_N re-encode flags
// Regenerate: python3 src/generate_polar_repaired_verilog.py

module polar_ecc_w8 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [7:0]     data_in,
    input  wire [15:0]     codeword_in,
    output reg  [15:0]     codeword_out,
    output reg  [7:0]     data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);
    function automatic signed [5:0] sat_add;
        input signed [5:0] a;
        input signed [5:0] b;
        reg signed [6:0] sum;
        begin
            sum = {a[5], a} + {b[5], b};
            if (sum > 7'sd31) sat_add = 6'sd31;
            else if (sum < -7'sd32) sat_add = -6'sd32;
            else sat_add = sum[5:0];
        end
    endfunction

    function automatic signed [5:0] sat_sub;
        input signed [5:0] a;
        input signed [5:0] b;
        reg signed [6:0] diff;
        begin
            diff = {a[5], a} - {b[5], b};
            if (diff > 7'sd31) sat_sub = 6'sd31;
            else if (diff < -7'sd32) sat_sub = -6'sd32;
            else sat_sub = diff[5:0];
        end
    endfunction

    function automatic [5:0] safe_abs;
        input signed [5:0] a;
        begin
            if (a == -6'sd32) safe_abs = 6'd31;
            else safe_abs = (a < 6'sd0) ? -a : a;
        end
    endfunction

    // Encoder
    wire [15:0] u_vec;
    assign u_vec[0] = 1'b0;
    assign u_vec[1] = 1'b0;
    assign u_vec[2] = 1'b0;
    assign u_vec[3] = 1'b0;
    assign u_vec[4] = 1'b0;
    assign u_vec[5] = 1'b0;
    assign u_vec[6] = 1'b0;
    assign u_vec[7] = data_in[0];
    assign u_vec[8] = 1'b0;
    assign u_vec[9] = data_in[1];
    assign u_vec[10] = data_in[2];
    assign u_vec[11] = data_in[3];
    assign u_vec[12] = data_in[4];
    assign u_vec[13] = data_in[5];
    assign u_vec[14] = data_in[6];
    assign u_vec[15] = data_in[7];
    wire enc_s0_0 = u_vec[0];
    wire enc_s0_1 = u_vec[1];
    wire enc_s0_2 = u_vec[2];
    wire enc_s0_3 = u_vec[3];
    wire enc_s0_4 = u_vec[4];
    wire enc_s0_5 = u_vec[5];
    wire enc_s0_6 = u_vec[6];
    wire enc_s0_7 = u_vec[7];
    wire enc_s0_8 = u_vec[8];
    wire enc_s0_9 = u_vec[9];
    wire enc_s0_10 = u_vec[10];
    wire enc_s0_11 = u_vec[11];
    wire enc_s0_12 = u_vec[12];
    wire enc_s0_13 = u_vec[13];
    wire enc_s0_14 = u_vec[14];
    wire enc_s0_15 = u_vec[15];
    wire enc_s1_0 = enc_s0_0 ^ enc_s0_1;
    wire enc_s1_1 = enc_s0_1;
    wire enc_s1_2 = enc_s0_2 ^ enc_s0_3;
    wire enc_s1_3 = enc_s0_3;
    wire enc_s1_4 = enc_s0_4 ^ enc_s0_5;
    wire enc_s1_5 = enc_s0_5;
    wire enc_s1_6 = enc_s0_6 ^ enc_s0_7;
    wire enc_s1_7 = enc_s0_7;
    wire enc_s1_8 = enc_s0_8 ^ enc_s0_9;
    wire enc_s1_9 = enc_s0_9;
    wire enc_s1_10 = enc_s0_10 ^ enc_s0_11;
    wire enc_s1_11 = enc_s0_11;
    wire enc_s1_12 = enc_s0_12 ^ enc_s0_13;
    wire enc_s1_13 = enc_s0_13;
    wire enc_s1_14 = enc_s0_14 ^ enc_s0_15;
    wire enc_s1_15 = enc_s0_15;
    wire enc_s2_0 = enc_s1_0 ^ enc_s1_2;
    wire enc_s2_2 = enc_s1_2;
    wire enc_s2_1 = enc_s1_1 ^ enc_s1_3;
    wire enc_s2_3 = enc_s1_3;
    wire enc_s2_4 = enc_s1_4 ^ enc_s1_6;
    wire enc_s2_6 = enc_s1_6;
    wire enc_s2_5 = enc_s1_5 ^ enc_s1_7;
    wire enc_s2_7 = enc_s1_7;
    wire enc_s2_8 = enc_s1_8 ^ enc_s1_10;
    wire enc_s2_10 = enc_s1_10;
    wire enc_s2_9 = enc_s1_9 ^ enc_s1_11;
    wire enc_s2_11 = enc_s1_11;
    wire enc_s2_12 = enc_s1_12 ^ enc_s1_14;
    wire enc_s2_14 = enc_s1_14;
    wire enc_s2_13 = enc_s1_13 ^ enc_s1_15;
    wire enc_s2_15 = enc_s1_15;
    wire enc_s3_0 = enc_s2_0 ^ enc_s2_4;
    wire enc_s3_4 = enc_s2_4;
    wire enc_s3_1 = enc_s2_1 ^ enc_s2_5;
    wire enc_s3_5 = enc_s2_5;
    wire enc_s3_2 = enc_s2_2 ^ enc_s2_6;
    wire enc_s3_6 = enc_s2_6;
    wire enc_s3_3 = enc_s2_3 ^ enc_s2_7;
    wire enc_s3_7 = enc_s2_7;
    wire enc_s3_8 = enc_s2_8 ^ enc_s2_12;
    wire enc_s3_12 = enc_s2_12;
    wire enc_s3_9 = enc_s2_9 ^ enc_s2_13;
    wire enc_s3_13 = enc_s2_13;
    wire enc_s3_10 = enc_s2_10 ^ enc_s2_14;
    wire enc_s3_14 = enc_s2_14;
    wire enc_s3_11 = enc_s2_11 ^ enc_s2_15;
    wire enc_s3_15 = enc_s2_15;
    wire enc_s4_0 = enc_s3_0 ^ enc_s3_8;
    wire enc_s4_8 = enc_s3_8;
    wire enc_s4_1 = enc_s3_1 ^ enc_s3_9;
    wire enc_s4_9 = enc_s3_9;
    wire enc_s4_2 = enc_s3_2 ^ enc_s3_10;
    wire enc_s4_10 = enc_s3_10;
    wire enc_s4_3 = enc_s3_3 ^ enc_s3_11;
    wire enc_s4_11 = enc_s3_11;
    wire enc_s4_4 = enc_s3_4 ^ enc_s3_12;
    wire enc_s4_12 = enc_s3_12;
    wire enc_s4_5 = enc_s3_5 ^ enc_s3_13;
    wire enc_s4_13 = enc_s3_13;
    wire enc_s4_6 = enc_s3_6 ^ enc_s3_14;
    wire enc_s4_14 = enc_s3_14;
    wire enc_s4_7 = enc_s3_7 ^ enc_s3_15;
    wire enc_s4_15 = enc_s3_15;
    wire [15:0] encoded_result;
    assign encoded_result[0] = enc_s4_0;
    assign encoded_result[1] = enc_s4_1;
    assign encoded_result[2] = enc_s4_2;
    assign encoded_result[3] = enc_s4_3;
    assign encoded_result[4] = enc_s4_4;
    assign encoded_result[5] = enc_s4_5;
    assign encoded_result[6] = enc_s4_6;
    assign encoded_result[7] = enc_s4_7;
    assign encoded_result[8] = enc_s4_8;
    assign encoded_result[9] = enc_s4_9;
    assign encoded_result[10] = enc_s4_10;
    assign encoded_result[11] = enc_s4_11;
    assign encoded_result[12] = enc_s4_12;
    assign encoded_result[13] = enc_s4_13;
    assign encoded_result[14] = enc_s4_14;
    assign encoded_result[15] = enc_s4_15;

    // Decoder (6-bit Saturated Min-Sum SC)
    wire signed [5:0] llr_ch_0 = codeword_in[0] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_1 = codeword_in[1] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_2 = codeword_in[2] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_3 = codeword_in[3] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_4 = codeword_in[4] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_5 = codeword_in[5] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_6 = codeword_in[6] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_7 = codeword_in[7] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_8 = codeword_in[8] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_9 = codeword_in[9] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_10 = codeword_in[10] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_11 = codeword_in[11] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_12 = codeword_in[12] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_13 = codeword_in[13] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_14 = codeword_in[14] ? -6'sd8 : 6'sd8;
    wire signed [5:0] llr_ch_15 = codeword_in[15] ? -6'sd8 : 6'sd8;
    wire u_est_0 = 1'b0;
    wire u_est_1 = 1'b0;
    wire u_est_2 = 1'b0;
    wire u_est_3 = 1'b0;
    wire u_est_4 = 1'b0;
    wire u_est_5 = 1'b0;
    wire u_est_6 = 1'b0;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [5:0] abs_llr_s3_r0_T = safe_abs(llr_ch_0);
    wire [5:0] abs_llr_s3_r0_B = safe_abs(llr_ch_8);
    wire [5:0] min_llr_s3_r0 = (abs_llr_s3_r0_T < abs_llr_s3_r0_B) ? abs_llr_s3_r0_T : abs_llr_s3_r0_B;
    wire sign_llr_s3_r0 = llr_ch_0[5] ^ llr_ch_8[5];
    wire signed [5:0] llr_s3_r0 = sign_llr_s3_r0 ? -$signed(min_llr_s3_r0) : $signed(min_llr_s3_r0);
    wire [5:0] abs_llr_s3_r4_T = safe_abs(llr_ch_4);
    wire [5:0] abs_llr_s3_r4_B = safe_abs(llr_ch_12);
    wire [5:0] min_llr_s3_r4 = (abs_llr_s3_r4_T < abs_llr_s3_r4_B) ? abs_llr_s3_r4_T : abs_llr_s3_r4_B;
    wire sign_llr_s3_r4 = llr_ch_4[5] ^ llr_ch_12[5];
    wire signed [5:0] llr_s3_r4 = sign_llr_s3_r4 ? -$signed(min_llr_s3_r4) : $signed(min_llr_s3_r4);
    wire psum_s1_0 = u_est_0 ^ u_est_1;
    wire psum_s1_2 = u_est_2 ^ u_est_3;
    wire psum_s2_0 = psum_s1_0 ^ psum_s1_2;
    wire signed [5:0] llr_s2_r4 = psum_s2_0 ? sat_sub(llr_s3_r4, llr_s3_r0) : sat_add(llr_s3_r4, llr_s3_r0);
    wire [5:0] abs_llr_s3_r2_T = safe_abs(llr_ch_2);
    wire [5:0] abs_llr_s3_r2_B = safe_abs(llr_ch_10);
    wire [5:0] min_llr_s3_r2 = (abs_llr_s3_r2_T < abs_llr_s3_r2_B) ? abs_llr_s3_r2_T : abs_llr_s3_r2_B;
    wire sign_llr_s3_r2 = llr_ch_2[5] ^ llr_ch_10[5];
    wire signed [5:0] llr_s3_r2 = sign_llr_s3_r2 ? -$signed(min_llr_s3_r2) : $signed(min_llr_s3_r2);
    wire [5:0] abs_llr_s3_r6_T = safe_abs(llr_ch_6);
    wire [5:0] abs_llr_s3_r6_B = safe_abs(llr_ch_14);
    wire [5:0] min_llr_s3_r6 = (abs_llr_s3_r6_T < abs_llr_s3_r6_B) ? abs_llr_s3_r6_T : abs_llr_s3_r6_B;
    wire sign_llr_s3_r6 = llr_ch_6[5] ^ llr_ch_14[5];
    wire signed [5:0] llr_s3_r6 = sign_llr_s3_r6 ? -$signed(min_llr_s3_r6) : $signed(min_llr_s3_r6);
    wire psum_s2_2 = psum_s1_2;
    wire signed [5:0] llr_s2_r6 = psum_s2_2 ? sat_sub(llr_s3_r6, llr_s3_r2) : sat_add(llr_s3_r6, llr_s3_r2);
    wire psum_s1_4 = u_est_4 ^ u_est_5;
    wire signed [5:0] llr_s1_r6 = psum_s1_4 ? sat_sub(llr_s2_r6, llr_s2_r4) : sat_add(llr_s2_r6, llr_s2_r4);
    wire [5:0] abs_llr_s3_r1_T = safe_abs(llr_ch_1);
    wire [5:0] abs_llr_s3_r1_B = safe_abs(llr_ch_9);
    wire [5:0] min_llr_s3_r1 = (abs_llr_s3_r1_T < abs_llr_s3_r1_B) ? abs_llr_s3_r1_T : abs_llr_s3_r1_B;
    wire sign_llr_s3_r1 = llr_ch_1[5] ^ llr_ch_9[5];
    wire signed [5:0] llr_s3_r1 = sign_llr_s3_r1 ? -$signed(min_llr_s3_r1) : $signed(min_llr_s3_r1);
    wire [5:0] abs_llr_s3_r5_T = safe_abs(llr_ch_5);
    wire [5:0] abs_llr_s3_r5_B = safe_abs(llr_ch_13);
    wire [5:0] min_llr_s3_r5 = (abs_llr_s3_r5_T < abs_llr_s3_r5_B) ? abs_llr_s3_r5_T : abs_llr_s3_r5_B;
    wire sign_llr_s3_r5 = llr_ch_5[5] ^ llr_ch_13[5];
    wire signed [5:0] llr_s3_r5 = sign_llr_s3_r5 ? -$signed(min_llr_s3_r5) : $signed(min_llr_s3_r5);
    wire psum_s1_1 = u_est_1;
    wire psum_s1_3 = u_est_3;
    wire psum_s2_1 = psum_s1_1 ^ psum_s1_3;
    wire signed [5:0] llr_s2_r5 = psum_s2_1 ? sat_sub(llr_s3_r5, llr_s3_r1) : sat_add(llr_s3_r5, llr_s3_r1);
    wire [5:0] abs_llr_s3_r3_T = safe_abs(llr_ch_3);
    wire [5:0] abs_llr_s3_r3_B = safe_abs(llr_ch_11);
    wire [5:0] min_llr_s3_r3 = (abs_llr_s3_r3_T < abs_llr_s3_r3_B) ? abs_llr_s3_r3_T : abs_llr_s3_r3_B;
    wire sign_llr_s3_r3 = llr_ch_3[5] ^ llr_ch_11[5];
    wire signed [5:0] llr_s3_r3 = sign_llr_s3_r3 ? -$signed(min_llr_s3_r3) : $signed(min_llr_s3_r3);
    wire [5:0] abs_llr_s3_r7_T = safe_abs(llr_ch_7);
    wire [5:0] abs_llr_s3_r7_B = safe_abs(llr_ch_15);
    wire [5:0] min_llr_s3_r7 = (abs_llr_s3_r7_T < abs_llr_s3_r7_B) ? abs_llr_s3_r7_T : abs_llr_s3_r7_B;
    wire sign_llr_s3_r7 = llr_ch_7[5] ^ llr_ch_15[5];
    wire signed [5:0] llr_s3_r7 = sign_llr_s3_r7 ? -$signed(min_llr_s3_r7) : $signed(min_llr_s3_r7);
    wire psum_s2_3 = psum_s1_3;
    wire signed [5:0] llr_s2_r7 = psum_s2_3 ? sat_sub(llr_s3_r7, llr_s3_r3) : sat_add(llr_s3_r7, llr_s3_r3);
    wire psum_s1_5 = u_est_5;
    wire signed [5:0] llr_s1_r7 = psum_s1_5 ? sat_sub(llr_s2_r7, llr_s2_r5) : sat_add(llr_s2_r7, llr_s2_r5);
    wire signed [5:0] llr_s0_r7 = u_est_6 ? sat_sub(llr_s1_r7, llr_s1_r6) : sat_add(llr_s1_r7, llr_s1_r6);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_7 = llr_s0_r7[5];
    wire u_est_8 = 1'b0;
    /* verilator lint_off UNUSEDSIGNAL */
    wire psum_s1_6 = u_est_6 ^ u_est_7;
    wire psum_s2_4 = psum_s1_4 ^ psum_s1_6;
    wire psum_s3_0 = psum_s2_0 ^ psum_s2_4;
    wire signed [5:0] llr_s3_r8 = psum_s3_0 ? sat_sub(llr_ch_8, llr_ch_0) : sat_add(llr_ch_8, llr_ch_0);
    wire psum_s3_4 = psum_s2_4;
    wire signed [5:0] llr_s3_r12 = psum_s3_4 ? sat_sub(llr_ch_12, llr_ch_4) : sat_add(llr_ch_12, llr_ch_4);
    wire [5:0] abs_llr_s2_r8_T = safe_abs(llr_s3_r8);
    wire [5:0] abs_llr_s2_r8_B = safe_abs(llr_s3_r12);
    wire [5:0] min_llr_s2_r8 = (abs_llr_s2_r8_T < abs_llr_s2_r8_B) ? abs_llr_s2_r8_T : abs_llr_s2_r8_B;
    wire sign_llr_s2_r8 = llr_s3_r8[5] ^ llr_s3_r12[5];
    wire signed [5:0] llr_s2_r8 = sign_llr_s2_r8 ? -$signed(min_llr_s2_r8) : $signed(min_llr_s2_r8);
    wire psum_s2_6 = psum_s1_6;
    wire psum_s3_2 = psum_s2_2 ^ psum_s2_6;
    wire signed [5:0] llr_s3_r10 = psum_s3_2 ? sat_sub(llr_ch_10, llr_ch_2) : sat_add(llr_ch_10, llr_ch_2);
    wire psum_s3_6 = psum_s2_6;
    wire signed [5:0] llr_s3_r14 = psum_s3_6 ? sat_sub(llr_ch_14, llr_ch_6) : sat_add(llr_ch_14, llr_ch_6);
    wire [5:0] abs_llr_s2_r10_T = safe_abs(llr_s3_r10);
    wire [5:0] abs_llr_s2_r10_B = safe_abs(llr_s3_r14);
    wire [5:0] min_llr_s2_r10 = (abs_llr_s2_r10_T < abs_llr_s2_r10_B) ? abs_llr_s2_r10_T : abs_llr_s2_r10_B;
    wire sign_llr_s2_r10 = llr_s3_r10[5] ^ llr_s3_r14[5];
    wire signed [5:0] llr_s2_r10 = sign_llr_s2_r10 ? -$signed(min_llr_s2_r10) : $signed(min_llr_s2_r10);
    wire [5:0] abs_llr_s1_r8_T = safe_abs(llr_s2_r8);
    wire [5:0] abs_llr_s1_r8_B = safe_abs(llr_s2_r10);
    wire [5:0] min_llr_s1_r8 = (abs_llr_s1_r8_T < abs_llr_s1_r8_B) ? abs_llr_s1_r8_T : abs_llr_s1_r8_B;
    wire sign_llr_s1_r8 = llr_s2_r8[5] ^ llr_s2_r10[5];
    wire signed [5:0] llr_s1_r8 = sign_llr_s1_r8 ? -$signed(min_llr_s1_r8) : $signed(min_llr_s1_r8);
    wire psum_s1_7 = u_est_7;
    wire psum_s2_5 = psum_s1_5 ^ psum_s1_7;
    wire psum_s3_1 = psum_s2_1 ^ psum_s2_5;
    wire signed [5:0] llr_s3_r9 = psum_s3_1 ? sat_sub(llr_ch_9, llr_ch_1) : sat_add(llr_ch_9, llr_ch_1);
    wire psum_s3_5 = psum_s2_5;
    wire signed [5:0] llr_s3_r13 = psum_s3_5 ? sat_sub(llr_ch_13, llr_ch_5) : sat_add(llr_ch_13, llr_ch_5);
    wire [5:0] abs_llr_s2_r9_T = safe_abs(llr_s3_r9);
    wire [5:0] abs_llr_s2_r9_B = safe_abs(llr_s3_r13);
    wire [5:0] min_llr_s2_r9 = (abs_llr_s2_r9_T < abs_llr_s2_r9_B) ? abs_llr_s2_r9_T : abs_llr_s2_r9_B;
    wire sign_llr_s2_r9 = llr_s3_r9[5] ^ llr_s3_r13[5];
    wire signed [5:0] llr_s2_r9 = sign_llr_s2_r9 ? -$signed(min_llr_s2_r9) : $signed(min_llr_s2_r9);
    wire psum_s2_7 = psum_s1_7;
    wire psum_s3_3 = psum_s2_3 ^ psum_s2_7;
    wire signed [5:0] llr_s3_r11 = psum_s3_3 ? sat_sub(llr_ch_11, llr_ch_3) : sat_add(llr_ch_11, llr_ch_3);
    wire psum_s3_7 = psum_s2_7;
    wire signed [5:0] llr_s3_r15 = psum_s3_7 ? sat_sub(llr_ch_15, llr_ch_7) : sat_add(llr_ch_15, llr_ch_7);
    wire [5:0] abs_llr_s2_r11_T = safe_abs(llr_s3_r11);
    wire [5:0] abs_llr_s2_r11_B = safe_abs(llr_s3_r15);
    wire [5:0] min_llr_s2_r11 = (abs_llr_s2_r11_T < abs_llr_s2_r11_B) ? abs_llr_s2_r11_T : abs_llr_s2_r11_B;
    wire sign_llr_s2_r11 = llr_s3_r11[5] ^ llr_s3_r15[5];
    wire signed [5:0] llr_s2_r11 = sign_llr_s2_r11 ? -$signed(min_llr_s2_r11) : $signed(min_llr_s2_r11);
    wire [5:0] abs_llr_s1_r9_T = safe_abs(llr_s2_r9);
    wire [5:0] abs_llr_s1_r9_B = safe_abs(llr_s2_r11);
    wire [5:0] min_llr_s1_r9 = (abs_llr_s1_r9_T < abs_llr_s1_r9_B) ? abs_llr_s1_r9_T : abs_llr_s1_r9_B;
    wire sign_llr_s1_r9 = llr_s2_r9[5] ^ llr_s2_r11[5];
    wire signed [5:0] llr_s1_r9 = sign_llr_s1_r9 ? -$signed(min_llr_s1_r9) : $signed(min_llr_s1_r9);
    wire signed [5:0] llr_s0_r9 = u_est_8 ? sat_sub(llr_s1_r9, llr_s1_r8) : sat_add(llr_s1_r9, llr_s1_r8);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_9 = llr_s0_r9[5];
    /* verilator lint_off UNUSEDSIGNAL */
    wire psum_s1_8 = u_est_8 ^ u_est_9;
    wire signed [5:0] llr_s1_r10 = psum_s1_8 ? sat_sub(llr_s2_r10, llr_s2_r8) : sat_add(llr_s2_r10, llr_s2_r8);
    wire psum_s1_9 = u_est_9;
    wire signed [5:0] llr_s1_r11 = psum_s1_9 ? sat_sub(llr_s2_r11, llr_s2_r9) : sat_add(llr_s2_r11, llr_s2_r9);
    wire [5:0] abs_llr_s0_r10_T = safe_abs(llr_s1_r10);
    wire [5:0] abs_llr_s0_r10_B = safe_abs(llr_s1_r11);
    wire [5:0] min_llr_s0_r10 = (abs_llr_s0_r10_T < abs_llr_s0_r10_B) ? abs_llr_s0_r10_T : abs_llr_s0_r10_B;
    wire sign_llr_s0_r10 = llr_s1_r10[5] ^ llr_s1_r11[5];
    wire signed [5:0] llr_s0_r10 = sign_llr_s0_r10 ? -$signed(min_llr_s0_r10) : $signed(min_llr_s0_r10);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_10 = llr_s0_r10[5];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] llr_s0_r11 = u_est_10 ? sat_sub(llr_s1_r11, llr_s1_r10) : sat_add(llr_s1_r11, llr_s1_r10);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_11 = llr_s0_r11[5];
    /* verilator lint_off UNUSEDSIGNAL */
    wire psum_s1_10 = u_est_10 ^ u_est_11;
    wire psum_s2_8 = psum_s1_8 ^ psum_s1_10;
    wire signed [5:0] llr_s2_r12 = psum_s2_8 ? sat_sub(llr_s3_r12, llr_s3_r8) : sat_add(llr_s3_r12, llr_s3_r8);
    wire psum_s2_10 = psum_s1_10;
    wire signed [5:0] llr_s2_r14 = psum_s2_10 ? sat_sub(llr_s3_r14, llr_s3_r10) : sat_add(llr_s3_r14, llr_s3_r10);
    wire [5:0] abs_llr_s1_r12_T = safe_abs(llr_s2_r12);
    wire [5:0] abs_llr_s1_r12_B = safe_abs(llr_s2_r14);
    wire [5:0] min_llr_s1_r12 = (abs_llr_s1_r12_T < abs_llr_s1_r12_B) ? abs_llr_s1_r12_T : abs_llr_s1_r12_B;
    wire sign_llr_s1_r12 = llr_s2_r12[5] ^ llr_s2_r14[5];
    wire signed [5:0] llr_s1_r12 = sign_llr_s1_r12 ? -$signed(min_llr_s1_r12) : $signed(min_llr_s1_r12);
    wire psum_s1_11 = u_est_11;
    wire psum_s2_9 = psum_s1_9 ^ psum_s1_11;
    wire signed [5:0] llr_s2_r13 = psum_s2_9 ? sat_sub(llr_s3_r13, llr_s3_r9) : sat_add(llr_s3_r13, llr_s3_r9);
    wire psum_s2_11 = psum_s1_11;
    wire signed [5:0] llr_s2_r15 = psum_s2_11 ? sat_sub(llr_s3_r15, llr_s3_r11) : sat_add(llr_s3_r15, llr_s3_r11);
    wire [5:0] abs_llr_s1_r13_T = safe_abs(llr_s2_r13);
    wire [5:0] abs_llr_s1_r13_B = safe_abs(llr_s2_r15);
    wire [5:0] min_llr_s1_r13 = (abs_llr_s1_r13_T < abs_llr_s1_r13_B) ? abs_llr_s1_r13_T : abs_llr_s1_r13_B;
    wire sign_llr_s1_r13 = llr_s2_r13[5] ^ llr_s2_r15[5];
    wire signed [5:0] llr_s1_r13 = sign_llr_s1_r13 ? -$signed(min_llr_s1_r13) : $signed(min_llr_s1_r13);
    wire [5:0] abs_llr_s0_r12_T = safe_abs(llr_s1_r12);
    wire [5:0] abs_llr_s0_r12_B = safe_abs(llr_s1_r13);
    wire [5:0] min_llr_s0_r12 = (abs_llr_s0_r12_T < abs_llr_s0_r12_B) ? abs_llr_s0_r12_T : abs_llr_s0_r12_B;
    wire sign_llr_s0_r12 = llr_s1_r12[5] ^ llr_s1_r13[5];
    wire signed [5:0] llr_s0_r12 = sign_llr_s0_r12 ? -$signed(min_llr_s0_r12) : $signed(min_llr_s0_r12);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_12 = llr_s0_r12[5];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] llr_s0_r13 = u_est_12 ? sat_sub(llr_s1_r13, llr_s1_r12) : sat_add(llr_s1_r13, llr_s1_r12);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_13 = llr_s0_r13[5];
    /* verilator lint_off UNUSEDSIGNAL */
    wire psum_s1_12 = u_est_12 ^ u_est_13;
    wire signed [5:0] llr_s1_r14 = psum_s1_12 ? sat_sub(llr_s2_r14, llr_s2_r12) : sat_add(llr_s2_r14, llr_s2_r12);
    wire psum_s1_13 = u_est_13;
    wire signed [5:0] llr_s1_r15 = psum_s1_13 ? sat_sub(llr_s2_r15, llr_s2_r13) : sat_add(llr_s2_r15, llr_s2_r13);
    wire [5:0] abs_llr_s0_r14_T = safe_abs(llr_s1_r14);
    wire [5:0] abs_llr_s0_r14_B = safe_abs(llr_s1_r15);
    wire [5:0] min_llr_s0_r14 = (abs_llr_s0_r14_T < abs_llr_s0_r14_B) ? abs_llr_s0_r14_T : abs_llr_s0_r14_B;
    wire sign_llr_s0_r14 = llr_s1_r14[5] ^ llr_s1_r15[5];
    wire signed [5:0] llr_s0_r14 = sign_llr_s0_r14 ? -$signed(min_llr_s0_r14) : $signed(min_llr_s0_r14);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_14 = llr_s0_r14[5];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] llr_s0_r15 = u_est_14 ? sat_sub(llr_s1_r15, llr_s1_r14) : sat_add(llr_s1_r15, llr_s1_r14);
    /* verilator lint_on UNUSEDSIGNAL */
    wire u_est_15 = llr_s0_r15[5];

    wire [15:0] u_est_vec;
    assign u_est_vec[0] = u_est_0;
    assign u_est_vec[1] = u_est_1;
    assign u_est_vec[2] = u_est_2;
    assign u_est_vec[3] = u_est_3;
    assign u_est_vec[4] = u_est_4;
    assign u_est_vec[5] = u_est_5;
    assign u_est_vec[6] = u_est_6;
    assign u_est_vec[7] = u_est_7;
    assign u_est_vec[8] = u_est_8;
    assign u_est_vec[9] = u_est_9;
    assign u_est_vec[10] = u_est_10;
    assign u_est_vec[11] = u_est_11;
    assign u_est_vec[12] = u_est_12;
    assign u_est_vec[13] = u_est_13;
    assign u_est_vec[14] = u_est_14;
    assign u_est_vec[15] = u_est_15;
    wire reenc_s0_0 = u_est_vec[0];
    wire reenc_s0_1 = u_est_vec[1];
    wire reenc_s0_2 = u_est_vec[2];
    wire reenc_s0_3 = u_est_vec[3];
    wire reenc_s0_4 = u_est_vec[4];
    wire reenc_s0_5 = u_est_vec[5];
    wire reenc_s0_6 = u_est_vec[6];
    wire reenc_s0_7 = u_est_vec[7];
    wire reenc_s0_8 = u_est_vec[8];
    wire reenc_s0_9 = u_est_vec[9];
    wire reenc_s0_10 = u_est_vec[10];
    wire reenc_s0_11 = u_est_vec[11];
    wire reenc_s0_12 = u_est_vec[12];
    wire reenc_s0_13 = u_est_vec[13];
    wire reenc_s0_14 = u_est_vec[14];
    wire reenc_s0_15 = u_est_vec[15];
    wire reenc_s1_0 = reenc_s0_0 ^ reenc_s0_1;
    wire reenc_s1_1 = reenc_s0_1;
    wire reenc_s1_2 = reenc_s0_2 ^ reenc_s0_3;
    wire reenc_s1_3 = reenc_s0_3;
    wire reenc_s1_4 = reenc_s0_4 ^ reenc_s0_5;
    wire reenc_s1_5 = reenc_s0_5;
    wire reenc_s1_6 = reenc_s0_6 ^ reenc_s0_7;
    wire reenc_s1_7 = reenc_s0_7;
    wire reenc_s1_8 = reenc_s0_8 ^ reenc_s0_9;
    wire reenc_s1_9 = reenc_s0_9;
    wire reenc_s1_10 = reenc_s0_10 ^ reenc_s0_11;
    wire reenc_s1_11 = reenc_s0_11;
    wire reenc_s1_12 = reenc_s0_12 ^ reenc_s0_13;
    wire reenc_s1_13 = reenc_s0_13;
    wire reenc_s1_14 = reenc_s0_14 ^ reenc_s0_15;
    wire reenc_s1_15 = reenc_s0_15;
    wire reenc_s2_0 = reenc_s1_0 ^ reenc_s1_2;
    wire reenc_s2_2 = reenc_s1_2;
    wire reenc_s2_1 = reenc_s1_1 ^ reenc_s1_3;
    wire reenc_s2_3 = reenc_s1_3;
    wire reenc_s2_4 = reenc_s1_4 ^ reenc_s1_6;
    wire reenc_s2_6 = reenc_s1_6;
    wire reenc_s2_5 = reenc_s1_5 ^ reenc_s1_7;
    wire reenc_s2_7 = reenc_s1_7;
    wire reenc_s2_8 = reenc_s1_8 ^ reenc_s1_10;
    wire reenc_s2_10 = reenc_s1_10;
    wire reenc_s2_9 = reenc_s1_9 ^ reenc_s1_11;
    wire reenc_s2_11 = reenc_s1_11;
    wire reenc_s2_12 = reenc_s1_12 ^ reenc_s1_14;
    wire reenc_s2_14 = reenc_s1_14;
    wire reenc_s2_13 = reenc_s1_13 ^ reenc_s1_15;
    wire reenc_s2_15 = reenc_s1_15;
    wire reenc_s3_0 = reenc_s2_0 ^ reenc_s2_4;
    wire reenc_s3_4 = reenc_s2_4;
    wire reenc_s3_1 = reenc_s2_1 ^ reenc_s2_5;
    wire reenc_s3_5 = reenc_s2_5;
    wire reenc_s3_2 = reenc_s2_2 ^ reenc_s2_6;
    wire reenc_s3_6 = reenc_s2_6;
    wire reenc_s3_3 = reenc_s2_3 ^ reenc_s2_7;
    wire reenc_s3_7 = reenc_s2_7;
    wire reenc_s3_8 = reenc_s2_8 ^ reenc_s2_12;
    wire reenc_s3_12 = reenc_s2_12;
    wire reenc_s3_9 = reenc_s2_9 ^ reenc_s2_13;
    wire reenc_s3_13 = reenc_s2_13;
    wire reenc_s3_10 = reenc_s2_10 ^ reenc_s2_14;
    wire reenc_s3_14 = reenc_s2_14;
    wire reenc_s3_11 = reenc_s2_11 ^ reenc_s2_15;
    wire reenc_s3_15 = reenc_s2_15;
    wire reenc_s4_0 = reenc_s3_0 ^ reenc_s3_8;
    wire reenc_s4_8 = reenc_s3_8;
    wire reenc_s4_1 = reenc_s3_1 ^ reenc_s3_9;
    wire reenc_s4_9 = reenc_s3_9;
    wire reenc_s4_2 = reenc_s3_2 ^ reenc_s3_10;
    wire reenc_s4_10 = reenc_s3_10;
    wire reenc_s4_3 = reenc_s3_3 ^ reenc_s3_11;
    wire reenc_s4_11 = reenc_s3_11;
    wire reenc_s4_4 = reenc_s3_4 ^ reenc_s3_12;
    wire reenc_s4_12 = reenc_s3_12;
    wire reenc_s4_5 = reenc_s3_5 ^ reenc_s3_13;
    wire reenc_s4_13 = reenc_s3_13;
    wire reenc_s4_6 = reenc_s3_6 ^ reenc_s3_14;
    wire reenc_s4_14 = reenc_s3_14;
    wire reenc_s4_7 = reenc_s3_7 ^ reenc_s3_15;
    wire reenc_s4_15 = reenc_s3_15;
    wire [15:0] reencoded_cw;
    assign reencoded_cw[0] = reenc_s4_0;
    assign reencoded_cw[1] = reenc_s4_1;
    assign reencoded_cw[2] = reenc_s4_2;
    assign reencoded_cw[3] = reenc_s4_3;
    assign reencoded_cw[4] = reenc_s4_4;
    assign reencoded_cw[5] = reenc_s4_5;
    assign reencoded_cw[6] = reenc_s4_6;
    assign reencoded_cw[7] = reenc_s4_7;
    assign reencoded_cw[8] = reenc_s4_8;
    assign reencoded_cw[9] = reenc_s4_9;
    assign reencoded_cw[10] = reenc_s4_10;
    assign reencoded_cw[11] = reenc_s4_11;
    assign reencoded_cw[12] = reenc_s4_12;
    assign reencoded_cw[13] = reenc_s4_13;
    assign reencoded_cw[14] = reenc_s4_14;
    assign reencoded_cw[15] = reenc_s4_15;

    wire [7:0] dec_data_comb;
    assign dec_data_comb[0] = u_est_7;
    assign dec_data_comb[1] = u_est_9;
    assign dec_data_comb[2] = u_est_10;
    assign dec_data_comb[3] = u_est_11;
    assign dec_data_comb[4] = u_est_12;
    assign dec_data_comb[5] = u_est_13;
    assign dec_data_comb[6] = u_est_14;
    assign dec_data_comb[7] = u_est_15;

    wire [15:0] err_diff = reencoded_cw ^ codeword_in;
    function automatic [4:0] calc_popcount;
        input [15:0] v;
        integer idx;
        reg [4:0] acc;
        begin
            acc = 5'd0;
            for (idx = 0; idx < 16; idx = idx + 1) begin
                acc = acc + {{4{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction
    wire [4:0] err_weight = calc_popcount(err_diff);
    wire err_det_comb  = (err_diff != 0);
    wire err_corr_comb = err_det_comb && (err_weight <= 5'd1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            codeword_out    <= 16'b0;
            data_out        <= 8'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else if (encode_en) begin
            codeword_out    <= encoded_result;
            data_out        <= 8'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b1;
        end else if (decode_en) begin
            codeword_out    <= 16'b0;
            data_out        <= dec_data_comb;
            error_detected  <= err_det_comb;
            error_corrected <= err_corr_comb;
            valid_out       <= 1'b1;
        end else begin
            valid_out       <= 1'b0;
        end
    end
endmodule
