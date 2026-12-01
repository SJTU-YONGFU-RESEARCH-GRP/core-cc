// Repaired Rate-1/2 Structured/QC-LDPC codec for DATA_WIDTH=4 (N=8, K=4)
// Algorithm: Layered Normalized Min-Sum (3/4), max_sweeps=6, l_ch=6, t_accept=1
// Regenerate: /usr/bin/python3 src/generate_ldpc_repaired_verilog.py

module ldpc_ecc_w4 (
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

    localparam [0:0] S_IDLE = 1'b0, S_LAYER = 1'b1;
    localparam [1:0] MAX_LAYER = 2'd3;
    localparam [2:0] MAX_SWEEP = 3'd5;
    localparam [3:0] T_ACCEPT  = 4'd1;

    // Systematic Encoder: G = [I_K | P^T]
    wire [3:0] parity_out;
    assign parity_out[0] = data_in[1] ^ data_in[2] ^ data_in[3];
    assign parity_out[1] = data_in[0] ^ data_in[2] ^ data_in[3];
    assign parity_out[2] = data_in[0] ^ data_in[1] ^ data_in[3];
    assign parity_out[3] = data_in[0] ^ data_in[1] ^ data_in[2];

    // Helper arithmetic matching LdpcCodec fixed-point rules
    function automatic signed [5:0] clip_v2c;
        input signed [7:0] x;
        begin
            if (x > 8'sd31)       clip_v2c = 6'sd31;
            else if (x < -8'sd31) clip_v2c = -6'sd31;
            else                  clip_v2c = x[5:0];
        end
    endfunction

    function automatic signed [6:0] sat_llr;
        input signed [7:0] x;
        begin
            if (x > 8'sd63)       sat_llr = 7'sd63;
            else if (x < -8'sd63) sat_llr = -7'sd63;
            else                  sat_llr = x[6:0];
        end
    endfunction

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic [4:0] abs6_to_5;
        input signed [5:0] x;
        reg [5:0] tmp;
        begin
            tmp = x[5] ? (6'd0 - x) : x;
            abs6_to_5 = tmp[4:0];
        end
    endfunction

    function automatic [4:0] scale_nms34;
        input [4:0] mag;
        reg [6:0] prod;
        begin
            prod = {2'b00, mag} + {1'b0, mag, 1'b0};
            scale_nms34 = prod[6:2];
        end
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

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

    // Combinational zero-syndrome check on codeword_in (1-cycle clean fast path)
    wire [3:0] init_syn;
    assign init_syn[0] = codeword_in[1] ^ codeword_in[2] ^ codeword_in[3] ^ codeword_in[4];
    assign init_syn[1] = codeword_in[0] ^ codeword_in[2] ^ codeword_in[3] ^ codeword_in[5];
    assign init_syn[2] = codeword_in[0] ^ codeword_in[1] ^ codeword_in[3] ^ codeword_in[6];
    assign init_syn[3] = codeword_in[0] ^ codeword_in[1] ^ codeword_in[2] ^ codeword_in[7];
    wire init_has_error = |init_syn;

    // State and LLR / C2V storage
    reg state;
    reg [1:0] layer_idx;
    reg [2:0] sweep_idx;
    reg [7:0] rx_reg;
    reg signed [6:0] llr_reg_0;
    reg signed [6:0] llr_reg_1;
    reg signed [6:0] llr_reg_2;
    reg signed [6:0] llr_reg_3;
    reg signed [6:0] llr_reg_4;
    reg signed [6:0] llr_reg_5;
    reg signed [6:0] llr_reg_6;
    reg signed [6:0] llr_reg_7;
    reg signed [5:0] c2v_reg_0;
    reg signed [5:0] c2v_reg_1;
    reg signed [5:0] c2v_reg_2;
    reg signed [5:0] c2v_reg_3;
    reg signed [5:0] c2v_reg_4;
    reg signed [5:0] c2v_reg_5;
    reg signed [5:0] c2v_reg_6;
    reg signed [5:0] c2v_reg_7;
    reg signed [5:0] c2v_reg_8;
    reg signed [5:0] c2v_reg_9;
    reg signed [5:0] c2v_reg_10;
    reg signed [5:0] c2v_reg_11;
    reg signed [5:0] c2v_reg_12;
    reg signed [5:0] c2v_reg_13;
    reg signed [5:0] c2v_reg_14;
    reg signed [5:0] c2v_reg_15;

    // Layered Normalized Min-Sum Datapath (1 parallel CNU slot(s))
    reg signed [5:0] slot_0_out_c2v_0;
    reg signed [6:0] slot_0_out_llr_0;
    reg signed [5:0] slot_0_out_c2v_1;
    reg signed [6:0] slot_0_out_llr_1;
    reg signed [5:0] slot_0_out_c2v_2;
    reg signed [6:0] slot_0_out_llr_2;
    reg signed [5:0] slot_0_out_c2v_3;
    reg signed [6:0] slot_0_out_llr_3;
    always @(*) begin : blk_cnu_slot_0
        reg signed [5:0] v2c_arr [0:3];
        reg [4:0]        mag_arr [0:3];
        reg              sgn_arr [0:3];
        reg [3:0]        act_deg;
        reg              tot_sgn;
        reg [4:0]        min1;
        reg [4:0]        min2;
        integer          min_idx;
        integer          j_i;
        reg [4:0]        raw_m;
        reg [4:0]        scaled_m;
        reg              s_out;
        reg signed [5:0] new_m;
        act_deg = 4'd0;
        for (j_i = 0; j_i < 4; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd4;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_0[5], c2v_reg_0[5], c2v_reg_0});
                v2c_arr[1] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_1[5], c2v_reg_1[5], c2v_reg_1});
                v2c_arr[2] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_2[5], c2v_reg_2[5], c2v_reg_2});
                v2c_arr[3] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_3[5], c2v_reg_3[5], c2v_reg_3});
            end
            2'd1: begin
                act_deg = 4'd4;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_4[5], c2v_reg_4[5], c2v_reg_4});
                v2c_arr[1] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_5[5], c2v_reg_5[5], c2v_reg_5});
                v2c_arr[2] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_6[5], c2v_reg_6[5], c2v_reg_6});
                v2c_arr[3] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_7[5], c2v_reg_7[5], c2v_reg_7});
            end
            2'd2: begin
                act_deg = 4'd4;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_8[5], c2v_reg_8[5], c2v_reg_8});
                v2c_arr[1] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_9[5], c2v_reg_9[5], c2v_reg_9});
                v2c_arr[2] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_10[5], c2v_reg_10[5], c2v_reg_10});
                v2c_arr[3] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_11[5], c2v_reg_11[5], c2v_reg_11});
            end
            2'd3: begin
                act_deg = 4'd4;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_12[5], c2v_reg_12[5], c2v_reg_12});
                v2c_arr[1] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_13[5], c2v_reg_13[5], c2v_reg_13});
                v2c_arr[2] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_14[5], c2v_reg_14[5], c2v_reg_14});
                v2c_arr[3] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_15[5], c2v_reg_15[5], c2v_reg_15});
            end
            default: begin
                act_deg = 4'd4;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 4; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 4; j_i = j_i + 1) begin
            if (j_i < integer'(act_deg)) begin
                if (mag_arr[j_i] < min1) begin
                    min2 = min1;
                    min1 = mag_arr[j_i];
                    min_idx = j_i;
                end else if (mag_arr[j_i] < min2) begin
                    min2 = mag_arr[j_i];
                end
            end
        end

        for (j_i = 0; j_i < 4; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_0_out_c2v_0 = new_m;
                    slot_0_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_0_out_c2v_1 = new_m;
                    slot_0_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_0_out_c2v_2 = new_m;
                    slot_0_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_0_out_c2v_3 = new_m;
                    slot_0_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    // Post-layer hard decision, syndrome, and bounded-distance difference
    reg signed [6:0] next_llr_0;
    always @(*) begin
        next_llr_0 = llr_reg_0;
        case (layer_idx)
            2'd1: next_llr_0 = slot_0_out_llr_0;
            2'd2: next_llr_0 = slot_0_out_llr_0;
            2'd3: next_llr_0 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_1;
    always @(*) begin
        next_llr_1 = llr_reg_1;
        case (layer_idx)
            2'd0: next_llr_1 = slot_0_out_llr_0;
            2'd2: next_llr_1 = slot_0_out_llr_1;
            2'd3: next_llr_1 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_2;
    always @(*) begin
        next_llr_2 = llr_reg_2;
        case (layer_idx)
            2'd0: next_llr_2 = slot_0_out_llr_1;
            2'd1: next_llr_2 = slot_0_out_llr_1;
            2'd3: next_llr_2 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_3;
    always @(*) begin
        next_llr_3 = llr_reg_3;
        case (layer_idx)
            2'd0: next_llr_3 = slot_0_out_llr_2;
            2'd1: next_llr_3 = slot_0_out_llr_2;
            2'd2: next_llr_3 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_4;
    always @(*) begin
        next_llr_4 = llr_reg_4;
        case (layer_idx)
            2'd0: next_llr_4 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_5;
    always @(*) begin
        next_llr_5 = llr_reg_5;
        case (layer_idx)
            2'd1: next_llr_5 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_6;
    always @(*) begin
        next_llr_6 = llr_reg_6;
        case (layer_idx)
            2'd2: next_llr_6 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_7;
    always @(*) begin
        next_llr_7 = llr_reg_7;
        case (layer_idx)
            2'd3: next_llr_7 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    wire [7:0] next_hard;
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_0 = next_llr_0;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[0] = next_llr_s_0[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_1 = next_llr_1;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[1] = next_llr_s_1[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_2 = next_llr_2;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[2] = next_llr_s_2[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_3 = next_llr_3;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[3] = next_llr_s_3[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_4 = next_llr_4;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[4] = next_llr_s_4[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_5 = next_llr_5;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[5] = next_llr_s_5[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_6 = next_llr_6;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[6] = next_llr_s_6[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_7 = next_llr_7;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[7] = next_llr_s_7[6];
    wire [3:0] next_syn;
    assign next_syn[0] = next_hard[1] ^ next_hard[2] ^ next_hard[3] ^ next_hard[4];
    assign next_syn[1] = next_hard[0] ^ next_hard[2] ^ next_hard[3] ^ next_hard[5];
    assign next_syn[2] = next_hard[0] ^ next_hard[1] ^ next_hard[3] ^ next_hard[6];
    assign next_syn[3] = next_hard[0] ^ next_hard[1] ^ next_hard[2] ^ next_hard[7];
    wire next_has_error = |next_syn;
    wire [7:0] next_diff = next_hard ^ rx_reg;
    wire [3:0] diff_weight = calc_popcount(next_diff);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            layer_idx       <= 2'd0;
            sweep_idx       <= 3'd0;
            rx_reg          <= 8'b0;
            codeword_out    <= 8'b0;
            data_out        <= 4'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
            llr_reg_0 <= 7'sd0;
            llr_reg_1 <= 7'sd0;
            llr_reg_2 <= 7'sd0;
            llr_reg_3 <= 7'sd0;
            llr_reg_4 <= 7'sd0;
            llr_reg_5 <= 7'sd0;
            llr_reg_6 <= 7'sd0;
            llr_reg_7 <= 7'sd0;
            c2v_reg_0 <= 6'sd0;
            c2v_reg_1 <= 6'sd0;
            c2v_reg_2 <= 6'sd0;
            c2v_reg_3 <= 6'sd0;
            c2v_reg_4 <= 6'sd0;
            c2v_reg_5 <= 6'sd0;
            c2v_reg_6 <= 6'sd0;
            c2v_reg_7 <= 6'sd0;
            c2v_reg_8 <= 6'sd0;
            c2v_reg_9 <= 6'sd0;
            c2v_reg_10 <= 6'sd0;
            c2v_reg_11 <= 6'sd0;
            c2v_reg_12 <= 6'sd0;
            c2v_reg_13 <= 6'sd0;
            c2v_reg_14 <= 6'sd0;
            c2v_reg_15 <= 6'sd0;
        end else begin
            valid_out <= 1'b0;
            case (state)
                S_IDLE: begin
                    if (encode_en) begin
                        codeword_out    <= {parity_out, data_in};
                        data_out        <= 4'b0;
                        error_detected  <= 1'b0;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                    end else if (decode_en) begin
                        if (!init_has_error) begin
                            codeword_out    <= 8'b0;
                            data_out        <= codeword_in[3:0];
                            error_detected  <= 1'b0;
                            error_corrected <= 1'b0;
                            valid_out       <= 1'b1;
                        end else begin
                            rx_reg    <= codeword_in;
                            layer_idx <= 2'd0;
                            sweep_idx <= 3'd0;
                            llr_reg_0 <= codeword_in[0] ? -7'sd6 : 7'sd6;
                            llr_reg_1 <= codeword_in[1] ? -7'sd6 : 7'sd6;
                            llr_reg_2 <= codeword_in[2] ? -7'sd6 : 7'sd6;
                            llr_reg_3 <= codeword_in[3] ? -7'sd6 : 7'sd6;
                            llr_reg_4 <= codeword_in[4] ? -7'sd6 : 7'sd6;
                            llr_reg_5 <= codeword_in[5] ? -7'sd6 : 7'sd6;
                            llr_reg_6 <= codeword_in[6] ? -7'sd6 : 7'sd6;
                            llr_reg_7 <= codeword_in[7] ? -7'sd6 : 7'sd6;
                            c2v_reg_0 <= 6'sd0;
                            c2v_reg_1 <= 6'sd0;
                            c2v_reg_2 <= 6'sd0;
                            c2v_reg_3 <= 6'sd0;
                            c2v_reg_4 <= 6'sd0;
                            c2v_reg_5 <= 6'sd0;
                            c2v_reg_6 <= 6'sd0;
                            c2v_reg_7 <= 6'sd0;
                            c2v_reg_8 <= 6'sd0;
                            c2v_reg_9 <= 6'sd0;
                            c2v_reg_10 <= 6'sd0;
                            c2v_reg_11 <= 6'sd0;
                            c2v_reg_12 <= 6'sd0;
                            c2v_reg_13 <= 6'sd0;
                            c2v_reg_14 <= 6'sd0;
                            c2v_reg_15 <= 6'sd0;
                            state     <= S_LAYER;
                        end
                    end
                end
                S_LAYER: begin
                    llr_reg_0 <= next_llr_0;
                    llr_reg_1 <= next_llr_1;
                    llr_reg_2 <= next_llr_2;
                    llr_reg_3 <= next_llr_3;
                    llr_reg_4 <= next_llr_4;
                    llr_reg_5 <= next_llr_5;
                    llr_reg_6 <= next_llr_6;
                    llr_reg_7 <= next_llr_7;
                    if (layer_idx == 2'd0) c2v_reg_0 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_1 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_2 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_3 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_4 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_5 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_6 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_7 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_8 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_9 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_10 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_11 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_12 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_13 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_14 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_15 <= slot_0_out_c2v_3;
                    if (!next_has_error) begin
                        codeword_out <= 8'b0;
                        if ((diff_weight >= 4'd1) && (diff_weight <= T_ACCEPT)) begin
                            data_out        <= next_hard[3:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b1;
                        end else begin
                            data_out        <= rx_reg[3:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b0;
                        end
                        valid_out <= 1'b1;
                        state     <= S_IDLE;
                    end else if ((layer_idx == MAX_LAYER) && (sweep_idx == MAX_SWEEP)) begin
                        codeword_out    <= 8'b0;
                        data_out        <= rx_reg[3:0];
                        error_detected  <= 1'b1;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                        state           <= S_IDLE;
                    end else if (layer_idx == MAX_LAYER) begin
                        layer_idx <= 2'd0;
                        sweep_idx <= sweep_idx + 1'b1;
                    end else begin
                        layer_idx <= layer_idx + 1'b1;
                    end
                end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
