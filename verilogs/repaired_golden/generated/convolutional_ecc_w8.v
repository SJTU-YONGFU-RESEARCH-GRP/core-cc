// Repaired Rate-1/2 K=3 (7,5)_8 Terminated Convolutional Code codec for DATA_WIDTH=8 (N=20, steps=10, d_min=5, t=2)
// Architecture: Combinational GF(2) Trellis Encoder + Register-Exchange Viterbi ML FSM
// Regenerate: /usr/bin/python3 src/generate_convolutional_repaired_verilog.py

module convolutional_ecc_w8 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [7:0]    data_in,
    input  wire [19:0]    codeword_in,
    output reg  [19:0]    codeword_out,
    output reg  [7:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam S_IDLE = 1'b0;
    localparam S_RUN  = 1'b1;
    localparam [9:0] PM_INF = 10'd300;

    // Combinational Rate-1/2 K=3 (7,5)_8 Encoder (8 data + 2 zero tail bits)
    wire [19:0] encoded_comb;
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
    assign encoded_comb[16]     = data_in[7] ^ data_in[6];
    assign encoded_comb[17] = data_in[6];
    assign encoded_comb[18]     = data_in[7];
    assign encoded_comb[19] = data_in[7];

    reg fsm_state;
    reg [19:0] cw_shift;
    reg [3:0] step_cnt;
    reg [9:0] pm0, pm1, pm2, pm3;
    reg [7:0] path0, path1, path2, path3;

    wire [1:0] rx_pair = cw_shift[1:0];
    wire is_tail = (step_cnt >= 4'd8);
    wire [7:0] step_bit_mask = is_tail ? 8'b0 : ({7'b0, 1'b1} << step_cnt[2:0]);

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
    wire [7:0] next_path0 = sel0_p0 ? path0 : path2;

    wire [9:0] c0_1 = pm0 + bm_11;
    wire [9:0] c1_1 = pm2 + bm_00;
    wire sel1_p0    = (c0_1 <= c1_1);
    wire [9:0] next_pm1 = is_tail ? PM_INF : (sel1_p0 ? c0_1 : c1_1);
    wire [7:0] next_path1 = is_tail ? 8'b0 : ((sel1_p0 ? path0 : path2) | step_bit_mask);

    wire [9:0] c0_2 = pm1 + bm_01;
    wire [9:0] c1_2 = pm3 + bm_10;
    wire sel2_p0    = (c0_2 <= c1_2);
    wire [9:0] next_pm2 = sel2_p0 ? c0_2 : c1_2;
    wire [7:0] next_path2 = sel2_p0 ? path1 : path3;

    wire [9:0] c0_3 = pm1 + bm_10;
    wire [9:0] c1_3 = pm3 + bm_01;
    wire sel3_p0    = (c0_3 <= c1_3);
    wire [9:0] next_pm3 = is_tail ? PM_INF : (sel3_p0 ? c0_3 : c1_3);
    wire [7:0] next_path3 = is_tail ? 8'b0 : ((sel3_p0 ? path1 : path3) | step_bit_mask);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm_state       <= S_IDLE;
            cw_shift        <= 20'b0;
            step_cnt        <= 4'b0;
            pm0             <= 10'd0;
            pm1             <= PM_INF;
            pm2             <= PM_INF;
            pm3             <= PM_INF;
            path0           <= 8'b0;
            path1           <= 8'b0;
            path2           <= 8'b0;
            path3           <= 8'b0;
            codeword_out    <= 20'b0;
            data_out        <= 8'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                fsm_state       <= S_IDLE;
                codeword_out    <= encoded_comb;
                data_out        <= 8'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (fsm_state == S_RUN) begin
                codeword_out <= 20'b0;
                if (step_cnt == 4'd9) begin
                    fsm_state       <= S_IDLE;
                    data_out        <= next_path0;
                    error_detected  <= (next_pm0 != 10'd0);
                    error_corrected <= (next_pm0 >= 10'd1) && (next_pm0 <= 10'd2);
                    valid_out       <= 1'b1;
                end else begin
                    cw_shift <= {2'b00, cw_shift[19:2]};
                    step_cnt <= step_cnt + 4'd1;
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
                step_cnt     <= 4'b0;
                pm0          <= 10'd0;
                pm1          <= PM_INF;
                pm2          <= PM_INF;
                pm3          <= PM_INF;
                path0        <= 8'b0;
                path1        <= 8'b0;
                path2        <= 8'b0;
                path3        <= 8'b0;
                codeword_out <= 20'b0;
            end
        end
    end
endmodule
