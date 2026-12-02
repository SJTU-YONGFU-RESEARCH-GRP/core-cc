// Repaired Systematic Reed-Muller RM(2,4) codec for DATA_WIDTH=8 (N=16, d_min=4, t=1)
// Architecture: 1-cycle Systematic G=[I|P^T] Encoder + Reed (1954) Majority-Logic Peeling Decoder
// Regenerate: /usr/bin/python3 src/generate_rm_repaired_verilog.py

module reed_muller_ecc_w8 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [7:0]    data_in,
    input  wire [15:0]    codeword_in,
    output reg  [15:0]    codeword_out,
    output reg  [7:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    // Combinational Systematic Encoder: {parity_out, data_in}
    wire [7:0] parity_out;
    assign parity_out[0] = data_in[0] ^ data_in[1] ^ data_in[2];
    assign parity_out[1] = data_in[0] ^ data_in[1] ^ data_in[3];
    assign parity_out[2] = data_in[0] ^ data_in[2] ^ data_in[3];
    assign parity_out[3] = data_in[1] ^ data_in[2] ^ data_in[3];
    assign parity_out[4] = data_in[4] ^ data_in[5] ^ data_in[6];
    assign parity_out[5] = data_in[4] ^ data_in[5] ^ data_in[7];
    assign parity_out[6] = data_in[4] ^ data_in[6] ^ data_in[7];
    assign parity_out[7] = data_in[5] ^ data_in[6] ^ data_in[7];

    // Permute systematic codeword_in to standard RM hypercube coordinates 0..N-1
    wire [15:0] rx_std;
    assign rx_std[0] = codeword_in[0];
    assign rx_std[1] = codeword_in[1];
    assign rx_std[2] = codeword_in[2];
    assign rx_std[4] = codeword_in[3];
    assign rx_std[8] = codeword_in[4];
    assign rx_std[9] = codeword_in[5];
    assign rx_std[10] = codeword_in[6];
    assign rx_std[12] = codeword_in[7];
    assign rx_std[3] = codeword_in[8];
    assign rx_std[5] = codeword_in[9];
    assign rx_std[6] = codeword_in[10];
    assign rx_std[7] = codeword_in[11];
    assign rx_std[11] = codeword_in[12];
    assign rx_std[13] = codeword_in[13];
    assign rx_std[14] = codeword_in[14];
    assign rx_std[15] = codeword_in[15];

    // Reed Majority-Logic Peeling across degrees 2 down to 0
    wire [15:0] work_2 = rx_std;
    // --- Degree 2: 3 monomial(s), 4 disjoint checksums each (vote > 2) ---
    wire chk_m5_0 = work_2[0] ^ work_2[1] ^ work_2[8] ^ work_2[9];
    wire chk_m5_1 = work_2[2] ^ work_2[3] ^ work_2[10] ^ work_2[11];
    wire chk_m5_2 = work_2[4] ^ work_2[5] ^ work_2[12] ^ work_2[13];
    wire chk_m5_3 = work_2[6] ^ work_2[7] ^ work_2[14] ^ work_2[15];
    wire [2:0] sum_m5 = {2'd0, chk_m5_0} + {2'd0, chk_m5_1} + {2'd0, chk_m5_2} + {2'd0, chk_m5_3};
    wire vote_m5 = (sum_m5 > 3'd2);
    wire chk_m6_0 = work_2[0] ^ work_2[2] ^ work_2[8] ^ work_2[10];
    wire chk_m6_1 = work_2[1] ^ work_2[3] ^ work_2[9] ^ work_2[11];
    wire chk_m6_2 = work_2[4] ^ work_2[6] ^ work_2[12] ^ work_2[14];
    wire chk_m6_3 = work_2[5] ^ work_2[7] ^ work_2[13] ^ work_2[15];
    wire [2:0] sum_m6 = {2'd0, chk_m6_0} + {2'd0, chk_m6_1} + {2'd0, chk_m6_2} + {2'd0, chk_m6_3};
    wire vote_m6 = (sum_m6 > 3'd2);
    wire chk_m7_0 = work_2[0] ^ work_2[4] ^ work_2[8] ^ work_2[12];
    wire chk_m7_1 = work_2[1] ^ work_2[5] ^ work_2[9] ^ work_2[13];
    wire chk_m7_2 = work_2[2] ^ work_2[6] ^ work_2[10] ^ work_2[14];
    wire chk_m7_3 = work_2[3] ^ work_2[7] ^ work_2[11] ^ work_2[15];
    wire [2:0] sum_m7 = {2'd0, chk_m7_0} + {2'd0, chk_m7_1} + {2'd0, chk_m7_2} + {2'd0, chk_m7_3};
    wire vote_m7 = (sum_m7 > 3'd2);
    wire [15:0] work_1;
    assign work_1[0] = work_2[0];
    assign work_1[1] = work_2[1];
    assign work_1[2] = work_2[2];
    assign work_1[3] = work_2[3];
    assign work_1[4] = work_2[4];
    assign work_1[5] = work_2[5];
    assign work_1[6] = work_2[6];
    assign work_1[7] = work_2[7];
    assign work_1[8] = work_2[8];
    assign work_1[9] = work_2[9] ^ vote_m5;
    assign work_1[10] = work_2[10] ^ vote_m6;
    assign work_1[11] = work_2[11] ^ vote_m5 ^ vote_m6;
    assign work_1[12] = work_2[12] ^ vote_m7;
    assign work_1[13] = work_2[13] ^ vote_m5 ^ vote_m7;
    assign work_1[14] = work_2[14] ^ vote_m6 ^ vote_m7;
    assign work_1[15] = work_2[15] ^ vote_m5 ^ vote_m6 ^ vote_m7;

    // --- Degree 1: 4 monomial(s), 8 disjoint checksums each (vote > 4) ---
    wire chk_m1_0 = work_1[0] ^ work_1[1];
    wire chk_m1_1 = work_1[2] ^ work_1[3];
    wire chk_m1_2 = work_1[4] ^ work_1[5];
    wire chk_m1_3 = work_1[6] ^ work_1[7];
    wire chk_m1_4 = work_1[8] ^ work_1[9];
    wire chk_m1_5 = work_1[10] ^ work_1[11];
    wire chk_m1_6 = work_1[12] ^ work_1[13];
    wire chk_m1_7 = work_1[14] ^ work_1[15];
    wire [3:0] sum_m1 = {3'd0, chk_m1_0} + {3'd0, chk_m1_1} + {3'd0, chk_m1_2} + {3'd0, chk_m1_3} + {3'd0, chk_m1_4} + {3'd0, chk_m1_5} + {3'd0, chk_m1_6} + {3'd0, chk_m1_7};
    wire vote_m1 = (sum_m1 > 4'd4);
    wire chk_m2_0 = work_1[0] ^ work_1[2];
    wire chk_m2_1 = work_1[1] ^ work_1[3];
    wire chk_m2_2 = work_1[4] ^ work_1[6];
    wire chk_m2_3 = work_1[5] ^ work_1[7];
    wire chk_m2_4 = work_1[8] ^ work_1[10];
    wire chk_m2_5 = work_1[9] ^ work_1[11];
    wire chk_m2_6 = work_1[12] ^ work_1[14];
    wire chk_m2_7 = work_1[13] ^ work_1[15];
    wire [3:0] sum_m2 = {3'd0, chk_m2_0} + {3'd0, chk_m2_1} + {3'd0, chk_m2_2} + {3'd0, chk_m2_3} + {3'd0, chk_m2_4} + {3'd0, chk_m2_5} + {3'd0, chk_m2_6} + {3'd0, chk_m2_7};
    wire vote_m2 = (sum_m2 > 4'd4);
    wire chk_m3_0 = work_1[0] ^ work_1[4];
    wire chk_m3_1 = work_1[1] ^ work_1[5];
    wire chk_m3_2 = work_1[2] ^ work_1[6];
    wire chk_m3_3 = work_1[3] ^ work_1[7];
    wire chk_m3_4 = work_1[8] ^ work_1[12];
    wire chk_m3_5 = work_1[9] ^ work_1[13];
    wire chk_m3_6 = work_1[10] ^ work_1[14];
    wire chk_m3_7 = work_1[11] ^ work_1[15];
    wire [3:0] sum_m3 = {3'd0, chk_m3_0} + {3'd0, chk_m3_1} + {3'd0, chk_m3_2} + {3'd0, chk_m3_3} + {3'd0, chk_m3_4} + {3'd0, chk_m3_5} + {3'd0, chk_m3_6} + {3'd0, chk_m3_7};
    wire vote_m3 = (sum_m3 > 4'd4);
    wire chk_m4_0 = work_1[0] ^ work_1[8];
    wire chk_m4_1 = work_1[1] ^ work_1[9];
    wire chk_m4_2 = work_1[2] ^ work_1[10];
    wire chk_m4_3 = work_1[3] ^ work_1[11];
    wire chk_m4_4 = work_1[4] ^ work_1[12];
    wire chk_m4_5 = work_1[5] ^ work_1[13];
    wire chk_m4_6 = work_1[6] ^ work_1[14];
    wire chk_m4_7 = work_1[7] ^ work_1[15];
    wire [3:0] sum_m4 = {3'd0, chk_m4_0} + {3'd0, chk_m4_1} + {3'd0, chk_m4_2} + {3'd0, chk_m4_3} + {3'd0, chk_m4_4} + {3'd0, chk_m4_5} + {3'd0, chk_m4_6} + {3'd0, chk_m4_7};
    wire vote_m4 = (sum_m4 > 4'd4);
    wire [15:0] work_0;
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

    // --- Degree 0: 1 monomial(s), 16 disjoint checksums each (vote > 8) ---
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
    wire [4:0] sum_m0 = {4'd0, chk_m0_0} + {4'd0, chk_m0_1} + {4'd0, chk_m0_2} + {4'd0, chk_m0_3} + {4'd0, chk_m0_4} + {4'd0, chk_m0_5} + {4'd0, chk_m0_6} + {4'd0, chk_m0_7} + {4'd0, chk_m0_8} + {4'd0, chk_m0_9} + {4'd0, chk_m0_10} + {4'd0, chk_m0_11} + {4'd0, chk_m0_12} + {4'd0, chk_m0_13} + {4'd0, chk_m0_14} + {4'd0, chk_m0_15};
    wire vote_m0 = (sum_m0 > 5'd8);

    // Re-encode decoded RM monomials and map back to systematic ordering
    wire [15:0] reenc_sys;
    assign reenc_sys[0] = vote_m0;
    assign reenc_sys[1] = vote_m1 ^ vote_m0;
    assign reenc_sys[2] = vote_m2 ^ vote_m0;
    assign reenc_sys[3] = vote_m3 ^ vote_m0;
    assign reenc_sys[4] = vote_m4 ^ vote_m0;
    assign reenc_sys[5] = vote_m5 ^ vote_m1 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[6] = vote_m6 ^ vote_m2 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[7] = vote_m7 ^ vote_m3 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[8] = vote_m1 ^ vote_m2 ^ vote_m0;
    assign reenc_sys[9] = vote_m1 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[10] = vote_m2 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[11] = vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[12] = vote_m5 ^ vote_m6 ^ vote_m1 ^ vote_m2 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[13] = vote_m5 ^ vote_m7 ^ vote_m1 ^ vote_m3 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[14] = vote_m6 ^ vote_m7 ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m0;
    assign reenc_sys[15] = vote_m5 ^ vote_m6 ^ vote_m7 ^ vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m4 ^ vote_m0;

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

    wire [15:0] err_diff = reenc_sys ^ codeword_in;
    wire [4:0] err_weight = calc_popcount(err_diff);
    wire err_det_comb  = (err_diff != 16'b0);
    wire err_corr_comb = err_det_comb && (err_weight <= 5'd1);
    wire [7:0] dec_data_comb = err_corr_comb ? reenc_sys[7:0] : codeword_in[7:0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            codeword_out    <= 16'b0;
            data_out        <= 8'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                codeword_out    <= {parity_out, data_in};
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
            end
        end
    end
endmodule
