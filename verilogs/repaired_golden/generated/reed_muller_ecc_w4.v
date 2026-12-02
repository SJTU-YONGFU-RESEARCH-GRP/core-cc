// Repaired Systematic Reed-Muller RM(1,3) codec for DATA_WIDTH=4 (N=8, d_min=4, t=1)
// Architecture: 1-cycle Systematic G=[I|P^T] Encoder + Reed (1954) Majority-Logic Peeling Decoder
// Regenerate: /usr/bin/python3 src/generate_rm_repaired_verilog.py

module reed_muller_ecc_w4 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [3:0]    data_in,
    input  wire [7:0]    codeword_in,
    output reg  [7:0]    codeword_out,
    output reg  [3:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    // Combinational Systematic Encoder: {parity_out, data_in}
    wire [3:0] parity_out;
    assign parity_out[0] = data_in[0] ^ data_in[1] ^ data_in[2];
    assign parity_out[1] = data_in[0] ^ data_in[1] ^ data_in[3];
    assign parity_out[2] = data_in[0] ^ data_in[2] ^ data_in[3];
    assign parity_out[3] = data_in[1] ^ data_in[2] ^ data_in[3];

    // Permute systematic codeword_in to standard RM hypercube coordinates 0..N-1
    wire [7:0] rx_std;
    assign rx_std[0] = codeword_in[0];
    assign rx_std[1] = codeword_in[1];
    assign rx_std[2] = codeword_in[2];
    assign rx_std[4] = codeword_in[3];
    assign rx_std[3] = codeword_in[4];
    assign rx_std[5] = codeword_in[5];
    assign rx_std[6] = codeword_in[6];
    assign rx_std[7] = codeword_in[7];

    // Reed Majority-Logic Peeling across degrees 1 down to 0
    wire [7:0] work_1 = rx_std;
    // --- Degree 1: 3 monomial(s), 4 disjoint checksums each (vote > 2) ---
    wire chk_m1_0 = work_1[0] ^ work_1[1];
    wire chk_m1_1 = work_1[2] ^ work_1[3];
    wire chk_m1_2 = work_1[4] ^ work_1[5];
    wire chk_m1_3 = work_1[6] ^ work_1[7];
    wire [2:0] sum_m1 = {2'd0, chk_m1_0} + {2'd0, chk_m1_1} + {2'd0, chk_m1_2} + {2'd0, chk_m1_3};
    wire vote_m1 = (sum_m1 > 3'd2);
    wire chk_m2_0 = work_1[0] ^ work_1[2];
    wire chk_m2_1 = work_1[1] ^ work_1[3];
    wire chk_m2_2 = work_1[4] ^ work_1[6];
    wire chk_m2_3 = work_1[5] ^ work_1[7];
    wire [2:0] sum_m2 = {2'd0, chk_m2_0} + {2'd0, chk_m2_1} + {2'd0, chk_m2_2} + {2'd0, chk_m2_3};
    wire vote_m2 = (sum_m2 > 3'd2);
    wire chk_m3_0 = work_1[0] ^ work_1[4];
    wire chk_m3_1 = work_1[1] ^ work_1[5];
    wire chk_m3_2 = work_1[2] ^ work_1[6];
    wire chk_m3_3 = work_1[3] ^ work_1[7];
    wire [2:0] sum_m3 = {2'd0, chk_m3_0} + {2'd0, chk_m3_1} + {2'd0, chk_m3_2} + {2'd0, chk_m3_3};
    wire vote_m3 = (sum_m3 > 3'd2);
    wire [7:0] work_0;
    assign work_0[0] = work_1[0];
    assign work_0[1] = work_1[1] ^ vote_m1;
    assign work_0[2] = work_1[2] ^ vote_m2;
    assign work_0[3] = work_1[3] ^ vote_m1 ^ vote_m2;
    assign work_0[4] = work_1[4] ^ vote_m3;
    assign work_0[5] = work_1[5] ^ vote_m1 ^ vote_m3;
    assign work_0[6] = work_1[6] ^ vote_m2 ^ vote_m3;
    assign work_0[7] = work_1[7] ^ vote_m1 ^ vote_m2 ^ vote_m3;

    // --- Degree 0: 1 monomial(s), 8 disjoint checksums each (vote > 4) ---
    wire chk_m0_0 = work_0[0];
    wire chk_m0_1 = work_0[1];
    wire chk_m0_2 = work_0[2];
    wire chk_m0_3 = work_0[3];
    wire chk_m0_4 = work_0[4];
    wire chk_m0_5 = work_0[5];
    wire chk_m0_6 = work_0[6];
    wire chk_m0_7 = work_0[7];
    wire [3:0] sum_m0 = {3'd0, chk_m0_0} + {3'd0, chk_m0_1} + {3'd0, chk_m0_2} + {3'd0, chk_m0_3} + {3'd0, chk_m0_4} + {3'd0, chk_m0_5} + {3'd0, chk_m0_6} + {3'd0, chk_m0_7};
    wire vote_m0 = (sum_m0 > 4'd4);

    // Re-encode decoded RM monomials and map back to systematic ordering
    wire [7:0] reenc_sys;
    assign reenc_sys[0] = vote_m0;
    assign reenc_sys[1] = vote_m1 ^ vote_m0;
    assign reenc_sys[2] = vote_m2 ^ vote_m0;
    assign reenc_sys[3] = vote_m3 ^ vote_m0;
    assign reenc_sys[4] = vote_m1 ^ vote_m2 ^ vote_m0;
    assign reenc_sys[5] = vote_m1 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[6] = vote_m2 ^ vote_m3 ^ vote_m0;
    assign reenc_sys[7] = vote_m1 ^ vote_m2 ^ vote_m3 ^ vote_m0;

    function automatic [3:0] calc_popcount;
        input [7:0] v;
        integer idx;
        reg [3:0] acc;
        begin
            acc = 4'd0;
            for (idx = 0; idx < 8; idx = idx + 1) begin
                acc = acc + {{3{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction

    wire [7:0] err_diff = reenc_sys ^ codeword_in;
    wire [3:0] err_weight = calc_popcount(err_diff);
    wire err_det_comb  = (err_diff != 8'b0);
    wire err_corr_comb = err_det_comb && (err_weight <= 4'd1);
    wire [3:0] dec_data_comb = err_corr_comb ? reenc_sys[3:0] : codeword_in[3:0];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            codeword_out    <= 8'b0;
            data_out        <= 4'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                codeword_out    <= {parity_out, data_in};
                data_out        <= 4'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (decode_en) begin
                codeword_out    <= 8'b0;
                data_out        <= dec_data_comb;
                error_detected  <= err_det_comb;
                error_corrected <= err_corr_comb;
                valid_out       <= 1'b1;
            end
        end
    end
endmodule
