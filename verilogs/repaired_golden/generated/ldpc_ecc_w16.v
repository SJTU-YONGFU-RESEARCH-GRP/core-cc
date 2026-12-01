// Repaired Rate-1/2 Structured/QC-LDPC codec for DATA_WIDTH=16 (N=32, K=16)
// Algorithm: Layered Normalized Min-Sum (3/4), max_sweeps=8, l_ch=5, t_accept=3
// Regenerate: /usr/bin/python3 src/generate_ldpc_repaired_verilog.py

module ldpc_ecc_w16 (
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

    localparam [0:0] S_IDLE = 1'b0, S_LAYER = 1'b1;
    localparam [3:0] MAX_LAYER = 4'd15;
    localparam [2:0] MAX_SWEEP = 3'd7;
    localparam [5:0] T_ACCEPT  = 6'd3;

    // Systematic Encoder: G = [I_K | P^T]
    wire [15:0] parity_out;
    assign parity_out[0] = data_in[1] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[13];
    assign parity_out[1] = data_in[0] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[12];
    assign parity_out[2] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[9] ^ data_in[11] ^ data_in[13] ^ data_in[15];
    assign parity_out[3] = data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[9] ^ data_in[11] ^ data_in[15];
    assign parity_out[4] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[12] ^ data_in[14];
    assign parity_out[5] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[7] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[15];
    assign parity_out[6] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[12] ^ data_in[13];
    assign parity_out[7] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[11] ^ data_in[12] ^ data_in[14];
    assign parity_out[8] = data_in[0] ^ data_in[5] ^ data_in[8] ^ data_in[10] ^ data_in[13] ^ data_in[14] ^ data_in[15];
    assign parity_out[9] = data_in[6] ^ data_in[7] ^ data_in[9] ^ data_in[11] ^ data_in[14] ^ data_in[15];
    assign parity_out[10] = data_in[2] ^ data_in[8] ^ data_in[9] ^ data_in[13] ^ data_in[14];
    assign parity_out[11] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[15];
    assign parity_out[12] = data_in[0] ^ data_in[1] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[13];
    assign parity_out[13] = data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[15];
    assign parity_out[14] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[15];
    assign parity_out[15] = data_in[3] ^ data_in[4] ^ data_in[13] ^ data_in[15];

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

    // Combinational zero-syndrome check on codeword_in (1-cycle clean fast path)
    wire [15:0] init_syn;
    assign init_syn[0] = codeword_in[4] ^ codeword_in[7] ^ codeword_in[13] ^ codeword_in[14] ^ codeword_in[16] ^ codeword_in[17] ^ codeword_in[20];
    assign init_syn[1] = codeword_in[2] ^ codeword_in[6] ^ codeword_in[17] ^ codeword_in[18] ^ codeword_in[21];
    assign init_syn[2] = codeword_in[3] ^ codeword_in[7] ^ codeword_in[12] ^ codeword_in[18] ^ codeword_in[19] ^ codeword_in[22];
    assign init_syn[3] = codeword_in[2] ^ codeword_in[5] ^ codeword_in[15] ^ codeword_in[19] ^ codeword_in[20] ^ codeword_in[23];
    assign init_syn[4] = codeword_in[3] ^ codeword_in[10] ^ codeword_in[11] ^ codeword_in[20] ^ codeword_in[21] ^ codeword_in[24];
    assign init_syn[5] = codeword_in[0] ^ codeword_in[5] ^ codeword_in[14] ^ codeword_in[21] ^ codeword_in[22] ^ codeword_in[25];
    assign init_syn[6] = codeword_in[4] ^ codeword_in[9] ^ codeword_in[11] ^ codeword_in[22] ^ codeword_in[23] ^ codeword_in[26];
    assign init_syn[7] = codeword_in[0] ^ codeword_in[8] ^ codeword_in[12] ^ codeword_in[23] ^ codeword_in[24] ^ codeword_in[27];
    assign init_syn[8] = codeword_in[1] ^ codeword_in[7] ^ codeword_in[24] ^ codeword_in[25] ^ codeword_in[28];
    assign init_syn[9] = codeword_in[2] ^ codeword_in[8] ^ codeword_in[10] ^ codeword_in[13] ^ codeword_in[25] ^ codeword_in[26] ^ codeword_in[29];
    assign init_syn[10] = codeword_in[3] ^ codeword_in[6] ^ codeword_in[14] ^ codeword_in[26] ^ codeword_in[27] ^ codeword_in[30];
    assign init_syn[11] = codeword_in[5] ^ codeword_in[9] ^ codeword_in[13] ^ codeword_in[27] ^ codeword_in[28] ^ codeword_in[31];
    assign init_syn[12] = codeword_in[0] ^ codeword_in[6] ^ codeword_in[15] ^ codeword_in[16] ^ codeword_in[28] ^ codeword_in[29];
    assign init_syn[13] = codeword_in[1] ^ codeword_in[9] ^ codeword_in[12] ^ codeword_in[17] ^ codeword_in[29] ^ codeword_in[30];
    assign init_syn[14] = codeword_in[4] ^ codeword_in[10] ^ codeword_in[15] ^ codeword_in[18] ^ codeword_in[30] ^ codeword_in[31];
    assign init_syn[15] = codeword_in[1] ^ codeword_in[8] ^ codeword_in[11] ^ codeword_in[16] ^ codeword_in[19] ^ codeword_in[31];
    wire init_has_error = |init_syn;

    // State and LLR / C2V storage
    reg state;
    reg [3:0] layer_idx;
    reg [2:0] sweep_idx;
    reg [31:0] rx_reg;
    reg signed [6:0] llr_reg_0;
    reg signed [6:0] llr_reg_1;
    reg signed [6:0] llr_reg_2;
    reg signed [6:0] llr_reg_3;
    reg signed [6:0] llr_reg_4;
    reg signed [6:0] llr_reg_5;
    reg signed [6:0] llr_reg_6;
    reg signed [6:0] llr_reg_7;
    reg signed [6:0] llr_reg_8;
    reg signed [6:0] llr_reg_9;
    reg signed [6:0] llr_reg_10;
    reg signed [6:0] llr_reg_11;
    reg signed [6:0] llr_reg_12;
    reg signed [6:0] llr_reg_13;
    reg signed [6:0] llr_reg_14;
    reg signed [6:0] llr_reg_15;
    reg signed [6:0] llr_reg_16;
    reg signed [6:0] llr_reg_17;
    reg signed [6:0] llr_reg_18;
    reg signed [6:0] llr_reg_19;
    reg signed [6:0] llr_reg_20;
    reg signed [6:0] llr_reg_21;
    reg signed [6:0] llr_reg_22;
    reg signed [6:0] llr_reg_23;
    reg signed [6:0] llr_reg_24;
    reg signed [6:0] llr_reg_25;
    reg signed [6:0] llr_reg_26;
    reg signed [6:0] llr_reg_27;
    reg signed [6:0] llr_reg_28;
    reg signed [6:0] llr_reg_29;
    reg signed [6:0] llr_reg_30;
    reg signed [6:0] llr_reg_31;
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
    reg signed [5:0] c2v_reg_16;
    reg signed [5:0] c2v_reg_17;
    reg signed [5:0] c2v_reg_18;
    reg signed [5:0] c2v_reg_19;
    reg signed [5:0] c2v_reg_20;
    reg signed [5:0] c2v_reg_21;
    reg signed [5:0] c2v_reg_22;
    reg signed [5:0] c2v_reg_23;
    reg signed [5:0] c2v_reg_24;
    reg signed [5:0] c2v_reg_25;
    reg signed [5:0] c2v_reg_26;
    reg signed [5:0] c2v_reg_27;
    reg signed [5:0] c2v_reg_28;
    reg signed [5:0] c2v_reg_29;
    reg signed [5:0] c2v_reg_30;
    reg signed [5:0] c2v_reg_31;
    reg signed [5:0] c2v_reg_32;
    reg signed [5:0] c2v_reg_33;
    reg signed [5:0] c2v_reg_34;
    reg signed [5:0] c2v_reg_35;
    reg signed [5:0] c2v_reg_36;
    reg signed [5:0] c2v_reg_37;
    reg signed [5:0] c2v_reg_38;
    reg signed [5:0] c2v_reg_39;
    reg signed [5:0] c2v_reg_40;
    reg signed [5:0] c2v_reg_41;
    reg signed [5:0] c2v_reg_42;
    reg signed [5:0] c2v_reg_43;
    reg signed [5:0] c2v_reg_44;
    reg signed [5:0] c2v_reg_45;
    reg signed [5:0] c2v_reg_46;
    reg signed [5:0] c2v_reg_47;
    reg signed [5:0] c2v_reg_48;
    reg signed [5:0] c2v_reg_49;
    reg signed [5:0] c2v_reg_50;
    reg signed [5:0] c2v_reg_51;
    reg signed [5:0] c2v_reg_52;
    reg signed [5:0] c2v_reg_53;
    reg signed [5:0] c2v_reg_54;
    reg signed [5:0] c2v_reg_55;
    reg signed [5:0] c2v_reg_56;
    reg signed [5:0] c2v_reg_57;
    reg signed [5:0] c2v_reg_58;
    reg signed [5:0] c2v_reg_59;
    reg signed [5:0] c2v_reg_60;
    reg signed [5:0] c2v_reg_61;
    reg signed [5:0] c2v_reg_62;
    reg signed [5:0] c2v_reg_63;
    reg signed [5:0] c2v_reg_64;
    reg signed [5:0] c2v_reg_65;
    reg signed [5:0] c2v_reg_66;
    reg signed [5:0] c2v_reg_67;
    reg signed [5:0] c2v_reg_68;
    reg signed [5:0] c2v_reg_69;
    reg signed [5:0] c2v_reg_70;
    reg signed [5:0] c2v_reg_71;
    reg signed [5:0] c2v_reg_72;
    reg signed [5:0] c2v_reg_73;
    reg signed [5:0] c2v_reg_74;
    reg signed [5:0] c2v_reg_75;
    reg signed [5:0] c2v_reg_76;
    reg signed [5:0] c2v_reg_77;
    reg signed [5:0] c2v_reg_78;
    reg signed [5:0] c2v_reg_79;
    reg signed [5:0] c2v_reg_80;
    reg signed [5:0] c2v_reg_81;
    reg signed [5:0] c2v_reg_82;
    reg signed [5:0] c2v_reg_83;
    reg signed [5:0] c2v_reg_84;
    reg signed [5:0] c2v_reg_85;
    reg signed [5:0] c2v_reg_86;
    reg signed [5:0] c2v_reg_87;
    reg signed [5:0] c2v_reg_88;
    reg signed [5:0] c2v_reg_89;
    reg signed [5:0] c2v_reg_90;
    reg signed [5:0] c2v_reg_91;
    reg signed [5:0] c2v_reg_92;
    reg signed [5:0] c2v_reg_93;
    reg signed [5:0] c2v_reg_94;
    reg signed [5:0] c2v_reg_95;

    // Layered Normalized Min-Sum Datapath (1 parallel CNU slot(s))
    reg signed [5:0] slot_0_out_c2v_0;
    reg signed [6:0] slot_0_out_llr_0;
    reg signed [5:0] slot_0_out_c2v_1;
    reg signed [6:0] slot_0_out_llr_1;
    reg signed [5:0] slot_0_out_c2v_2;
    reg signed [6:0] slot_0_out_llr_2;
    reg signed [5:0] slot_0_out_c2v_3;
    reg signed [6:0] slot_0_out_llr_3;
    reg signed [5:0] slot_0_out_c2v_4;
    reg signed [6:0] slot_0_out_llr_4;
    reg signed [5:0] slot_0_out_c2v_5;
    reg signed [6:0] slot_0_out_llr_5;
    reg signed [5:0] slot_0_out_c2v_6;
    reg signed [6:0] slot_0_out_llr_6;
    always @(*) begin : blk_cnu_slot_0
        reg signed [5:0] v2c_arr [0:6];
        reg [4:0]        mag_arr [0:6];
        reg              sgn_arr [0:6];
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
        for (j_i = 0; j_i < 7; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            4'd0: begin
                act_deg = 4'd7;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_0[5], c2v_reg_0[5], c2v_reg_0});
                v2c_arr[1] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_1[5], c2v_reg_1[5], c2v_reg_1});
                v2c_arr[2] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_2[5], c2v_reg_2[5], c2v_reg_2});
                v2c_arr[3] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_3[5], c2v_reg_3[5], c2v_reg_3});
                v2c_arr[4] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_4[5], c2v_reg_4[5], c2v_reg_4});
                v2c_arr[5] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_5[5], c2v_reg_5[5], c2v_reg_5});
                v2c_arr[6] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_6[5], c2v_reg_6[5], c2v_reg_6});
            end
            4'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_7[5], c2v_reg_7[5], c2v_reg_7});
                v2c_arr[1] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_8[5], c2v_reg_8[5], c2v_reg_8});
                v2c_arr[2] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_9[5], c2v_reg_9[5], c2v_reg_9});
                v2c_arr[3] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_10[5], c2v_reg_10[5], c2v_reg_10});
                v2c_arr[4] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_11[5], c2v_reg_11[5], c2v_reg_11});
            end
            4'd2: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_12[5], c2v_reg_12[5], c2v_reg_12});
                v2c_arr[1] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_13[5], c2v_reg_13[5], c2v_reg_13});
                v2c_arr[2] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_14[5], c2v_reg_14[5], c2v_reg_14});
                v2c_arr[3] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_15[5], c2v_reg_15[5], c2v_reg_15});
                v2c_arr[4] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_16[5], c2v_reg_16[5], c2v_reg_16});
                v2c_arr[5] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_17[5], c2v_reg_17[5], c2v_reg_17});
            end
            4'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_18[5], c2v_reg_18[5], c2v_reg_18});
                v2c_arr[1] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_19[5], c2v_reg_19[5], c2v_reg_19});
                v2c_arr[2] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_20[5], c2v_reg_20[5], c2v_reg_20});
                v2c_arr[3] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_21[5], c2v_reg_21[5], c2v_reg_21});
                v2c_arr[4] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_22[5], c2v_reg_22[5], c2v_reg_22});
                v2c_arr[5] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_23[5], c2v_reg_23[5], c2v_reg_23});
            end
            4'd4: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_24[5], c2v_reg_24[5], c2v_reg_24});
                v2c_arr[1] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_25[5], c2v_reg_25[5], c2v_reg_25});
                v2c_arr[2] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_26[5], c2v_reg_26[5], c2v_reg_26});
                v2c_arr[3] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_27[5], c2v_reg_27[5], c2v_reg_27});
                v2c_arr[4] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_28[5], c2v_reg_28[5], c2v_reg_28});
                v2c_arr[5] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_29[5], c2v_reg_29[5], c2v_reg_29});
            end
            4'd5: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_30[5], c2v_reg_30[5], c2v_reg_30});
                v2c_arr[1] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_31[5], c2v_reg_31[5], c2v_reg_31});
                v2c_arr[2] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_32[5], c2v_reg_32[5], c2v_reg_32});
                v2c_arr[3] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_33[5], c2v_reg_33[5], c2v_reg_33});
                v2c_arr[4] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_34[5], c2v_reg_34[5], c2v_reg_34});
                v2c_arr[5] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_35[5], c2v_reg_35[5], c2v_reg_35});
            end
            4'd6: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_36[5], c2v_reg_36[5], c2v_reg_36});
                v2c_arr[1] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_37[5], c2v_reg_37[5], c2v_reg_37});
                v2c_arr[2] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_38[5], c2v_reg_38[5], c2v_reg_38});
                v2c_arr[3] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_39[5], c2v_reg_39[5], c2v_reg_39});
                v2c_arr[4] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_40[5], c2v_reg_40[5], c2v_reg_40});
                v2c_arr[5] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_41[5], c2v_reg_41[5], c2v_reg_41});
            end
            4'd7: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_42[5], c2v_reg_42[5], c2v_reg_42});
                v2c_arr[1] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_43[5], c2v_reg_43[5], c2v_reg_43});
                v2c_arr[2] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_44[5], c2v_reg_44[5], c2v_reg_44});
                v2c_arr[3] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_45[5], c2v_reg_45[5], c2v_reg_45});
                v2c_arr[4] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_46[5], c2v_reg_46[5], c2v_reg_46});
                v2c_arr[5] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_47[5], c2v_reg_47[5], c2v_reg_47});
            end
            4'd8: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_48[5], c2v_reg_48[5], c2v_reg_48});
                v2c_arr[1] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_49[5], c2v_reg_49[5], c2v_reg_49});
                v2c_arr[2] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_50[5], c2v_reg_50[5], c2v_reg_50});
                v2c_arr[3] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_51[5], c2v_reg_51[5], c2v_reg_51});
                v2c_arr[4] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_52[5], c2v_reg_52[5], c2v_reg_52});
            end
            4'd9: begin
                act_deg = 4'd7;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_53[5], c2v_reg_53[5], c2v_reg_53});
                v2c_arr[1] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_54[5], c2v_reg_54[5], c2v_reg_54});
                v2c_arr[2] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_55[5], c2v_reg_55[5], c2v_reg_55});
                v2c_arr[3] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_56[5], c2v_reg_56[5], c2v_reg_56});
                v2c_arr[4] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_57[5], c2v_reg_57[5], c2v_reg_57});
                v2c_arr[5] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_58[5], c2v_reg_58[5], c2v_reg_58});
                v2c_arr[6] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_59[5], c2v_reg_59[5], c2v_reg_59});
            end
            4'd10: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_60[5], c2v_reg_60[5], c2v_reg_60});
                v2c_arr[1] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_61[5], c2v_reg_61[5], c2v_reg_61});
                v2c_arr[2] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_62[5], c2v_reg_62[5], c2v_reg_62});
                v2c_arr[3] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_63[5], c2v_reg_63[5], c2v_reg_63});
                v2c_arr[4] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_64[5], c2v_reg_64[5], c2v_reg_64});
                v2c_arr[5] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_65[5], c2v_reg_65[5], c2v_reg_65});
            end
            4'd11: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_66[5], c2v_reg_66[5], c2v_reg_66});
                v2c_arr[1] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_67[5], c2v_reg_67[5], c2v_reg_67});
                v2c_arr[2] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_68[5], c2v_reg_68[5], c2v_reg_68});
                v2c_arr[3] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_69[5], c2v_reg_69[5], c2v_reg_69});
                v2c_arr[4] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_70[5], c2v_reg_70[5], c2v_reg_70});
                v2c_arr[5] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_71[5], c2v_reg_71[5], c2v_reg_71});
            end
            4'd12: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_72[5], c2v_reg_72[5], c2v_reg_72});
                v2c_arr[1] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_73[5], c2v_reg_73[5], c2v_reg_73});
                v2c_arr[2] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_74[5], c2v_reg_74[5], c2v_reg_74});
                v2c_arr[3] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_75[5], c2v_reg_75[5], c2v_reg_75});
                v2c_arr[4] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_76[5], c2v_reg_76[5], c2v_reg_76});
                v2c_arr[5] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_77[5], c2v_reg_77[5], c2v_reg_77});
            end
            4'd13: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_78[5], c2v_reg_78[5], c2v_reg_78});
                v2c_arr[1] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_79[5], c2v_reg_79[5], c2v_reg_79});
                v2c_arr[2] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_80[5], c2v_reg_80[5], c2v_reg_80});
                v2c_arr[3] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_81[5], c2v_reg_81[5], c2v_reg_81});
                v2c_arr[4] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_82[5], c2v_reg_82[5], c2v_reg_82});
                v2c_arr[5] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_83[5], c2v_reg_83[5], c2v_reg_83});
            end
            4'd14: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_84[5], c2v_reg_84[5], c2v_reg_84});
                v2c_arr[1] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_85[5], c2v_reg_85[5], c2v_reg_85});
                v2c_arr[2] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_86[5], c2v_reg_86[5], c2v_reg_86});
                v2c_arr[3] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_87[5], c2v_reg_87[5], c2v_reg_87});
                v2c_arr[4] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_88[5], c2v_reg_88[5], c2v_reg_88});
                v2c_arr[5] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_89[5], c2v_reg_89[5], c2v_reg_89});
            end
            4'd15: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_90[5], c2v_reg_90[5], c2v_reg_90});
                v2c_arr[1] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_91[5], c2v_reg_91[5], c2v_reg_91});
                v2c_arr[2] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_92[5], c2v_reg_92[5], c2v_reg_92});
                v2c_arr[3] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_93[5], c2v_reg_93[5], c2v_reg_93});
                v2c_arr[4] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_94[5], c2v_reg_94[5], c2v_reg_94});
                v2c_arr[5] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_95[5], c2v_reg_95[5], c2v_reg_95});
            end
            default: begin
                act_deg = 4'd7;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 7; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 7; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 7; j_i = j_i + 1) begin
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
                4: begin
                    slot_0_out_c2v_4 = new_m;
                    slot_0_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_0_out_c2v_5 = new_m;
                    slot_0_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                6: begin
                    slot_0_out_c2v_6 = new_m;
                    slot_0_out_llr_6 = sat_llr({v2c_arr[6][5], v2c_arr[6][5], v2c_arr[6]} + {new_m[5], new_m[5], new_m});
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
            4'd5: next_llr_0 = slot_0_out_llr_0;
            4'd7: next_llr_0 = slot_0_out_llr_0;
            4'd12: next_llr_0 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_1;
    always @(*) begin
        next_llr_1 = llr_reg_1;
        case (layer_idx)
            4'd8: next_llr_1 = slot_0_out_llr_0;
            4'd13: next_llr_1 = slot_0_out_llr_0;
            4'd15: next_llr_1 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_2;
    always @(*) begin
        next_llr_2 = llr_reg_2;
        case (layer_idx)
            4'd1: next_llr_2 = slot_0_out_llr_0;
            4'd3: next_llr_2 = slot_0_out_llr_0;
            4'd9: next_llr_2 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_3;
    always @(*) begin
        next_llr_3 = llr_reg_3;
        case (layer_idx)
            4'd2: next_llr_3 = slot_0_out_llr_0;
            4'd4: next_llr_3 = slot_0_out_llr_0;
            4'd10: next_llr_3 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_4;
    always @(*) begin
        next_llr_4 = llr_reg_4;
        case (layer_idx)
            4'd0: next_llr_4 = slot_0_out_llr_0;
            4'd6: next_llr_4 = slot_0_out_llr_0;
            4'd14: next_llr_4 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_5;
    always @(*) begin
        next_llr_5 = llr_reg_5;
        case (layer_idx)
            4'd3: next_llr_5 = slot_0_out_llr_1;
            4'd5: next_llr_5 = slot_0_out_llr_1;
            4'd11: next_llr_5 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_6;
    always @(*) begin
        next_llr_6 = llr_reg_6;
        case (layer_idx)
            4'd1: next_llr_6 = slot_0_out_llr_1;
            4'd10: next_llr_6 = slot_0_out_llr_1;
            4'd12: next_llr_6 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_7;
    always @(*) begin
        next_llr_7 = llr_reg_7;
        case (layer_idx)
            4'd0: next_llr_7 = slot_0_out_llr_1;
            4'd2: next_llr_7 = slot_0_out_llr_1;
            4'd8: next_llr_7 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_8;
    always @(*) begin
        next_llr_8 = llr_reg_8;
        case (layer_idx)
            4'd7: next_llr_8 = slot_0_out_llr_1;
            4'd9: next_llr_8 = slot_0_out_llr_1;
            4'd15: next_llr_8 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_9;
    always @(*) begin
        next_llr_9 = llr_reg_9;
        case (layer_idx)
            4'd6: next_llr_9 = slot_0_out_llr_1;
            4'd11: next_llr_9 = slot_0_out_llr_1;
            4'd13: next_llr_9 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_10;
    always @(*) begin
        next_llr_10 = llr_reg_10;
        case (layer_idx)
            4'd4: next_llr_10 = slot_0_out_llr_1;
            4'd9: next_llr_10 = slot_0_out_llr_2;
            4'd14: next_llr_10 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_11;
    always @(*) begin
        next_llr_11 = llr_reg_11;
        case (layer_idx)
            4'd4: next_llr_11 = slot_0_out_llr_2;
            4'd6: next_llr_11 = slot_0_out_llr_2;
            4'd15: next_llr_11 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_12;
    always @(*) begin
        next_llr_12 = llr_reg_12;
        case (layer_idx)
            4'd2: next_llr_12 = slot_0_out_llr_2;
            4'd7: next_llr_12 = slot_0_out_llr_2;
            4'd13: next_llr_12 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_13;
    always @(*) begin
        next_llr_13 = llr_reg_13;
        case (layer_idx)
            4'd0: next_llr_13 = slot_0_out_llr_2;
            4'd9: next_llr_13 = slot_0_out_llr_3;
            4'd11: next_llr_13 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_14;
    always @(*) begin
        next_llr_14 = llr_reg_14;
        case (layer_idx)
            4'd0: next_llr_14 = slot_0_out_llr_3;
            4'd5: next_llr_14 = slot_0_out_llr_2;
            4'd10: next_llr_14 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_15;
    always @(*) begin
        next_llr_15 = llr_reg_15;
        case (layer_idx)
            4'd3: next_llr_15 = slot_0_out_llr_2;
            4'd12: next_llr_15 = slot_0_out_llr_2;
            4'd14: next_llr_15 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_16;
    always @(*) begin
        next_llr_16 = llr_reg_16;
        case (layer_idx)
            4'd0: next_llr_16 = slot_0_out_llr_4;
            4'd12: next_llr_16 = slot_0_out_llr_3;
            4'd15: next_llr_16 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_17;
    always @(*) begin
        next_llr_17 = llr_reg_17;
        case (layer_idx)
            4'd0: next_llr_17 = slot_0_out_llr_5;
            4'd1: next_llr_17 = slot_0_out_llr_2;
            4'd13: next_llr_17 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_18;
    always @(*) begin
        next_llr_18 = llr_reg_18;
        case (layer_idx)
            4'd1: next_llr_18 = slot_0_out_llr_3;
            4'd2: next_llr_18 = slot_0_out_llr_3;
            4'd14: next_llr_18 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_19;
    always @(*) begin
        next_llr_19 = llr_reg_19;
        case (layer_idx)
            4'd2: next_llr_19 = slot_0_out_llr_4;
            4'd3: next_llr_19 = slot_0_out_llr_3;
            4'd15: next_llr_19 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_20;
    always @(*) begin
        next_llr_20 = llr_reg_20;
        case (layer_idx)
            4'd0: next_llr_20 = slot_0_out_llr_6;
            4'd3: next_llr_20 = slot_0_out_llr_4;
            4'd4: next_llr_20 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_21;
    always @(*) begin
        next_llr_21 = llr_reg_21;
        case (layer_idx)
            4'd1: next_llr_21 = slot_0_out_llr_4;
            4'd4: next_llr_21 = slot_0_out_llr_4;
            4'd5: next_llr_21 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_22;
    always @(*) begin
        next_llr_22 = llr_reg_22;
        case (layer_idx)
            4'd2: next_llr_22 = slot_0_out_llr_5;
            4'd5: next_llr_22 = slot_0_out_llr_4;
            4'd6: next_llr_22 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_23;
    always @(*) begin
        next_llr_23 = llr_reg_23;
        case (layer_idx)
            4'd3: next_llr_23 = slot_0_out_llr_5;
            4'd6: next_llr_23 = slot_0_out_llr_4;
            4'd7: next_llr_23 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_24;
    always @(*) begin
        next_llr_24 = llr_reg_24;
        case (layer_idx)
            4'd4: next_llr_24 = slot_0_out_llr_5;
            4'd7: next_llr_24 = slot_0_out_llr_4;
            4'd8: next_llr_24 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_25;
    always @(*) begin
        next_llr_25 = llr_reg_25;
        case (layer_idx)
            4'd5: next_llr_25 = slot_0_out_llr_5;
            4'd8: next_llr_25 = slot_0_out_llr_3;
            4'd9: next_llr_25 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_26;
    always @(*) begin
        next_llr_26 = llr_reg_26;
        case (layer_idx)
            4'd6: next_llr_26 = slot_0_out_llr_5;
            4'd9: next_llr_26 = slot_0_out_llr_5;
            4'd10: next_llr_26 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_27;
    always @(*) begin
        next_llr_27 = llr_reg_27;
        case (layer_idx)
            4'd7: next_llr_27 = slot_0_out_llr_5;
            4'd10: next_llr_27 = slot_0_out_llr_4;
            4'd11: next_llr_27 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_28;
    always @(*) begin
        next_llr_28 = llr_reg_28;
        case (layer_idx)
            4'd8: next_llr_28 = slot_0_out_llr_4;
            4'd11: next_llr_28 = slot_0_out_llr_4;
            4'd12: next_llr_28 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_29;
    always @(*) begin
        next_llr_29 = llr_reg_29;
        case (layer_idx)
            4'd9: next_llr_29 = slot_0_out_llr_6;
            4'd12: next_llr_29 = slot_0_out_llr_5;
            4'd13: next_llr_29 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_30;
    always @(*) begin
        next_llr_30 = llr_reg_30;
        case (layer_idx)
            4'd10: next_llr_30 = slot_0_out_llr_5;
            4'd13: next_llr_30 = slot_0_out_llr_5;
            4'd14: next_llr_30 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_31;
    always @(*) begin
        next_llr_31 = llr_reg_31;
        case (layer_idx)
            4'd11: next_llr_31 = slot_0_out_llr_5;
            4'd14: next_llr_31 = slot_0_out_llr_5;
            4'd15: next_llr_31 = slot_0_out_llr_5;
            default: begin end
        endcase
    end
    wire [31:0] next_hard;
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
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_8 = next_llr_8;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[8] = next_llr_s_8[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_9 = next_llr_9;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[9] = next_llr_s_9[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_10 = next_llr_10;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[10] = next_llr_s_10[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_11 = next_llr_11;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[11] = next_llr_s_11[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_12 = next_llr_12;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[12] = next_llr_s_12[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_13 = next_llr_13;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[13] = next_llr_s_13[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_14 = next_llr_14;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[14] = next_llr_s_14[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_15 = next_llr_15;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[15] = next_llr_s_15[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_16 = next_llr_16;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[16] = next_llr_s_16[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_17 = next_llr_17;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[17] = next_llr_s_17[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_18 = next_llr_18;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[18] = next_llr_s_18[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_19 = next_llr_19;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[19] = next_llr_s_19[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_20 = next_llr_20;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[20] = next_llr_s_20[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_21 = next_llr_21;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[21] = next_llr_s_21[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_22 = next_llr_22;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[22] = next_llr_s_22[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_23 = next_llr_23;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[23] = next_llr_s_23[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_24 = next_llr_24;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[24] = next_llr_s_24[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_25 = next_llr_25;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[25] = next_llr_s_25[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_26 = next_llr_26;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[26] = next_llr_s_26[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_27 = next_llr_27;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[27] = next_llr_s_27[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_28 = next_llr_28;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[28] = next_llr_s_28[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_29 = next_llr_29;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[29] = next_llr_s_29[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_30 = next_llr_30;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[30] = next_llr_s_30[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_31 = next_llr_31;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[31] = next_llr_s_31[6];
    wire [15:0] next_syn;
    assign next_syn[0] = next_hard[4] ^ next_hard[7] ^ next_hard[13] ^ next_hard[14] ^ next_hard[16] ^ next_hard[17] ^ next_hard[20];
    assign next_syn[1] = next_hard[2] ^ next_hard[6] ^ next_hard[17] ^ next_hard[18] ^ next_hard[21];
    assign next_syn[2] = next_hard[3] ^ next_hard[7] ^ next_hard[12] ^ next_hard[18] ^ next_hard[19] ^ next_hard[22];
    assign next_syn[3] = next_hard[2] ^ next_hard[5] ^ next_hard[15] ^ next_hard[19] ^ next_hard[20] ^ next_hard[23];
    assign next_syn[4] = next_hard[3] ^ next_hard[10] ^ next_hard[11] ^ next_hard[20] ^ next_hard[21] ^ next_hard[24];
    assign next_syn[5] = next_hard[0] ^ next_hard[5] ^ next_hard[14] ^ next_hard[21] ^ next_hard[22] ^ next_hard[25];
    assign next_syn[6] = next_hard[4] ^ next_hard[9] ^ next_hard[11] ^ next_hard[22] ^ next_hard[23] ^ next_hard[26];
    assign next_syn[7] = next_hard[0] ^ next_hard[8] ^ next_hard[12] ^ next_hard[23] ^ next_hard[24] ^ next_hard[27];
    assign next_syn[8] = next_hard[1] ^ next_hard[7] ^ next_hard[24] ^ next_hard[25] ^ next_hard[28];
    assign next_syn[9] = next_hard[2] ^ next_hard[8] ^ next_hard[10] ^ next_hard[13] ^ next_hard[25] ^ next_hard[26] ^ next_hard[29];
    assign next_syn[10] = next_hard[3] ^ next_hard[6] ^ next_hard[14] ^ next_hard[26] ^ next_hard[27] ^ next_hard[30];
    assign next_syn[11] = next_hard[5] ^ next_hard[9] ^ next_hard[13] ^ next_hard[27] ^ next_hard[28] ^ next_hard[31];
    assign next_syn[12] = next_hard[0] ^ next_hard[6] ^ next_hard[15] ^ next_hard[16] ^ next_hard[28] ^ next_hard[29];
    assign next_syn[13] = next_hard[1] ^ next_hard[9] ^ next_hard[12] ^ next_hard[17] ^ next_hard[29] ^ next_hard[30];
    assign next_syn[14] = next_hard[4] ^ next_hard[10] ^ next_hard[15] ^ next_hard[18] ^ next_hard[30] ^ next_hard[31];
    assign next_syn[15] = next_hard[1] ^ next_hard[8] ^ next_hard[11] ^ next_hard[16] ^ next_hard[19] ^ next_hard[31];
    wire next_has_error = |next_syn;
    wire [31:0] next_diff = next_hard ^ rx_reg;
    wire [5:0] diff_weight = calc_popcount(next_diff);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            layer_idx       <= 4'd0;
            sweep_idx       <= 3'd0;
            rx_reg          <= 32'b0;
            codeword_out    <= 32'b0;
            data_out        <= 16'b0;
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
            llr_reg_8 <= 7'sd0;
            llr_reg_9 <= 7'sd0;
            llr_reg_10 <= 7'sd0;
            llr_reg_11 <= 7'sd0;
            llr_reg_12 <= 7'sd0;
            llr_reg_13 <= 7'sd0;
            llr_reg_14 <= 7'sd0;
            llr_reg_15 <= 7'sd0;
            llr_reg_16 <= 7'sd0;
            llr_reg_17 <= 7'sd0;
            llr_reg_18 <= 7'sd0;
            llr_reg_19 <= 7'sd0;
            llr_reg_20 <= 7'sd0;
            llr_reg_21 <= 7'sd0;
            llr_reg_22 <= 7'sd0;
            llr_reg_23 <= 7'sd0;
            llr_reg_24 <= 7'sd0;
            llr_reg_25 <= 7'sd0;
            llr_reg_26 <= 7'sd0;
            llr_reg_27 <= 7'sd0;
            llr_reg_28 <= 7'sd0;
            llr_reg_29 <= 7'sd0;
            llr_reg_30 <= 7'sd0;
            llr_reg_31 <= 7'sd0;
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
            c2v_reg_16 <= 6'sd0;
            c2v_reg_17 <= 6'sd0;
            c2v_reg_18 <= 6'sd0;
            c2v_reg_19 <= 6'sd0;
            c2v_reg_20 <= 6'sd0;
            c2v_reg_21 <= 6'sd0;
            c2v_reg_22 <= 6'sd0;
            c2v_reg_23 <= 6'sd0;
            c2v_reg_24 <= 6'sd0;
            c2v_reg_25 <= 6'sd0;
            c2v_reg_26 <= 6'sd0;
            c2v_reg_27 <= 6'sd0;
            c2v_reg_28 <= 6'sd0;
            c2v_reg_29 <= 6'sd0;
            c2v_reg_30 <= 6'sd0;
            c2v_reg_31 <= 6'sd0;
            c2v_reg_32 <= 6'sd0;
            c2v_reg_33 <= 6'sd0;
            c2v_reg_34 <= 6'sd0;
            c2v_reg_35 <= 6'sd0;
            c2v_reg_36 <= 6'sd0;
            c2v_reg_37 <= 6'sd0;
            c2v_reg_38 <= 6'sd0;
            c2v_reg_39 <= 6'sd0;
            c2v_reg_40 <= 6'sd0;
            c2v_reg_41 <= 6'sd0;
            c2v_reg_42 <= 6'sd0;
            c2v_reg_43 <= 6'sd0;
            c2v_reg_44 <= 6'sd0;
            c2v_reg_45 <= 6'sd0;
            c2v_reg_46 <= 6'sd0;
            c2v_reg_47 <= 6'sd0;
            c2v_reg_48 <= 6'sd0;
            c2v_reg_49 <= 6'sd0;
            c2v_reg_50 <= 6'sd0;
            c2v_reg_51 <= 6'sd0;
            c2v_reg_52 <= 6'sd0;
            c2v_reg_53 <= 6'sd0;
            c2v_reg_54 <= 6'sd0;
            c2v_reg_55 <= 6'sd0;
            c2v_reg_56 <= 6'sd0;
            c2v_reg_57 <= 6'sd0;
            c2v_reg_58 <= 6'sd0;
            c2v_reg_59 <= 6'sd0;
            c2v_reg_60 <= 6'sd0;
            c2v_reg_61 <= 6'sd0;
            c2v_reg_62 <= 6'sd0;
            c2v_reg_63 <= 6'sd0;
            c2v_reg_64 <= 6'sd0;
            c2v_reg_65 <= 6'sd0;
            c2v_reg_66 <= 6'sd0;
            c2v_reg_67 <= 6'sd0;
            c2v_reg_68 <= 6'sd0;
            c2v_reg_69 <= 6'sd0;
            c2v_reg_70 <= 6'sd0;
            c2v_reg_71 <= 6'sd0;
            c2v_reg_72 <= 6'sd0;
            c2v_reg_73 <= 6'sd0;
            c2v_reg_74 <= 6'sd0;
            c2v_reg_75 <= 6'sd0;
            c2v_reg_76 <= 6'sd0;
            c2v_reg_77 <= 6'sd0;
            c2v_reg_78 <= 6'sd0;
            c2v_reg_79 <= 6'sd0;
            c2v_reg_80 <= 6'sd0;
            c2v_reg_81 <= 6'sd0;
            c2v_reg_82 <= 6'sd0;
            c2v_reg_83 <= 6'sd0;
            c2v_reg_84 <= 6'sd0;
            c2v_reg_85 <= 6'sd0;
            c2v_reg_86 <= 6'sd0;
            c2v_reg_87 <= 6'sd0;
            c2v_reg_88 <= 6'sd0;
            c2v_reg_89 <= 6'sd0;
            c2v_reg_90 <= 6'sd0;
            c2v_reg_91 <= 6'sd0;
            c2v_reg_92 <= 6'sd0;
            c2v_reg_93 <= 6'sd0;
            c2v_reg_94 <= 6'sd0;
            c2v_reg_95 <= 6'sd0;
        end else begin
            valid_out <= 1'b0;
            case (state)
                S_IDLE: begin
                    if (encode_en) begin
                        codeword_out    <= {parity_out, data_in};
                        data_out        <= 16'b0;
                        error_detected  <= 1'b0;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                    end else if (decode_en) begin
                        if (!init_has_error) begin
                            codeword_out    <= 32'b0;
                            data_out        <= codeword_in[15:0];
                            error_detected  <= 1'b0;
                            error_corrected <= 1'b0;
                            valid_out       <= 1'b1;
                        end else begin
                            rx_reg    <= codeword_in;
                            layer_idx <= 4'd0;
                            sweep_idx <= 3'd0;
                            llr_reg_0 <= codeword_in[0] ? -7'sd5 : 7'sd5;
                            llr_reg_1 <= codeword_in[1] ? -7'sd5 : 7'sd5;
                            llr_reg_2 <= codeword_in[2] ? -7'sd5 : 7'sd5;
                            llr_reg_3 <= codeword_in[3] ? -7'sd5 : 7'sd5;
                            llr_reg_4 <= codeword_in[4] ? -7'sd5 : 7'sd5;
                            llr_reg_5 <= codeword_in[5] ? -7'sd5 : 7'sd5;
                            llr_reg_6 <= codeword_in[6] ? -7'sd5 : 7'sd5;
                            llr_reg_7 <= codeword_in[7] ? -7'sd5 : 7'sd5;
                            llr_reg_8 <= codeword_in[8] ? -7'sd5 : 7'sd5;
                            llr_reg_9 <= codeword_in[9] ? -7'sd5 : 7'sd5;
                            llr_reg_10 <= codeword_in[10] ? -7'sd5 : 7'sd5;
                            llr_reg_11 <= codeword_in[11] ? -7'sd5 : 7'sd5;
                            llr_reg_12 <= codeword_in[12] ? -7'sd5 : 7'sd5;
                            llr_reg_13 <= codeword_in[13] ? -7'sd5 : 7'sd5;
                            llr_reg_14 <= codeword_in[14] ? -7'sd5 : 7'sd5;
                            llr_reg_15 <= codeword_in[15] ? -7'sd5 : 7'sd5;
                            llr_reg_16 <= codeword_in[16] ? -7'sd5 : 7'sd5;
                            llr_reg_17 <= codeword_in[17] ? -7'sd5 : 7'sd5;
                            llr_reg_18 <= codeword_in[18] ? -7'sd5 : 7'sd5;
                            llr_reg_19 <= codeword_in[19] ? -7'sd5 : 7'sd5;
                            llr_reg_20 <= codeword_in[20] ? -7'sd5 : 7'sd5;
                            llr_reg_21 <= codeword_in[21] ? -7'sd5 : 7'sd5;
                            llr_reg_22 <= codeword_in[22] ? -7'sd5 : 7'sd5;
                            llr_reg_23 <= codeword_in[23] ? -7'sd5 : 7'sd5;
                            llr_reg_24 <= codeword_in[24] ? -7'sd5 : 7'sd5;
                            llr_reg_25 <= codeword_in[25] ? -7'sd5 : 7'sd5;
                            llr_reg_26 <= codeword_in[26] ? -7'sd5 : 7'sd5;
                            llr_reg_27 <= codeword_in[27] ? -7'sd5 : 7'sd5;
                            llr_reg_28 <= codeword_in[28] ? -7'sd5 : 7'sd5;
                            llr_reg_29 <= codeword_in[29] ? -7'sd5 : 7'sd5;
                            llr_reg_30 <= codeword_in[30] ? -7'sd5 : 7'sd5;
                            llr_reg_31 <= codeword_in[31] ? -7'sd5 : 7'sd5;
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
                            c2v_reg_16 <= 6'sd0;
                            c2v_reg_17 <= 6'sd0;
                            c2v_reg_18 <= 6'sd0;
                            c2v_reg_19 <= 6'sd0;
                            c2v_reg_20 <= 6'sd0;
                            c2v_reg_21 <= 6'sd0;
                            c2v_reg_22 <= 6'sd0;
                            c2v_reg_23 <= 6'sd0;
                            c2v_reg_24 <= 6'sd0;
                            c2v_reg_25 <= 6'sd0;
                            c2v_reg_26 <= 6'sd0;
                            c2v_reg_27 <= 6'sd0;
                            c2v_reg_28 <= 6'sd0;
                            c2v_reg_29 <= 6'sd0;
                            c2v_reg_30 <= 6'sd0;
                            c2v_reg_31 <= 6'sd0;
                            c2v_reg_32 <= 6'sd0;
                            c2v_reg_33 <= 6'sd0;
                            c2v_reg_34 <= 6'sd0;
                            c2v_reg_35 <= 6'sd0;
                            c2v_reg_36 <= 6'sd0;
                            c2v_reg_37 <= 6'sd0;
                            c2v_reg_38 <= 6'sd0;
                            c2v_reg_39 <= 6'sd0;
                            c2v_reg_40 <= 6'sd0;
                            c2v_reg_41 <= 6'sd0;
                            c2v_reg_42 <= 6'sd0;
                            c2v_reg_43 <= 6'sd0;
                            c2v_reg_44 <= 6'sd0;
                            c2v_reg_45 <= 6'sd0;
                            c2v_reg_46 <= 6'sd0;
                            c2v_reg_47 <= 6'sd0;
                            c2v_reg_48 <= 6'sd0;
                            c2v_reg_49 <= 6'sd0;
                            c2v_reg_50 <= 6'sd0;
                            c2v_reg_51 <= 6'sd0;
                            c2v_reg_52 <= 6'sd0;
                            c2v_reg_53 <= 6'sd0;
                            c2v_reg_54 <= 6'sd0;
                            c2v_reg_55 <= 6'sd0;
                            c2v_reg_56 <= 6'sd0;
                            c2v_reg_57 <= 6'sd0;
                            c2v_reg_58 <= 6'sd0;
                            c2v_reg_59 <= 6'sd0;
                            c2v_reg_60 <= 6'sd0;
                            c2v_reg_61 <= 6'sd0;
                            c2v_reg_62 <= 6'sd0;
                            c2v_reg_63 <= 6'sd0;
                            c2v_reg_64 <= 6'sd0;
                            c2v_reg_65 <= 6'sd0;
                            c2v_reg_66 <= 6'sd0;
                            c2v_reg_67 <= 6'sd0;
                            c2v_reg_68 <= 6'sd0;
                            c2v_reg_69 <= 6'sd0;
                            c2v_reg_70 <= 6'sd0;
                            c2v_reg_71 <= 6'sd0;
                            c2v_reg_72 <= 6'sd0;
                            c2v_reg_73 <= 6'sd0;
                            c2v_reg_74 <= 6'sd0;
                            c2v_reg_75 <= 6'sd0;
                            c2v_reg_76 <= 6'sd0;
                            c2v_reg_77 <= 6'sd0;
                            c2v_reg_78 <= 6'sd0;
                            c2v_reg_79 <= 6'sd0;
                            c2v_reg_80 <= 6'sd0;
                            c2v_reg_81 <= 6'sd0;
                            c2v_reg_82 <= 6'sd0;
                            c2v_reg_83 <= 6'sd0;
                            c2v_reg_84 <= 6'sd0;
                            c2v_reg_85 <= 6'sd0;
                            c2v_reg_86 <= 6'sd0;
                            c2v_reg_87 <= 6'sd0;
                            c2v_reg_88 <= 6'sd0;
                            c2v_reg_89 <= 6'sd0;
                            c2v_reg_90 <= 6'sd0;
                            c2v_reg_91 <= 6'sd0;
                            c2v_reg_92 <= 6'sd0;
                            c2v_reg_93 <= 6'sd0;
                            c2v_reg_94 <= 6'sd0;
                            c2v_reg_95 <= 6'sd0;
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
                    llr_reg_8 <= next_llr_8;
                    llr_reg_9 <= next_llr_9;
                    llr_reg_10 <= next_llr_10;
                    llr_reg_11 <= next_llr_11;
                    llr_reg_12 <= next_llr_12;
                    llr_reg_13 <= next_llr_13;
                    llr_reg_14 <= next_llr_14;
                    llr_reg_15 <= next_llr_15;
                    llr_reg_16 <= next_llr_16;
                    llr_reg_17 <= next_llr_17;
                    llr_reg_18 <= next_llr_18;
                    llr_reg_19 <= next_llr_19;
                    llr_reg_20 <= next_llr_20;
                    llr_reg_21 <= next_llr_21;
                    llr_reg_22 <= next_llr_22;
                    llr_reg_23 <= next_llr_23;
                    llr_reg_24 <= next_llr_24;
                    llr_reg_25 <= next_llr_25;
                    llr_reg_26 <= next_llr_26;
                    llr_reg_27 <= next_llr_27;
                    llr_reg_28 <= next_llr_28;
                    llr_reg_29 <= next_llr_29;
                    llr_reg_30 <= next_llr_30;
                    llr_reg_31 <= next_llr_31;
                    if (layer_idx == 4'd0) c2v_reg_0 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd0) c2v_reg_1 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd0) c2v_reg_2 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd0) c2v_reg_3 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd0) c2v_reg_4 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd0) c2v_reg_5 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd0) c2v_reg_6 <= slot_0_out_c2v_6;
                    if (layer_idx == 4'd1) c2v_reg_7 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd1) c2v_reg_8 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd1) c2v_reg_9 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd1) c2v_reg_10 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd1) c2v_reg_11 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd2) c2v_reg_12 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd2) c2v_reg_13 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd2) c2v_reg_14 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd2) c2v_reg_15 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd2) c2v_reg_16 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd2) c2v_reg_17 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd3) c2v_reg_18 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd3) c2v_reg_19 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd3) c2v_reg_20 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd3) c2v_reg_21 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd3) c2v_reg_22 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd3) c2v_reg_23 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd4) c2v_reg_24 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd4) c2v_reg_25 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd4) c2v_reg_26 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd4) c2v_reg_27 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd4) c2v_reg_28 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd4) c2v_reg_29 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd5) c2v_reg_30 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd5) c2v_reg_31 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd5) c2v_reg_32 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd5) c2v_reg_33 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd5) c2v_reg_34 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd5) c2v_reg_35 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd6) c2v_reg_36 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd6) c2v_reg_37 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd6) c2v_reg_38 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd6) c2v_reg_39 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd6) c2v_reg_40 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd6) c2v_reg_41 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd7) c2v_reg_42 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd7) c2v_reg_43 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd7) c2v_reg_44 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd7) c2v_reg_45 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd7) c2v_reg_46 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd7) c2v_reg_47 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd8) c2v_reg_48 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd8) c2v_reg_49 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd8) c2v_reg_50 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd8) c2v_reg_51 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd8) c2v_reg_52 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd9) c2v_reg_53 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd9) c2v_reg_54 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd9) c2v_reg_55 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd9) c2v_reg_56 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd9) c2v_reg_57 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd9) c2v_reg_58 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd9) c2v_reg_59 <= slot_0_out_c2v_6;
                    if (layer_idx == 4'd10) c2v_reg_60 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd10) c2v_reg_61 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd10) c2v_reg_62 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd10) c2v_reg_63 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd10) c2v_reg_64 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd10) c2v_reg_65 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd11) c2v_reg_66 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd11) c2v_reg_67 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd11) c2v_reg_68 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd11) c2v_reg_69 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd11) c2v_reg_70 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd11) c2v_reg_71 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd12) c2v_reg_72 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd12) c2v_reg_73 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd12) c2v_reg_74 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd12) c2v_reg_75 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd12) c2v_reg_76 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd12) c2v_reg_77 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd13) c2v_reg_78 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd13) c2v_reg_79 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd13) c2v_reg_80 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd13) c2v_reg_81 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd13) c2v_reg_82 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd13) c2v_reg_83 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd14) c2v_reg_84 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd14) c2v_reg_85 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd14) c2v_reg_86 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd14) c2v_reg_87 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd14) c2v_reg_88 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd14) c2v_reg_89 <= slot_0_out_c2v_5;
                    if (layer_idx == 4'd15) c2v_reg_90 <= slot_0_out_c2v_0;
                    if (layer_idx == 4'd15) c2v_reg_91 <= slot_0_out_c2v_1;
                    if (layer_idx == 4'd15) c2v_reg_92 <= slot_0_out_c2v_2;
                    if (layer_idx == 4'd15) c2v_reg_93 <= slot_0_out_c2v_3;
                    if (layer_idx == 4'd15) c2v_reg_94 <= slot_0_out_c2v_4;
                    if (layer_idx == 4'd15) c2v_reg_95 <= slot_0_out_c2v_5;
                    if (!next_has_error) begin
                        codeword_out <= 32'b0;
                        if ((diff_weight >= 6'd1) && (diff_weight <= T_ACCEPT)) begin
                            data_out        <= next_hard[15:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b1;
                        end else begin
                            data_out        <= rx_reg[15:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b0;
                        end
                        valid_out <= 1'b1;
                        state     <= S_IDLE;
                    end else if ((layer_idx == MAX_LAYER) && (sweep_idx == MAX_SWEEP)) begin
                        codeword_out    <= 32'b0;
                        data_out        <= rx_reg[15:0];
                        error_detected  <= 1'b1;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                        state           <= S_IDLE;
                    end else if (layer_idx == MAX_LAYER) begin
                        layer_idx <= 4'd0;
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
