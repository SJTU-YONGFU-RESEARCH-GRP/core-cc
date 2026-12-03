// Repaired Rate-1/2 K=3 (7,5)_8 Terminated Convolutional Code codec for DATA_WIDTH=64 (N=132, steps=66, d_min=5, t=2)
// Architecture: Combinational GF(2) Trellis Encoder + Register-Exchange Viterbi ML FSM
// Regenerate: /usr/bin/python3 src/generate_convolutional_repaired_verilog.py

module convolutional_ecc_w64 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [63:0]    data_in,
    input  wire [131:0]    codeword_in,
    output reg  [131:0]    codeword_out,
    output reg  [63:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam S_IDLE = 1'b0;
    localparam S_RUN  = 1'b1;
    localparam [9:0] PM_INF = 10'd300;

    // Combinational Rate-1/2 K=3 (7,5)_8 Encoder (64 data + 2 zero tail bits)
    wire [131:0] encoded_comb;
    assign encoded_comb[0]     = data_in[0];
    assign encoded_comb[1] = data_in[0];
    assign encoded_comb[2]     = data_in[1] ^ data_in[0];
    assign encoded_comb[3] = data_in[1];
    assign encoded_comb[4]     = data_in[2] ^ data_in[1] ^ data_in[0];
    assign encoded_comb[5] = data_in[2] ^ data_in[0];
    assign encoded_comb[6]     = data_in[3] ^ data_in[2] ^ data_in[1];
    assign encoded_comb[7] = data_in[3] ^ data_in[1];
    assign encoded_comb[8]     = data_in[4] ^ data_in[3] ^ data_in[2];
    assign encoded_comb[9] = data_in[4] ^ data_in[2];
    assign encoded_comb[10]     = data_in[5] ^ data_in[4] ^ data_in[3];
    assign encoded_comb[11] = data_in[5] ^ data_in[3];
    assign encoded_comb[12]     = data_in[6] ^ data_in[5] ^ data_in[4];
    assign encoded_comb[13] = data_in[6] ^ data_in[4];
    assign encoded_comb[14]     = data_in[7] ^ data_in[6] ^ data_in[5];
    assign encoded_comb[15] = data_in[7] ^ data_in[5];
    assign encoded_comb[16]     = data_in[8] ^ data_in[7] ^ data_in[6];
    assign encoded_comb[17] = data_in[8] ^ data_in[6];
    assign encoded_comb[18]     = data_in[9] ^ data_in[8] ^ data_in[7];
    assign encoded_comb[19] = data_in[9] ^ data_in[7];
    assign encoded_comb[20]     = data_in[10] ^ data_in[9] ^ data_in[8];
    assign encoded_comb[21] = data_in[10] ^ data_in[8];
    assign encoded_comb[22]     = data_in[11] ^ data_in[10] ^ data_in[9];
    assign encoded_comb[23] = data_in[11] ^ data_in[9];
    assign encoded_comb[24]     = data_in[12] ^ data_in[11] ^ data_in[10];
    assign encoded_comb[25] = data_in[12] ^ data_in[10];
    assign encoded_comb[26]     = data_in[13] ^ data_in[12] ^ data_in[11];
    assign encoded_comb[27] = data_in[13] ^ data_in[11];
    assign encoded_comb[28]     = data_in[14] ^ data_in[13] ^ data_in[12];
    assign encoded_comb[29] = data_in[14] ^ data_in[12];
    assign encoded_comb[30]     = data_in[15] ^ data_in[14] ^ data_in[13];
    assign encoded_comb[31] = data_in[15] ^ data_in[13];
    assign encoded_comb[32]     = data_in[16] ^ data_in[15] ^ data_in[14];
    assign encoded_comb[33] = data_in[16] ^ data_in[14];
    assign encoded_comb[34]     = data_in[17] ^ data_in[16] ^ data_in[15];
    assign encoded_comb[35] = data_in[17] ^ data_in[15];
    assign encoded_comb[36]     = data_in[18] ^ data_in[17] ^ data_in[16];
    assign encoded_comb[37] = data_in[18] ^ data_in[16];
    assign encoded_comb[38]     = data_in[19] ^ data_in[18] ^ data_in[17];
    assign encoded_comb[39] = data_in[19] ^ data_in[17];
    assign encoded_comb[40]     = data_in[20] ^ data_in[19] ^ data_in[18];
    assign encoded_comb[41] = data_in[20] ^ data_in[18];
    assign encoded_comb[42]     = data_in[21] ^ data_in[20] ^ data_in[19];
    assign encoded_comb[43] = data_in[21] ^ data_in[19];
    assign encoded_comb[44]     = data_in[22] ^ data_in[21] ^ data_in[20];
    assign encoded_comb[45] = data_in[22] ^ data_in[20];
    assign encoded_comb[46]     = data_in[23] ^ data_in[22] ^ data_in[21];
    assign encoded_comb[47] = data_in[23] ^ data_in[21];
    assign encoded_comb[48]     = data_in[24] ^ data_in[23] ^ data_in[22];
    assign encoded_comb[49] = data_in[24] ^ data_in[22];
    assign encoded_comb[50]     = data_in[25] ^ data_in[24] ^ data_in[23];
    assign encoded_comb[51] = data_in[25] ^ data_in[23];
    assign encoded_comb[52]     = data_in[26] ^ data_in[25] ^ data_in[24];
    assign encoded_comb[53] = data_in[26] ^ data_in[24];
    assign encoded_comb[54]     = data_in[27] ^ data_in[26] ^ data_in[25];
    assign encoded_comb[55] = data_in[27] ^ data_in[25];
    assign encoded_comb[56]     = data_in[28] ^ data_in[27] ^ data_in[26];
    assign encoded_comb[57] = data_in[28] ^ data_in[26];
    assign encoded_comb[58]     = data_in[29] ^ data_in[28] ^ data_in[27];
    assign encoded_comb[59] = data_in[29] ^ data_in[27];
    assign encoded_comb[60]     = data_in[30] ^ data_in[29] ^ data_in[28];
    assign encoded_comb[61] = data_in[30] ^ data_in[28];
    assign encoded_comb[62]     = data_in[31] ^ data_in[30] ^ data_in[29];
    assign encoded_comb[63] = data_in[31] ^ data_in[29];
    assign encoded_comb[64]     = data_in[32] ^ data_in[31] ^ data_in[30];
    assign encoded_comb[65] = data_in[32] ^ data_in[30];
    assign encoded_comb[66]     = data_in[33] ^ data_in[32] ^ data_in[31];
    assign encoded_comb[67] = data_in[33] ^ data_in[31];
    assign encoded_comb[68]     = data_in[34] ^ data_in[33] ^ data_in[32];
    assign encoded_comb[69] = data_in[34] ^ data_in[32];
    assign encoded_comb[70]     = data_in[35] ^ data_in[34] ^ data_in[33];
    assign encoded_comb[71] = data_in[35] ^ data_in[33];
    assign encoded_comb[72]     = data_in[36] ^ data_in[35] ^ data_in[34];
    assign encoded_comb[73] = data_in[36] ^ data_in[34];
    assign encoded_comb[74]     = data_in[37] ^ data_in[36] ^ data_in[35];
    assign encoded_comb[75] = data_in[37] ^ data_in[35];
    assign encoded_comb[76]     = data_in[38] ^ data_in[37] ^ data_in[36];
    assign encoded_comb[77] = data_in[38] ^ data_in[36];
    assign encoded_comb[78]     = data_in[39] ^ data_in[38] ^ data_in[37];
    assign encoded_comb[79] = data_in[39] ^ data_in[37];
    assign encoded_comb[80]     = data_in[40] ^ data_in[39] ^ data_in[38];
    assign encoded_comb[81] = data_in[40] ^ data_in[38];
    assign encoded_comb[82]     = data_in[41] ^ data_in[40] ^ data_in[39];
    assign encoded_comb[83] = data_in[41] ^ data_in[39];
    assign encoded_comb[84]     = data_in[42] ^ data_in[41] ^ data_in[40];
    assign encoded_comb[85] = data_in[42] ^ data_in[40];
    assign encoded_comb[86]     = data_in[43] ^ data_in[42] ^ data_in[41];
    assign encoded_comb[87] = data_in[43] ^ data_in[41];
    assign encoded_comb[88]     = data_in[44] ^ data_in[43] ^ data_in[42];
    assign encoded_comb[89] = data_in[44] ^ data_in[42];
    assign encoded_comb[90]     = data_in[45] ^ data_in[44] ^ data_in[43];
    assign encoded_comb[91] = data_in[45] ^ data_in[43];
    assign encoded_comb[92]     = data_in[46] ^ data_in[45] ^ data_in[44];
    assign encoded_comb[93] = data_in[46] ^ data_in[44];
    assign encoded_comb[94]     = data_in[47] ^ data_in[46] ^ data_in[45];
    assign encoded_comb[95] = data_in[47] ^ data_in[45];
    assign encoded_comb[96]     = data_in[48] ^ data_in[47] ^ data_in[46];
    assign encoded_comb[97] = data_in[48] ^ data_in[46];
    assign encoded_comb[98]     = data_in[49] ^ data_in[48] ^ data_in[47];
    assign encoded_comb[99] = data_in[49] ^ data_in[47];
    assign encoded_comb[100]     = data_in[50] ^ data_in[49] ^ data_in[48];
    assign encoded_comb[101] = data_in[50] ^ data_in[48];
    assign encoded_comb[102]     = data_in[51] ^ data_in[50] ^ data_in[49];
    assign encoded_comb[103] = data_in[51] ^ data_in[49];
    assign encoded_comb[104]     = data_in[52] ^ data_in[51] ^ data_in[50];
    assign encoded_comb[105] = data_in[52] ^ data_in[50];
    assign encoded_comb[106]     = data_in[53] ^ data_in[52] ^ data_in[51];
    assign encoded_comb[107] = data_in[53] ^ data_in[51];
    assign encoded_comb[108]     = data_in[54] ^ data_in[53] ^ data_in[52];
    assign encoded_comb[109] = data_in[54] ^ data_in[52];
    assign encoded_comb[110]     = data_in[55] ^ data_in[54] ^ data_in[53];
    assign encoded_comb[111] = data_in[55] ^ data_in[53];
    assign encoded_comb[112]     = data_in[56] ^ data_in[55] ^ data_in[54];
    assign encoded_comb[113] = data_in[56] ^ data_in[54];
    assign encoded_comb[114]     = data_in[57] ^ data_in[56] ^ data_in[55];
    assign encoded_comb[115] = data_in[57] ^ data_in[55];
    assign encoded_comb[116]     = data_in[58] ^ data_in[57] ^ data_in[56];
    assign encoded_comb[117] = data_in[58] ^ data_in[56];
    assign encoded_comb[118]     = data_in[59] ^ data_in[58] ^ data_in[57];
    assign encoded_comb[119] = data_in[59] ^ data_in[57];
    assign encoded_comb[120]     = data_in[60] ^ data_in[59] ^ data_in[58];
    assign encoded_comb[121] = data_in[60] ^ data_in[58];
    assign encoded_comb[122]     = data_in[61] ^ data_in[60] ^ data_in[59];
    assign encoded_comb[123] = data_in[61] ^ data_in[59];
    assign encoded_comb[124]     = data_in[62] ^ data_in[61] ^ data_in[60];
    assign encoded_comb[125] = data_in[62] ^ data_in[60];
    assign encoded_comb[126]     = data_in[63] ^ data_in[62] ^ data_in[61];
    assign encoded_comb[127] = data_in[63] ^ data_in[61];
    assign encoded_comb[128]     = data_in[63] ^ data_in[62];
    assign encoded_comb[129] = data_in[62];
    assign encoded_comb[130]     = data_in[63];
    assign encoded_comb[131] = data_in[63];

    reg fsm_state;
    reg [131:0] cw_shift;
    reg [6:0] step_cnt;
    reg [9:0] pm0, pm1, pm2, pm3;
    reg [63:0] path0, path1, path2, path3;

    wire [1:0] rx_pair = cw_shift[1:0];
    wire is_tail = (step_cnt >= 7'd64);
    wire [63:0] step_bit_mask = is_tail ? 64'b0 : ({63'b0, 1'b1} << step_cnt[5:0]);

    // 2-bit Hamming branch metrics for expected output pairs (o2, o1) in {00, 11, 01, 10}
    wire [9:0] bm_00 = {8'b0, ({1'b0, rx_pair[1]}  + {1'b0, rx_pair[0]})};
    wire [9:0] bm_11 = {8'b0, ({1'b0, ~rx_pair[1]} + {1'b0, ~rx_pair[0]})};
    wire [9:0] bm_01 = {8'b0, ({1'b0, rx_pair[1]}  + {1'b0, ~rx_pair[0]})};
    wire [9:0] bm_10 = {8'b0, ({1'b0, ~rx_pair[1]} + {1'b0, rx_pair[0]})};

    // 4-state ACS candidates with canonical tie-break (c0 <= c1 selects p0)
    wire [9:0] c0_0 = pm0 + bm_00;
    wire [9:0] c1_0 = pm2 + bm_11;
    wire sel0_p0    = (c0_0 <= c1_0);
    wire [9:0] next_pm0 = sel0_p0 ? c0_0 : c1_0;
    wire [63:0] next_path0 = sel0_p0 ? path0 : path2;

    wire [9:0] c0_1 = pm0 + bm_11;
    wire [9:0] c1_1 = pm2 + bm_00;
    wire sel1_p0    = (c0_1 <= c1_1);
    wire [9:0] next_pm1 = is_tail ? PM_INF : (sel1_p0 ? c0_1 : c1_1);
    wire [63:0] next_path1 = is_tail ? 64'b0 : ((sel1_p0 ? path0 : path2) | step_bit_mask);

    wire [9:0] c0_2 = pm1 + bm_01;
    wire [9:0] c1_2 = pm3 + bm_10;
    wire sel2_p0    = (c0_2 <= c1_2);
    wire [9:0] next_pm2 = sel2_p0 ? c0_2 : c1_2;
    wire [63:0] next_path2 = sel2_p0 ? path1 : path3;

    wire [9:0] c0_3 = pm1 + bm_10;
    wire [9:0] c1_3 = pm3 + bm_01;
    wire sel3_p0    = (c0_3 <= c1_3);
    wire [9:0] next_pm3 = is_tail ? PM_INF : (sel3_p0 ? c0_3 : c1_3);
    wire [63:0] next_path3 = is_tail ? 64'b0 : ((sel3_p0 ? path1 : path3) | step_bit_mask);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm_state       <= S_IDLE;
            cw_shift        <= 132'b0;
            step_cnt        <= 7'b0;
            pm0             <= 10'd0;
            pm1             <= PM_INF;
            pm2             <= PM_INF;
            pm3             <= PM_INF;
            path0           <= 64'b0;
            path1           <= 64'b0;
            path2           <= 64'b0;
            path3           <= 64'b0;
            codeword_out    <= 132'b0;
            data_out        <= 64'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                fsm_state       <= S_IDLE;
                codeword_out    <= encoded_comb;
                data_out        <= 64'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (fsm_state == S_RUN) begin
                codeword_out <= 132'b0;
                if (step_cnt == 7'd65) begin
                    fsm_state       <= S_IDLE;
                    data_out        <= next_path0;
                    error_detected  <= (next_pm0 != 10'd0);
                    error_corrected <= (next_pm0 >= 10'd1) && (next_pm0 <= 10'd2);
                    valid_out       <= 1'b1;
                end else begin
                    cw_shift <= {2'b00, cw_shift[131:2]};
                    step_cnt <= step_cnt + 7'd1;
                    pm0      <= next_pm0;
                    pm1      <= next_pm1;
                    pm2      <= next_pm2;
                    pm3      <= next_pm3;
                    path0    <= next_path0;
                    path1    <= next_path1;
                    path2    <= next_path2;
                    path3    <= next_path3;
                end
            end else if (decode_en) begin
                fsm_state    <= S_RUN;
                cw_shift     <= codeword_in;
                step_cnt     <= 7'b0;
                pm0          <= 10'd0;
                pm1          <= PM_INF;
                pm2          <= PM_INF;
                pm3          <= PM_INF;
                path0        <= 64'b0;
                path1        <= 64'b0;
                path2        <= 64'b0;
                path3        <= 64'b0;
                codeword_out <= 132'b0;
            end
        end
    end
endmodule
