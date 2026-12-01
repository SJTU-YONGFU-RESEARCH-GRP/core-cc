// Repaired Rate-1/2 Structured/QC-LDPC codec for DATA_WIDTH=32 (N=64, K=32)
// Algorithm: Layered Normalized Min-Sum (3/4), max_sweeps=10, l_ch=6, t_accept=4
// Regenerate: /usr/bin/python3 src/generate_ldpc_repaired_verilog.py

module ldpc_ecc_w32 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [31:0]    data_in,
    input  wire [63:0]    codeword_in,
    output reg  [63:0]    codeword_out,
    output reg  [31:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [0:0] S_IDLE = 1'b0, S_LAYER = 1'b1;
    localparam [1:0] MAX_LAYER = 2'd3;
    localparam [3:0] MAX_SWEEP = 4'd9;
    localparam [6:0] T_ACCEPT  = 7'd4;

    // Systematic Encoder: G = [I_K | P^T]
    wire [31:0] parity_out;
    assign parity_out[0] = data_in[0] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[29];
    assign parity_out[1] = data_in[1] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[30];
    assign parity_out[2] = data_in[0] ^ data_in[2] ^ data_in[7] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[31];
    assign parity_out[3] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[16] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[27] ^ data_in[28] ^ data_in[30];
    assign parity_out[4] = data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[17] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[28] ^ data_in[29] ^ data_in[31];
    assign parity_out[5] = data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[8] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[29] ^ data_in[30];
    assign parity_out[6] = data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[15] ^ data_in[17] ^ data_in[19] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[30] ^ data_in[31];
    assign parity_out[7] = data_in[4] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[31];
    assign parity_out[8] = data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[17] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[30];
    assign parity_out[9] = data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[18] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_out[10] = data_in[0] ^ data_in[7] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[31];
    assign parity_out[11] = data_in[0] ^ data_in[1] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[16] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[30];
    assign parity_out[12] = data_in[1] ^ data_in[2] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[31];
    assign parity_out[13] = data_in[2] ^ data_in[3] ^ data_in[8] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30];
    assign parity_out[14] = data_in[3] ^ data_in[4] ^ data_in[8] ^ data_in[9] ^ data_in[15] ^ data_in[17] ^ data_in[18] ^ data_in[19] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_out[15] = data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[31];
    assign parity_out[16] = data_in[1] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[16] ^ data_in[17] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[30];
    assign parity_out[17] = data_in[2] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[14] ^ data_in[17] ^ data_in[18] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_out[18] = data_in[0] ^ data_in[3] ^ data_in[7] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[15] ^ data_in[18] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[27] ^ data_in[29] ^ data_in[31];
    assign parity_out[19] = data_in[0] ^ data_in[1] ^ data_in[4] ^ data_in[8] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[16] ^ data_in[19] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[28] ^ data_in[30];
    assign parity_out[20] = data_in[1] ^ data_in[2] ^ data_in[5] ^ data_in[9] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[29] ^ data_in[31];
    assign parity_out[21] = data_in[2] ^ data_in[3] ^ data_in[6] ^ data_in[8] ^ data_in[10] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[30];
    assign parity_out[22] = data_in[3] ^ data_in[4] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[11] ^ data_in[15] ^ data_in[17] ^ data_in[18] ^ data_in[19] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[31];
    assign parity_out[23] = data_in[0] ^ data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[12] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[23] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[29];
    assign parity_out[24] = data_in[0] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[29];
    assign parity_out[25] = data_in[1] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[30];
    assign parity_out[26] = data_in[0] ^ data_in[2] ^ data_in[5] ^ data_in[7] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[16] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[26] ^ data_in[27] ^ data_in[31];
    assign parity_out[27] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[6] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[27] ^ data_in[28];
    assign parity_out[28] = data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[7] ^ data_in[8] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[28] ^ data_in[29];
    assign parity_out[29] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[8] ^ data_in[9] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[22] ^ data_in[26] ^ data_in[29] ^ data_in[30];
    assign parity_out[30] = data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[15] ^ data_in[17] ^ data_in[19] ^ data_in[20] ^ data_in[23] ^ data_in[27] ^ data_in[30] ^ data_in[31];
    assign parity_out[31] = data_in[2] ^ data_in[4] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[21] ^ data_in[24] ^ data_in[28] ^ data_in[31];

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

    function automatic [6:0] calc_popcount;
        input [63:0] v;
        integer idx;
        reg [6:0] acc;
        begin
            acc = 7'd0;
            for (idx = 0; idx < 64; idx = idx + 1) begin
                acc = acc + {{6{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction

    // Combinational zero-syndrome check on codeword_in (1-cycle clean fast path)
    wire [31:0] init_syn;
    assign init_syn[0] = codeword_in[0] ^ codeword_in[20] ^ codeword_in[30] ^ codeword_in[32] ^ codeword_in[40];
    assign init_syn[1] = codeword_in[1] ^ codeword_in[21] ^ codeword_in[31] ^ codeword_in[33] ^ codeword_in[41];
    assign init_syn[2] = codeword_in[2] ^ codeword_in[22] ^ codeword_in[24] ^ codeword_in[34] ^ codeword_in[42];
    assign init_syn[3] = codeword_in[3] ^ codeword_in[23] ^ codeword_in[25] ^ codeword_in[35] ^ codeword_in[43];
    assign init_syn[4] = codeword_in[4] ^ codeword_in[16] ^ codeword_in[26] ^ codeword_in[36] ^ codeword_in[44];
    assign init_syn[5] = codeword_in[5] ^ codeword_in[17] ^ codeword_in[27] ^ codeword_in[37] ^ codeword_in[45];
    assign init_syn[6] = codeword_in[6] ^ codeword_in[18] ^ codeword_in[28] ^ codeword_in[38] ^ codeword_in[46];
    assign init_syn[7] = codeword_in[7] ^ codeword_in[19] ^ codeword_in[29] ^ codeword_in[39] ^ codeword_in[47];
    assign init_syn[8] = codeword_in[1] ^ codeword_in[13] ^ codeword_in[16] ^ codeword_in[24] ^ codeword_in[40] ^ codeword_in[48];
    assign init_syn[9] = codeword_in[2] ^ codeword_in[14] ^ codeword_in[17] ^ codeword_in[25] ^ codeword_in[41] ^ codeword_in[49];
    assign init_syn[10] = codeword_in[3] ^ codeword_in[15] ^ codeword_in[18] ^ codeword_in[26] ^ codeword_in[42] ^ codeword_in[50];
    assign init_syn[11] = codeword_in[4] ^ codeword_in[8] ^ codeword_in[19] ^ codeword_in[27] ^ codeword_in[43] ^ codeword_in[51];
    assign init_syn[12] = codeword_in[5] ^ codeword_in[9] ^ codeword_in[20] ^ codeword_in[28] ^ codeword_in[44] ^ codeword_in[52];
    assign init_syn[13] = codeword_in[6] ^ codeword_in[10] ^ codeword_in[21] ^ codeword_in[29] ^ codeword_in[45] ^ codeword_in[53];
    assign init_syn[14] = codeword_in[7] ^ codeword_in[11] ^ codeword_in[22] ^ codeword_in[30] ^ codeword_in[46] ^ codeword_in[54];
    assign init_syn[15] = codeword_in[0] ^ codeword_in[12] ^ codeword_in[23] ^ codeword_in[31] ^ codeword_in[47] ^ codeword_in[55];
    assign init_syn[16] = codeword_in[14] ^ codeword_in[28] ^ codeword_in[35] ^ codeword_in[48] ^ codeword_in[56];
    assign init_syn[17] = codeword_in[15] ^ codeword_in[29] ^ codeword_in[36] ^ codeword_in[49] ^ codeword_in[57];
    assign init_syn[18] = codeword_in[8] ^ codeword_in[30] ^ codeword_in[37] ^ codeword_in[50] ^ codeword_in[58];
    assign init_syn[19] = codeword_in[9] ^ codeword_in[31] ^ codeword_in[38] ^ codeword_in[51] ^ codeword_in[59];
    assign init_syn[20] = codeword_in[10] ^ codeword_in[24] ^ codeword_in[39] ^ codeword_in[52] ^ codeword_in[60];
    assign init_syn[21] = codeword_in[11] ^ codeword_in[25] ^ codeword_in[32] ^ codeword_in[53] ^ codeword_in[61];
    assign init_syn[22] = codeword_in[12] ^ codeword_in[26] ^ codeword_in[33] ^ codeword_in[54] ^ codeword_in[62];
    assign init_syn[23] = codeword_in[13] ^ codeword_in[27] ^ codeword_in[34] ^ codeword_in[55] ^ codeword_in[63];
    assign init_syn[24] = codeword_in[3] ^ codeword_in[12] ^ codeword_in[22] ^ codeword_in[27] ^ codeword_in[32] ^ codeword_in[56];
    assign init_syn[25] = codeword_in[4] ^ codeword_in[13] ^ codeword_in[23] ^ codeword_in[28] ^ codeword_in[33] ^ codeword_in[57];
    assign init_syn[26] = codeword_in[5] ^ codeword_in[14] ^ codeword_in[16] ^ codeword_in[29] ^ codeword_in[34] ^ codeword_in[58];
    assign init_syn[27] = codeword_in[6] ^ codeword_in[15] ^ codeword_in[17] ^ codeword_in[30] ^ codeword_in[35] ^ codeword_in[59];
    assign init_syn[28] = codeword_in[7] ^ codeword_in[8] ^ codeword_in[18] ^ codeword_in[31] ^ codeword_in[36] ^ codeword_in[60];
    assign init_syn[29] = codeword_in[0] ^ codeword_in[9] ^ codeword_in[19] ^ codeword_in[24] ^ codeword_in[37] ^ codeword_in[61];
    assign init_syn[30] = codeword_in[1] ^ codeword_in[10] ^ codeword_in[20] ^ codeword_in[25] ^ codeword_in[38] ^ codeword_in[62];
    assign init_syn[31] = codeword_in[2] ^ codeword_in[11] ^ codeword_in[21] ^ codeword_in[26] ^ codeword_in[39] ^ codeword_in[63];
    wire init_has_error = |init_syn;

    // State and LLR / C2V storage
    reg state;
    reg [1:0] layer_idx;
    reg [3:0] sweep_idx;
    reg [63:0] rx_reg;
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
    reg signed [6:0] llr_reg_32;
    reg signed [6:0] llr_reg_33;
    reg signed [6:0] llr_reg_34;
    reg signed [6:0] llr_reg_35;
    reg signed [6:0] llr_reg_36;
    reg signed [6:0] llr_reg_37;
    reg signed [6:0] llr_reg_38;
    reg signed [6:0] llr_reg_39;
    reg signed [6:0] llr_reg_40;
    reg signed [6:0] llr_reg_41;
    reg signed [6:0] llr_reg_42;
    reg signed [6:0] llr_reg_43;
    reg signed [6:0] llr_reg_44;
    reg signed [6:0] llr_reg_45;
    reg signed [6:0] llr_reg_46;
    reg signed [6:0] llr_reg_47;
    reg signed [6:0] llr_reg_48;
    reg signed [6:0] llr_reg_49;
    reg signed [6:0] llr_reg_50;
    reg signed [6:0] llr_reg_51;
    reg signed [6:0] llr_reg_52;
    reg signed [6:0] llr_reg_53;
    reg signed [6:0] llr_reg_54;
    reg signed [6:0] llr_reg_55;
    reg signed [6:0] llr_reg_56;
    reg signed [6:0] llr_reg_57;
    reg signed [6:0] llr_reg_58;
    reg signed [6:0] llr_reg_59;
    reg signed [6:0] llr_reg_60;
    reg signed [6:0] llr_reg_61;
    reg signed [6:0] llr_reg_62;
    reg signed [6:0] llr_reg_63;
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
    reg signed [5:0] c2v_reg_96;
    reg signed [5:0] c2v_reg_97;
    reg signed [5:0] c2v_reg_98;
    reg signed [5:0] c2v_reg_99;
    reg signed [5:0] c2v_reg_100;
    reg signed [5:0] c2v_reg_101;
    reg signed [5:0] c2v_reg_102;
    reg signed [5:0] c2v_reg_103;
    reg signed [5:0] c2v_reg_104;
    reg signed [5:0] c2v_reg_105;
    reg signed [5:0] c2v_reg_106;
    reg signed [5:0] c2v_reg_107;
    reg signed [5:0] c2v_reg_108;
    reg signed [5:0] c2v_reg_109;
    reg signed [5:0] c2v_reg_110;
    reg signed [5:0] c2v_reg_111;
    reg signed [5:0] c2v_reg_112;
    reg signed [5:0] c2v_reg_113;
    reg signed [5:0] c2v_reg_114;
    reg signed [5:0] c2v_reg_115;
    reg signed [5:0] c2v_reg_116;
    reg signed [5:0] c2v_reg_117;
    reg signed [5:0] c2v_reg_118;
    reg signed [5:0] c2v_reg_119;
    reg signed [5:0] c2v_reg_120;
    reg signed [5:0] c2v_reg_121;
    reg signed [5:0] c2v_reg_122;
    reg signed [5:0] c2v_reg_123;
    reg signed [5:0] c2v_reg_124;
    reg signed [5:0] c2v_reg_125;
    reg signed [5:0] c2v_reg_126;
    reg signed [5:0] c2v_reg_127;
    reg signed [5:0] c2v_reg_128;
    reg signed [5:0] c2v_reg_129;
    reg signed [5:0] c2v_reg_130;
    reg signed [5:0] c2v_reg_131;
    reg signed [5:0] c2v_reg_132;
    reg signed [5:0] c2v_reg_133;
    reg signed [5:0] c2v_reg_134;
    reg signed [5:0] c2v_reg_135;
    reg signed [5:0] c2v_reg_136;
    reg signed [5:0] c2v_reg_137;
    reg signed [5:0] c2v_reg_138;
    reg signed [5:0] c2v_reg_139;
    reg signed [5:0] c2v_reg_140;
    reg signed [5:0] c2v_reg_141;
    reg signed [5:0] c2v_reg_142;
    reg signed [5:0] c2v_reg_143;
    reg signed [5:0] c2v_reg_144;
    reg signed [5:0] c2v_reg_145;
    reg signed [5:0] c2v_reg_146;
    reg signed [5:0] c2v_reg_147;
    reg signed [5:0] c2v_reg_148;
    reg signed [5:0] c2v_reg_149;
    reg signed [5:0] c2v_reg_150;
    reg signed [5:0] c2v_reg_151;
    reg signed [5:0] c2v_reg_152;
    reg signed [5:0] c2v_reg_153;
    reg signed [5:0] c2v_reg_154;
    reg signed [5:0] c2v_reg_155;
    reg signed [5:0] c2v_reg_156;
    reg signed [5:0] c2v_reg_157;
    reg signed [5:0] c2v_reg_158;
    reg signed [5:0] c2v_reg_159;
    reg signed [5:0] c2v_reg_160;
    reg signed [5:0] c2v_reg_161;
    reg signed [5:0] c2v_reg_162;
    reg signed [5:0] c2v_reg_163;
    reg signed [5:0] c2v_reg_164;
    reg signed [5:0] c2v_reg_165;
    reg signed [5:0] c2v_reg_166;
    reg signed [5:0] c2v_reg_167;
    reg signed [5:0] c2v_reg_168;
    reg signed [5:0] c2v_reg_169;
    reg signed [5:0] c2v_reg_170;
    reg signed [5:0] c2v_reg_171;
    reg signed [5:0] c2v_reg_172;
    reg signed [5:0] c2v_reg_173;
    reg signed [5:0] c2v_reg_174;
    reg signed [5:0] c2v_reg_175;

    // Layered Normalized Min-Sum Datapath (8 parallel CNU slot(s))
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
    always @(*) begin : blk_cnu_slot_0
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_0[5], c2v_reg_0[5], c2v_reg_0});
                v2c_arr[1] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_1[5], c2v_reg_1[5], c2v_reg_1});
                v2c_arr[2] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_2[5], c2v_reg_2[5], c2v_reg_2});
                v2c_arr[3] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_3[5], c2v_reg_3[5], c2v_reg_3});
                v2c_arr[4] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_4[5], c2v_reg_4[5], c2v_reg_4});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_40[5], c2v_reg_40[5], c2v_reg_40});
                v2c_arr[1] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_41[5], c2v_reg_41[5], c2v_reg_41});
                v2c_arr[2] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_42[5], c2v_reg_42[5], c2v_reg_42});
                v2c_arr[3] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_43[5], c2v_reg_43[5], c2v_reg_43});
                v2c_arr[4] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_44[5], c2v_reg_44[5], c2v_reg_44});
                v2c_arr[5] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_45[5], c2v_reg_45[5], c2v_reg_45});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_88[5], c2v_reg_88[5], c2v_reg_88});
                v2c_arr[1] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_89[5], c2v_reg_89[5], c2v_reg_89});
                v2c_arr[2] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_90[5], c2v_reg_90[5], c2v_reg_90});
                v2c_arr[3] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_91[5], c2v_reg_91[5], c2v_reg_91});
                v2c_arr[4] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_92[5], c2v_reg_92[5], c2v_reg_92});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_128[5], c2v_reg_128[5], c2v_reg_128});
                v2c_arr[1] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_129[5], c2v_reg_129[5], c2v_reg_129});
                v2c_arr[2] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_130[5], c2v_reg_130[5], c2v_reg_130});
                v2c_arr[3] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_131[5], c2v_reg_131[5], c2v_reg_131});
                v2c_arr[4] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_132[5], c2v_reg_132[5], c2v_reg_132});
                v2c_arr[5] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_133[5], c2v_reg_133[5], c2v_reg_133});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_1_out_c2v_0;
    reg signed [6:0] slot_1_out_llr_0;
    reg signed [5:0] slot_1_out_c2v_1;
    reg signed [6:0] slot_1_out_llr_1;
    reg signed [5:0] slot_1_out_c2v_2;
    reg signed [6:0] slot_1_out_llr_2;
    reg signed [5:0] slot_1_out_c2v_3;
    reg signed [6:0] slot_1_out_llr_3;
    reg signed [5:0] slot_1_out_c2v_4;
    reg signed [6:0] slot_1_out_llr_4;
    reg signed [5:0] slot_1_out_c2v_5;
    reg signed [6:0] slot_1_out_llr_5;
    always @(*) begin : blk_cnu_slot_1
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_5[5], c2v_reg_5[5], c2v_reg_5});
                v2c_arr[1] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_6[5], c2v_reg_6[5], c2v_reg_6});
                v2c_arr[2] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_7[5], c2v_reg_7[5], c2v_reg_7});
                v2c_arr[3] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_8[5], c2v_reg_8[5], c2v_reg_8});
                v2c_arr[4] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_9[5], c2v_reg_9[5], c2v_reg_9});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_46[5], c2v_reg_46[5], c2v_reg_46});
                v2c_arr[1] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_47[5], c2v_reg_47[5], c2v_reg_47});
                v2c_arr[2] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_48[5], c2v_reg_48[5], c2v_reg_48});
                v2c_arr[3] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_49[5], c2v_reg_49[5], c2v_reg_49});
                v2c_arr[4] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_50[5], c2v_reg_50[5], c2v_reg_50});
                v2c_arr[5] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_51[5], c2v_reg_51[5], c2v_reg_51});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_93[5], c2v_reg_93[5], c2v_reg_93});
                v2c_arr[1] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_94[5], c2v_reg_94[5], c2v_reg_94});
                v2c_arr[2] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_95[5], c2v_reg_95[5], c2v_reg_95});
                v2c_arr[3] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_96[5], c2v_reg_96[5], c2v_reg_96});
                v2c_arr[4] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_97[5], c2v_reg_97[5], c2v_reg_97});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_134[5], c2v_reg_134[5], c2v_reg_134});
                v2c_arr[1] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_135[5], c2v_reg_135[5], c2v_reg_135});
                v2c_arr[2] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_136[5], c2v_reg_136[5], c2v_reg_136});
                v2c_arr[3] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_137[5], c2v_reg_137[5], c2v_reg_137});
                v2c_arr[4] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_138[5], c2v_reg_138[5], c2v_reg_138});
                v2c_arr[5] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_139[5], c2v_reg_139[5], c2v_reg_139});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_1_out_c2v_0 = new_m;
                    slot_1_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_1_out_c2v_1 = new_m;
                    slot_1_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_1_out_c2v_2 = new_m;
                    slot_1_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_1_out_c2v_3 = new_m;
                    slot_1_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_1_out_c2v_4 = new_m;
                    slot_1_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_1_out_c2v_5 = new_m;
                    slot_1_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_2_out_c2v_0;
    reg signed [6:0] slot_2_out_llr_0;
    reg signed [5:0] slot_2_out_c2v_1;
    reg signed [6:0] slot_2_out_llr_1;
    reg signed [5:0] slot_2_out_c2v_2;
    reg signed [6:0] slot_2_out_llr_2;
    reg signed [5:0] slot_2_out_c2v_3;
    reg signed [6:0] slot_2_out_llr_3;
    reg signed [5:0] slot_2_out_c2v_4;
    reg signed [6:0] slot_2_out_llr_4;
    reg signed [5:0] slot_2_out_c2v_5;
    reg signed [6:0] slot_2_out_llr_5;
    always @(*) begin : blk_cnu_slot_2
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_10[5], c2v_reg_10[5], c2v_reg_10});
                v2c_arr[1] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_11[5], c2v_reg_11[5], c2v_reg_11});
                v2c_arr[2] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_12[5], c2v_reg_12[5], c2v_reg_12});
                v2c_arr[3] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_13[5], c2v_reg_13[5], c2v_reg_13});
                v2c_arr[4] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_14[5], c2v_reg_14[5], c2v_reg_14});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_52[5], c2v_reg_52[5], c2v_reg_52});
                v2c_arr[1] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_53[5], c2v_reg_53[5], c2v_reg_53});
                v2c_arr[2] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_54[5], c2v_reg_54[5], c2v_reg_54});
                v2c_arr[3] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_55[5], c2v_reg_55[5], c2v_reg_55});
                v2c_arr[4] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_56[5], c2v_reg_56[5], c2v_reg_56});
                v2c_arr[5] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_57[5], c2v_reg_57[5], c2v_reg_57});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_98[5], c2v_reg_98[5], c2v_reg_98});
                v2c_arr[1] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_99[5], c2v_reg_99[5], c2v_reg_99});
                v2c_arr[2] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_100[5], c2v_reg_100[5], c2v_reg_100});
                v2c_arr[3] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_101[5], c2v_reg_101[5], c2v_reg_101});
                v2c_arr[4] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_102[5], c2v_reg_102[5], c2v_reg_102});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_140[5], c2v_reg_140[5], c2v_reg_140});
                v2c_arr[1] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_141[5], c2v_reg_141[5], c2v_reg_141});
                v2c_arr[2] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_142[5], c2v_reg_142[5], c2v_reg_142});
                v2c_arr[3] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_143[5], c2v_reg_143[5], c2v_reg_143});
                v2c_arr[4] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_144[5], c2v_reg_144[5], c2v_reg_144});
                v2c_arr[5] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_145[5], c2v_reg_145[5], c2v_reg_145});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_2_out_c2v_0 = new_m;
                    slot_2_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_2_out_c2v_1 = new_m;
                    slot_2_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_2_out_c2v_2 = new_m;
                    slot_2_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_2_out_c2v_3 = new_m;
                    slot_2_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_2_out_c2v_4 = new_m;
                    slot_2_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_2_out_c2v_5 = new_m;
                    slot_2_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_3_out_c2v_0;
    reg signed [6:0] slot_3_out_llr_0;
    reg signed [5:0] slot_3_out_c2v_1;
    reg signed [6:0] slot_3_out_llr_1;
    reg signed [5:0] slot_3_out_c2v_2;
    reg signed [6:0] slot_3_out_llr_2;
    reg signed [5:0] slot_3_out_c2v_3;
    reg signed [6:0] slot_3_out_llr_3;
    reg signed [5:0] slot_3_out_c2v_4;
    reg signed [6:0] slot_3_out_llr_4;
    reg signed [5:0] slot_3_out_c2v_5;
    reg signed [6:0] slot_3_out_llr_5;
    always @(*) begin : blk_cnu_slot_3
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_15[5], c2v_reg_15[5], c2v_reg_15});
                v2c_arr[1] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_16[5], c2v_reg_16[5], c2v_reg_16});
                v2c_arr[2] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_17[5], c2v_reg_17[5], c2v_reg_17});
                v2c_arr[3] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_18[5], c2v_reg_18[5], c2v_reg_18});
                v2c_arr[4] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_19[5], c2v_reg_19[5], c2v_reg_19});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_58[5], c2v_reg_58[5], c2v_reg_58});
                v2c_arr[1] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_59[5], c2v_reg_59[5], c2v_reg_59});
                v2c_arr[2] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_60[5], c2v_reg_60[5], c2v_reg_60});
                v2c_arr[3] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_61[5], c2v_reg_61[5], c2v_reg_61});
                v2c_arr[4] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_62[5], c2v_reg_62[5], c2v_reg_62});
                v2c_arr[5] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_63[5], c2v_reg_63[5], c2v_reg_63});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_103[5], c2v_reg_103[5], c2v_reg_103});
                v2c_arr[1] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_104[5], c2v_reg_104[5], c2v_reg_104});
                v2c_arr[2] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_105[5], c2v_reg_105[5], c2v_reg_105});
                v2c_arr[3] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_106[5], c2v_reg_106[5], c2v_reg_106});
                v2c_arr[4] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_107[5], c2v_reg_107[5], c2v_reg_107});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_146[5], c2v_reg_146[5], c2v_reg_146});
                v2c_arr[1] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_147[5], c2v_reg_147[5], c2v_reg_147});
                v2c_arr[2] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_148[5], c2v_reg_148[5], c2v_reg_148});
                v2c_arr[3] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_149[5], c2v_reg_149[5], c2v_reg_149});
                v2c_arr[4] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_150[5], c2v_reg_150[5], c2v_reg_150});
                v2c_arr[5] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_151[5], c2v_reg_151[5], c2v_reg_151});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_3_out_c2v_0 = new_m;
                    slot_3_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_3_out_c2v_1 = new_m;
                    slot_3_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_3_out_c2v_2 = new_m;
                    slot_3_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_3_out_c2v_3 = new_m;
                    slot_3_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_3_out_c2v_4 = new_m;
                    slot_3_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_3_out_c2v_5 = new_m;
                    slot_3_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_4_out_c2v_0;
    reg signed [6:0] slot_4_out_llr_0;
    reg signed [5:0] slot_4_out_c2v_1;
    reg signed [6:0] slot_4_out_llr_1;
    reg signed [5:0] slot_4_out_c2v_2;
    reg signed [6:0] slot_4_out_llr_2;
    reg signed [5:0] slot_4_out_c2v_3;
    reg signed [6:0] slot_4_out_llr_3;
    reg signed [5:0] slot_4_out_c2v_4;
    reg signed [6:0] slot_4_out_llr_4;
    reg signed [5:0] slot_4_out_c2v_5;
    reg signed [6:0] slot_4_out_llr_5;
    always @(*) begin : blk_cnu_slot_4
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_20[5], c2v_reg_20[5], c2v_reg_20});
                v2c_arr[1] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_21[5], c2v_reg_21[5], c2v_reg_21});
                v2c_arr[2] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_22[5], c2v_reg_22[5], c2v_reg_22});
                v2c_arr[3] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_23[5], c2v_reg_23[5], c2v_reg_23});
                v2c_arr[4] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_24[5], c2v_reg_24[5], c2v_reg_24});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_64[5], c2v_reg_64[5], c2v_reg_64});
                v2c_arr[1] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_65[5], c2v_reg_65[5], c2v_reg_65});
                v2c_arr[2] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_66[5], c2v_reg_66[5], c2v_reg_66});
                v2c_arr[3] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_67[5], c2v_reg_67[5], c2v_reg_67});
                v2c_arr[4] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_68[5], c2v_reg_68[5], c2v_reg_68});
                v2c_arr[5] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_69[5], c2v_reg_69[5], c2v_reg_69});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_108[5], c2v_reg_108[5], c2v_reg_108});
                v2c_arr[1] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_109[5], c2v_reg_109[5], c2v_reg_109});
                v2c_arr[2] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_110[5], c2v_reg_110[5], c2v_reg_110});
                v2c_arr[3] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_111[5], c2v_reg_111[5], c2v_reg_111});
                v2c_arr[4] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_112[5], c2v_reg_112[5], c2v_reg_112});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_152[5], c2v_reg_152[5], c2v_reg_152});
                v2c_arr[1] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_153[5], c2v_reg_153[5], c2v_reg_153});
                v2c_arr[2] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_154[5], c2v_reg_154[5], c2v_reg_154});
                v2c_arr[3] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_155[5], c2v_reg_155[5], c2v_reg_155});
                v2c_arr[4] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_156[5], c2v_reg_156[5], c2v_reg_156});
                v2c_arr[5] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_157[5], c2v_reg_157[5], c2v_reg_157});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_4_out_c2v_0 = new_m;
                    slot_4_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_4_out_c2v_1 = new_m;
                    slot_4_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_4_out_c2v_2 = new_m;
                    slot_4_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_4_out_c2v_3 = new_m;
                    slot_4_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_4_out_c2v_4 = new_m;
                    slot_4_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_4_out_c2v_5 = new_m;
                    slot_4_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_5_out_c2v_0;
    reg signed [6:0] slot_5_out_llr_0;
    reg signed [5:0] slot_5_out_c2v_1;
    reg signed [6:0] slot_5_out_llr_1;
    reg signed [5:0] slot_5_out_c2v_2;
    reg signed [6:0] slot_5_out_llr_2;
    reg signed [5:0] slot_5_out_c2v_3;
    reg signed [6:0] slot_5_out_llr_3;
    reg signed [5:0] slot_5_out_c2v_4;
    reg signed [6:0] slot_5_out_llr_4;
    reg signed [5:0] slot_5_out_c2v_5;
    reg signed [6:0] slot_5_out_llr_5;
    always @(*) begin : blk_cnu_slot_5
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_25[5], c2v_reg_25[5], c2v_reg_25});
                v2c_arr[1] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_26[5], c2v_reg_26[5], c2v_reg_26});
                v2c_arr[2] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_27[5], c2v_reg_27[5], c2v_reg_27});
                v2c_arr[3] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_28[5], c2v_reg_28[5], c2v_reg_28});
                v2c_arr[4] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_29[5], c2v_reg_29[5], c2v_reg_29});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_70[5], c2v_reg_70[5], c2v_reg_70});
                v2c_arr[1] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_71[5], c2v_reg_71[5], c2v_reg_71});
                v2c_arr[2] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_72[5], c2v_reg_72[5], c2v_reg_72});
                v2c_arr[3] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_73[5], c2v_reg_73[5], c2v_reg_73});
                v2c_arr[4] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_74[5], c2v_reg_74[5], c2v_reg_74});
                v2c_arr[5] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_75[5], c2v_reg_75[5], c2v_reg_75});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_113[5], c2v_reg_113[5], c2v_reg_113});
                v2c_arr[1] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_114[5], c2v_reg_114[5], c2v_reg_114});
                v2c_arr[2] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_115[5], c2v_reg_115[5], c2v_reg_115});
                v2c_arr[3] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_116[5], c2v_reg_116[5], c2v_reg_116});
                v2c_arr[4] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_117[5], c2v_reg_117[5], c2v_reg_117});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_158[5], c2v_reg_158[5], c2v_reg_158});
                v2c_arr[1] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_159[5], c2v_reg_159[5], c2v_reg_159});
                v2c_arr[2] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_160[5], c2v_reg_160[5], c2v_reg_160});
                v2c_arr[3] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_161[5], c2v_reg_161[5], c2v_reg_161});
                v2c_arr[4] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_162[5], c2v_reg_162[5], c2v_reg_162});
                v2c_arr[5] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_163[5], c2v_reg_163[5], c2v_reg_163});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_5_out_c2v_0 = new_m;
                    slot_5_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_5_out_c2v_1 = new_m;
                    slot_5_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_5_out_c2v_2 = new_m;
                    slot_5_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_5_out_c2v_3 = new_m;
                    slot_5_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_5_out_c2v_4 = new_m;
                    slot_5_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_5_out_c2v_5 = new_m;
                    slot_5_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_6_out_c2v_0;
    reg signed [6:0] slot_6_out_llr_0;
    reg signed [5:0] slot_6_out_c2v_1;
    reg signed [6:0] slot_6_out_llr_1;
    reg signed [5:0] slot_6_out_c2v_2;
    reg signed [6:0] slot_6_out_llr_2;
    reg signed [5:0] slot_6_out_c2v_3;
    reg signed [6:0] slot_6_out_llr_3;
    reg signed [5:0] slot_6_out_c2v_4;
    reg signed [6:0] slot_6_out_llr_4;
    reg signed [5:0] slot_6_out_c2v_5;
    reg signed [6:0] slot_6_out_llr_5;
    always @(*) begin : blk_cnu_slot_6
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_30[5], c2v_reg_30[5], c2v_reg_30});
                v2c_arr[1] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_31[5], c2v_reg_31[5], c2v_reg_31});
                v2c_arr[2] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_32[5], c2v_reg_32[5], c2v_reg_32});
                v2c_arr[3] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_33[5], c2v_reg_33[5], c2v_reg_33});
                v2c_arr[4] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_34[5], c2v_reg_34[5], c2v_reg_34});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_76[5], c2v_reg_76[5], c2v_reg_76});
                v2c_arr[1] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_77[5], c2v_reg_77[5], c2v_reg_77});
                v2c_arr[2] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_78[5], c2v_reg_78[5], c2v_reg_78});
                v2c_arr[3] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_79[5], c2v_reg_79[5], c2v_reg_79});
                v2c_arr[4] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_80[5], c2v_reg_80[5], c2v_reg_80});
                v2c_arr[5] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_81[5], c2v_reg_81[5], c2v_reg_81});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_118[5], c2v_reg_118[5], c2v_reg_118});
                v2c_arr[1] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_119[5], c2v_reg_119[5], c2v_reg_119});
                v2c_arr[2] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_120[5], c2v_reg_120[5], c2v_reg_120});
                v2c_arr[3] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_121[5], c2v_reg_121[5], c2v_reg_121});
                v2c_arr[4] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_122[5], c2v_reg_122[5], c2v_reg_122});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_164[5], c2v_reg_164[5], c2v_reg_164});
                v2c_arr[1] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_165[5], c2v_reg_165[5], c2v_reg_165});
                v2c_arr[2] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_166[5], c2v_reg_166[5], c2v_reg_166});
                v2c_arr[3] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_167[5], c2v_reg_167[5], c2v_reg_167});
                v2c_arr[4] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_168[5], c2v_reg_168[5], c2v_reg_168});
                v2c_arr[5] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_169[5], c2v_reg_169[5], c2v_reg_169});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_6_out_c2v_0 = new_m;
                    slot_6_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_6_out_c2v_1 = new_m;
                    slot_6_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_6_out_c2v_2 = new_m;
                    slot_6_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_6_out_c2v_3 = new_m;
                    slot_6_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_6_out_c2v_4 = new_m;
                    slot_6_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_6_out_c2v_5 = new_m;
                    slot_6_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_7_out_c2v_0;
    reg signed [6:0] slot_7_out_llr_0;
    reg signed [5:0] slot_7_out_c2v_1;
    reg signed [6:0] slot_7_out_llr_1;
    reg signed [5:0] slot_7_out_c2v_2;
    reg signed [6:0] slot_7_out_llr_2;
    reg signed [5:0] slot_7_out_c2v_3;
    reg signed [6:0] slot_7_out_llr_3;
    reg signed [5:0] slot_7_out_c2v_4;
    reg signed [6:0] slot_7_out_llr_4;
    reg signed [5:0] slot_7_out_c2v_5;
    reg signed [6:0] slot_7_out_llr_5;
    always @(*) begin : blk_cnu_slot_7
        reg signed [5:0] v2c_arr [0:5];
        reg [4:0]        mag_arr [0:5];
        reg              sgn_arr [0:5];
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
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            v2c_arr[j_i] = 6'sd31;
        end
        case (layer_idx)
            2'd0: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_35[5], c2v_reg_35[5], c2v_reg_35});
                v2c_arr[1] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_36[5], c2v_reg_36[5], c2v_reg_36});
                v2c_arr[2] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_37[5], c2v_reg_37[5], c2v_reg_37});
                v2c_arr[3] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_38[5], c2v_reg_38[5], c2v_reg_38});
                v2c_arr[4] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_39[5], c2v_reg_39[5], c2v_reg_39});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_82[5], c2v_reg_82[5], c2v_reg_82});
                v2c_arr[1] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_83[5], c2v_reg_83[5], c2v_reg_83});
                v2c_arr[2] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_84[5], c2v_reg_84[5], c2v_reg_84});
                v2c_arr[3] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_85[5], c2v_reg_85[5], c2v_reg_85});
                v2c_arr[4] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_86[5], c2v_reg_86[5], c2v_reg_86});
                v2c_arr[5] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_87[5], c2v_reg_87[5], c2v_reg_87});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_123[5], c2v_reg_123[5], c2v_reg_123});
                v2c_arr[1] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_124[5], c2v_reg_124[5], c2v_reg_124});
                v2c_arr[2] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_125[5], c2v_reg_125[5], c2v_reg_125});
                v2c_arr[3] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_126[5], c2v_reg_126[5], c2v_reg_126});
                v2c_arr[4] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_127[5], c2v_reg_127[5], c2v_reg_127});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_170[5], c2v_reg_170[5], c2v_reg_170});
                v2c_arr[1] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_171[5], c2v_reg_171[5], c2v_reg_171});
                v2c_arr[2] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_172[5], c2v_reg_172[5], c2v_reg_172});
                v2c_arr[3] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_173[5], c2v_reg_173[5], c2v_reg_173});
                v2c_arr[4] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_174[5], c2v_reg_174[5], c2v_reg_174});
                v2c_arr[5] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_175[5], c2v_reg_175[5], c2v_reg_175});
            end
            default: begin
                act_deg = 4'd6;
            end
        endcase

        tot_sgn = 1'b0;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            sgn_arr[j_i] = v2c_arr[j_i][5];
            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);
            if (j_i < integer'(act_deg)) begin
                tot_sgn = tot_sgn ^ sgn_arr[j_i];
            end
        end

        min1 = 5'd31;
        min2 = 5'd31;
        min_idx = -1;
        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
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

        for (j_i = 0; j_i < 6; j_i = j_i + 1) begin
            s_out = tot_sgn ^ sgn_arr[j_i];
            raw_m = (j_i == min_idx) ? min2 : min1;
            scaled_m = scale_nms34(raw_m);
            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});
            case (j_i)
                0: begin
                    slot_7_out_c2v_0 = new_m;
                    slot_7_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_7_out_c2v_1 = new_m;
                    slot_7_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_7_out_c2v_2 = new_m;
                    slot_7_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_7_out_c2v_3 = new_m;
                    slot_7_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_7_out_c2v_4 = new_m;
                    slot_7_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_7_out_c2v_5 = new_m;
                    slot_7_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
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
            2'd0: next_llr_0 = slot_0_out_llr_0;
            2'd1: next_llr_0 = slot_7_out_llr_0;
            2'd3: next_llr_0 = slot_5_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_1;
    always @(*) begin
        next_llr_1 = llr_reg_1;
        case (layer_idx)
            2'd0: next_llr_1 = slot_1_out_llr_0;
            2'd1: next_llr_1 = slot_0_out_llr_0;
            2'd3: next_llr_1 = slot_6_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_2;
    always @(*) begin
        next_llr_2 = llr_reg_2;
        case (layer_idx)
            2'd0: next_llr_2 = slot_2_out_llr_0;
            2'd1: next_llr_2 = slot_1_out_llr_0;
            2'd3: next_llr_2 = slot_7_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_3;
    always @(*) begin
        next_llr_3 = llr_reg_3;
        case (layer_idx)
            2'd0: next_llr_3 = slot_3_out_llr_0;
            2'd1: next_llr_3 = slot_2_out_llr_0;
            2'd3: next_llr_3 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_4;
    always @(*) begin
        next_llr_4 = llr_reg_4;
        case (layer_idx)
            2'd0: next_llr_4 = slot_4_out_llr_0;
            2'd1: next_llr_4 = slot_3_out_llr_0;
            2'd3: next_llr_4 = slot_1_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_5;
    always @(*) begin
        next_llr_5 = llr_reg_5;
        case (layer_idx)
            2'd0: next_llr_5 = slot_5_out_llr_0;
            2'd1: next_llr_5 = slot_4_out_llr_0;
            2'd3: next_llr_5 = slot_2_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_6;
    always @(*) begin
        next_llr_6 = llr_reg_6;
        case (layer_idx)
            2'd0: next_llr_6 = slot_6_out_llr_0;
            2'd1: next_llr_6 = slot_5_out_llr_0;
            2'd3: next_llr_6 = slot_3_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_7;
    always @(*) begin
        next_llr_7 = llr_reg_7;
        case (layer_idx)
            2'd0: next_llr_7 = slot_7_out_llr_0;
            2'd1: next_llr_7 = slot_6_out_llr_0;
            2'd3: next_llr_7 = slot_4_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_8;
    always @(*) begin
        next_llr_8 = llr_reg_8;
        case (layer_idx)
            2'd1: next_llr_8 = slot_3_out_llr_1;
            2'd2: next_llr_8 = slot_2_out_llr_0;
            2'd3: next_llr_8 = slot_4_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_9;
    always @(*) begin
        next_llr_9 = llr_reg_9;
        case (layer_idx)
            2'd1: next_llr_9 = slot_4_out_llr_1;
            2'd2: next_llr_9 = slot_3_out_llr_0;
            2'd3: next_llr_9 = slot_5_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_10;
    always @(*) begin
        next_llr_10 = llr_reg_10;
        case (layer_idx)
            2'd1: next_llr_10 = slot_5_out_llr_1;
            2'd2: next_llr_10 = slot_4_out_llr_0;
            2'd3: next_llr_10 = slot_6_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_11;
    always @(*) begin
        next_llr_11 = llr_reg_11;
        case (layer_idx)
            2'd1: next_llr_11 = slot_6_out_llr_1;
            2'd2: next_llr_11 = slot_5_out_llr_0;
            2'd3: next_llr_11 = slot_7_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_12;
    always @(*) begin
        next_llr_12 = llr_reg_12;
        case (layer_idx)
            2'd1: next_llr_12 = slot_7_out_llr_1;
            2'd2: next_llr_12 = slot_6_out_llr_0;
            2'd3: next_llr_12 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_13;
    always @(*) begin
        next_llr_13 = llr_reg_13;
        case (layer_idx)
            2'd1: next_llr_13 = slot_0_out_llr_1;
            2'd2: next_llr_13 = slot_7_out_llr_0;
            2'd3: next_llr_13 = slot_1_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_14;
    always @(*) begin
        next_llr_14 = llr_reg_14;
        case (layer_idx)
            2'd1: next_llr_14 = slot_1_out_llr_1;
            2'd2: next_llr_14 = slot_0_out_llr_0;
            2'd3: next_llr_14 = slot_2_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_15;
    always @(*) begin
        next_llr_15 = llr_reg_15;
        case (layer_idx)
            2'd1: next_llr_15 = slot_2_out_llr_1;
            2'd2: next_llr_15 = slot_1_out_llr_0;
            2'd3: next_llr_15 = slot_3_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_16;
    always @(*) begin
        next_llr_16 = llr_reg_16;
        case (layer_idx)
            2'd0: next_llr_16 = slot_4_out_llr_1;
            2'd1: next_llr_16 = slot_0_out_llr_2;
            2'd3: next_llr_16 = slot_2_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_17;
    always @(*) begin
        next_llr_17 = llr_reg_17;
        case (layer_idx)
            2'd0: next_llr_17 = slot_5_out_llr_1;
            2'd1: next_llr_17 = slot_1_out_llr_2;
            2'd3: next_llr_17 = slot_3_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_18;
    always @(*) begin
        next_llr_18 = llr_reg_18;
        case (layer_idx)
            2'd0: next_llr_18 = slot_6_out_llr_1;
            2'd1: next_llr_18 = slot_2_out_llr_2;
            2'd3: next_llr_18 = slot_4_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_19;
    always @(*) begin
        next_llr_19 = llr_reg_19;
        case (layer_idx)
            2'd0: next_llr_19 = slot_7_out_llr_1;
            2'd1: next_llr_19 = slot_3_out_llr_2;
            2'd3: next_llr_19 = slot_5_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_20;
    always @(*) begin
        next_llr_20 = llr_reg_20;
        case (layer_idx)
            2'd0: next_llr_20 = slot_0_out_llr_1;
            2'd1: next_llr_20 = slot_4_out_llr_2;
            2'd3: next_llr_20 = slot_6_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_21;
    always @(*) begin
        next_llr_21 = llr_reg_21;
        case (layer_idx)
            2'd0: next_llr_21 = slot_1_out_llr_1;
            2'd1: next_llr_21 = slot_5_out_llr_2;
            2'd3: next_llr_21 = slot_7_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_22;
    always @(*) begin
        next_llr_22 = llr_reg_22;
        case (layer_idx)
            2'd0: next_llr_22 = slot_2_out_llr_1;
            2'd1: next_llr_22 = slot_6_out_llr_2;
            2'd3: next_llr_22 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_23;
    always @(*) begin
        next_llr_23 = llr_reg_23;
        case (layer_idx)
            2'd0: next_llr_23 = slot_3_out_llr_1;
            2'd1: next_llr_23 = slot_7_out_llr_2;
            2'd3: next_llr_23 = slot_1_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_24;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_24 = slot_2_out_llr_2;
            2'd1: next_llr_24 = slot_0_out_llr_3;
            2'd2: next_llr_24 = slot_4_out_llr_1;
            2'd3: next_llr_24 = slot_5_out_llr_3;
            default: next_llr_24 = llr_reg_24;
        endcase
    end
    reg signed [6:0] next_llr_25;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_25 = slot_3_out_llr_2;
            2'd1: next_llr_25 = slot_1_out_llr_3;
            2'd2: next_llr_25 = slot_5_out_llr_1;
            2'd3: next_llr_25 = slot_6_out_llr_3;
            default: next_llr_25 = llr_reg_25;
        endcase
    end
    reg signed [6:0] next_llr_26;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_26 = slot_4_out_llr_2;
            2'd1: next_llr_26 = slot_2_out_llr_3;
            2'd2: next_llr_26 = slot_6_out_llr_1;
            2'd3: next_llr_26 = slot_7_out_llr_3;
            default: next_llr_26 = llr_reg_26;
        endcase
    end
    reg signed [6:0] next_llr_27;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_27 = slot_5_out_llr_2;
            2'd1: next_llr_27 = slot_3_out_llr_3;
            2'd2: next_llr_27 = slot_7_out_llr_1;
            2'd3: next_llr_27 = slot_0_out_llr_3;
            default: next_llr_27 = llr_reg_27;
        endcase
    end
    reg signed [6:0] next_llr_28;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_28 = slot_6_out_llr_2;
            2'd1: next_llr_28 = slot_4_out_llr_3;
            2'd2: next_llr_28 = slot_0_out_llr_1;
            2'd3: next_llr_28 = slot_1_out_llr_3;
            default: next_llr_28 = llr_reg_28;
        endcase
    end
    reg signed [6:0] next_llr_29;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_29 = slot_7_out_llr_2;
            2'd1: next_llr_29 = slot_5_out_llr_3;
            2'd2: next_llr_29 = slot_1_out_llr_1;
            2'd3: next_llr_29 = slot_2_out_llr_3;
            default: next_llr_29 = llr_reg_29;
        endcase
    end
    reg signed [6:0] next_llr_30;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_30 = slot_0_out_llr_2;
            2'd1: next_llr_30 = slot_6_out_llr_3;
            2'd2: next_llr_30 = slot_2_out_llr_1;
            2'd3: next_llr_30 = slot_3_out_llr_3;
            default: next_llr_30 = llr_reg_30;
        endcase
    end
    reg signed [6:0] next_llr_31;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_31 = slot_1_out_llr_2;
            2'd1: next_llr_31 = slot_7_out_llr_3;
            2'd2: next_llr_31 = slot_3_out_llr_1;
            2'd3: next_llr_31 = slot_4_out_llr_3;
            default: next_llr_31 = llr_reg_31;
        endcase
    end
    reg signed [6:0] next_llr_32;
    always @(*) begin
        next_llr_32 = llr_reg_32;
        case (layer_idx)
            2'd0: next_llr_32 = slot_0_out_llr_3;
            2'd2: next_llr_32 = slot_5_out_llr_2;
            2'd3: next_llr_32 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_33;
    always @(*) begin
        next_llr_33 = llr_reg_33;
        case (layer_idx)
            2'd0: next_llr_33 = slot_1_out_llr_3;
            2'd2: next_llr_33 = slot_6_out_llr_2;
            2'd3: next_llr_33 = slot_1_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_34;
    always @(*) begin
        next_llr_34 = llr_reg_34;
        case (layer_idx)
            2'd0: next_llr_34 = slot_2_out_llr_3;
            2'd2: next_llr_34 = slot_7_out_llr_2;
            2'd3: next_llr_34 = slot_2_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_35;
    always @(*) begin
        next_llr_35 = llr_reg_35;
        case (layer_idx)
            2'd0: next_llr_35 = slot_3_out_llr_3;
            2'd2: next_llr_35 = slot_0_out_llr_2;
            2'd3: next_llr_35 = slot_3_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_36;
    always @(*) begin
        next_llr_36 = llr_reg_36;
        case (layer_idx)
            2'd0: next_llr_36 = slot_4_out_llr_3;
            2'd2: next_llr_36 = slot_1_out_llr_2;
            2'd3: next_llr_36 = slot_4_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_37;
    always @(*) begin
        next_llr_37 = llr_reg_37;
        case (layer_idx)
            2'd0: next_llr_37 = slot_5_out_llr_3;
            2'd2: next_llr_37 = slot_2_out_llr_2;
            2'd3: next_llr_37 = slot_5_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_38;
    always @(*) begin
        next_llr_38 = llr_reg_38;
        case (layer_idx)
            2'd0: next_llr_38 = slot_6_out_llr_3;
            2'd2: next_llr_38 = slot_3_out_llr_2;
            2'd3: next_llr_38 = slot_6_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_39;
    always @(*) begin
        next_llr_39 = llr_reg_39;
        case (layer_idx)
            2'd0: next_llr_39 = slot_7_out_llr_3;
            2'd2: next_llr_39 = slot_4_out_llr_2;
            2'd3: next_llr_39 = slot_7_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_40;
    always @(*) begin
        next_llr_40 = llr_reg_40;
        case (layer_idx)
            2'd0: next_llr_40 = slot_0_out_llr_4;
            2'd1: next_llr_40 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_41;
    always @(*) begin
        next_llr_41 = llr_reg_41;
        case (layer_idx)
            2'd0: next_llr_41 = slot_1_out_llr_4;
            2'd1: next_llr_41 = slot_1_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_42;
    always @(*) begin
        next_llr_42 = llr_reg_42;
        case (layer_idx)
            2'd0: next_llr_42 = slot_2_out_llr_4;
            2'd1: next_llr_42 = slot_2_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_43;
    always @(*) begin
        next_llr_43 = llr_reg_43;
        case (layer_idx)
            2'd0: next_llr_43 = slot_3_out_llr_4;
            2'd1: next_llr_43 = slot_3_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_44;
    always @(*) begin
        next_llr_44 = llr_reg_44;
        case (layer_idx)
            2'd0: next_llr_44 = slot_4_out_llr_4;
            2'd1: next_llr_44 = slot_4_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_45;
    always @(*) begin
        next_llr_45 = llr_reg_45;
        case (layer_idx)
            2'd0: next_llr_45 = slot_5_out_llr_4;
            2'd1: next_llr_45 = slot_5_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_46;
    always @(*) begin
        next_llr_46 = llr_reg_46;
        case (layer_idx)
            2'd0: next_llr_46 = slot_6_out_llr_4;
            2'd1: next_llr_46 = slot_6_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_47;
    always @(*) begin
        next_llr_47 = llr_reg_47;
        case (layer_idx)
            2'd0: next_llr_47 = slot_7_out_llr_4;
            2'd1: next_llr_47 = slot_7_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_48;
    always @(*) begin
        next_llr_48 = llr_reg_48;
        case (layer_idx)
            2'd1: next_llr_48 = slot_0_out_llr_5;
            2'd2: next_llr_48 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_49;
    always @(*) begin
        next_llr_49 = llr_reg_49;
        case (layer_idx)
            2'd1: next_llr_49 = slot_1_out_llr_5;
            2'd2: next_llr_49 = slot_1_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_50;
    always @(*) begin
        next_llr_50 = llr_reg_50;
        case (layer_idx)
            2'd1: next_llr_50 = slot_2_out_llr_5;
            2'd2: next_llr_50 = slot_2_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_51;
    always @(*) begin
        next_llr_51 = llr_reg_51;
        case (layer_idx)
            2'd1: next_llr_51 = slot_3_out_llr_5;
            2'd2: next_llr_51 = slot_3_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_52;
    always @(*) begin
        next_llr_52 = llr_reg_52;
        case (layer_idx)
            2'd1: next_llr_52 = slot_4_out_llr_5;
            2'd2: next_llr_52 = slot_4_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_53;
    always @(*) begin
        next_llr_53 = llr_reg_53;
        case (layer_idx)
            2'd1: next_llr_53 = slot_5_out_llr_5;
            2'd2: next_llr_53 = slot_5_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_54;
    always @(*) begin
        next_llr_54 = llr_reg_54;
        case (layer_idx)
            2'd1: next_llr_54 = slot_6_out_llr_5;
            2'd2: next_llr_54 = slot_6_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_55;
    always @(*) begin
        next_llr_55 = llr_reg_55;
        case (layer_idx)
            2'd1: next_llr_55 = slot_7_out_llr_5;
            2'd2: next_llr_55 = slot_7_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_56;
    always @(*) begin
        next_llr_56 = llr_reg_56;
        case (layer_idx)
            2'd2: next_llr_56 = slot_0_out_llr_4;
            2'd3: next_llr_56 = slot_0_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_57;
    always @(*) begin
        next_llr_57 = llr_reg_57;
        case (layer_idx)
            2'd2: next_llr_57 = slot_1_out_llr_4;
            2'd3: next_llr_57 = slot_1_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_58;
    always @(*) begin
        next_llr_58 = llr_reg_58;
        case (layer_idx)
            2'd2: next_llr_58 = slot_2_out_llr_4;
            2'd3: next_llr_58 = slot_2_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_59;
    always @(*) begin
        next_llr_59 = llr_reg_59;
        case (layer_idx)
            2'd2: next_llr_59 = slot_3_out_llr_4;
            2'd3: next_llr_59 = slot_3_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_60;
    always @(*) begin
        next_llr_60 = llr_reg_60;
        case (layer_idx)
            2'd2: next_llr_60 = slot_4_out_llr_4;
            2'd3: next_llr_60 = slot_4_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_61;
    always @(*) begin
        next_llr_61 = llr_reg_61;
        case (layer_idx)
            2'd2: next_llr_61 = slot_5_out_llr_4;
            2'd3: next_llr_61 = slot_5_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_62;
    always @(*) begin
        next_llr_62 = llr_reg_62;
        case (layer_idx)
            2'd2: next_llr_62 = slot_6_out_llr_4;
            2'd3: next_llr_62 = slot_6_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_63;
    always @(*) begin
        next_llr_63 = llr_reg_63;
        case (layer_idx)
            2'd2: next_llr_63 = slot_7_out_llr_4;
            2'd3: next_llr_63 = slot_7_out_llr_5;
            default: begin end
        endcase
    end
    wire [63:0] next_hard;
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
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_32 = next_llr_32;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[32] = next_llr_s_32[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_33 = next_llr_33;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[33] = next_llr_s_33[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_34 = next_llr_34;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[34] = next_llr_s_34[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_35 = next_llr_35;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[35] = next_llr_s_35[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_36 = next_llr_36;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[36] = next_llr_s_36[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_37 = next_llr_37;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[37] = next_llr_s_37[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_38 = next_llr_38;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[38] = next_llr_s_38[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_39 = next_llr_39;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[39] = next_llr_s_39[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_40 = next_llr_40;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[40] = next_llr_s_40[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_41 = next_llr_41;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[41] = next_llr_s_41[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_42 = next_llr_42;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[42] = next_llr_s_42[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_43 = next_llr_43;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[43] = next_llr_s_43[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_44 = next_llr_44;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[44] = next_llr_s_44[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_45 = next_llr_45;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[45] = next_llr_s_45[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_46 = next_llr_46;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[46] = next_llr_s_46[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_47 = next_llr_47;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[47] = next_llr_s_47[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_48 = next_llr_48;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[48] = next_llr_s_48[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_49 = next_llr_49;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[49] = next_llr_s_49[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_50 = next_llr_50;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[50] = next_llr_s_50[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_51 = next_llr_51;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[51] = next_llr_s_51[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_52 = next_llr_52;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[52] = next_llr_s_52[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_53 = next_llr_53;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[53] = next_llr_s_53[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_54 = next_llr_54;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[54] = next_llr_s_54[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_55 = next_llr_55;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[55] = next_llr_s_55[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_56 = next_llr_56;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[56] = next_llr_s_56[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_57 = next_llr_57;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[57] = next_llr_s_57[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_58 = next_llr_58;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[58] = next_llr_s_58[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_59 = next_llr_59;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[59] = next_llr_s_59[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_60 = next_llr_60;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[60] = next_llr_s_60[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_61 = next_llr_61;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[61] = next_llr_s_61[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_62 = next_llr_62;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[62] = next_llr_s_62[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_63 = next_llr_63;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[63] = next_llr_s_63[6];
    wire [31:0] next_syn;
    assign next_syn[0] = next_hard[0] ^ next_hard[20] ^ next_hard[30] ^ next_hard[32] ^ next_hard[40];
    assign next_syn[1] = next_hard[1] ^ next_hard[21] ^ next_hard[31] ^ next_hard[33] ^ next_hard[41];
    assign next_syn[2] = next_hard[2] ^ next_hard[22] ^ next_hard[24] ^ next_hard[34] ^ next_hard[42];
    assign next_syn[3] = next_hard[3] ^ next_hard[23] ^ next_hard[25] ^ next_hard[35] ^ next_hard[43];
    assign next_syn[4] = next_hard[4] ^ next_hard[16] ^ next_hard[26] ^ next_hard[36] ^ next_hard[44];
    assign next_syn[5] = next_hard[5] ^ next_hard[17] ^ next_hard[27] ^ next_hard[37] ^ next_hard[45];
    assign next_syn[6] = next_hard[6] ^ next_hard[18] ^ next_hard[28] ^ next_hard[38] ^ next_hard[46];
    assign next_syn[7] = next_hard[7] ^ next_hard[19] ^ next_hard[29] ^ next_hard[39] ^ next_hard[47];
    assign next_syn[8] = next_hard[1] ^ next_hard[13] ^ next_hard[16] ^ next_hard[24] ^ next_hard[40] ^ next_hard[48];
    assign next_syn[9] = next_hard[2] ^ next_hard[14] ^ next_hard[17] ^ next_hard[25] ^ next_hard[41] ^ next_hard[49];
    assign next_syn[10] = next_hard[3] ^ next_hard[15] ^ next_hard[18] ^ next_hard[26] ^ next_hard[42] ^ next_hard[50];
    assign next_syn[11] = next_hard[4] ^ next_hard[8] ^ next_hard[19] ^ next_hard[27] ^ next_hard[43] ^ next_hard[51];
    assign next_syn[12] = next_hard[5] ^ next_hard[9] ^ next_hard[20] ^ next_hard[28] ^ next_hard[44] ^ next_hard[52];
    assign next_syn[13] = next_hard[6] ^ next_hard[10] ^ next_hard[21] ^ next_hard[29] ^ next_hard[45] ^ next_hard[53];
    assign next_syn[14] = next_hard[7] ^ next_hard[11] ^ next_hard[22] ^ next_hard[30] ^ next_hard[46] ^ next_hard[54];
    assign next_syn[15] = next_hard[0] ^ next_hard[12] ^ next_hard[23] ^ next_hard[31] ^ next_hard[47] ^ next_hard[55];
    assign next_syn[16] = next_hard[14] ^ next_hard[28] ^ next_hard[35] ^ next_hard[48] ^ next_hard[56];
    assign next_syn[17] = next_hard[15] ^ next_hard[29] ^ next_hard[36] ^ next_hard[49] ^ next_hard[57];
    assign next_syn[18] = next_hard[8] ^ next_hard[30] ^ next_hard[37] ^ next_hard[50] ^ next_hard[58];
    assign next_syn[19] = next_hard[9] ^ next_hard[31] ^ next_hard[38] ^ next_hard[51] ^ next_hard[59];
    assign next_syn[20] = next_hard[10] ^ next_hard[24] ^ next_hard[39] ^ next_hard[52] ^ next_hard[60];
    assign next_syn[21] = next_hard[11] ^ next_hard[25] ^ next_hard[32] ^ next_hard[53] ^ next_hard[61];
    assign next_syn[22] = next_hard[12] ^ next_hard[26] ^ next_hard[33] ^ next_hard[54] ^ next_hard[62];
    assign next_syn[23] = next_hard[13] ^ next_hard[27] ^ next_hard[34] ^ next_hard[55] ^ next_hard[63];
    assign next_syn[24] = next_hard[3] ^ next_hard[12] ^ next_hard[22] ^ next_hard[27] ^ next_hard[32] ^ next_hard[56];
    assign next_syn[25] = next_hard[4] ^ next_hard[13] ^ next_hard[23] ^ next_hard[28] ^ next_hard[33] ^ next_hard[57];
    assign next_syn[26] = next_hard[5] ^ next_hard[14] ^ next_hard[16] ^ next_hard[29] ^ next_hard[34] ^ next_hard[58];
    assign next_syn[27] = next_hard[6] ^ next_hard[15] ^ next_hard[17] ^ next_hard[30] ^ next_hard[35] ^ next_hard[59];
    assign next_syn[28] = next_hard[7] ^ next_hard[8] ^ next_hard[18] ^ next_hard[31] ^ next_hard[36] ^ next_hard[60];
    assign next_syn[29] = next_hard[0] ^ next_hard[9] ^ next_hard[19] ^ next_hard[24] ^ next_hard[37] ^ next_hard[61];
    assign next_syn[30] = next_hard[1] ^ next_hard[10] ^ next_hard[20] ^ next_hard[25] ^ next_hard[38] ^ next_hard[62];
    assign next_syn[31] = next_hard[2] ^ next_hard[11] ^ next_hard[21] ^ next_hard[26] ^ next_hard[39] ^ next_hard[63];
    wire next_has_error = |next_syn;
    wire [63:0] next_diff = next_hard ^ rx_reg;
    wire [6:0] diff_weight = calc_popcount(next_diff);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            layer_idx       <= 2'd0;
            sweep_idx       <= 4'd0;
            rx_reg          <= 64'b0;
            codeword_out    <= 64'b0;
            data_out        <= 32'b0;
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
            llr_reg_32 <= 7'sd0;
            llr_reg_33 <= 7'sd0;
            llr_reg_34 <= 7'sd0;
            llr_reg_35 <= 7'sd0;
            llr_reg_36 <= 7'sd0;
            llr_reg_37 <= 7'sd0;
            llr_reg_38 <= 7'sd0;
            llr_reg_39 <= 7'sd0;
            llr_reg_40 <= 7'sd0;
            llr_reg_41 <= 7'sd0;
            llr_reg_42 <= 7'sd0;
            llr_reg_43 <= 7'sd0;
            llr_reg_44 <= 7'sd0;
            llr_reg_45 <= 7'sd0;
            llr_reg_46 <= 7'sd0;
            llr_reg_47 <= 7'sd0;
            llr_reg_48 <= 7'sd0;
            llr_reg_49 <= 7'sd0;
            llr_reg_50 <= 7'sd0;
            llr_reg_51 <= 7'sd0;
            llr_reg_52 <= 7'sd0;
            llr_reg_53 <= 7'sd0;
            llr_reg_54 <= 7'sd0;
            llr_reg_55 <= 7'sd0;
            llr_reg_56 <= 7'sd0;
            llr_reg_57 <= 7'sd0;
            llr_reg_58 <= 7'sd0;
            llr_reg_59 <= 7'sd0;
            llr_reg_60 <= 7'sd0;
            llr_reg_61 <= 7'sd0;
            llr_reg_62 <= 7'sd0;
            llr_reg_63 <= 7'sd0;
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
            c2v_reg_96 <= 6'sd0;
            c2v_reg_97 <= 6'sd0;
            c2v_reg_98 <= 6'sd0;
            c2v_reg_99 <= 6'sd0;
            c2v_reg_100 <= 6'sd0;
            c2v_reg_101 <= 6'sd0;
            c2v_reg_102 <= 6'sd0;
            c2v_reg_103 <= 6'sd0;
            c2v_reg_104 <= 6'sd0;
            c2v_reg_105 <= 6'sd0;
            c2v_reg_106 <= 6'sd0;
            c2v_reg_107 <= 6'sd0;
            c2v_reg_108 <= 6'sd0;
            c2v_reg_109 <= 6'sd0;
            c2v_reg_110 <= 6'sd0;
            c2v_reg_111 <= 6'sd0;
            c2v_reg_112 <= 6'sd0;
            c2v_reg_113 <= 6'sd0;
            c2v_reg_114 <= 6'sd0;
            c2v_reg_115 <= 6'sd0;
            c2v_reg_116 <= 6'sd0;
            c2v_reg_117 <= 6'sd0;
            c2v_reg_118 <= 6'sd0;
            c2v_reg_119 <= 6'sd0;
            c2v_reg_120 <= 6'sd0;
            c2v_reg_121 <= 6'sd0;
            c2v_reg_122 <= 6'sd0;
            c2v_reg_123 <= 6'sd0;
            c2v_reg_124 <= 6'sd0;
            c2v_reg_125 <= 6'sd0;
            c2v_reg_126 <= 6'sd0;
            c2v_reg_127 <= 6'sd0;
            c2v_reg_128 <= 6'sd0;
            c2v_reg_129 <= 6'sd0;
            c2v_reg_130 <= 6'sd0;
            c2v_reg_131 <= 6'sd0;
            c2v_reg_132 <= 6'sd0;
            c2v_reg_133 <= 6'sd0;
            c2v_reg_134 <= 6'sd0;
            c2v_reg_135 <= 6'sd0;
            c2v_reg_136 <= 6'sd0;
            c2v_reg_137 <= 6'sd0;
            c2v_reg_138 <= 6'sd0;
            c2v_reg_139 <= 6'sd0;
            c2v_reg_140 <= 6'sd0;
            c2v_reg_141 <= 6'sd0;
            c2v_reg_142 <= 6'sd0;
            c2v_reg_143 <= 6'sd0;
            c2v_reg_144 <= 6'sd0;
            c2v_reg_145 <= 6'sd0;
            c2v_reg_146 <= 6'sd0;
            c2v_reg_147 <= 6'sd0;
            c2v_reg_148 <= 6'sd0;
            c2v_reg_149 <= 6'sd0;
            c2v_reg_150 <= 6'sd0;
            c2v_reg_151 <= 6'sd0;
            c2v_reg_152 <= 6'sd0;
            c2v_reg_153 <= 6'sd0;
            c2v_reg_154 <= 6'sd0;
            c2v_reg_155 <= 6'sd0;
            c2v_reg_156 <= 6'sd0;
            c2v_reg_157 <= 6'sd0;
            c2v_reg_158 <= 6'sd0;
            c2v_reg_159 <= 6'sd0;
            c2v_reg_160 <= 6'sd0;
            c2v_reg_161 <= 6'sd0;
            c2v_reg_162 <= 6'sd0;
            c2v_reg_163 <= 6'sd0;
            c2v_reg_164 <= 6'sd0;
            c2v_reg_165 <= 6'sd0;
            c2v_reg_166 <= 6'sd0;
            c2v_reg_167 <= 6'sd0;
            c2v_reg_168 <= 6'sd0;
            c2v_reg_169 <= 6'sd0;
            c2v_reg_170 <= 6'sd0;
            c2v_reg_171 <= 6'sd0;
            c2v_reg_172 <= 6'sd0;
            c2v_reg_173 <= 6'sd0;
            c2v_reg_174 <= 6'sd0;
            c2v_reg_175 <= 6'sd0;
        end else begin
            valid_out <= 1'b0;
            case (state)
                S_IDLE: begin
                    if (encode_en) begin
                        codeword_out    <= {parity_out, data_in};
                        data_out        <= 32'b0;
                        error_detected  <= 1'b0;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                    end else if (decode_en) begin
                        if (!init_has_error) begin
                            codeword_out    <= 64'b0;
                            data_out        <= codeword_in[31:0];
                            error_detected  <= 1'b0;
                            error_corrected <= 1'b0;
                            valid_out       <= 1'b1;
                        end else begin
                            rx_reg    <= codeword_in;
                            layer_idx <= 2'd0;
                            sweep_idx <= 4'd0;
                            llr_reg_0 <= codeword_in[0] ? -7'sd6 : 7'sd6;
                            llr_reg_1 <= codeword_in[1] ? -7'sd6 : 7'sd6;
                            llr_reg_2 <= codeword_in[2] ? -7'sd6 : 7'sd6;
                            llr_reg_3 <= codeword_in[3] ? -7'sd6 : 7'sd6;
                            llr_reg_4 <= codeword_in[4] ? -7'sd6 : 7'sd6;
                            llr_reg_5 <= codeword_in[5] ? -7'sd6 : 7'sd6;
                            llr_reg_6 <= codeword_in[6] ? -7'sd6 : 7'sd6;
                            llr_reg_7 <= codeword_in[7] ? -7'sd6 : 7'sd6;
                            llr_reg_8 <= codeword_in[8] ? -7'sd6 : 7'sd6;
                            llr_reg_9 <= codeword_in[9] ? -7'sd6 : 7'sd6;
                            llr_reg_10 <= codeword_in[10] ? -7'sd6 : 7'sd6;
                            llr_reg_11 <= codeword_in[11] ? -7'sd6 : 7'sd6;
                            llr_reg_12 <= codeword_in[12] ? -7'sd6 : 7'sd6;
                            llr_reg_13 <= codeword_in[13] ? -7'sd6 : 7'sd6;
                            llr_reg_14 <= codeword_in[14] ? -7'sd6 : 7'sd6;
                            llr_reg_15 <= codeword_in[15] ? -7'sd6 : 7'sd6;
                            llr_reg_16 <= codeword_in[16] ? -7'sd6 : 7'sd6;
                            llr_reg_17 <= codeword_in[17] ? -7'sd6 : 7'sd6;
                            llr_reg_18 <= codeword_in[18] ? -7'sd6 : 7'sd6;
                            llr_reg_19 <= codeword_in[19] ? -7'sd6 : 7'sd6;
                            llr_reg_20 <= codeword_in[20] ? -7'sd6 : 7'sd6;
                            llr_reg_21 <= codeword_in[21] ? -7'sd6 : 7'sd6;
                            llr_reg_22 <= codeword_in[22] ? -7'sd6 : 7'sd6;
                            llr_reg_23 <= codeword_in[23] ? -7'sd6 : 7'sd6;
                            llr_reg_24 <= codeword_in[24] ? -7'sd6 : 7'sd6;
                            llr_reg_25 <= codeword_in[25] ? -7'sd6 : 7'sd6;
                            llr_reg_26 <= codeword_in[26] ? -7'sd6 : 7'sd6;
                            llr_reg_27 <= codeword_in[27] ? -7'sd6 : 7'sd6;
                            llr_reg_28 <= codeword_in[28] ? -7'sd6 : 7'sd6;
                            llr_reg_29 <= codeword_in[29] ? -7'sd6 : 7'sd6;
                            llr_reg_30 <= codeword_in[30] ? -7'sd6 : 7'sd6;
                            llr_reg_31 <= codeword_in[31] ? -7'sd6 : 7'sd6;
                            llr_reg_32 <= codeword_in[32] ? -7'sd6 : 7'sd6;
                            llr_reg_33 <= codeword_in[33] ? -7'sd6 : 7'sd6;
                            llr_reg_34 <= codeword_in[34] ? -7'sd6 : 7'sd6;
                            llr_reg_35 <= codeword_in[35] ? -7'sd6 : 7'sd6;
                            llr_reg_36 <= codeword_in[36] ? -7'sd6 : 7'sd6;
                            llr_reg_37 <= codeword_in[37] ? -7'sd6 : 7'sd6;
                            llr_reg_38 <= codeword_in[38] ? -7'sd6 : 7'sd6;
                            llr_reg_39 <= codeword_in[39] ? -7'sd6 : 7'sd6;
                            llr_reg_40 <= codeword_in[40] ? -7'sd6 : 7'sd6;
                            llr_reg_41 <= codeword_in[41] ? -7'sd6 : 7'sd6;
                            llr_reg_42 <= codeword_in[42] ? -7'sd6 : 7'sd6;
                            llr_reg_43 <= codeword_in[43] ? -7'sd6 : 7'sd6;
                            llr_reg_44 <= codeword_in[44] ? -7'sd6 : 7'sd6;
                            llr_reg_45 <= codeword_in[45] ? -7'sd6 : 7'sd6;
                            llr_reg_46 <= codeword_in[46] ? -7'sd6 : 7'sd6;
                            llr_reg_47 <= codeword_in[47] ? -7'sd6 : 7'sd6;
                            llr_reg_48 <= codeword_in[48] ? -7'sd6 : 7'sd6;
                            llr_reg_49 <= codeword_in[49] ? -7'sd6 : 7'sd6;
                            llr_reg_50 <= codeword_in[50] ? -7'sd6 : 7'sd6;
                            llr_reg_51 <= codeword_in[51] ? -7'sd6 : 7'sd6;
                            llr_reg_52 <= codeword_in[52] ? -7'sd6 : 7'sd6;
                            llr_reg_53 <= codeword_in[53] ? -7'sd6 : 7'sd6;
                            llr_reg_54 <= codeword_in[54] ? -7'sd6 : 7'sd6;
                            llr_reg_55 <= codeword_in[55] ? -7'sd6 : 7'sd6;
                            llr_reg_56 <= codeword_in[56] ? -7'sd6 : 7'sd6;
                            llr_reg_57 <= codeword_in[57] ? -7'sd6 : 7'sd6;
                            llr_reg_58 <= codeword_in[58] ? -7'sd6 : 7'sd6;
                            llr_reg_59 <= codeword_in[59] ? -7'sd6 : 7'sd6;
                            llr_reg_60 <= codeword_in[60] ? -7'sd6 : 7'sd6;
                            llr_reg_61 <= codeword_in[61] ? -7'sd6 : 7'sd6;
                            llr_reg_62 <= codeword_in[62] ? -7'sd6 : 7'sd6;
                            llr_reg_63 <= codeword_in[63] ? -7'sd6 : 7'sd6;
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
                            c2v_reg_96 <= 6'sd0;
                            c2v_reg_97 <= 6'sd0;
                            c2v_reg_98 <= 6'sd0;
                            c2v_reg_99 <= 6'sd0;
                            c2v_reg_100 <= 6'sd0;
                            c2v_reg_101 <= 6'sd0;
                            c2v_reg_102 <= 6'sd0;
                            c2v_reg_103 <= 6'sd0;
                            c2v_reg_104 <= 6'sd0;
                            c2v_reg_105 <= 6'sd0;
                            c2v_reg_106 <= 6'sd0;
                            c2v_reg_107 <= 6'sd0;
                            c2v_reg_108 <= 6'sd0;
                            c2v_reg_109 <= 6'sd0;
                            c2v_reg_110 <= 6'sd0;
                            c2v_reg_111 <= 6'sd0;
                            c2v_reg_112 <= 6'sd0;
                            c2v_reg_113 <= 6'sd0;
                            c2v_reg_114 <= 6'sd0;
                            c2v_reg_115 <= 6'sd0;
                            c2v_reg_116 <= 6'sd0;
                            c2v_reg_117 <= 6'sd0;
                            c2v_reg_118 <= 6'sd0;
                            c2v_reg_119 <= 6'sd0;
                            c2v_reg_120 <= 6'sd0;
                            c2v_reg_121 <= 6'sd0;
                            c2v_reg_122 <= 6'sd0;
                            c2v_reg_123 <= 6'sd0;
                            c2v_reg_124 <= 6'sd0;
                            c2v_reg_125 <= 6'sd0;
                            c2v_reg_126 <= 6'sd0;
                            c2v_reg_127 <= 6'sd0;
                            c2v_reg_128 <= 6'sd0;
                            c2v_reg_129 <= 6'sd0;
                            c2v_reg_130 <= 6'sd0;
                            c2v_reg_131 <= 6'sd0;
                            c2v_reg_132 <= 6'sd0;
                            c2v_reg_133 <= 6'sd0;
                            c2v_reg_134 <= 6'sd0;
                            c2v_reg_135 <= 6'sd0;
                            c2v_reg_136 <= 6'sd0;
                            c2v_reg_137 <= 6'sd0;
                            c2v_reg_138 <= 6'sd0;
                            c2v_reg_139 <= 6'sd0;
                            c2v_reg_140 <= 6'sd0;
                            c2v_reg_141 <= 6'sd0;
                            c2v_reg_142 <= 6'sd0;
                            c2v_reg_143 <= 6'sd0;
                            c2v_reg_144 <= 6'sd0;
                            c2v_reg_145 <= 6'sd0;
                            c2v_reg_146 <= 6'sd0;
                            c2v_reg_147 <= 6'sd0;
                            c2v_reg_148 <= 6'sd0;
                            c2v_reg_149 <= 6'sd0;
                            c2v_reg_150 <= 6'sd0;
                            c2v_reg_151 <= 6'sd0;
                            c2v_reg_152 <= 6'sd0;
                            c2v_reg_153 <= 6'sd0;
                            c2v_reg_154 <= 6'sd0;
                            c2v_reg_155 <= 6'sd0;
                            c2v_reg_156 <= 6'sd0;
                            c2v_reg_157 <= 6'sd0;
                            c2v_reg_158 <= 6'sd0;
                            c2v_reg_159 <= 6'sd0;
                            c2v_reg_160 <= 6'sd0;
                            c2v_reg_161 <= 6'sd0;
                            c2v_reg_162 <= 6'sd0;
                            c2v_reg_163 <= 6'sd0;
                            c2v_reg_164 <= 6'sd0;
                            c2v_reg_165 <= 6'sd0;
                            c2v_reg_166 <= 6'sd0;
                            c2v_reg_167 <= 6'sd0;
                            c2v_reg_168 <= 6'sd0;
                            c2v_reg_169 <= 6'sd0;
                            c2v_reg_170 <= 6'sd0;
                            c2v_reg_171 <= 6'sd0;
                            c2v_reg_172 <= 6'sd0;
                            c2v_reg_173 <= 6'sd0;
                            c2v_reg_174 <= 6'sd0;
                            c2v_reg_175 <= 6'sd0;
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
                    llr_reg_32 <= next_llr_32;
                    llr_reg_33 <= next_llr_33;
                    llr_reg_34 <= next_llr_34;
                    llr_reg_35 <= next_llr_35;
                    llr_reg_36 <= next_llr_36;
                    llr_reg_37 <= next_llr_37;
                    llr_reg_38 <= next_llr_38;
                    llr_reg_39 <= next_llr_39;
                    llr_reg_40 <= next_llr_40;
                    llr_reg_41 <= next_llr_41;
                    llr_reg_42 <= next_llr_42;
                    llr_reg_43 <= next_llr_43;
                    llr_reg_44 <= next_llr_44;
                    llr_reg_45 <= next_llr_45;
                    llr_reg_46 <= next_llr_46;
                    llr_reg_47 <= next_llr_47;
                    llr_reg_48 <= next_llr_48;
                    llr_reg_49 <= next_llr_49;
                    llr_reg_50 <= next_llr_50;
                    llr_reg_51 <= next_llr_51;
                    llr_reg_52 <= next_llr_52;
                    llr_reg_53 <= next_llr_53;
                    llr_reg_54 <= next_llr_54;
                    llr_reg_55 <= next_llr_55;
                    llr_reg_56 <= next_llr_56;
                    llr_reg_57 <= next_llr_57;
                    llr_reg_58 <= next_llr_58;
                    llr_reg_59 <= next_llr_59;
                    llr_reg_60 <= next_llr_60;
                    llr_reg_61 <= next_llr_61;
                    llr_reg_62 <= next_llr_62;
                    llr_reg_63 <= next_llr_63;
                    if (layer_idx == 2'd0) c2v_reg_0 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_1 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_2 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_3 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_4 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_5 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_6 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_7 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_8 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_9 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_10 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_11 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_12 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_13 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_14 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_15 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_16 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_17 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_18 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_19 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_20 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_21 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_22 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_23 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_24 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_25 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_26 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_27 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_28 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_29 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_30 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_31 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_32 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_33 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_34 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_35 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_36 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_37 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_38 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_39 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_40 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_41 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_42 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_43 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_44 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_45 <= slot_0_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_46 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_47 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_48 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_49 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_50 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_51 <= slot_1_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_52 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_53 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_54 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_55 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_56 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_57 <= slot_2_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_58 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_59 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_60 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_61 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_62 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_63 <= slot_3_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_64 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_65 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_66 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_67 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_68 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_69 <= slot_4_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_70 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_71 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_72 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_73 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_74 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_75 <= slot_5_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_76 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_77 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_78 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_79 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_80 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_81 <= slot_6_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_82 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_83 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_84 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_85 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_86 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_87 <= slot_7_out_c2v_5;
                    if (layer_idx == 2'd2) c2v_reg_88 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_89 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_90 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_91 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_92 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_93 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_94 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_95 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_96 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_97 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_98 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_99 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_100 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_101 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_102 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_103 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_104 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_105 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_106 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_107 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_108 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_109 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_110 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_111 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_112 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_113 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_114 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_115 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_116 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_117 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_118 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_119 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_120 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_121 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_122 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_123 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_124 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_125 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_126 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_127 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_128 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_129 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_130 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_131 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_132 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_133 <= slot_0_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_134 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_135 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_136 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_137 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_138 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_139 <= slot_1_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_140 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_141 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_142 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_143 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_144 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_145 <= slot_2_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_146 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_147 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_148 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_149 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_150 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_151 <= slot_3_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_152 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_153 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_154 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_155 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_156 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_157 <= slot_4_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_158 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_159 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_160 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_161 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_162 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_163 <= slot_5_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_164 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_165 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_166 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_167 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_168 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_169 <= slot_6_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_170 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_171 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_172 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_173 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_174 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_175 <= slot_7_out_c2v_5;
                    if (!next_has_error) begin
                        codeword_out <= 64'b0;
                        if ((diff_weight >= 7'd1) && (diff_weight <= T_ACCEPT)) begin
                            data_out        <= next_hard[31:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b1;
                        end else begin
                            data_out        <= rx_reg[31:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b0;
                        end
                        valid_out <= 1'b1;
                        state     <= S_IDLE;
                    end else if ((layer_idx == MAX_LAYER) && (sweep_idx == MAX_SWEEP)) begin
                        codeword_out    <= 64'b0;
                        data_out        <= rx_reg[31:0];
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
