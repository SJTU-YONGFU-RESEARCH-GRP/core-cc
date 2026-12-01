// Repaired Rate-1/2 Structured/QC-LDPC codec for DATA_WIDTH=64 (N=128, K=64)
// Algorithm: Layered Normalized Min-Sum (3/4), max_sweeps=10, l_ch=6, t_accept=8
// Regenerate: /usr/bin/python3 src/generate_ldpc_repaired_verilog.py

module ldpc_ecc_w64 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [63:0]    data_in,
    input  wire [127:0]    codeword_in,
    output reg  [127:0]    codeword_out,
    output reg  [63:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [0:0] S_IDLE = 1'b0, S_LAYER = 1'b1;
    localparam [1:0] MAX_LAYER = 2'd3;
    localparam [3:0] MAX_SWEEP = 4'd9;
    localparam [7:0] T_ACCEPT  = 8'd8;

    // Systematic Encoder: G = [I_K | P^T]
    wire [63:0] parity_out;
    assign parity_out[0] = data_in[2] ^ data_in[3] ^ data_in[11] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[33] ^ data_in[46] ^ data_in[47] ^ data_in[52] ^ data_in[55] ^ data_in[57] ^ data_in[61];
    assign parity_out[1] = data_in[3] ^ data_in[4] ^ data_in[12] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[32] ^ data_in[34] ^ data_in[47] ^ data_in[53] ^ data_in[56] ^ data_in[58] ^ data_in[62];
    assign parity_out[2] = data_in[4] ^ data_in[5] ^ data_in[13] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[32] ^ data_in[33] ^ data_in[35] ^ data_in[54] ^ data_in[57] ^ data_in[59] ^ data_in[63];
    assign parity_out[3] = data_in[5] ^ data_in[6] ^ data_in[14] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[33] ^ data_in[34] ^ data_in[36] ^ data_in[48] ^ data_in[55] ^ data_in[58] ^ data_in[60];
    assign parity_out[4] = data_in[6] ^ data_in[7] ^ data_in[15] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[34] ^ data_in[35] ^ data_in[37] ^ data_in[49] ^ data_in[56] ^ data_in[59] ^ data_in[61];
    assign parity_out[5] = data_in[0] ^ data_in[7] ^ data_in[8] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[50] ^ data_in[57] ^ data_in[60] ^ data_in[62];
    assign parity_out[6] = data_in[1] ^ data_in[8] ^ data_in[9] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[36] ^ data_in[37] ^ data_in[39] ^ data_in[51] ^ data_in[58] ^ data_in[61] ^ data_in[63];
    assign parity_out[7] = data_in[2] ^ data_in[9] ^ data_in[10] ^ data_in[27] ^ data_in[29] ^ data_in[31] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[48] ^ data_in[52] ^ data_in[59] ^ data_in[62];
    assign parity_out[8] = data_in[3] ^ data_in[10] ^ data_in[11] ^ data_in[16] ^ data_in[28] ^ data_in[30] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[49] ^ data_in[53] ^ data_in[60] ^ data_in[63];
    assign parity_out[9] = data_in[4] ^ data_in[11] ^ data_in[12] ^ data_in[17] ^ data_in[29] ^ data_in[31] ^ data_in[39] ^ data_in[40] ^ data_in[42] ^ data_in[48] ^ data_in[50] ^ data_in[54] ^ data_in[61];
    assign parity_out[10] = data_in[5] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[30] ^ data_in[40] ^ data_in[41] ^ data_in[43] ^ data_in[49] ^ data_in[51] ^ data_in[55] ^ data_in[62];
    assign parity_out[11] = data_in[6] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[31] ^ data_in[41] ^ data_in[42] ^ data_in[44] ^ data_in[50] ^ data_in[52] ^ data_in[56] ^ data_in[63];
    assign parity_out[12] = data_in[7] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[42] ^ data_in[43] ^ data_in[45] ^ data_in[48] ^ data_in[51] ^ data_in[53] ^ data_in[57];
    assign parity_out[13] = data_in[0] ^ data_in[8] ^ data_in[15] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[43] ^ data_in[44] ^ data_in[46] ^ data_in[49] ^ data_in[52] ^ data_in[54] ^ data_in[58];
    assign parity_out[14] = data_in[0] ^ data_in[1] ^ data_in[9] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[44] ^ data_in[45] ^ data_in[47] ^ data_in[50] ^ data_in[53] ^ data_in[55] ^ data_in[59];
    assign parity_out[15] = data_in[1] ^ data_in[2] ^ data_in[10] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[32] ^ data_in[45] ^ data_in[46] ^ data_in[51] ^ data_in[54] ^ data_in[56] ^ data_in[60];
    assign parity_out[16] = data_in[2] ^ data_in[3] ^ data_in[8] ^ data_in[11] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[33] ^ data_in[38] ^ data_in[46] ^ data_in[47] ^ data_in[52] ^ data_in[55] ^ data_in[61];
    assign parity_out[17] = data_in[3] ^ data_in[4] ^ data_in[9] ^ data_in[12] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[32] ^ data_in[34] ^ data_in[39] ^ data_in[47] ^ data_in[53] ^ data_in[56] ^ data_in[62];
    assign parity_out[18] = data_in[4] ^ data_in[5] ^ data_in[10] ^ data_in[13] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[32] ^ data_in[33] ^ data_in[35] ^ data_in[40] ^ data_in[54] ^ data_in[57] ^ data_in[63];
    assign parity_out[19] = data_in[5] ^ data_in[6] ^ data_in[11] ^ data_in[14] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[33] ^ data_in[34] ^ data_in[36] ^ data_in[41] ^ data_in[48] ^ data_in[55] ^ data_in[58];
    assign parity_out[20] = data_in[6] ^ data_in[7] ^ data_in[12] ^ data_in[15] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[34] ^ data_in[35] ^ data_in[37] ^ data_in[42] ^ data_in[49] ^ data_in[56] ^ data_in[59];
    assign parity_out[21] = data_in[0] ^ data_in[7] ^ data_in[8] ^ data_in[13] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[43] ^ data_in[50] ^ data_in[57] ^ data_in[60];
    assign parity_out[22] = data_in[1] ^ data_in[8] ^ data_in[9] ^ data_in[14] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[36] ^ data_in[37] ^ data_in[39] ^ data_in[44] ^ data_in[51] ^ data_in[58] ^ data_in[61];
    assign parity_out[23] = data_in[2] ^ data_in[9] ^ data_in[10] ^ data_in[15] ^ data_in[27] ^ data_in[29] ^ data_in[31] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[45] ^ data_in[52] ^ data_in[59] ^ data_in[62];
    assign parity_out[24] = data_in[0] ^ data_in[3] ^ data_in[10] ^ data_in[11] ^ data_in[16] ^ data_in[28] ^ data_in[30] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[46] ^ data_in[53] ^ data_in[60] ^ data_in[63];
    assign parity_out[25] = data_in[1] ^ data_in[4] ^ data_in[11] ^ data_in[12] ^ data_in[17] ^ data_in[29] ^ data_in[31] ^ data_in[39] ^ data_in[40] ^ data_in[42] ^ data_in[47] ^ data_in[48] ^ data_in[54] ^ data_in[61];
    assign parity_out[26] = data_in[2] ^ data_in[5] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[30] ^ data_in[32] ^ data_in[40] ^ data_in[41] ^ data_in[43] ^ data_in[49] ^ data_in[55] ^ data_in[62];
    assign parity_out[27] = data_in[3] ^ data_in[6] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[31] ^ data_in[33] ^ data_in[41] ^ data_in[42] ^ data_in[44] ^ data_in[50] ^ data_in[56] ^ data_in[63];
    assign parity_out[28] = data_in[4] ^ data_in[7] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[34] ^ data_in[42] ^ data_in[43] ^ data_in[45] ^ data_in[48] ^ data_in[51] ^ data_in[57];
    assign parity_out[29] = data_in[0] ^ data_in[5] ^ data_in[8] ^ data_in[15] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[35] ^ data_in[43] ^ data_in[44] ^ data_in[46] ^ data_in[49] ^ data_in[52] ^ data_in[58];
    assign parity_out[30] = data_in[0] ^ data_in[1] ^ data_in[6] ^ data_in[9] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[36] ^ data_in[44] ^ data_in[45] ^ data_in[47] ^ data_in[50] ^ data_in[53] ^ data_in[59];
    assign parity_out[31] = data_in[1] ^ data_in[2] ^ data_in[7] ^ data_in[10] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[32] ^ data_in[37] ^ data_in[45] ^ data_in[46] ^ data_in[51] ^ data_in[54] ^ data_in[60];
    assign parity_out[32] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[8] ^ data_in[11] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[33] ^ data_in[35] ^ data_in[38] ^ data_in[46] ^ data_in[47] ^ data_in[50] ^ data_in[52] ^ data_in[55] ^ data_in[61];
    assign parity_out[33] = data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[9] ^ data_in[12] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[32] ^ data_in[34] ^ data_in[36] ^ data_in[39] ^ data_in[47] ^ data_in[51] ^ data_in[53] ^ data_in[56] ^ data_in[62];
    assign parity_out[34] = data_in[2] ^ data_in[4] ^ data_in[5] ^ data_in[10] ^ data_in[13] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[32] ^ data_in[33] ^ data_in[35] ^ data_in[37] ^ data_in[40] ^ data_in[52] ^ data_in[54] ^ data_in[57] ^ data_in[63];
    assign parity_out[35] = data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[11] ^ data_in[14] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[33] ^ data_in[34] ^ data_in[36] ^ data_in[38] ^ data_in[41] ^ data_in[48] ^ data_in[53] ^ data_in[55] ^ data_in[58];
    assign parity_out[36] = data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[12] ^ data_in[15] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[34] ^ data_in[35] ^ data_in[37] ^ data_in[39] ^ data_in[42] ^ data_in[49] ^ data_in[54] ^ data_in[56] ^ data_in[59];
    assign parity_out[37] = data_in[0] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[13] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[40] ^ data_in[43] ^ data_in[50] ^ data_in[55] ^ data_in[57] ^ data_in[60];
    assign parity_out[38] = data_in[1] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[14] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[31] ^ data_in[36] ^ data_in[37] ^ data_in[39] ^ data_in[41] ^ data_in[44] ^ data_in[51] ^ data_in[56] ^ data_in[58] ^ data_in[61];
    assign parity_out[39] = data_in[2] ^ data_in[7] ^ data_in[9] ^ data_in[10] ^ data_in[15] ^ data_in[16] ^ data_in[27] ^ data_in[29] ^ data_in[31] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[42] ^ data_in[45] ^ data_in[52] ^ data_in[57] ^ data_in[59] ^ data_in[62];
    assign parity_out[40] = data_in[0] ^ data_in[3] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[16] ^ data_in[17] ^ data_in[28] ^ data_in[30] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[43] ^ data_in[46] ^ data_in[53] ^ data_in[58] ^ data_in[60] ^ data_in[63];
    assign parity_out[41] = data_in[1] ^ data_in[4] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[17] ^ data_in[18] ^ data_in[29] ^ data_in[31] ^ data_in[39] ^ data_in[40] ^ data_in[42] ^ data_in[44] ^ data_in[47] ^ data_in[48] ^ data_in[54] ^ data_in[59] ^ data_in[61];
    assign parity_out[42] = data_in[2] ^ data_in[5] ^ data_in[10] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[30] ^ data_in[32] ^ data_in[40] ^ data_in[41] ^ data_in[43] ^ data_in[45] ^ data_in[49] ^ data_in[55] ^ data_in[60] ^ data_in[62];
    assign parity_out[43] = data_in[3] ^ data_in[6] ^ data_in[11] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[20] ^ data_in[31] ^ data_in[33] ^ data_in[41] ^ data_in[42] ^ data_in[44] ^ data_in[46] ^ data_in[50] ^ data_in[56] ^ data_in[61] ^ data_in[63];
    assign parity_out[44] = data_in[4] ^ data_in[7] ^ data_in[12] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[21] ^ data_in[34] ^ data_in[42] ^ data_in[43] ^ data_in[45] ^ data_in[47] ^ data_in[48] ^ data_in[51] ^ data_in[57] ^ data_in[62];
    assign parity_out[45] = data_in[0] ^ data_in[5] ^ data_in[8] ^ data_in[13] ^ data_in[15] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[32] ^ data_in[35] ^ data_in[43] ^ data_in[44] ^ data_in[46] ^ data_in[49] ^ data_in[52] ^ data_in[58] ^ data_in[63];
    assign parity_out[46] = data_in[0] ^ data_in[1] ^ data_in[6] ^ data_in[9] ^ data_in[14] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[33] ^ data_in[36] ^ data_in[44] ^ data_in[45] ^ data_in[47] ^ data_in[48] ^ data_in[50] ^ data_in[53] ^ data_in[59];
    assign parity_out[47] = data_in[1] ^ data_in[2] ^ data_in[7] ^ data_in[10] ^ data_in[15] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[24] ^ data_in[32] ^ data_in[34] ^ data_in[37] ^ data_in[45] ^ data_in[46] ^ data_in[49] ^ data_in[51] ^ data_in[54] ^ data_in[60];
    assign parity_out[48] = data_in[2] ^ data_in[3] ^ data_in[7] ^ data_in[11] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[27] ^ data_in[33] ^ data_in[36] ^ data_in[46] ^ data_in[47] ^ data_in[52] ^ data_in[55] ^ data_in[57] ^ data_in[61] ^ data_in[62];
    assign parity_out[49] = data_in[3] ^ data_in[4] ^ data_in[8] ^ data_in[12] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[28] ^ data_in[32] ^ data_in[34] ^ data_in[37] ^ data_in[47] ^ data_in[53] ^ data_in[56] ^ data_in[58] ^ data_in[62] ^ data_in[63];
    assign parity_out[50] = data_in[4] ^ data_in[5] ^ data_in[9] ^ data_in[13] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[29] ^ data_in[32] ^ data_in[33] ^ data_in[35] ^ data_in[38] ^ data_in[48] ^ data_in[54] ^ data_in[57] ^ data_in[59] ^ data_in[63];
    assign parity_out[51] = data_in[5] ^ data_in[6] ^ data_in[10] ^ data_in[14] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[30] ^ data_in[33] ^ data_in[34] ^ data_in[36] ^ data_in[39] ^ data_in[48] ^ data_in[49] ^ data_in[55] ^ data_in[58] ^ data_in[60];
    assign parity_out[52] = data_in[6] ^ data_in[7] ^ data_in[11] ^ data_in[15] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[31] ^ data_in[34] ^ data_in[35] ^ data_in[37] ^ data_in[40] ^ data_in[49] ^ data_in[50] ^ data_in[56] ^ data_in[59] ^ data_in[61];
    assign parity_out[53] = data_in[0] ^ data_in[7] ^ data_in[8] ^ data_in[12] ^ data_in[16] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[41] ^ data_in[50] ^ data_in[51] ^ data_in[57] ^ data_in[60] ^ data_in[62];
    assign parity_out[54] = data_in[1] ^ data_in[8] ^ data_in[9] ^ data_in[13] ^ data_in[17] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[36] ^ data_in[37] ^ data_in[39] ^ data_in[42] ^ data_in[51] ^ data_in[52] ^ data_in[58] ^ data_in[61] ^ data_in[63];
    assign parity_out[55] = data_in[2] ^ data_in[9] ^ data_in[10] ^ data_in[14] ^ data_in[18] ^ data_in[27] ^ data_in[29] ^ data_in[31] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[43] ^ data_in[48] ^ data_in[52] ^ data_in[53] ^ data_in[59] ^ data_in[62];
    assign parity_out[56] = data_in[3] ^ data_in[10] ^ data_in[11] ^ data_in[15] ^ data_in[16] ^ data_in[19] ^ data_in[28] ^ data_in[30] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[44] ^ data_in[49] ^ data_in[53] ^ data_in[54] ^ data_in[60] ^ data_in[63];
    assign parity_out[57] = data_in[0] ^ data_in[4] ^ data_in[11] ^ data_in[12] ^ data_in[17] ^ data_in[20] ^ data_in[29] ^ data_in[31] ^ data_in[39] ^ data_in[40] ^ data_in[42] ^ data_in[45] ^ data_in[48] ^ data_in[50] ^ data_in[54] ^ data_in[55] ^ data_in[61];
    assign parity_out[58] = data_in[1] ^ data_in[5] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[21] ^ data_in[30] ^ data_in[40] ^ data_in[41] ^ data_in[43] ^ data_in[46] ^ data_in[49] ^ data_in[51] ^ data_in[55] ^ data_in[56] ^ data_in[62];
    assign parity_out[59] = data_in[2] ^ data_in[6] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[22] ^ data_in[31] ^ data_in[41] ^ data_in[42] ^ data_in[44] ^ data_in[47] ^ data_in[50] ^ data_in[52] ^ data_in[56] ^ data_in[57] ^ data_in[63];
    assign parity_out[60] = data_in[3] ^ data_in[7] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[23] ^ data_in[32] ^ data_in[42] ^ data_in[43] ^ data_in[45] ^ data_in[48] ^ data_in[51] ^ data_in[53] ^ data_in[57] ^ data_in[58];
    assign parity_out[61] = data_in[0] ^ data_in[4] ^ data_in[8] ^ data_in[15] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[24] ^ data_in[33] ^ data_in[43] ^ data_in[44] ^ data_in[46] ^ data_in[49] ^ data_in[52] ^ data_in[54] ^ data_in[58] ^ data_in[59];
    assign parity_out[62] = data_in[0] ^ data_in[1] ^ data_in[5] ^ data_in[9] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[25] ^ data_in[34] ^ data_in[44] ^ data_in[45] ^ data_in[47] ^ data_in[50] ^ data_in[53] ^ data_in[55] ^ data_in[59] ^ data_in[60];
    assign parity_out[63] = data_in[1] ^ data_in[2] ^ data_in[6] ^ data_in[10] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[26] ^ data_in[32] ^ data_in[35] ^ data_in[45] ^ data_in[46] ^ data_in[51] ^ data_in[54] ^ data_in[56] ^ data_in[60] ^ data_in[61];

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

    function automatic [7:0] calc_popcount;
        input [127:0] v;
        integer idx;
        reg [7:0] acc;
        begin
            acc = 8'd0;
            for (idx = 0; idx < 128; idx = idx + 1) begin
                acc = acc + {{7{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction

    // Combinational zero-syndrome check on codeword_in (1-cycle clean fast path)
    wire [63:0] init_syn;
    assign init_syn[0] = codeword_in[8] ^ codeword_in[38] ^ codeword_in[57] ^ codeword_in[64] ^ codeword_in[80];
    assign init_syn[1] = codeword_in[9] ^ codeword_in[39] ^ codeword_in[58] ^ codeword_in[65] ^ codeword_in[81];
    assign init_syn[2] = codeword_in[10] ^ codeword_in[40] ^ codeword_in[59] ^ codeword_in[66] ^ codeword_in[82];
    assign init_syn[3] = codeword_in[11] ^ codeword_in[41] ^ codeword_in[60] ^ codeword_in[67] ^ codeword_in[83];
    assign init_syn[4] = codeword_in[12] ^ codeword_in[42] ^ codeword_in[61] ^ codeword_in[68] ^ codeword_in[84];
    assign init_syn[5] = codeword_in[13] ^ codeword_in[43] ^ codeword_in[62] ^ codeword_in[69] ^ codeword_in[85];
    assign init_syn[6] = codeword_in[14] ^ codeword_in[44] ^ codeword_in[63] ^ codeword_in[70] ^ codeword_in[86];
    assign init_syn[7] = codeword_in[15] ^ codeword_in[45] ^ codeword_in[48] ^ codeword_in[71] ^ codeword_in[87];
    assign init_syn[8] = codeword_in[0] ^ codeword_in[46] ^ codeword_in[49] ^ codeword_in[72] ^ codeword_in[88];
    assign init_syn[9] = codeword_in[1] ^ codeword_in[47] ^ codeword_in[50] ^ codeword_in[73] ^ codeword_in[89];
    assign init_syn[10] = codeword_in[2] ^ codeword_in[32] ^ codeword_in[51] ^ codeword_in[74] ^ codeword_in[90];
    assign init_syn[11] = codeword_in[3] ^ codeword_in[33] ^ codeword_in[52] ^ codeword_in[75] ^ codeword_in[91];
    assign init_syn[12] = codeword_in[4] ^ codeword_in[34] ^ codeword_in[53] ^ codeword_in[76] ^ codeword_in[92];
    assign init_syn[13] = codeword_in[5] ^ codeword_in[35] ^ codeword_in[54] ^ codeword_in[77] ^ codeword_in[93];
    assign init_syn[14] = codeword_in[6] ^ codeword_in[36] ^ codeword_in[55] ^ codeword_in[78] ^ codeword_in[94];
    assign init_syn[15] = codeword_in[7] ^ codeword_in[37] ^ codeword_in[56] ^ codeword_in[79] ^ codeword_in[95];
    assign init_syn[16] = codeword_in[0] ^ codeword_in[25] ^ codeword_in[35] ^ codeword_in[50] ^ codeword_in[80] ^ codeword_in[96];
    assign init_syn[17] = codeword_in[1] ^ codeword_in[26] ^ codeword_in[36] ^ codeword_in[51] ^ codeword_in[81] ^ codeword_in[97];
    assign init_syn[18] = codeword_in[2] ^ codeword_in[27] ^ codeword_in[37] ^ codeword_in[52] ^ codeword_in[82] ^ codeword_in[98];
    assign init_syn[19] = codeword_in[3] ^ codeword_in[28] ^ codeword_in[38] ^ codeword_in[53] ^ codeword_in[83] ^ codeword_in[99];
    assign init_syn[20] = codeword_in[4] ^ codeword_in[29] ^ codeword_in[39] ^ codeword_in[54] ^ codeword_in[84] ^ codeword_in[100];
    assign init_syn[21] = codeword_in[5] ^ codeword_in[30] ^ codeword_in[40] ^ codeword_in[55] ^ codeword_in[85] ^ codeword_in[101];
    assign init_syn[22] = codeword_in[6] ^ codeword_in[31] ^ codeword_in[41] ^ codeword_in[56] ^ codeword_in[86] ^ codeword_in[102];
    assign init_syn[23] = codeword_in[7] ^ codeword_in[16] ^ codeword_in[42] ^ codeword_in[57] ^ codeword_in[87] ^ codeword_in[103];
    assign init_syn[24] = codeword_in[8] ^ codeword_in[17] ^ codeword_in[43] ^ codeword_in[58] ^ codeword_in[88] ^ codeword_in[104];
    assign init_syn[25] = codeword_in[9] ^ codeword_in[18] ^ codeword_in[44] ^ codeword_in[59] ^ codeword_in[89] ^ codeword_in[105];
    assign init_syn[26] = codeword_in[10] ^ codeword_in[19] ^ codeword_in[45] ^ codeword_in[60] ^ codeword_in[90] ^ codeword_in[106];
    assign init_syn[27] = codeword_in[11] ^ codeword_in[20] ^ codeword_in[46] ^ codeword_in[61] ^ codeword_in[91] ^ codeword_in[107];
    assign init_syn[28] = codeword_in[12] ^ codeword_in[21] ^ codeword_in[47] ^ codeword_in[62] ^ codeword_in[92] ^ codeword_in[108];
    assign init_syn[29] = codeword_in[13] ^ codeword_in[22] ^ codeword_in[32] ^ codeword_in[63] ^ codeword_in[93] ^ codeword_in[109];
    assign init_syn[30] = codeword_in[14] ^ codeword_in[23] ^ codeword_in[33] ^ codeword_in[48] ^ codeword_in[94] ^ codeword_in[110];
    assign init_syn[31] = codeword_in[15] ^ codeword_in[24] ^ codeword_in[34] ^ codeword_in[49] ^ codeword_in[95] ^ codeword_in[111];
    assign init_syn[32] = codeword_in[29] ^ codeword_in[60] ^ codeword_in[69] ^ codeword_in[96] ^ codeword_in[112];
    assign init_syn[33] = codeword_in[30] ^ codeword_in[61] ^ codeword_in[70] ^ codeword_in[97] ^ codeword_in[113];
    assign init_syn[34] = codeword_in[31] ^ codeword_in[62] ^ codeword_in[71] ^ codeword_in[98] ^ codeword_in[114];
    assign init_syn[35] = codeword_in[16] ^ codeword_in[63] ^ codeword_in[72] ^ codeword_in[99] ^ codeword_in[115];
    assign init_syn[36] = codeword_in[17] ^ codeword_in[48] ^ codeword_in[73] ^ codeword_in[100] ^ codeword_in[116];
    assign init_syn[37] = codeword_in[18] ^ codeword_in[49] ^ codeword_in[74] ^ codeword_in[101] ^ codeword_in[117];
    assign init_syn[38] = codeword_in[19] ^ codeword_in[50] ^ codeword_in[75] ^ codeword_in[102] ^ codeword_in[118];
    assign init_syn[39] = codeword_in[20] ^ codeword_in[51] ^ codeword_in[76] ^ codeword_in[103] ^ codeword_in[119];
    assign init_syn[40] = codeword_in[21] ^ codeword_in[52] ^ codeword_in[77] ^ codeword_in[104] ^ codeword_in[120];
    assign init_syn[41] = codeword_in[22] ^ codeword_in[53] ^ codeword_in[78] ^ codeword_in[105] ^ codeword_in[121];
    assign init_syn[42] = codeword_in[23] ^ codeword_in[54] ^ codeword_in[79] ^ codeword_in[106] ^ codeword_in[122];
    assign init_syn[43] = codeword_in[24] ^ codeword_in[55] ^ codeword_in[64] ^ codeword_in[107] ^ codeword_in[123];
    assign init_syn[44] = codeword_in[25] ^ codeword_in[56] ^ codeword_in[65] ^ codeword_in[108] ^ codeword_in[124];
    assign init_syn[45] = codeword_in[26] ^ codeword_in[57] ^ codeword_in[66] ^ codeword_in[109] ^ codeword_in[125];
    assign init_syn[46] = codeword_in[27] ^ codeword_in[58] ^ codeword_in[67] ^ codeword_in[110] ^ codeword_in[126];
    assign init_syn[47] = codeword_in[28] ^ codeword_in[59] ^ codeword_in[68] ^ codeword_in[111] ^ codeword_in[127];
    assign init_syn[48] = codeword_in[7] ^ codeword_in[27] ^ codeword_in[36] ^ codeword_in[62] ^ codeword_in[64] ^ codeword_in[112];
    assign init_syn[49] = codeword_in[8] ^ codeword_in[28] ^ codeword_in[37] ^ codeword_in[63] ^ codeword_in[65] ^ codeword_in[113];
    assign init_syn[50] = codeword_in[9] ^ codeword_in[29] ^ codeword_in[38] ^ codeword_in[48] ^ codeword_in[66] ^ codeword_in[114];
    assign init_syn[51] = codeword_in[10] ^ codeword_in[30] ^ codeword_in[39] ^ codeword_in[49] ^ codeword_in[67] ^ codeword_in[115];
    assign init_syn[52] = codeword_in[11] ^ codeword_in[31] ^ codeword_in[40] ^ codeword_in[50] ^ codeword_in[68] ^ codeword_in[116];
    assign init_syn[53] = codeword_in[12] ^ codeword_in[16] ^ codeword_in[41] ^ codeword_in[51] ^ codeword_in[69] ^ codeword_in[117];
    assign init_syn[54] = codeword_in[13] ^ codeword_in[17] ^ codeword_in[42] ^ codeword_in[52] ^ codeword_in[70] ^ codeword_in[118];
    assign init_syn[55] = codeword_in[14] ^ codeword_in[18] ^ codeword_in[43] ^ codeword_in[53] ^ codeword_in[71] ^ codeword_in[119];
    assign init_syn[56] = codeword_in[15] ^ codeword_in[19] ^ codeword_in[44] ^ codeword_in[54] ^ codeword_in[72] ^ codeword_in[120];
    assign init_syn[57] = codeword_in[0] ^ codeword_in[20] ^ codeword_in[45] ^ codeword_in[55] ^ codeword_in[73] ^ codeword_in[121];
    assign init_syn[58] = codeword_in[1] ^ codeword_in[21] ^ codeword_in[46] ^ codeword_in[56] ^ codeword_in[74] ^ codeword_in[122];
    assign init_syn[59] = codeword_in[2] ^ codeword_in[22] ^ codeword_in[47] ^ codeword_in[57] ^ codeword_in[75] ^ codeword_in[123];
    assign init_syn[60] = codeword_in[3] ^ codeword_in[23] ^ codeword_in[32] ^ codeword_in[58] ^ codeword_in[76] ^ codeword_in[124];
    assign init_syn[61] = codeword_in[4] ^ codeword_in[24] ^ codeword_in[33] ^ codeword_in[59] ^ codeword_in[77] ^ codeword_in[125];
    assign init_syn[62] = codeword_in[5] ^ codeword_in[25] ^ codeword_in[34] ^ codeword_in[60] ^ codeword_in[78] ^ codeword_in[126];
    assign init_syn[63] = codeword_in[6] ^ codeword_in[26] ^ codeword_in[35] ^ codeword_in[61] ^ codeword_in[79] ^ codeword_in[127];
    wire init_has_error = |init_syn;

    // State and LLR / C2V storage
    reg state;
    reg [1:0] layer_idx;
    reg [3:0] sweep_idx;
    reg [127:0] rx_reg;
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
    reg signed [6:0] llr_reg_64;
    reg signed [6:0] llr_reg_65;
    reg signed [6:0] llr_reg_66;
    reg signed [6:0] llr_reg_67;
    reg signed [6:0] llr_reg_68;
    reg signed [6:0] llr_reg_69;
    reg signed [6:0] llr_reg_70;
    reg signed [6:0] llr_reg_71;
    reg signed [6:0] llr_reg_72;
    reg signed [6:0] llr_reg_73;
    reg signed [6:0] llr_reg_74;
    reg signed [6:0] llr_reg_75;
    reg signed [6:0] llr_reg_76;
    reg signed [6:0] llr_reg_77;
    reg signed [6:0] llr_reg_78;
    reg signed [6:0] llr_reg_79;
    reg signed [6:0] llr_reg_80;
    reg signed [6:0] llr_reg_81;
    reg signed [6:0] llr_reg_82;
    reg signed [6:0] llr_reg_83;
    reg signed [6:0] llr_reg_84;
    reg signed [6:0] llr_reg_85;
    reg signed [6:0] llr_reg_86;
    reg signed [6:0] llr_reg_87;
    reg signed [6:0] llr_reg_88;
    reg signed [6:0] llr_reg_89;
    reg signed [6:0] llr_reg_90;
    reg signed [6:0] llr_reg_91;
    reg signed [6:0] llr_reg_92;
    reg signed [6:0] llr_reg_93;
    reg signed [6:0] llr_reg_94;
    reg signed [6:0] llr_reg_95;
    reg signed [6:0] llr_reg_96;
    reg signed [6:0] llr_reg_97;
    reg signed [6:0] llr_reg_98;
    reg signed [6:0] llr_reg_99;
    reg signed [6:0] llr_reg_100;
    reg signed [6:0] llr_reg_101;
    reg signed [6:0] llr_reg_102;
    reg signed [6:0] llr_reg_103;
    reg signed [6:0] llr_reg_104;
    reg signed [6:0] llr_reg_105;
    reg signed [6:0] llr_reg_106;
    reg signed [6:0] llr_reg_107;
    reg signed [6:0] llr_reg_108;
    reg signed [6:0] llr_reg_109;
    reg signed [6:0] llr_reg_110;
    reg signed [6:0] llr_reg_111;
    reg signed [6:0] llr_reg_112;
    reg signed [6:0] llr_reg_113;
    reg signed [6:0] llr_reg_114;
    reg signed [6:0] llr_reg_115;
    reg signed [6:0] llr_reg_116;
    reg signed [6:0] llr_reg_117;
    reg signed [6:0] llr_reg_118;
    reg signed [6:0] llr_reg_119;
    reg signed [6:0] llr_reg_120;
    reg signed [6:0] llr_reg_121;
    reg signed [6:0] llr_reg_122;
    reg signed [6:0] llr_reg_123;
    reg signed [6:0] llr_reg_124;
    reg signed [6:0] llr_reg_125;
    reg signed [6:0] llr_reg_126;
    reg signed [6:0] llr_reg_127;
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
    reg signed [5:0] c2v_reg_176;
    reg signed [5:0] c2v_reg_177;
    reg signed [5:0] c2v_reg_178;
    reg signed [5:0] c2v_reg_179;
    reg signed [5:0] c2v_reg_180;
    reg signed [5:0] c2v_reg_181;
    reg signed [5:0] c2v_reg_182;
    reg signed [5:0] c2v_reg_183;
    reg signed [5:0] c2v_reg_184;
    reg signed [5:0] c2v_reg_185;
    reg signed [5:0] c2v_reg_186;
    reg signed [5:0] c2v_reg_187;
    reg signed [5:0] c2v_reg_188;
    reg signed [5:0] c2v_reg_189;
    reg signed [5:0] c2v_reg_190;
    reg signed [5:0] c2v_reg_191;
    reg signed [5:0] c2v_reg_192;
    reg signed [5:0] c2v_reg_193;
    reg signed [5:0] c2v_reg_194;
    reg signed [5:0] c2v_reg_195;
    reg signed [5:0] c2v_reg_196;
    reg signed [5:0] c2v_reg_197;
    reg signed [5:0] c2v_reg_198;
    reg signed [5:0] c2v_reg_199;
    reg signed [5:0] c2v_reg_200;
    reg signed [5:0] c2v_reg_201;
    reg signed [5:0] c2v_reg_202;
    reg signed [5:0] c2v_reg_203;
    reg signed [5:0] c2v_reg_204;
    reg signed [5:0] c2v_reg_205;
    reg signed [5:0] c2v_reg_206;
    reg signed [5:0] c2v_reg_207;
    reg signed [5:0] c2v_reg_208;
    reg signed [5:0] c2v_reg_209;
    reg signed [5:0] c2v_reg_210;
    reg signed [5:0] c2v_reg_211;
    reg signed [5:0] c2v_reg_212;
    reg signed [5:0] c2v_reg_213;
    reg signed [5:0] c2v_reg_214;
    reg signed [5:0] c2v_reg_215;
    reg signed [5:0] c2v_reg_216;
    reg signed [5:0] c2v_reg_217;
    reg signed [5:0] c2v_reg_218;
    reg signed [5:0] c2v_reg_219;
    reg signed [5:0] c2v_reg_220;
    reg signed [5:0] c2v_reg_221;
    reg signed [5:0] c2v_reg_222;
    reg signed [5:0] c2v_reg_223;
    reg signed [5:0] c2v_reg_224;
    reg signed [5:0] c2v_reg_225;
    reg signed [5:0] c2v_reg_226;
    reg signed [5:0] c2v_reg_227;
    reg signed [5:0] c2v_reg_228;
    reg signed [5:0] c2v_reg_229;
    reg signed [5:0] c2v_reg_230;
    reg signed [5:0] c2v_reg_231;
    reg signed [5:0] c2v_reg_232;
    reg signed [5:0] c2v_reg_233;
    reg signed [5:0] c2v_reg_234;
    reg signed [5:0] c2v_reg_235;
    reg signed [5:0] c2v_reg_236;
    reg signed [5:0] c2v_reg_237;
    reg signed [5:0] c2v_reg_238;
    reg signed [5:0] c2v_reg_239;
    reg signed [5:0] c2v_reg_240;
    reg signed [5:0] c2v_reg_241;
    reg signed [5:0] c2v_reg_242;
    reg signed [5:0] c2v_reg_243;
    reg signed [5:0] c2v_reg_244;
    reg signed [5:0] c2v_reg_245;
    reg signed [5:0] c2v_reg_246;
    reg signed [5:0] c2v_reg_247;
    reg signed [5:0] c2v_reg_248;
    reg signed [5:0] c2v_reg_249;
    reg signed [5:0] c2v_reg_250;
    reg signed [5:0] c2v_reg_251;
    reg signed [5:0] c2v_reg_252;
    reg signed [5:0] c2v_reg_253;
    reg signed [5:0] c2v_reg_254;
    reg signed [5:0] c2v_reg_255;
    reg signed [5:0] c2v_reg_256;
    reg signed [5:0] c2v_reg_257;
    reg signed [5:0] c2v_reg_258;
    reg signed [5:0] c2v_reg_259;
    reg signed [5:0] c2v_reg_260;
    reg signed [5:0] c2v_reg_261;
    reg signed [5:0] c2v_reg_262;
    reg signed [5:0] c2v_reg_263;
    reg signed [5:0] c2v_reg_264;
    reg signed [5:0] c2v_reg_265;
    reg signed [5:0] c2v_reg_266;
    reg signed [5:0] c2v_reg_267;
    reg signed [5:0] c2v_reg_268;
    reg signed [5:0] c2v_reg_269;
    reg signed [5:0] c2v_reg_270;
    reg signed [5:0] c2v_reg_271;
    reg signed [5:0] c2v_reg_272;
    reg signed [5:0] c2v_reg_273;
    reg signed [5:0] c2v_reg_274;
    reg signed [5:0] c2v_reg_275;
    reg signed [5:0] c2v_reg_276;
    reg signed [5:0] c2v_reg_277;
    reg signed [5:0] c2v_reg_278;
    reg signed [5:0] c2v_reg_279;
    reg signed [5:0] c2v_reg_280;
    reg signed [5:0] c2v_reg_281;
    reg signed [5:0] c2v_reg_282;
    reg signed [5:0] c2v_reg_283;
    reg signed [5:0] c2v_reg_284;
    reg signed [5:0] c2v_reg_285;
    reg signed [5:0] c2v_reg_286;
    reg signed [5:0] c2v_reg_287;
    reg signed [5:0] c2v_reg_288;
    reg signed [5:0] c2v_reg_289;
    reg signed [5:0] c2v_reg_290;
    reg signed [5:0] c2v_reg_291;
    reg signed [5:0] c2v_reg_292;
    reg signed [5:0] c2v_reg_293;
    reg signed [5:0] c2v_reg_294;
    reg signed [5:0] c2v_reg_295;
    reg signed [5:0] c2v_reg_296;
    reg signed [5:0] c2v_reg_297;
    reg signed [5:0] c2v_reg_298;
    reg signed [5:0] c2v_reg_299;
    reg signed [5:0] c2v_reg_300;
    reg signed [5:0] c2v_reg_301;
    reg signed [5:0] c2v_reg_302;
    reg signed [5:0] c2v_reg_303;
    reg signed [5:0] c2v_reg_304;
    reg signed [5:0] c2v_reg_305;
    reg signed [5:0] c2v_reg_306;
    reg signed [5:0] c2v_reg_307;
    reg signed [5:0] c2v_reg_308;
    reg signed [5:0] c2v_reg_309;
    reg signed [5:0] c2v_reg_310;
    reg signed [5:0] c2v_reg_311;
    reg signed [5:0] c2v_reg_312;
    reg signed [5:0] c2v_reg_313;
    reg signed [5:0] c2v_reg_314;
    reg signed [5:0] c2v_reg_315;
    reg signed [5:0] c2v_reg_316;
    reg signed [5:0] c2v_reg_317;
    reg signed [5:0] c2v_reg_318;
    reg signed [5:0] c2v_reg_319;
    reg signed [5:0] c2v_reg_320;
    reg signed [5:0] c2v_reg_321;
    reg signed [5:0] c2v_reg_322;
    reg signed [5:0] c2v_reg_323;
    reg signed [5:0] c2v_reg_324;
    reg signed [5:0] c2v_reg_325;
    reg signed [5:0] c2v_reg_326;
    reg signed [5:0] c2v_reg_327;
    reg signed [5:0] c2v_reg_328;
    reg signed [5:0] c2v_reg_329;
    reg signed [5:0] c2v_reg_330;
    reg signed [5:0] c2v_reg_331;
    reg signed [5:0] c2v_reg_332;
    reg signed [5:0] c2v_reg_333;
    reg signed [5:0] c2v_reg_334;
    reg signed [5:0] c2v_reg_335;
    reg signed [5:0] c2v_reg_336;
    reg signed [5:0] c2v_reg_337;
    reg signed [5:0] c2v_reg_338;
    reg signed [5:0] c2v_reg_339;
    reg signed [5:0] c2v_reg_340;
    reg signed [5:0] c2v_reg_341;
    reg signed [5:0] c2v_reg_342;
    reg signed [5:0] c2v_reg_343;
    reg signed [5:0] c2v_reg_344;
    reg signed [5:0] c2v_reg_345;
    reg signed [5:0] c2v_reg_346;
    reg signed [5:0] c2v_reg_347;
    reg signed [5:0] c2v_reg_348;
    reg signed [5:0] c2v_reg_349;
    reg signed [5:0] c2v_reg_350;
    reg signed [5:0] c2v_reg_351;

    // Layered Normalized Min-Sum Datapath (16 parallel CNU slot(s))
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
                v2c_arr[0] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_0[5], c2v_reg_0[5], c2v_reg_0});
                v2c_arr[1] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_1[5], c2v_reg_1[5], c2v_reg_1});
                v2c_arr[2] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_2[5], c2v_reg_2[5], c2v_reg_2});
                v2c_arr[3] = clip_v2c({llr_reg_64[6], llr_reg_64} - {c2v_reg_3[5], c2v_reg_3[5], c2v_reg_3});
                v2c_arr[4] = clip_v2c({llr_reg_80[6], llr_reg_80} - {c2v_reg_4[5], c2v_reg_4[5], c2v_reg_4});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_80[5], c2v_reg_80[5], c2v_reg_80});
                v2c_arr[1] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_81[5], c2v_reg_81[5], c2v_reg_81});
                v2c_arr[2] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_82[5], c2v_reg_82[5], c2v_reg_82});
                v2c_arr[3] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_83[5], c2v_reg_83[5], c2v_reg_83});
                v2c_arr[4] = clip_v2c({llr_reg_80[6], llr_reg_80} - {c2v_reg_84[5], c2v_reg_84[5], c2v_reg_84});
                v2c_arr[5] = clip_v2c({llr_reg_96[6], llr_reg_96} - {c2v_reg_85[5], c2v_reg_85[5], c2v_reg_85});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_176[5], c2v_reg_176[5], c2v_reg_176});
                v2c_arr[1] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_177[5], c2v_reg_177[5], c2v_reg_177});
                v2c_arr[2] = clip_v2c({llr_reg_69[6], llr_reg_69} - {c2v_reg_178[5], c2v_reg_178[5], c2v_reg_178});
                v2c_arr[3] = clip_v2c({llr_reg_96[6], llr_reg_96} - {c2v_reg_179[5], c2v_reg_179[5], c2v_reg_179});
                v2c_arr[4] = clip_v2c({llr_reg_112[6], llr_reg_112} - {c2v_reg_180[5], c2v_reg_180[5], c2v_reg_180});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_256[5], c2v_reg_256[5], c2v_reg_256});
                v2c_arr[1] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_257[5], c2v_reg_257[5], c2v_reg_257});
                v2c_arr[2] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_258[5], c2v_reg_258[5], c2v_reg_258});
                v2c_arr[3] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_259[5], c2v_reg_259[5], c2v_reg_259});
                v2c_arr[4] = clip_v2c({llr_reg_64[6], llr_reg_64} - {c2v_reg_260[5], c2v_reg_260[5], c2v_reg_260});
                v2c_arr[5] = clip_v2c({llr_reg_112[6], llr_reg_112} - {c2v_reg_261[5], c2v_reg_261[5], c2v_reg_261});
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
                v2c_arr[0] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_5[5], c2v_reg_5[5], c2v_reg_5});
                v2c_arr[1] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_6[5], c2v_reg_6[5], c2v_reg_6});
                v2c_arr[2] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_7[5], c2v_reg_7[5], c2v_reg_7});
                v2c_arr[3] = clip_v2c({llr_reg_65[6], llr_reg_65} - {c2v_reg_8[5], c2v_reg_8[5], c2v_reg_8});
                v2c_arr[4] = clip_v2c({llr_reg_81[6], llr_reg_81} - {c2v_reg_9[5], c2v_reg_9[5], c2v_reg_9});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_86[5], c2v_reg_86[5], c2v_reg_86});
                v2c_arr[1] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_87[5], c2v_reg_87[5], c2v_reg_87});
                v2c_arr[2] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_88[5], c2v_reg_88[5], c2v_reg_88});
                v2c_arr[3] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_89[5], c2v_reg_89[5], c2v_reg_89});
                v2c_arr[4] = clip_v2c({llr_reg_81[6], llr_reg_81} - {c2v_reg_90[5], c2v_reg_90[5], c2v_reg_90});
                v2c_arr[5] = clip_v2c({llr_reg_97[6], llr_reg_97} - {c2v_reg_91[5], c2v_reg_91[5], c2v_reg_91});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_181[5], c2v_reg_181[5], c2v_reg_181});
                v2c_arr[1] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_182[5], c2v_reg_182[5], c2v_reg_182});
                v2c_arr[2] = clip_v2c({llr_reg_70[6], llr_reg_70} - {c2v_reg_183[5], c2v_reg_183[5], c2v_reg_183});
                v2c_arr[3] = clip_v2c({llr_reg_97[6], llr_reg_97} - {c2v_reg_184[5], c2v_reg_184[5], c2v_reg_184});
                v2c_arr[4] = clip_v2c({llr_reg_113[6], llr_reg_113} - {c2v_reg_185[5], c2v_reg_185[5], c2v_reg_185});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_262[5], c2v_reg_262[5], c2v_reg_262});
                v2c_arr[1] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_263[5], c2v_reg_263[5], c2v_reg_263});
                v2c_arr[2] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_264[5], c2v_reg_264[5], c2v_reg_264});
                v2c_arr[3] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_265[5], c2v_reg_265[5], c2v_reg_265});
                v2c_arr[4] = clip_v2c({llr_reg_65[6], llr_reg_65} - {c2v_reg_266[5], c2v_reg_266[5], c2v_reg_266});
                v2c_arr[5] = clip_v2c({llr_reg_113[6], llr_reg_113} - {c2v_reg_267[5], c2v_reg_267[5], c2v_reg_267});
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
                v2c_arr[0] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_10[5], c2v_reg_10[5], c2v_reg_10});
                v2c_arr[1] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_11[5], c2v_reg_11[5], c2v_reg_11});
                v2c_arr[2] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_12[5], c2v_reg_12[5], c2v_reg_12});
                v2c_arr[3] = clip_v2c({llr_reg_66[6], llr_reg_66} - {c2v_reg_13[5], c2v_reg_13[5], c2v_reg_13});
                v2c_arr[4] = clip_v2c({llr_reg_82[6], llr_reg_82} - {c2v_reg_14[5], c2v_reg_14[5], c2v_reg_14});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_92[5], c2v_reg_92[5], c2v_reg_92});
                v2c_arr[1] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_93[5], c2v_reg_93[5], c2v_reg_93});
                v2c_arr[2] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_94[5], c2v_reg_94[5], c2v_reg_94});
                v2c_arr[3] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_95[5], c2v_reg_95[5], c2v_reg_95});
                v2c_arr[4] = clip_v2c({llr_reg_82[6], llr_reg_82} - {c2v_reg_96[5], c2v_reg_96[5], c2v_reg_96});
                v2c_arr[5] = clip_v2c({llr_reg_98[6], llr_reg_98} - {c2v_reg_97[5], c2v_reg_97[5], c2v_reg_97});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_186[5], c2v_reg_186[5], c2v_reg_186});
                v2c_arr[1] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_187[5], c2v_reg_187[5], c2v_reg_187});
                v2c_arr[2] = clip_v2c({llr_reg_71[6], llr_reg_71} - {c2v_reg_188[5], c2v_reg_188[5], c2v_reg_188});
                v2c_arr[3] = clip_v2c({llr_reg_98[6], llr_reg_98} - {c2v_reg_189[5], c2v_reg_189[5], c2v_reg_189});
                v2c_arr[4] = clip_v2c({llr_reg_114[6], llr_reg_114} - {c2v_reg_190[5], c2v_reg_190[5], c2v_reg_190});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_268[5], c2v_reg_268[5], c2v_reg_268});
                v2c_arr[1] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_269[5], c2v_reg_269[5], c2v_reg_269});
                v2c_arr[2] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_270[5], c2v_reg_270[5], c2v_reg_270});
                v2c_arr[3] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_271[5], c2v_reg_271[5], c2v_reg_271});
                v2c_arr[4] = clip_v2c({llr_reg_66[6], llr_reg_66} - {c2v_reg_272[5], c2v_reg_272[5], c2v_reg_272});
                v2c_arr[5] = clip_v2c({llr_reg_114[6], llr_reg_114} - {c2v_reg_273[5], c2v_reg_273[5], c2v_reg_273});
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
                v2c_arr[0] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_15[5], c2v_reg_15[5], c2v_reg_15});
                v2c_arr[1] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_16[5], c2v_reg_16[5], c2v_reg_16});
                v2c_arr[2] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_17[5], c2v_reg_17[5], c2v_reg_17});
                v2c_arr[3] = clip_v2c({llr_reg_67[6], llr_reg_67} - {c2v_reg_18[5], c2v_reg_18[5], c2v_reg_18});
                v2c_arr[4] = clip_v2c({llr_reg_83[6], llr_reg_83} - {c2v_reg_19[5], c2v_reg_19[5], c2v_reg_19});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_98[5], c2v_reg_98[5], c2v_reg_98});
                v2c_arr[1] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_99[5], c2v_reg_99[5], c2v_reg_99});
                v2c_arr[2] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_100[5], c2v_reg_100[5], c2v_reg_100});
                v2c_arr[3] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_101[5], c2v_reg_101[5], c2v_reg_101});
                v2c_arr[4] = clip_v2c({llr_reg_83[6], llr_reg_83} - {c2v_reg_102[5], c2v_reg_102[5], c2v_reg_102});
                v2c_arr[5] = clip_v2c({llr_reg_99[6], llr_reg_99} - {c2v_reg_103[5], c2v_reg_103[5], c2v_reg_103});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_191[5], c2v_reg_191[5], c2v_reg_191});
                v2c_arr[1] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_192[5], c2v_reg_192[5], c2v_reg_192});
                v2c_arr[2] = clip_v2c({llr_reg_72[6], llr_reg_72} - {c2v_reg_193[5], c2v_reg_193[5], c2v_reg_193});
                v2c_arr[3] = clip_v2c({llr_reg_99[6], llr_reg_99} - {c2v_reg_194[5], c2v_reg_194[5], c2v_reg_194});
                v2c_arr[4] = clip_v2c({llr_reg_115[6], llr_reg_115} - {c2v_reg_195[5], c2v_reg_195[5], c2v_reg_195});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_274[5], c2v_reg_274[5], c2v_reg_274});
                v2c_arr[1] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_275[5], c2v_reg_275[5], c2v_reg_275});
                v2c_arr[2] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_276[5], c2v_reg_276[5], c2v_reg_276});
                v2c_arr[3] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_277[5], c2v_reg_277[5], c2v_reg_277});
                v2c_arr[4] = clip_v2c({llr_reg_67[6], llr_reg_67} - {c2v_reg_278[5], c2v_reg_278[5], c2v_reg_278});
                v2c_arr[5] = clip_v2c({llr_reg_115[6], llr_reg_115} - {c2v_reg_279[5], c2v_reg_279[5], c2v_reg_279});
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
                v2c_arr[0] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_20[5], c2v_reg_20[5], c2v_reg_20});
                v2c_arr[1] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_21[5], c2v_reg_21[5], c2v_reg_21});
                v2c_arr[2] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_22[5], c2v_reg_22[5], c2v_reg_22});
                v2c_arr[3] = clip_v2c({llr_reg_68[6], llr_reg_68} - {c2v_reg_23[5], c2v_reg_23[5], c2v_reg_23});
                v2c_arr[4] = clip_v2c({llr_reg_84[6], llr_reg_84} - {c2v_reg_24[5], c2v_reg_24[5], c2v_reg_24});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_104[5], c2v_reg_104[5], c2v_reg_104});
                v2c_arr[1] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_105[5], c2v_reg_105[5], c2v_reg_105});
                v2c_arr[2] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_106[5], c2v_reg_106[5], c2v_reg_106});
                v2c_arr[3] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_107[5], c2v_reg_107[5], c2v_reg_107});
                v2c_arr[4] = clip_v2c({llr_reg_84[6], llr_reg_84} - {c2v_reg_108[5], c2v_reg_108[5], c2v_reg_108});
                v2c_arr[5] = clip_v2c({llr_reg_100[6], llr_reg_100} - {c2v_reg_109[5], c2v_reg_109[5], c2v_reg_109});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_196[5], c2v_reg_196[5], c2v_reg_196});
                v2c_arr[1] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_197[5], c2v_reg_197[5], c2v_reg_197});
                v2c_arr[2] = clip_v2c({llr_reg_73[6], llr_reg_73} - {c2v_reg_198[5], c2v_reg_198[5], c2v_reg_198});
                v2c_arr[3] = clip_v2c({llr_reg_100[6], llr_reg_100} - {c2v_reg_199[5], c2v_reg_199[5], c2v_reg_199});
                v2c_arr[4] = clip_v2c({llr_reg_116[6], llr_reg_116} - {c2v_reg_200[5], c2v_reg_200[5], c2v_reg_200});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_280[5], c2v_reg_280[5], c2v_reg_280});
                v2c_arr[1] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_281[5], c2v_reg_281[5], c2v_reg_281});
                v2c_arr[2] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_282[5], c2v_reg_282[5], c2v_reg_282});
                v2c_arr[3] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_283[5], c2v_reg_283[5], c2v_reg_283});
                v2c_arr[4] = clip_v2c({llr_reg_68[6], llr_reg_68} - {c2v_reg_284[5], c2v_reg_284[5], c2v_reg_284});
                v2c_arr[5] = clip_v2c({llr_reg_116[6], llr_reg_116} - {c2v_reg_285[5], c2v_reg_285[5], c2v_reg_285});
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
                v2c_arr[0] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_25[5], c2v_reg_25[5], c2v_reg_25});
                v2c_arr[1] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_26[5], c2v_reg_26[5], c2v_reg_26});
                v2c_arr[2] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_27[5], c2v_reg_27[5], c2v_reg_27});
                v2c_arr[3] = clip_v2c({llr_reg_69[6], llr_reg_69} - {c2v_reg_28[5], c2v_reg_28[5], c2v_reg_28});
                v2c_arr[4] = clip_v2c({llr_reg_85[6], llr_reg_85} - {c2v_reg_29[5], c2v_reg_29[5], c2v_reg_29});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_110[5], c2v_reg_110[5], c2v_reg_110});
                v2c_arr[1] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_111[5], c2v_reg_111[5], c2v_reg_111});
                v2c_arr[2] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_112[5], c2v_reg_112[5], c2v_reg_112});
                v2c_arr[3] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_113[5], c2v_reg_113[5], c2v_reg_113});
                v2c_arr[4] = clip_v2c({llr_reg_85[6], llr_reg_85} - {c2v_reg_114[5], c2v_reg_114[5], c2v_reg_114});
                v2c_arr[5] = clip_v2c({llr_reg_101[6], llr_reg_101} - {c2v_reg_115[5], c2v_reg_115[5], c2v_reg_115});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_201[5], c2v_reg_201[5], c2v_reg_201});
                v2c_arr[1] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_202[5], c2v_reg_202[5], c2v_reg_202});
                v2c_arr[2] = clip_v2c({llr_reg_74[6], llr_reg_74} - {c2v_reg_203[5], c2v_reg_203[5], c2v_reg_203});
                v2c_arr[3] = clip_v2c({llr_reg_101[6], llr_reg_101} - {c2v_reg_204[5], c2v_reg_204[5], c2v_reg_204});
                v2c_arr[4] = clip_v2c({llr_reg_117[6], llr_reg_117} - {c2v_reg_205[5], c2v_reg_205[5], c2v_reg_205});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_286[5], c2v_reg_286[5], c2v_reg_286});
                v2c_arr[1] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_287[5], c2v_reg_287[5], c2v_reg_287});
                v2c_arr[2] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_288[5], c2v_reg_288[5], c2v_reg_288});
                v2c_arr[3] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_289[5], c2v_reg_289[5], c2v_reg_289});
                v2c_arr[4] = clip_v2c({llr_reg_69[6], llr_reg_69} - {c2v_reg_290[5], c2v_reg_290[5], c2v_reg_290});
                v2c_arr[5] = clip_v2c({llr_reg_117[6], llr_reg_117} - {c2v_reg_291[5], c2v_reg_291[5], c2v_reg_291});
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
                v2c_arr[0] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_30[5], c2v_reg_30[5], c2v_reg_30});
                v2c_arr[1] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_31[5], c2v_reg_31[5], c2v_reg_31});
                v2c_arr[2] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_32[5], c2v_reg_32[5], c2v_reg_32});
                v2c_arr[3] = clip_v2c({llr_reg_70[6], llr_reg_70} - {c2v_reg_33[5], c2v_reg_33[5], c2v_reg_33});
                v2c_arr[4] = clip_v2c({llr_reg_86[6], llr_reg_86} - {c2v_reg_34[5], c2v_reg_34[5], c2v_reg_34});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_116[5], c2v_reg_116[5], c2v_reg_116});
                v2c_arr[1] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_117[5], c2v_reg_117[5], c2v_reg_117});
                v2c_arr[2] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_118[5], c2v_reg_118[5], c2v_reg_118});
                v2c_arr[3] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_119[5], c2v_reg_119[5], c2v_reg_119});
                v2c_arr[4] = clip_v2c({llr_reg_86[6], llr_reg_86} - {c2v_reg_120[5], c2v_reg_120[5], c2v_reg_120});
                v2c_arr[5] = clip_v2c({llr_reg_102[6], llr_reg_102} - {c2v_reg_121[5], c2v_reg_121[5], c2v_reg_121});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_206[5], c2v_reg_206[5], c2v_reg_206});
                v2c_arr[1] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_207[5], c2v_reg_207[5], c2v_reg_207});
                v2c_arr[2] = clip_v2c({llr_reg_75[6], llr_reg_75} - {c2v_reg_208[5], c2v_reg_208[5], c2v_reg_208});
                v2c_arr[3] = clip_v2c({llr_reg_102[6], llr_reg_102} - {c2v_reg_209[5], c2v_reg_209[5], c2v_reg_209});
                v2c_arr[4] = clip_v2c({llr_reg_118[6], llr_reg_118} - {c2v_reg_210[5], c2v_reg_210[5], c2v_reg_210});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_292[5], c2v_reg_292[5], c2v_reg_292});
                v2c_arr[1] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_293[5], c2v_reg_293[5], c2v_reg_293});
                v2c_arr[2] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_294[5], c2v_reg_294[5], c2v_reg_294});
                v2c_arr[3] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_295[5], c2v_reg_295[5], c2v_reg_295});
                v2c_arr[4] = clip_v2c({llr_reg_70[6], llr_reg_70} - {c2v_reg_296[5], c2v_reg_296[5], c2v_reg_296});
                v2c_arr[5] = clip_v2c({llr_reg_118[6], llr_reg_118} - {c2v_reg_297[5], c2v_reg_297[5], c2v_reg_297});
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
                v2c_arr[0] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_35[5], c2v_reg_35[5], c2v_reg_35});
                v2c_arr[1] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_36[5], c2v_reg_36[5], c2v_reg_36});
                v2c_arr[2] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_37[5], c2v_reg_37[5], c2v_reg_37});
                v2c_arr[3] = clip_v2c({llr_reg_71[6], llr_reg_71} - {c2v_reg_38[5], c2v_reg_38[5], c2v_reg_38});
                v2c_arr[4] = clip_v2c({llr_reg_87[6], llr_reg_87} - {c2v_reg_39[5], c2v_reg_39[5], c2v_reg_39});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_122[5], c2v_reg_122[5], c2v_reg_122});
                v2c_arr[1] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_123[5], c2v_reg_123[5], c2v_reg_123});
                v2c_arr[2] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_124[5], c2v_reg_124[5], c2v_reg_124});
                v2c_arr[3] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_125[5], c2v_reg_125[5], c2v_reg_125});
                v2c_arr[4] = clip_v2c({llr_reg_87[6], llr_reg_87} - {c2v_reg_126[5], c2v_reg_126[5], c2v_reg_126});
                v2c_arr[5] = clip_v2c({llr_reg_103[6], llr_reg_103} - {c2v_reg_127[5], c2v_reg_127[5], c2v_reg_127});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_211[5], c2v_reg_211[5], c2v_reg_211});
                v2c_arr[1] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_212[5], c2v_reg_212[5], c2v_reg_212});
                v2c_arr[2] = clip_v2c({llr_reg_76[6], llr_reg_76} - {c2v_reg_213[5], c2v_reg_213[5], c2v_reg_213});
                v2c_arr[3] = clip_v2c({llr_reg_103[6], llr_reg_103} - {c2v_reg_214[5], c2v_reg_214[5], c2v_reg_214});
                v2c_arr[4] = clip_v2c({llr_reg_119[6], llr_reg_119} - {c2v_reg_215[5], c2v_reg_215[5], c2v_reg_215});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_298[5], c2v_reg_298[5], c2v_reg_298});
                v2c_arr[1] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_299[5], c2v_reg_299[5], c2v_reg_299});
                v2c_arr[2] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_300[5], c2v_reg_300[5], c2v_reg_300});
                v2c_arr[3] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_301[5], c2v_reg_301[5], c2v_reg_301});
                v2c_arr[4] = clip_v2c({llr_reg_71[6], llr_reg_71} - {c2v_reg_302[5], c2v_reg_302[5], c2v_reg_302});
                v2c_arr[5] = clip_v2c({llr_reg_119[6], llr_reg_119} - {c2v_reg_303[5], c2v_reg_303[5], c2v_reg_303});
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

    reg signed [5:0] slot_8_out_c2v_0;
    reg signed [6:0] slot_8_out_llr_0;
    reg signed [5:0] slot_8_out_c2v_1;
    reg signed [6:0] slot_8_out_llr_1;
    reg signed [5:0] slot_8_out_c2v_2;
    reg signed [6:0] slot_8_out_llr_2;
    reg signed [5:0] slot_8_out_c2v_3;
    reg signed [6:0] slot_8_out_llr_3;
    reg signed [5:0] slot_8_out_c2v_4;
    reg signed [6:0] slot_8_out_llr_4;
    reg signed [5:0] slot_8_out_c2v_5;
    reg signed [6:0] slot_8_out_llr_5;
    always @(*) begin : blk_cnu_slot_8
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
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_40[5], c2v_reg_40[5], c2v_reg_40});
                v2c_arr[1] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_41[5], c2v_reg_41[5], c2v_reg_41});
                v2c_arr[2] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_42[5], c2v_reg_42[5], c2v_reg_42});
                v2c_arr[3] = clip_v2c({llr_reg_72[6], llr_reg_72} - {c2v_reg_43[5], c2v_reg_43[5], c2v_reg_43});
                v2c_arr[4] = clip_v2c({llr_reg_88[6], llr_reg_88} - {c2v_reg_44[5], c2v_reg_44[5], c2v_reg_44});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_128[5], c2v_reg_128[5], c2v_reg_128});
                v2c_arr[1] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_129[5], c2v_reg_129[5], c2v_reg_129});
                v2c_arr[2] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_130[5], c2v_reg_130[5], c2v_reg_130});
                v2c_arr[3] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_131[5], c2v_reg_131[5], c2v_reg_131});
                v2c_arr[4] = clip_v2c({llr_reg_88[6], llr_reg_88} - {c2v_reg_132[5], c2v_reg_132[5], c2v_reg_132});
                v2c_arr[5] = clip_v2c({llr_reg_104[6], llr_reg_104} - {c2v_reg_133[5], c2v_reg_133[5], c2v_reg_133});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_216[5], c2v_reg_216[5], c2v_reg_216});
                v2c_arr[1] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_217[5], c2v_reg_217[5], c2v_reg_217});
                v2c_arr[2] = clip_v2c({llr_reg_77[6], llr_reg_77} - {c2v_reg_218[5], c2v_reg_218[5], c2v_reg_218});
                v2c_arr[3] = clip_v2c({llr_reg_104[6], llr_reg_104} - {c2v_reg_219[5], c2v_reg_219[5], c2v_reg_219});
                v2c_arr[4] = clip_v2c({llr_reg_120[6], llr_reg_120} - {c2v_reg_220[5], c2v_reg_220[5], c2v_reg_220});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_304[5], c2v_reg_304[5], c2v_reg_304});
                v2c_arr[1] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_305[5], c2v_reg_305[5], c2v_reg_305});
                v2c_arr[2] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_306[5], c2v_reg_306[5], c2v_reg_306});
                v2c_arr[3] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_307[5], c2v_reg_307[5], c2v_reg_307});
                v2c_arr[4] = clip_v2c({llr_reg_72[6], llr_reg_72} - {c2v_reg_308[5], c2v_reg_308[5], c2v_reg_308});
                v2c_arr[5] = clip_v2c({llr_reg_120[6], llr_reg_120} - {c2v_reg_309[5], c2v_reg_309[5], c2v_reg_309});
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
                    slot_8_out_c2v_0 = new_m;
                    slot_8_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_8_out_c2v_1 = new_m;
                    slot_8_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_8_out_c2v_2 = new_m;
                    slot_8_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_8_out_c2v_3 = new_m;
                    slot_8_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_8_out_c2v_4 = new_m;
                    slot_8_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_8_out_c2v_5 = new_m;
                    slot_8_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_9_out_c2v_0;
    reg signed [6:0] slot_9_out_llr_0;
    reg signed [5:0] slot_9_out_c2v_1;
    reg signed [6:0] slot_9_out_llr_1;
    reg signed [5:0] slot_9_out_c2v_2;
    reg signed [6:0] slot_9_out_llr_2;
    reg signed [5:0] slot_9_out_c2v_3;
    reg signed [6:0] slot_9_out_llr_3;
    reg signed [5:0] slot_9_out_c2v_4;
    reg signed [6:0] slot_9_out_llr_4;
    reg signed [5:0] slot_9_out_c2v_5;
    reg signed [6:0] slot_9_out_llr_5;
    always @(*) begin : blk_cnu_slot_9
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
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_45[5], c2v_reg_45[5], c2v_reg_45});
                v2c_arr[1] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_46[5], c2v_reg_46[5], c2v_reg_46});
                v2c_arr[2] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_47[5], c2v_reg_47[5], c2v_reg_47});
                v2c_arr[3] = clip_v2c({llr_reg_73[6], llr_reg_73} - {c2v_reg_48[5], c2v_reg_48[5], c2v_reg_48});
                v2c_arr[4] = clip_v2c({llr_reg_89[6], llr_reg_89} - {c2v_reg_49[5], c2v_reg_49[5], c2v_reg_49});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_134[5], c2v_reg_134[5], c2v_reg_134});
                v2c_arr[1] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_135[5], c2v_reg_135[5], c2v_reg_135});
                v2c_arr[2] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_136[5], c2v_reg_136[5], c2v_reg_136});
                v2c_arr[3] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_137[5], c2v_reg_137[5], c2v_reg_137});
                v2c_arr[4] = clip_v2c({llr_reg_89[6], llr_reg_89} - {c2v_reg_138[5], c2v_reg_138[5], c2v_reg_138});
                v2c_arr[5] = clip_v2c({llr_reg_105[6], llr_reg_105} - {c2v_reg_139[5], c2v_reg_139[5], c2v_reg_139});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_221[5], c2v_reg_221[5], c2v_reg_221});
                v2c_arr[1] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_222[5], c2v_reg_222[5], c2v_reg_222});
                v2c_arr[2] = clip_v2c({llr_reg_78[6], llr_reg_78} - {c2v_reg_223[5], c2v_reg_223[5], c2v_reg_223});
                v2c_arr[3] = clip_v2c({llr_reg_105[6], llr_reg_105} - {c2v_reg_224[5], c2v_reg_224[5], c2v_reg_224});
                v2c_arr[4] = clip_v2c({llr_reg_121[6], llr_reg_121} - {c2v_reg_225[5], c2v_reg_225[5], c2v_reg_225});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_310[5], c2v_reg_310[5], c2v_reg_310});
                v2c_arr[1] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_311[5], c2v_reg_311[5], c2v_reg_311});
                v2c_arr[2] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_312[5], c2v_reg_312[5], c2v_reg_312});
                v2c_arr[3] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_313[5], c2v_reg_313[5], c2v_reg_313});
                v2c_arr[4] = clip_v2c({llr_reg_73[6], llr_reg_73} - {c2v_reg_314[5], c2v_reg_314[5], c2v_reg_314});
                v2c_arr[5] = clip_v2c({llr_reg_121[6], llr_reg_121} - {c2v_reg_315[5], c2v_reg_315[5], c2v_reg_315});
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
                    slot_9_out_c2v_0 = new_m;
                    slot_9_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_9_out_c2v_1 = new_m;
                    slot_9_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_9_out_c2v_2 = new_m;
                    slot_9_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_9_out_c2v_3 = new_m;
                    slot_9_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_9_out_c2v_4 = new_m;
                    slot_9_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_9_out_c2v_5 = new_m;
                    slot_9_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_10_out_c2v_0;
    reg signed [6:0] slot_10_out_llr_0;
    reg signed [5:0] slot_10_out_c2v_1;
    reg signed [6:0] slot_10_out_llr_1;
    reg signed [5:0] slot_10_out_c2v_2;
    reg signed [6:0] slot_10_out_llr_2;
    reg signed [5:0] slot_10_out_c2v_3;
    reg signed [6:0] slot_10_out_llr_3;
    reg signed [5:0] slot_10_out_c2v_4;
    reg signed [6:0] slot_10_out_llr_4;
    reg signed [5:0] slot_10_out_c2v_5;
    reg signed [6:0] slot_10_out_llr_5;
    always @(*) begin : blk_cnu_slot_10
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
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_50[5], c2v_reg_50[5], c2v_reg_50});
                v2c_arr[1] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_51[5], c2v_reg_51[5], c2v_reg_51});
                v2c_arr[2] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_52[5], c2v_reg_52[5], c2v_reg_52});
                v2c_arr[3] = clip_v2c({llr_reg_74[6], llr_reg_74} - {c2v_reg_53[5], c2v_reg_53[5], c2v_reg_53});
                v2c_arr[4] = clip_v2c({llr_reg_90[6], llr_reg_90} - {c2v_reg_54[5], c2v_reg_54[5], c2v_reg_54});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_140[5], c2v_reg_140[5], c2v_reg_140});
                v2c_arr[1] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_141[5], c2v_reg_141[5], c2v_reg_141});
                v2c_arr[2] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_142[5], c2v_reg_142[5], c2v_reg_142});
                v2c_arr[3] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_143[5], c2v_reg_143[5], c2v_reg_143});
                v2c_arr[4] = clip_v2c({llr_reg_90[6], llr_reg_90} - {c2v_reg_144[5], c2v_reg_144[5], c2v_reg_144});
                v2c_arr[5] = clip_v2c({llr_reg_106[6], llr_reg_106} - {c2v_reg_145[5], c2v_reg_145[5], c2v_reg_145});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_226[5], c2v_reg_226[5], c2v_reg_226});
                v2c_arr[1] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_227[5], c2v_reg_227[5], c2v_reg_227});
                v2c_arr[2] = clip_v2c({llr_reg_79[6], llr_reg_79} - {c2v_reg_228[5], c2v_reg_228[5], c2v_reg_228});
                v2c_arr[3] = clip_v2c({llr_reg_106[6], llr_reg_106} - {c2v_reg_229[5], c2v_reg_229[5], c2v_reg_229});
                v2c_arr[4] = clip_v2c({llr_reg_122[6], llr_reg_122} - {c2v_reg_230[5], c2v_reg_230[5], c2v_reg_230});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_316[5], c2v_reg_316[5], c2v_reg_316});
                v2c_arr[1] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_317[5], c2v_reg_317[5], c2v_reg_317});
                v2c_arr[2] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_318[5], c2v_reg_318[5], c2v_reg_318});
                v2c_arr[3] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_319[5], c2v_reg_319[5], c2v_reg_319});
                v2c_arr[4] = clip_v2c({llr_reg_74[6], llr_reg_74} - {c2v_reg_320[5], c2v_reg_320[5], c2v_reg_320});
                v2c_arr[5] = clip_v2c({llr_reg_122[6], llr_reg_122} - {c2v_reg_321[5], c2v_reg_321[5], c2v_reg_321});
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
                    slot_10_out_c2v_0 = new_m;
                    slot_10_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_10_out_c2v_1 = new_m;
                    slot_10_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_10_out_c2v_2 = new_m;
                    slot_10_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_10_out_c2v_3 = new_m;
                    slot_10_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_10_out_c2v_4 = new_m;
                    slot_10_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_10_out_c2v_5 = new_m;
                    slot_10_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_11_out_c2v_0;
    reg signed [6:0] slot_11_out_llr_0;
    reg signed [5:0] slot_11_out_c2v_1;
    reg signed [6:0] slot_11_out_llr_1;
    reg signed [5:0] slot_11_out_c2v_2;
    reg signed [6:0] slot_11_out_llr_2;
    reg signed [5:0] slot_11_out_c2v_3;
    reg signed [6:0] slot_11_out_llr_3;
    reg signed [5:0] slot_11_out_c2v_4;
    reg signed [6:0] slot_11_out_llr_4;
    reg signed [5:0] slot_11_out_c2v_5;
    reg signed [6:0] slot_11_out_llr_5;
    always @(*) begin : blk_cnu_slot_11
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
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_55[5], c2v_reg_55[5], c2v_reg_55});
                v2c_arr[1] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_56[5], c2v_reg_56[5], c2v_reg_56});
                v2c_arr[2] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_57[5], c2v_reg_57[5], c2v_reg_57});
                v2c_arr[3] = clip_v2c({llr_reg_75[6], llr_reg_75} - {c2v_reg_58[5], c2v_reg_58[5], c2v_reg_58});
                v2c_arr[4] = clip_v2c({llr_reg_91[6], llr_reg_91} - {c2v_reg_59[5], c2v_reg_59[5], c2v_reg_59});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_146[5], c2v_reg_146[5], c2v_reg_146});
                v2c_arr[1] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_147[5], c2v_reg_147[5], c2v_reg_147});
                v2c_arr[2] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_148[5], c2v_reg_148[5], c2v_reg_148});
                v2c_arr[3] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_149[5], c2v_reg_149[5], c2v_reg_149});
                v2c_arr[4] = clip_v2c({llr_reg_91[6], llr_reg_91} - {c2v_reg_150[5], c2v_reg_150[5], c2v_reg_150});
                v2c_arr[5] = clip_v2c({llr_reg_107[6], llr_reg_107} - {c2v_reg_151[5], c2v_reg_151[5], c2v_reg_151});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_231[5], c2v_reg_231[5], c2v_reg_231});
                v2c_arr[1] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_232[5], c2v_reg_232[5], c2v_reg_232});
                v2c_arr[2] = clip_v2c({llr_reg_64[6], llr_reg_64} - {c2v_reg_233[5], c2v_reg_233[5], c2v_reg_233});
                v2c_arr[3] = clip_v2c({llr_reg_107[6], llr_reg_107} - {c2v_reg_234[5], c2v_reg_234[5], c2v_reg_234});
                v2c_arr[4] = clip_v2c({llr_reg_123[6], llr_reg_123} - {c2v_reg_235[5], c2v_reg_235[5], c2v_reg_235});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_322[5], c2v_reg_322[5], c2v_reg_322});
                v2c_arr[1] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_323[5], c2v_reg_323[5], c2v_reg_323});
                v2c_arr[2] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_324[5], c2v_reg_324[5], c2v_reg_324});
                v2c_arr[3] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_325[5], c2v_reg_325[5], c2v_reg_325});
                v2c_arr[4] = clip_v2c({llr_reg_75[6], llr_reg_75} - {c2v_reg_326[5], c2v_reg_326[5], c2v_reg_326});
                v2c_arr[5] = clip_v2c({llr_reg_123[6], llr_reg_123} - {c2v_reg_327[5], c2v_reg_327[5], c2v_reg_327});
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
                    slot_11_out_c2v_0 = new_m;
                    slot_11_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_11_out_c2v_1 = new_m;
                    slot_11_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_11_out_c2v_2 = new_m;
                    slot_11_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_11_out_c2v_3 = new_m;
                    slot_11_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_11_out_c2v_4 = new_m;
                    slot_11_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_11_out_c2v_5 = new_m;
                    slot_11_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_12_out_c2v_0;
    reg signed [6:0] slot_12_out_llr_0;
    reg signed [5:0] slot_12_out_c2v_1;
    reg signed [6:0] slot_12_out_llr_1;
    reg signed [5:0] slot_12_out_c2v_2;
    reg signed [6:0] slot_12_out_llr_2;
    reg signed [5:0] slot_12_out_c2v_3;
    reg signed [6:0] slot_12_out_llr_3;
    reg signed [5:0] slot_12_out_c2v_4;
    reg signed [6:0] slot_12_out_llr_4;
    reg signed [5:0] slot_12_out_c2v_5;
    reg signed [6:0] slot_12_out_llr_5;
    always @(*) begin : blk_cnu_slot_12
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
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_60[5], c2v_reg_60[5], c2v_reg_60});
                v2c_arr[1] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_61[5], c2v_reg_61[5], c2v_reg_61});
                v2c_arr[2] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_62[5], c2v_reg_62[5], c2v_reg_62});
                v2c_arr[3] = clip_v2c({llr_reg_76[6], llr_reg_76} - {c2v_reg_63[5], c2v_reg_63[5], c2v_reg_63});
                v2c_arr[4] = clip_v2c({llr_reg_92[6], llr_reg_92} - {c2v_reg_64[5], c2v_reg_64[5], c2v_reg_64});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_152[5], c2v_reg_152[5], c2v_reg_152});
                v2c_arr[1] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_153[5], c2v_reg_153[5], c2v_reg_153});
                v2c_arr[2] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_154[5], c2v_reg_154[5], c2v_reg_154});
                v2c_arr[3] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_155[5], c2v_reg_155[5], c2v_reg_155});
                v2c_arr[4] = clip_v2c({llr_reg_92[6], llr_reg_92} - {c2v_reg_156[5], c2v_reg_156[5], c2v_reg_156});
                v2c_arr[5] = clip_v2c({llr_reg_108[6], llr_reg_108} - {c2v_reg_157[5], c2v_reg_157[5], c2v_reg_157});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_236[5], c2v_reg_236[5], c2v_reg_236});
                v2c_arr[1] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_237[5], c2v_reg_237[5], c2v_reg_237});
                v2c_arr[2] = clip_v2c({llr_reg_65[6], llr_reg_65} - {c2v_reg_238[5], c2v_reg_238[5], c2v_reg_238});
                v2c_arr[3] = clip_v2c({llr_reg_108[6], llr_reg_108} - {c2v_reg_239[5], c2v_reg_239[5], c2v_reg_239});
                v2c_arr[4] = clip_v2c({llr_reg_124[6], llr_reg_124} - {c2v_reg_240[5], c2v_reg_240[5], c2v_reg_240});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_328[5], c2v_reg_328[5], c2v_reg_328});
                v2c_arr[1] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_329[5], c2v_reg_329[5], c2v_reg_329});
                v2c_arr[2] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_330[5], c2v_reg_330[5], c2v_reg_330});
                v2c_arr[3] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_331[5], c2v_reg_331[5], c2v_reg_331});
                v2c_arr[4] = clip_v2c({llr_reg_76[6], llr_reg_76} - {c2v_reg_332[5], c2v_reg_332[5], c2v_reg_332});
                v2c_arr[5] = clip_v2c({llr_reg_124[6], llr_reg_124} - {c2v_reg_333[5], c2v_reg_333[5], c2v_reg_333});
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
                    slot_12_out_c2v_0 = new_m;
                    slot_12_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_12_out_c2v_1 = new_m;
                    slot_12_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_12_out_c2v_2 = new_m;
                    slot_12_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_12_out_c2v_3 = new_m;
                    slot_12_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_12_out_c2v_4 = new_m;
                    slot_12_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_12_out_c2v_5 = new_m;
                    slot_12_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_13_out_c2v_0;
    reg signed [6:0] slot_13_out_llr_0;
    reg signed [5:0] slot_13_out_c2v_1;
    reg signed [6:0] slot_13_out_llr_1;
    reg signed [5:0] slot_13_out_c2v_2;
    reg signed [6:0] slot_13_out_llr_2;
    reg signed [5:0] slot_13_out_c2v_3;
    reg signed [6:0] slot_13_out_llr_3;
    reg signed [5:0] slot_13_out_c2v_4;
    reg signed [6:0] slot_13_out_llr_4;
    reg signed [5:0] slot_13_out_c2v_5;
    reg signed [6:0] slot_13_out_llr_5;
    always @(*) begin : blk_cnu_slot_13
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
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_65[5], c2v_reg_65[5], c2v_reg_65});
                v2c_arr[1] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_66[5], c2v_reg_66[5], c2v_reg_66});
                v2c_arr[2] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_67[5], c2v_reg_67[5], c2v_reg_67});
                v2c_arr[3] = clip_v2c({llr_reg_77[6], llr_reg_77} - {c2v_reg_68[5], c2v_reg_68[5], c2v_reg_68});
                v2c_arr[4] = clip_v2c({llr_reg_93[6], llr_reg_93} - {c2v_reg_69[5], c2v_reg_69[5], c2v_reg_69});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_158[5], c2v_reg_158[5], c2v_reg_158});
                v2c_arr[1] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_159[5], c2v_reg_159[5], c2v_reg_159});
                v2c_arr[2] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_160[5], c2v_reg_160[5], c2v_reg_160});
                v2c_arr[3] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_161[5], c2v_reg_161[5], c2v_reg_161});
                v2c_arr[4] = clip_v2c({llr_reg_93[6], llr_reg_93} - {c2v_reg_162[5], c2v_reg_162[5], c2v_reg_162});
                v2c_arr[5] = clip_v2c({llr_reg_109[6], llr_reg_109} - {c2v_reg_163[5], c2v_reg_163[5], c2v_reg_163});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_241[5], c2v_reg_241[5], c2v_reg_241});
                v2c_arr[1] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_242[5], c2v_reg_242[5], c2v_reg_242});
                v2c_arr[2] = clip_v2c({llr_reg_66[6], llr_reg_66} - {c2v_reg_243[5], c2v_reg_243[5], c2v_reg_243});
                v2c_arr[3] = clip_v2c({llr_reg_109[6], llr_reg_109} - {c2v_reg_244[5], c2v_reg_244[5], c2v_reg_244});
                v2c_arr[4] = clip_v2c({llr_reg_125[6], llr_reg_125} - {c2v_reg_245[5], c2v_reg_245[5], c2v_reg_245});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_334[5], c2v_reg_334[5], c2v_reg_334});
                v2c_arr[1] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_335[5], c2v_reg_335[5], c2v_reg_335});
                v2c_arr[2] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_336[5], c2v_reg_336[5], c2v_reg_336});
                v2c_arr[3] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_337[5], c2v_reg_337[5], c2v_reg_337});
                v2c_arr[4] = clip_v2c({llr_reg_77[6], llr_reg_77} - {c2v_reg_338[5], c2v_reg_338[5], c2v_reg_338});
                v2c_arr[5] = clip_v2c({llr_reg_125[6], llr_reg_125} - {c2v_reg_339[5], c2v_reg_339[5], c2v_reg_339});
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
                    slot_13_out_c2v_0 = new_m;
                    slot_13_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_13_out_c2v_1 = new_m;
                    slot_13_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_13_out_c2v_2 = new_m;
                    slot_13_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_13_out_c2v_3 = new_m;
                    slot_13_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_13_out_c2v_4 = new_m;
                    slot_13_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_13_out_c2v_5 = new_m;
                    slot_13_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_14_out_c2v_0;
    reg signed [6:0] slot_14_out_llr_0;
    reg signed [5:0] slot_14_out_c2v_1;
    reg signed [6:0] slot_14_out_llr_1;
    reg signed [5:0] slot_14_out_c2v_2;
    reg signed [6:0] slot_14_out_llr_2;
    reg signed [5:0] slot_14_out_c2v_3;
    reg signed [6:0] slot_14_out_llr_3;
    reg signed [5:0] slot_14_out_c2v_4;
    reg signed [6:0] slot_14_out_llr_4;
    reg signed [5:0] slot_14_out_c2v_5;
    reg signed [6:0] slot_14_out_llr_5;
    always @(*) begin : blk_cnu_slot_14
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
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_70[5], c2v_reg_70[5], c2v_reg_70});
                v2c_arr[1] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_71[5], c2v_reg_71[5], c2v_reg_71});
                v2c_arr[2] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_72[5], c2v_reg_72[5], c2v_reg_72});
                v2c_arr[3] = clip_v2c({llr_reg_78[6], llr_reg_78} - {c2v_reg_73[5], c2v_reg_73[5], c2v_reg_73});
                v2c_arr[4] = clip_v2c({llr_reg_94[6], llr_reg_94} - {c2v_reg_74[5], c2v_reg_74[5], c2v_reg_74});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_164[5], c2v_reg_164[5], c2v_reg_164});
                v2c_arr[1] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_165[5], c2v_reg_165[5], c2v_reg_165});
                v2c_arr[2] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_166[5], c2v_reg_166[5], c2v_reg_166});
                v2c_arr[3] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_167[5], c2v_reg_167[5], c2v_reg_167});
                v2c_arr[4] = clip_v2c({llr_reg_94[6], llr_reg_94} - {c2v_reg_168[5], c2v_reg_168[5], c2v_reg_168});
                v2c_arr[5] = clip_v2c({llr_reg_110[6], llr_reg_110} - {c2v_reg_169[5], c2v_reg_169[5], c2v_reg_169});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_246[5], c2v_reg_246[5], c2v_reg_246});
                v2c_arr[1] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_247[5], c2v_reg_247[5], c2v_reg_247});
                v2c_arr[2] = clip_v2c({llr_reg_67[6], llr_reg_67} - {c2v_reg_248[5], c2v_reg_248[5], c2v_reg_248});
                v2c_arr[3] = clip_v2c({llr_reg_110[6], llr_reg_110} - {c2v_reg_249[5], c2v_reg_249[5], c2v_reg_249});
                v2c_arr[4] = clip_v2c({llr_reg_126[6], llr_reg_126} - {c2v_reg_250[5], c2v_reg_250[5], c2v_reg_250});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_340[5], c2v_reg_340[5], c2v_reg_340});
                v2c_arr[1] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_341[5], c2v_reg_341[5], c2v_reg_341});
                v2c_arr[2] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_342[5], c2v_reg_342[5], c2v_reg_342});
                v2c_arr[3] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_343[5], c2v_reg_343[5], c2v_reg_343});
                v2c_arr[4] = clip_v2c({llr_reg_78[6], llr_reg_78} - {c2v_reg_344[5], c2v_reg_344[5], c2v_reg_344});
                v2c_arr[5] = clip_v2c({llr_reg_126[6], llr_reg_126} - {c2v_reg_345[5], c2v_reg_345[5], c2v_reg_345});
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
                    slot_14_out_c2v_0 = new_m;
                    slot_14_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_14_out_c2v_1 = new_m;
                    slot_14_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_14_out_c2v_2 = new_m;
                    slot_14_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_14_out_c2v_3 = new_m;
                    slot_14_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_14_out_c2v_4 = new_m;
                    slot_14_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_14_out_c2v_5 = new_m;
                    slot_14_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_15_out_c2v_0;
    reg signed [6:0] slot_15_out_llr_0;
    reg signed [5:0] slot_15_out_c2v_1;
    reg signed [6:0] slot_15_out_llr_1;
    reg signed [5:0] slot_15_out_c2v_2;
    reg signed [6:0] slot_15_out_llr_2;
    reg signed [5:0] slot_15_out_c2v_3;
    reg signed [6:0] slot_15_out_llr_3;
    reg signed [5:0] slot_15_out_c2v_4;
    reg signed [6:0] slot_15_out_llr_4;
    reg signed [5:0] slot_15_out_c2v_5;
    reg signed [6:0] slot_15_out_llr_5;
    always @(*) begin : blk_cnu_slot_15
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
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_75[5], c2v_reg_75[5], c2v_reg_75});
                v2c_arr[1] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_76[5], c2v_reg_76[5], c2v_reg_76});
                v2c_arr[2] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_77[5], c2v_reg_77[5], c2v_reg_77});
                v2c_arr[3] = clip_v2c({llr_reg_79[6], llr_reg_79} - {c2v_reg_78[5], c2v_reg_78[5], c2v_reg_78});
                v2c_arr[4] = clip_v2c({llr_reg_95[6], llr_reg_95} - {c2v_reg_79[5], c2v_reg_79[5], c2v_reg_79});
            end
            2'd1: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_170[5], c2v_reg_170[5], c2v_reg_170});
                v2c_arr[1] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_171[5], c2v_reg_171[5], c2v_reg_171});
                v2c_arr[2] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_172[5], c2v_reg_172[5], c2v_reg_172});
                v2c_arr[3] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_173[5], c2v_reg_173[5], c2v_reg_173});
                v2c_arr[4] = clip_v2c({llr_reg_95[6], llr_reg_95} - {c2v_reg_174[5], c2v_reg_174[5], c2v_reg_174});
                v2c_arr[5] = clip_v2c({llr_reg_111[6], llr_reg_111} - {c2v_reg_175[5], c2v_reg_175[5], c2v_reg_175});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_251[5], c2v_reg_251[5], c2v_reg_251});
                v2c_arr[1] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_252[5], c2v_reg_252[5], c2v_reg_252});
                v2c_arr[2] = clip_v2c({llr_reg_68[6], llr_reg_68} - {c2v_reg_253[5], c2v_reg_253[5], c2v_reg_253});
                v2c_arr[3] = clip_v2c({llr_reg_111[6], llr_reg_111} - {c2v_reg_254[5], c2v_reg_254[5], c2v_reg_254});
                v2c_arr[4] = clip_v2c({llr_reg_127[6], llr_reg_127} - {c2v_reg_255[5], c2v_reg_255[5], c2v_reg_255});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_346[5], c2v_reg_346[5], c2v_reg_346});
                v2c_arr[1] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_347[5], c2v_reg_347[5], c2v_reg_347});
                v2c_arr[2] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_348[5], c2v_reg_348[5], c2v_reg_348});
                v2c_arr[3] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_349[5], c2v_reg_349[5], c2v_reg_349});
                v2c_arr[4] = clip_v2c({llr_reg_79[6], llr_reg_79} - {c2v_reg_350[5], c2v_reg_350[5], c2v_reg_350});
                v2c_arr[5] = clip_v2c({llr_reg_127[6], llr_reg_127} - {c2v_reg_351[5], c2v_reg_351[5], c2v_reg_351});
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
                    slot_15_out_c2v_0 = new_m;
                    slot_15_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_15_out_c2v_1 = new_m;
                    slot_15_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_15_out_c2v_2 = new_m;
                    slot_15_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_15_out_c2v_3 = new_m;
                    slot_15_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_15_out_c2v_4 = new_m;
                    slot_15_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_15_out_c2v_5 = new_m;
                    slot_15_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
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
            2'd0: next_llr_0 = slot_8_out_llr_0;
            2'd1: next_llr_0 = slot_0_out_llr_0;
            2'd3: next_llr_0 = slot_9_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_1;
    always @(*) begin
        next_llr_1 = llr_reg_1;
        case (layer_idx)
            2'd0: next_llr_1 = slot_9_out_llr_0;
            2'd1: next_llr_1 = slot_1_out_llr_0;
            2'd3: next_llr_1 = slot_10_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_2;
    always @(*) begin
        next_llr_2 = llr_reg_2;
        case (layer_idx)
            2'd0: next_llr_2 = slot_10_out_llr_0;
            2'd1: next_llr_2 = slot_2_out_llr_0;
            2'd3: next_llr_2 = slot_11_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_3;
    always @(*) begin
        next_llr_3 = llr_reg_3;
        case (layer_idx)
            2'd0: next_llr_3 = slot_11_out_llr_0;
            2'd1: next_llr_3 = slot_3_out_llr_0;
            2'd3: next_llr_3 = slot_12_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_4;
    always @(*) begin
        next_llr_4 = llr_reg_4;
        case (layer_idx)
            2'd0: next_llr_4 = slot_12_out_llr_0;
            2'd1: next_llr_4 = slot_4_out_llr_0;
            2'd3: next_llr_4 = slot_13_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_5;
    always @(*) begin
        next_llr_5 = llr_reg_5;
        case (layer_idx)
            2'd0: next_llr_5 = slot_13_out_llr_0;
            2'd1: next_llr_5 = slot_5_out_llr_0;
            2'd3: next_llr_5 = slot_14_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_6;
    always @(*) begin
        next_llr_6 = llr_reg_6;
        case (layer_idx)
            2'd0: next_llr_6 = slot_14_out_llr_0;
            2'd1: next_llr_6 = slot_6_out_llr_0;
            2'd3: next_llr_6 = slot_15_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_7;
    always @(*) begin
        next_llr_7 = llr_reg_7;
        case (layer_idx)
            2'd0: next_llr_7 = slot_15_out_llr_0;
            2'd1: next_llr_7 = slot_7_out_llr_0;
            2'd3: next_llr_7 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_8;
    always @(*) begin
        next_llr_8 = llr_reg_8;
        case (layer_idx)
            2'd0: next_llr_8 = slot_0_out_llr_0;
            2'd1: next_llr_8 = slot_8_out_llr_0;
            2'd3: next_llr_8 = slot_1_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_9;
    always @(*) begin
        next_llr_9 = llr_reg_9;
        case (layer_idx)
            2'd0: next_llr_9 = slot_1_out_llr_0;
            2'd1: next_llr_9 = slot_9_out_llr_0;
            2'd3: next_llr_9 = slot_2_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_10;
    always @(*) begin
        next_llr_10 = llr_reg_10;
        case (layer_idx)
            2'd0: next_llr_10 = slot_2_out_llr_0;
            2'd1: next_llr_10 = slot_10_out_llr_0;
            2'd3: next_llr_10 = slot_3_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_11;
    always @(*) begin
        next_llr_11 = llr_reg_11;
        case (layer_idx)
            2'd0: next_llr_11 = slot_3_out_llr_0;
            2'd1: next_llr_11 = slot_11_out_llr_0;
            2'd3: next_llr_11 = slot_4_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_12;
    always @(*) begin
        next_llr_12 = llr_reg_12;
        case (layer_idx)
            2'd0: next_llr_12 = slot_4_out_llr_0;
            2'd1: next_llr_12 = slot_12_out_llr_0;
            2'd3: next_llr_12 = slot_5_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_13;
    always @(*) begin
        next_llr_13 = llr_reg_13;
        case (layer_idx)
            2'd0: next_llr_13 = slot_5_out_llr_0;
            2'd1: next_llr_13 = slot_13_out_llr_0;
            2'd3: next_llr_13 = slot_6_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_14;
    always @(*) begin
        next_llr_14 = llr_reg_14;
        case (layer_idx)
            2'd0: next_llr_14 = slot_6_out_llr_0;
            2'd1: next_llr_14 = slot_14_out_llr_0;
            2'd3: next_llr_14 = slot_7_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_15;
    always @(*) begin
        next_llr_15 = llr_reg_15;
        case (layer_idx)
            2'd0: next_llr_15 = slot_7_out_llr_0;
            2'd1: next_llr_15 = slot_15_out_llr_0;
            2'd3: next_llr_15 = slot_8_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_16;
    always @(*) begin
        next_llr_16 = llr_reg_16;
        case (layer_idx)
            2'd1: next_llr_16 = slot_7_out_llr_1;
            2'd2: next_llr_16 = slot_3_out_llr_0;
            2'd3: next_llr_16 = slot_5_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_17;
    always @(*) begin
        next_llr_17 = llr_reg_17;
        case (layer_idx)
            2'd1: next_llr_17 = slot_8_out_llr_1;
            2'd2: next_llr_17 = slot_4_out_llr_0;
            2'd3: next_llr_17 = slot_6_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_18;
    always @(*) begin
        next_llr_18 = llr_reg_18;
        case (layer_idx)
            2'd1: next_llr_18 = slot_9_out_llr_1;
            2'd2: next_llr_18 = slot_5_out_llr_0;
            2'd3: next_llr_18 = slot_7_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_19;
    always @(*) begin
        next_llr_19 = llr_reg_19;
        case (layer_idx)
            2'd1: next_llr_19 = slot_10_out_llr_1;
            2'd2: next_llr_19 = slot_6_out_llr_0;
            2'd3: next_llr_19 = slot_8_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_20;
    always @(*) begin
        next_llr_20 = llr_reg_20;
        case (layer_idx)
            2'd1: next_llr_20 = slot_11_out_llr_1;
            2'd2: next_llr_20 = slot_7_out_llr_0;
            2'd3: next_llr_20 = slot_9_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_21;
    always @(*) begin
        next_llr_21 = llr_reg_21;
        case (layer_idx)
            2'd1: next_llr_21 = slot_12_out_llr_1;
            2'd2: next_llr_21 = slot_8_out_llr_0;
            2'd3: next_llr_21 = slot_10_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_22;
    always @(*) begin
        next_llr_22 = llr_reg_22;
        case (layer_idx)
            2'd1: next_llr_22 = slot_13_out_llr_1;
            2'd2: next_llr_22 = slot_9_out_llr_0;
            2'd3: next_llr_22 = slot_11_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_23;
    always @(*) begin
        next_llr_23 = llr_reg_23;
        case (layer_idx)
            2'd1: next_llr_23 = slot_14_out_llr_1;
            2'd2: next_llr_23 = slot_10_out_llr_0;
            2'd3: next_llr_23 = slot_12_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_24;
    always @(*) begin
        next_llr_24 = llr_reg_24;
        case (layer_idx)
            2'd1: next_llr_24 = slot_15_out_llr_1;
            2'd2: next_llr_24 = slot_11_out_llr_0;
            2'd3: next_llr_24 = slot_13_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_25;
    always @(*) begin
        next_llr_25 = llr_reg_25;
        case (layer_idx)
            2'd1: next_llr_25 = slot_0_out_llr_1;
            2'd2: next_llr_25 = slot_12_out_llr_0;
            2'd3: next_llr_25 = slot_14_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_26;
    always @(*) begin
        next_llr_26 = llr_reg_26;
        case (layer_idx)
            2'd1: next_llr_26 = slot_1_out_llr_1;
            2'd2: next_llr_26 = slot_13_out_llr_0;
            2'd3: next_llr_26 = slot_15_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_27;
    always @(*) begin
        next_llr_27 = llr_reg_27;
        case (layer_idx)
            2'd1: next_llr_27 = slot_2_out_llr_1;
            2'd2: next_llr_27 = slot_14_out_llr_0;
            2'd3: next_llr_27 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_28;
    always @(*) begin
        next_llr_28 = llr_reg_28;
        case (layer_idx)
            2'd1: next_llr_28 = slot_3_out_llr_1;
            2'd2: next_llr_28 = slot_15_out_llr_0;
            2'd3: next_llr_28 = slot_1_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_29;
    always @(*) begin
        next_llr_29 = llr_reg_29;
        case (layer_idx)
            2'd1: next_llr_29 = slot_4_out_llr_1;
            2'd2: next_llr_29 = slot_0_out_llr_0;
            2'd3: next_llr_29 = slot_2_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_30;
    always @(*) begin
        next_llr_30 = llr_reg_30;
        case (layer_idx)
            2'd1: next_llr_30 = slot_5_out_llr_1;
            2'd2: next_llr_30 = slot_1_out_llr_0;
            2'd3: next_llr_30 = slot_3_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_31;
    always @(*) begin
        next_llr_31 = llr_reg_31;
        case (layer_idx)
            2'd1: next_llr_31 = slot_6_out_llr_1;
            2'd2: next_llr_31 = slot_2_out_llr_0;
            2'd3: next_llr_31 = slot_4_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_32;
    always @(*) begin
        next_llr_32 = llr_reg_32;
        case (layer_idx)
            2'd0: next_llr_32 = slot_10_out_llr_1;
            2'd1: next_llr_32 = slot_13_out_llr_2;
            2'd3: next_llr_32 = slot_12_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_33;
    always @(*) begin
        next_llr_33 = llr_reg_33;
        case (layer_idx)
            2'd0: next_llr_33 = slot_11_out_llr_1;
            2'd1: next_llr_33 = slot_14_out_llr_2;
            2'd3: next_llr_33 = slot_13_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_34;
    always @(*) begin
        next_llr_34 = llr_reg_34;
        case (layer_idx)
            2'd0: next_llr_34 = slot_12_out_llr_1;
            2'd1: next_llr_34 = slot_15_out_llr_2;
            2'd3: next_llr_34 = slot_14_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_35;
    always @(*) begin
        next_llr_35 = llr_reg_35;
        case (layer_idx)
            2'd0: next_llr_35 = slot_13_out_llr_1;
            2'd1: next_llr_35 = slot_0_out_llr_2;
            2'd3: next_llr_35 = slot_15_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_36;
    always @(*) begin
        next_llr_36 = llr_reg_36;
        case (layer_idx)
            2'd0: next_llr_36 = slot_14_out_llr_1;
            2'd1: next_llr_36 = slot_1_out_llr_2;
            2'd3: next_llr_36 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_37;
    always @(*) begin
        next_llr_37 = llr_reg_37;
        case (layer_idx)
            2'd0: next_llr_37 = slot_15_out_llr_1;
            2'd1: next_llr_37 = slot_2_out_llr_2;
            2'd3: next_llr_37 = slot_1_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_38;
    always @(*) begin
        next_llr_38 = llr_reg_38;
        case (layer_idx)
            2'd0: next_llr_38 = slot_0_out_llr_1;
            2'd1: next_llr_38 = slot_3_out_llr_2;
            2'd3: next_llr_38 = slot_2_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_39;
    always @(*) begin
        next_llr_39 = llr_reg_39;
        case (layer_idx)
            2'd0: next_llr_39 = slot_1_out_llr_1;
            2'd1: next_llr_39 = slot_4_out_llr_2;
            2'd3: next_llr_39 = slot_3_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_40;
    always @(*) begin
        next_llr_40 = llr_reg_40;
        case (layer_idx)
            2'd0: next_llr_40 = slot_2_out_llr_1;
            2'd1: next_llr_40 = slot_5_out_llr_2;
            2'd3: next_llr_40 = slot_4_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_41;
    always @(*) begin
        next_llr_41 = llr_reg_41;
        case (layer_idx)
            2'd0: next_llr_41 = slot_3_out_llr_1;
            2'd1: next_llr_41 = slot_6_out_llr_2;
            2'd3: next_llr_41 = slot_5_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_42;
    always @(*) begin
        next_llr_42 = llr_reg_42;
        case (layer_idx)
            2'd0: next_llr_42 = slot_4_out_llr_1;
            2'd1: next_llr_42 = slot_7_out_llr_2;
            2'd3: next_llr_42 = slot_6_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_43;
    always @(*) begin
        next_llr_43 = llr_reg_43;
        case (layer_idx)
            2'd0: next_llr_43 = slot_5_out_llr_1;
            2'd1: next_llr_43 = slot_8_out_llr_2;
            2'd3: next_llr_43 = slot_7_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_44;
    always @(*) begin
        next_llr_44 = llr_reg_44;
        case (layer_idx)
            2'd0: next_llr_44 = slot_6_out_llr_1;
            2'd1: next_llr_44 = slot_9_out_llr_2;
            2'd3: next_llr_44 = slot_8_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_45;
    always @(*) begin
        next_llr_45 = llr_reg_45;
        case (layer_idx)
            2'd0: next_llr_45 = slot_7_out_llr_1;
            2'd1: next_llr_45 = slot_10_out_llr_2;
            2'd3: next_llr_45 = slot_9_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_46;
    always @(*) begin
        next_llr_46 = llr_reg_46;
        case (layer_idx)
            2'd0: next_llr_46 = slot_8_out_llr_1;
            2'd1: next_llr_46 = slot_11_out_llr_2;
            2'd3: next_llr_46 = slot_10_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_47;
    always @(*) begin
        next_llr_47 = llr_reg_47;
        case (layer_idx)
            2'd0: next_llr_47 = slot_9_out_llr_1;
            2'd1: next_llr_47 = slot_12_out_llr_2;
            2'd3: next_llr_47 = slot_11_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_48;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_48 = slot_7_out_llr_2;
            2'd1: next_llr_48 = slot_14_out_llr_3;
            2'd2: next_llr_48 = slot_4_out_llr_1;
            2'd3: next_llr_48 = slot_2_out_llr_3;
            default: next_llr_48 = llr_reg_48;
        endcase
    end
    reg signed [6:0] next_llr_49;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_49 = slot_8_out_llr_2;
            2'd1: next_llr_49 = slot_15_out_llr_3;
            2'd2: next_llr_49 = slot_5_out_llr_1;
            2'd3: next_llr_49 = slot_3_out_llr_3;
            default: next_llr_49 = llr_reg_49;
        endcase
    end
    reg signed [6:0] next_llr_50;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_50 = slot_9_out_llr_2;
            2'd1: next_llr_50 = slot_0_out_llr_3;
            2'd2: next_llr_50 = slot_6_out_llr_1;
            2'd3: next_llr_50 = slot_4_out_llr_3;
            default: next_llr_50 = llr_reg_50;
        endcase
    end
    reg signed [6:0] next_llr_51;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_51 = slot_10_out_llr_2;
            2'd1: next_llr_51 = slot_1_out_llr_3;
            2'd2: next_llr_51 = slot_7_out_llr_1;
            2'd3: next_llr_51 = slot_5_out_llr_3;
            default: next_llr_51 = llr_reg_51;
        endcase
    end
    reg signed [6:0] next_llr_52;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_52 = slot_11_out_llr_2;
            2'd1: next_llr_52 = slot_2_out_llr_3;
            2'd2: next_llr_52 = slot_8_out_llr_1;
            2'd3: next_llr_52 = slot_6_out_llr_3;
            default: next_llr_52 = llr_reg_52;
        endcase
    end
    reg signed [6:0] next_llr_53;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_53 = slot_12_out_llr_2;
            2'd1: next_llr_53 = slot_3_out_llr_3;
            2'd2: next_llr_53 = slot_9_out_llr_1;
            2'd3: next_llr_53 = slot_7_out_llr_3;
            default: next_llr_53 = llr_reg_53;
        endcase
    end
    reg signed [6:0] next_llr_54;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_54 = slot_13_out_llr_2;
            2'd1: next_llr_54 = slot_4_out_llr_3;
            2'd2: next_llr_54 = slot_10_out_llr_1;
            2'd3: next_llr_54 = slot_8_out_llr_3;
            default: next_llr_54 = llr_reg_54;
        endcase
    end
    reg signed [6:0] next_llr_55;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_55 = slot_14_out_llr_2;
            2'd1: next_llr_55 = slot_5_out_llr_3;
            2'd2: next_llr_55 = slot_11_out_llr_1;
            2'd3: next_llr_55 = slot_9_out_llr_3;
            default: next_llr_55 = llr_reg_55;
        endcase
    end
    reg signed [6:0] next_llr_56;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_56 = slot_15_out_llr_2;
            2'd1: next_llr_56 = slot_6_out_llr_3;
            2'd2: next_llr_56 = slot_12_out_llr_1;
            2'd3: next_llr_56 = slot_10_out_llr_3;
            default: next_llr_56 = llr_reg_56;
        endcase
    end
    reg signed [6:0] next_llr_57;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_57 = slot_0_out_llr_2;
            2'd1: next_llr_57 = slot_7_out_llr_3;
            2'd2: next_llr_57 = slot_13_out_llr_1;
            2'd3: next_llr_57 = slot_11_out_llr_3;
            default: next_llr_57 = llr_reg_57;
        endcase
    end
    reg signed [6:0] next_llr_58;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_58 = slot_1_out_llr_2;
            2'd1: next_llr_58 = slot_8_out_llr_3;
            2'd2: next_llr_58 = slot_14_out_llr_1;
            2'd3: next_llr_58 = slot_12_out_llr_3;
            default: next_llr_58 = llr_reg_58;
        endcase
    end
    reg signed [6:0] next_llr_59;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_59 = slot_2_out_llr_2;
            2'd1: next_llr_59 = slot_9_out_llr_3;
            2'd2: next_llr_59 = slot_15_out_llr_1;
            2'd3: next_llr_59 = slot_13_out_llr_3;
            default: next_llr_59 = llr_reg_59;
        endcase
    end
    reg signed [6:0] next_llr_60;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_60 = slot_3_out_llr_2;
            2'd1: next_llr_60 = slot_10_out_llr_3;
            2'd2: next_llr_60 = slot_0_out_llr_1;
            2'd3: next_llr_60 = slot_14_out_llr_3;
            default: next_llr_60 = llr_reg_60;
        endcase
    end
    reg signed [6:0] next_llr_61;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_61 = slot_4_out_llr_2;
            2'd1: next_llr_61 = slot_11_out_llr_3;
            2'd2: next_llr_61 = slot_1_out_llr_1;
            2'd3: next_llr_61 = slot_15_out_llr_3;
            default: next_llr_61 = llr_reg_61;
        endcase
    end
    reg signed [6:0] next_llr_62;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_62 = slot_5_out_llr_2;
            2'd1: next_llr_62 = slot_12_out_llr_3;
            2'd2: next_llr_62 = slot_2_out_llr_1;
            2'd3: next_llr_62 = slot_0_out_llr_3;
            default: next_llr_62 = llr_reg_62;
        endcase
    end
    reg signed [6:0] next_llr_63;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_63 = slot_6_out_llr_2;
            2'd1: next_llr_63 = slot_13_out_llr_3;
            2'd2: next_llr_63 = slot_3_out_llr_1;
            2'd3: next_llr_63 = slot_1_out_llr_3;
            default: next_llr_63 = llr_reg_63;
        endcase
    end
    reg signed [6:0] next_llr_64;
    always @(*) begin
        next_llr_64 = llr_reg_64;
        case (layer_idx)
            2'd0: next_llr_64 = slot_0_out_llr_3;
            2'd2: next_llr_64 = slot_11_out_llr_2;
            2'd3: next_llr_64 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_65;
    always @(*) begin
        next_llr_65 = llr_reg_65;
        case (layer_idx)
            2'd0: next_llr_65 = slot_1_out_llr_3;
            2'd2: next_llr_65 = slot_12_out_llr_2;
            2'd3: next_llr_65 = slot_1_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_66;
    always @(*) begin
        next_llr_66 = llr_reg_66;
        case (layer_idx)
            2'd0: next_llr_66 = slot_2_out_llr_3;
            2'd2: next_llr_66 = slot_13_out_llr_2;
            2'd3: next_llr_66 = slot_2_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_67;
    always @(*) begin
        next_llr_67 = llr_reg_67;
        case (layer_idx)
            2'd0: next_llr_67 = slot_3_out_llr_3;
            2'd2: next_llr_67 = slot_14_out_llr_2;
            2'd3: next_llr_67 = slot_3_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_68;
    always @(*) begin
        next_llr_68 = llr_reg_68;
        case (layer_idx)
            2'd0: next_llr_68 = slot_4_out_llr_3;
            2'd2: next_llr_68 = slot_15_out_llr_2;
            2'd3: next_llr_68 = slot_4_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_69;
    always @(*) begin
        next_llr_69 = llr_reg_69;
        case (layer_idx)
            2'd0: next_llr_69 = slot_5_out_llr_3;
            2'd2: next_llr_69 = slot_0_out_llr_2;
            2'd3: next_llr_69 = slot_5_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_70;
    always @(*) begin
        next_llr_70 = llr_reg_70;
        case (layer_idx)
            2'd0: next_llr_70 = slot_6_out_llr_3;
            2'd2: next_llr_70 = slot_1_out_llr_2;
            2'd3: next_llr_70 = slot_6_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_71;
    always @(*) begin
        next_llr_71 = llr_reg_71;
        case (layer_idx)
            2'd0: next_llr_71 = slot_7_out_llr_3;
            2'd2: next_llr_71 = slot_2_out_llr_2;
            2'd3: next_llr_71 = slot_7_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_72;
    always @(*) begin
        next_llr_72 = llr_reg_72;
        case (layer_idx)
            2'd0: next_llr_72 = slot_8_out_llr_3;
            2'd2: next_llr_72 = slot_3_out_llr_2;
            2'd3: next_llr_72 = slot_8_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_73;
    always @(*) begin
        next_llr_73 = llr_reg_73;
        case (layer_idx)
            2'd0: next_llr_73 = slot_9_out_llr_3;
            2'd2: next_llr_73 = slot_4_out_llr_2;
            2'd3: next_llr_73 = slot_9_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_74;
    always @(*) begin
        next_llr_74 = llr_reg_74;
        case (layer_idx)
            2'd0: next_llr_74 = slot_10_out_llr_3;
            2'd2: next_llr_74 = slot_5_out_llr_2;
            2'd3: next_llr_74 = slot_10_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_75;
    always @(*) begin
        next_llr_75 = llr_reg_75;
        case (layer_idx)
            2'd0: next_llr_75 = slot_11_out_llr_3;
            2'd2: next_llr_75 = slot_6_out_llr_2;
            2'd3: next_llr_75 = slot_11_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_76;
    always @(*) begin
        next_llr_76 = llr_reg_76;
        case (layer_idx)
            2'd0: next_llr_76 = slot_12_out_llr_3;
            2'd2: next_llr_76 = slot_7_out_llr_2;
            2'd3: next_llr_76 = slot_12_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_77;
    always @(*) begin
        next_llr_77 = llr_reg_77;
        case (layer_idx)
            2'd0: next_llr_77 = slot_13_out_llr_3;
            2'd2: next_llr_77 = slot_8_out_llr_2;
            2'd3: next_llr_77 = slot_13_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_78;
    always @(*) begin
        next_llr_78 = llr_reg_78;
        case (layer_idx)
            2'd0: next_llr_78 = slot_14_out_llr_3;
            2'd2: next_llr_78 = slot_9_out_llr_2;
            2'd3: next_llr_78 = slot_14_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_79;
    always @(*) begin
        next_llr_79 = llr_reg_79;
        case (layer_idx)
            2'd0: next_llr_79 = slot_15_out_llr_3;
            2'd2: next_llr_79 = slot_10_out_llr_2;
            2'd3: next_llr_79 = slot_15_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_80;
    always @(*) begin
        next_llr_80 = llr_reg_80;
        case (layer_idx)
            2'd0: next_llr_80 = slot_0_out_llr_4;
            2'd1: next_llr_80 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_81;
    always @(*) begin
        next_llr_81 = llr_reg_81;
        case (layer_idx)
            2'd0: next_llr_81 = slot_1_out_llr_4;
            2'd1: next_llr_81 = slot_1_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_82;
    always @(*) begin
        next_llr_82 = llr_reg_82;
        case (layer_idx)
            2'd0: next_llr_82 = slot_2_out_llr_4;
            2'd1: next_llr_82 = slot_2_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_83;
    always @(*) begin
        next_llr_83 = llr_reg_83;
        case (layer_idx)
            2'd0: next_llr_83 = slot_3_out_llr_4;
            2'd1: next_llr_83 = slot_3_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_84;
    always @(*) begin
        next_llr_84 = llr_reg_84;
        case (layer_idx)
            2'd0: next_llr_84 = slot_4_out_llr_4;
            2'd1: next_llr_84 = slot_4_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_85;
    always @(*) begin
        next_llr_85 = llr_reg_85;
        case (layer_idx)
            2'd0: next_llr_85 = slot_5_out_llr_4;
            2'd1: next_llr_85 = slot_5_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_86;
    always @(*) begin
        next_llr_86 = llr_reg_86;
        case (layer_idx)
            2'd0: next_llr_86 = slot_6_out_llr_4;
            2'd1: next_llr_86 = slot_6_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_87;
    always @(*) begin
        next_llr_87 = llr_reg_87;
        case (layer_idx)
            2'd0: next_llr_87 = slot_7_out_llr_4;
            2'd1: next_llr_87 = slot_7_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_88;
    always @(*) begin
        next_llr_88 = llr_reg_88;
        case (layer_idx)
            2'd0: next_llr_88 = slot_8_out_llr_4;
            2'd1: next_llr_88 = slot_8_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_89;
    always @(*) begin
        next_llr_89 = llr_reg_89;
        case (layer_idx)
            2'd0: next_llr_89 = slot_9_out_llr_4;
            2'd1: next_llr_89 = slot_9_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_90;
    always @(*) begin
        next_llr_90 = llr_reg_90;
        case (layer_idx)
            2'd0: next_llr_90 = slot_10_out_llr_4;
            2'd1: next_llr_90 = slot_10_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_91;
    always @(*) begin
        next_llr_91 = llr_reg_91;
        case (layer_idx)
            2'd0: next_llr_91 = slot_11_out_llr_4;
            2'd1: next_llr_91 = slot_11_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_92;
    always @(*) begin
        next_llr_92 = llr_reg_92;
        case (layer_idx)
            2'd0: next_llr_92 = slot_12_out_llr_4;
            2'd1: next_llr_92 = slot_12_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_93;
    always @(*) begin
        next_llr_93 = llr_reg_93;
        case (layer_idx)
            2'd0: next_llr_93 = slot_13_out_llr_4;
            2'd1: next_llr_93 = slot_13_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_94;
    always @(*) begin
        next_llr_94 = llr_reg_94;
        case (layer_idx)
            2'd0: next_llr_94 = slot_14_out_llr_4;
            2'd1: next_llr_94 = slot_14_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_95;
    always @(*) begin
        next_llr_95 = llr_reg_95;
        case (layer_idx)
            2'd0: next_llr_95 = slot_15_out_llr_4;
            2'd1: next_llr_95 = slot_15_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_96;
    always @(*) begin
        next_llr_96 = llr_reg_96;
        case (layer_idx)
            2'd1: next_llr_96 = slot_0_out_llr_5;
            2'd2: next_llr_96 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_97;
    always @(*) begin
        next_llr_97 = llr_reg_97;
        case (layer_idx)
            2'd1: next_llr_97 = slot_1_out_llr_5;
            2'd2: next_llr_97 = slot_1_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_98;
    always @(*) begin
        next_llr_98 = llr_reg_98;
        case (layer_idx)
            2'd1: next_llr_98 = slot_2_out_llr_5;
            2'd2: next_llr_98 = slot_2_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_99;
    always @(*) begin
        next_llr_99 = llr_reg_99;
        case (layer_idx)
            2'd1: next_llr_99 = slot_3_out_llr_5;
            2'd2: next_llr_99 = slot_3_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_100;
    always @(*) begin
        next_llr_100 = llr_reg_100;
        case (layer_idx)
            2'd1: next_llr_100 = slot_4_out_llr_5;
            2'd2: next_llr_100 = slot_4_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_101;
    always @(*) begin
        next_llr_101 = llr_reg_101;
        case (layer_idx)
            2'd1: next_llr_101 = slot_5_out_llr_5;
            2'd2: next_llr_101 = slot_5_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_102;
    always @(*) begin
        next_llr_102 = llr_reg_102;
        case (layer_idx)
            2'd1: next_llr_102 = slot_6_out_llr_5;
            2'd2: next_llr_102 = slot_6_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_103;
    always @(*) begin
        next_llr_103 = llr_reg_103;
        case (layer_idx)
            2'd1: next_llr_103 = slot_7_out_llr_5;
            2'd2: next_llr_103 = slot_7_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_104;
    always @(*) begin
        next_llr_104 = llr_reg_104;
        case (layer_idx)
            2'd1: next_llr_104 = slot_8_out_llr_5;
            2'd2: next_llr_104 = slot_8_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_105;
    always @(*) begin
        next_llr_105 = llr_reg_105;
        case (layer_idx)
            2'd1: next_llr_105 = slot_9_out_llr_5;
            2'd2: next_llr_105 = slot_9_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_106;
    always @(*) begin
        next_llr_106 = llr_reg_106;
        case (layer_idx)
            2'd1: next_llr_106 = slot_10_out_llr_5;
            2'd2: next_llr_106 = slot_10_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_107;
    always @(*) begin
        next_llr_107 = llr_reg_107;
        case (layer_idx)
            2'd1: next_llr_107 = slot_11_out_llr_5;
            2'd2: next_llr_107 = slot_11_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_108;
    always @(*) begin
        next_llr_108 = llr_reg_108;
        case (layer_idx)
            2'd1: next_llr_108 = slot_12_out_llr_5;
            2'd2: next_llr_108 = slot_12_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_109;
    always @(*) begin
        next_llr_109 = llr_reg_109;
        case (layer_idx)
            2'd1: next_llr_109 = slot_13_out_llr_5;
            2'd2: next_llr_109 = slot_13_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_110;
    always @(*) begin
        next_llr_110 = llr_reg_110;
        case (layer_idx)
            2'd1: next_llr_110 = slot_14_out_llr_5;
            2'd2: next_llr_110 = slot_14_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_111;
    always @(*) begin
        next_llr_111 = llr_reg_111;
        case (layer_idx)
            2'd1: next_llr_111 = slot_15_out_llr_5;
            2'd2: next_llr_111 = slot_15_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_112;
    always @(*) begin
        next_llr_112 = llr_reg_112;
        case (layer_idx)
            2'd2: next_llr_112 = slot_0_out_llr_4;
            2'd3: next_llr_112 = slot_0_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_113;
    always @(*) begin
        next_llr_113 = llr_reg_113;
        case (layer_idx)
            2'd2: next_llr_113 = slot_1_out_llr_4;
            2'd3: next_llr_113 = slot_1_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_114;
    always @(*) begin
        next_llr_114 = llr_reg_114;
        case (layer_idx)
            2'd2: next_llr_114 = slot_2_out_llr_4;
            2'd3: next_llr_114 = slot_2_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_115;
    always @(*) begin
        next_llr_115 = llr_reg_115;
        case (layer_idx)
            2'd2: next_llr_115 = slot_3_out_llr_4;
            2'd3: next_llr_115 = slot_3_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_116;
    always @(*) begin
        next_llr_116 = llr_reg_116;
        case (layer_idx)
            2'd2: next_llr_116 = slot_4_out_llr_4;
            2'd3: next_llr_116 = slot_4_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_117;
    always @(*) begin
        next_llr_117 = llr_reg_117;
        case (layer_idx)
            2'd2: next_llr_117 = slot_5_out_llr_4;
            2'd3: next_llr_117 = slot_5_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_118;
    always @(*) begin
        next_llr_118 = llr_reg_118;
        case (layer_idx)
            2'd2: next_llr_118 = slot_6_out_llr_4;
            2'd3: next_llr_118 = slot_6_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_119;
    always @(*) begin
        next_llr_119 = llr_reg_119;
        case (layer_idx)
            2'd2: next_llr_119 = slot_7_out_llr_4;
            2'd3: next_llr_119 = slot_7_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_120;
    always @(*) begin
        next_llr_120 = llr_reg_120;
        case (layer_idx)
            2'd2: next_llr_120 = slot_8_out_llr_4;
            2'd3: next_llr_120 = slot_8_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_121;
    always @(*) begin
        next_llr_121 = llr_reg_121;
        case (layer_idx)
            2'd2: next_llr_121 = slot_9_out_llr_4;
            2'd3: next_llr_121 = slot_9_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_122;
    always @(*) begin
        next_llr_122 = llr_reg_122;
        case (layer_idx)
            2'd2: next_llr_122 = slot_10_out_llr_4;
            2'd3: next_llr_122 = slot_10_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_123;
    always @(*) begin
        next_llr_123 = llr_reg_123;
        case (layer_idx)
            2'd2: next_llr_123 = slot_11_out_llr_4;
            2'd3: next_llr_123 = slot_11_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_124;
    always @(*) begin
        next_llr_124 = llr_reg_124;
        case (layer_idx)
            2'd2: next_llr_124 = slot_12_out_llr_4;
            2'd3: next_llr_124 = slot_12_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_125;
    always @(*) begin
        next_llr_125 = llr_reg_125;
        case (layer_idx)
            2'd2: next_llr_125 = slot_13_out_llr_4;
            2'd3: next_llr_125 = slot_13_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_126;
    always @(*) begin
        next_llr_126 = llr_reg_126;
        case (layer_idx)
            2'd2: next_llr_126 = slot_14_out_llr_4;
            2'd3: next_llr_126 = slot_14_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_127;
    always @(*) begin
        next_llr_127 = llr_reg_127;
        case (layer_idx)
            2'd2: next_llr_127 = slot_15_out_llr_4;
            2'd3: next_llr_127 = slot_15_out_llr_5;
            default: begin end
        endcase
    end
    wire [127:0] next_hard;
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
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_64 = next_llr_64;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[64] = next_llr_s_64[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_65 = next_llr_65;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[65] = next_llr_s_65[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_66 = next_llr_66;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[66] = next_llr_s_66[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_67 = next_llr_67;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[67] = next_llr_s_67[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_68 = next_llr_68;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[68] = next_llr_s_68[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_69 = next_llr_69;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[69] = next_llr_s_69[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_70 = next_llr_70;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[70] = next_llr_s_70[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_71 = next_llr_71;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[71] = next_llr_s_71[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_72 = next_llr_72;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[72] = next_llr_s_72[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_73 = next_llr_73;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[73] = next_llr_s_73[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_74 = next_llr_74;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[74] = next_llr_s_74[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_75 = next_llr_75;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[75] = next_llr_s_75[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_76 = next_llr_76;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[76] = next_llr_s_76[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_77 = next_llr_77;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[77] = next_llr_s_77[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_78 = next_llr_78;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[78] = next_llr_s_78[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_79 = next_llr_79;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[79] = next_llr_s_79[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_80 = next_llr_80;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[80] = next_llr_s_80[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_81 = next_llr_81;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[81] = next_llr_s_81[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_82 = next_llr_82;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[82] = next_llr_s_82[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_83 = next_llr_83;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[83] = next_llr_s_83[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_84 = next_llr_84;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[84] = next_llr_s_84[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_85 = next_llr_85;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[85] = next_llr_s_85[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_86 = next_llr_86;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[86] = next_llr_s_86[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_87 = next_llr_87;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[87] = next_llr_s_87[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_88 = next_llr_88;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[88] = next_llr_s_88[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_89 = next_llr_89;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[89] = next_llr_s_89[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_90 = next_llr_90;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[90] = next_llr_s_90[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_91 = next_llr_91;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[91] = next_llr_s_91[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_92 = next_llr_92;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[92] = next_llr_s_92[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_93 = next_llr_93;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[93] = next_llr_s_93[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_94 = next_llr_94;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[94] = next_llr_s_94[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_95 = next_llr_95;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[95] = next_llr_s_95[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_96 = next_llr_96;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[96] = next_llr_s_96[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_97 = next_llr_97;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[97] = next_llr_s_97[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_98 = next_llr_98;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[98] = next_llr_s_98[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_99 = next_llr_99;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[99] = next_llr_s_99[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_100 = next_llr_100;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[100] = next_llr_s_100[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_101 = next_llr_101;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[101] = next_llr_s_101[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_102 = next_llr_102;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[102] = next_llr_s_102[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_103 = next_llr_103;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[103] = next_llr_s_103[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_104 = next_llr_104;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[104] = next_llr_s_104[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_105 = next_llr_105;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[105] = next_llr_s_105[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_106 = next_llr_106;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[106] = next_llr_s_106[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_107 = next_llr_107;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[107] = next_llr_s_107[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_108 = next_llr_108;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[108] = next_llr_s_108[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_109 = next_llr_109;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[109] = next_llr_s_109[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_110 = next_llr_110;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[110] = next_llr_s_110[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_111 = next_llr_111;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[111] = next_llr_s_111[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_112 = next_llr_112;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[112] = next_llr_s_112[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_113 = next_llr_113;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[113] = next_llr_s_113[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_114 = next_llr_114;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[114] = next_llr_s_114[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_115 = next_llr_115;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[115] = next_llr_s_115[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_116 = next_llr_116;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[116] = next_llr_s_116[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_117 = next_llr_117;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[117] = next_llr_s_117[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_118 = next_llr_118;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[118] = next_llr_s_118[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_119 = next_llr_119;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[119] = next_llr_s_119[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_120 = next_llr_120;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[120] = next_llr_s_120[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_121 = next_llr_121;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[121] = next_llr_s_121[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_122 = next_llr_122;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[122] = next_llr_s_122[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_123 = next_llr_123;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[123] = next_llr_s_123[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_124 = next_llr_124;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[124] = next_llr_s_124[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_125 = next_llr_125;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[125] = next_llr_s_125[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_126 = next_llr_126;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[126] = next_llr_s_126[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_127 = next_llr_127;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[127] = next_llr_s_127[6];
    wire [63:0] next_syn;
    assign next_syn[0] = next_hard[8] ^ next_hard[38] ^ next_hard[57] ^ next_hard[64] ^ next_hard[80];
    assign next_syn[1] = next_hard[9] ^ next_hard[39] ^ next_hard[58] ^ next_hard[65] ^ next_hard[81];
    assign next_syn[2] = next_hard[10] ^ next_hard[40] ^ next_hard[59] ^ next_hard[66] ^ next_hard[82];
    assign next_syn[3] = next_hard[11] ^ next_hard[41] ^ next_hard[60] ^ next_hard[67] ^ next_hard[83];
    assign next_syn[4] = next_hard[12] ^ next_hard[42] ^ next_hard[61] ^ next_hard[68] ^ next_hard[84];
    assign next_syn[5] = next_hard[13] ^ next_hard[43] ^ next_hard[62] ^ next_hard[69] ^ next_hard[85];
    assign next_syn[6] = next_hard[14] ^ next_hard[44] ^ next_hard[63] ^ next_hard[70] ^ next_hard[86];
    assign next_syn[7] = next_hard[15] ^ next_hard[45] ^ next_hard[48] ^ next_hard[71] ^ next_hard[87];
    assign next_syn[8] = next_hard[0] ^ next_hard[46] ^ next_hard[49] ^ next_hard[72] ^ next_hard[88];
    assign next_syn[9] = next_hard[1] ^ next_hard[47] ^ next_hard[50] ^ next_hard[73] ^ next_hard[89];
    assign next_syn[10] = next_hard[2] ^ next_hard[32] ^ next_hard[51] ^ next_hard[74] ^ next_hard[90];
    assign next_syn[11] = next_hard[3] ^ next_hard[33] ^ next_hard[52] ^ next_hard[75] ^ next_hard[91];
    assign next_syn[12] = next_hard[4] ^ next_hard[34] ^ next_hard[53] ^ next_hard[76] ^ next_hard[92];
    assign next_syn[13] = next_hard[5] ^ next_hard[35] ^ next_hard[54] ^ next_hard[77] ^ next_hard[93];
    assign next_syn[14] = next_hard[6] ^ next_hard[36] ^ next_hard[55] ^ next_hard[78] ^ next_hard[94];
    assign next_syn[15] = next_hard[7] ^ next_hard[37] ^ next_hard[56] ^ next_hard[79] ^ next_hard[95];
    assign next_syn[16] = next_hard[0] ^ next_hard[25] ^ next_hard[35] ^ next_hard[50] ^ next_hard[80] ^ next_hard[96];
    assign next_syn[17] = next_hard[1] ^ next_hard[26] ^ next_hard[36] ^ next_hard[51] ^ next_hard[81] ^ next_hard[97];
    assign next_syn[18] = next_hard[2] ^ next_hard[27] ^ next_hard[37] ^ next_hard[52] ^ next_hard[82] ^ next_hard[98];
    assign next_syn[19] = next_hard[3] ^ next_hard[28] ^ next_hard[38] ^ next_hard[53] ^ next_hard[83] ^ next_hard[99];
    assign next_syn[20] = next_hard[4] ^ next_hard[29] ^ next_hard[39] ^ next_hard[54] ^ next_hard[84] ^ next_hard[100];
    assign next_syn[21] = next_hard[5] ^ next_hard[30] ^ next_hard[40] ^ next_hard[55] ^ next_hard[85] ^ next_hard[101];
    assign next_syn[22] = next_hard[6] ^ next_hard[31] ^ next_hard[41] ^ next_hard[56] ^ next_hard[86] ^ next_hard[102];
    assign next_syn[23] = next_hard[7] ^ next_hard[16] ^ next_hard[42] ^ next_hard[57] ^ next_hard[87] ^ next_hard[103];
    assign next_syn[24] = next_hard[8] ^ next_hard[17] ^ next_hard[43] ^ next_hard[58] ^ next_hard[88] ^ next_hard[104];
    assign next_syn[25] = next_hard[9] ^ next_hard[18] ^ next_hard[44] ^ next_hard[59] ^ next_hard[89] ^ next_hard[105];
    assign next_syn[26] = next_hard[10] ^ next_hard[19] ^ next_hard[45] ^ next_hard[60] ^ next_hard[90] ^ next_hard[106];
    assign next_syn[27] = next_hard[11] ^ next_hard[20] ^ next_hard[46] ^ next_hard[61] ^ next_hard[91] ^ next_hard[107];
    assign next_syn[28] = next_hard[12] ^ next_hard[21] ^ next_hard[47] ^ next_hard[62] ^ next_hard[92] ^ next_hard[108];
    assign next_syn[29] = next_hard[13] ^ next_hard[22] ^ next_hard[32] ^ next_hard[63] ^ next_hard[93] ^ next_hard[109];
    assign next_syn[30] = next_hard[14] ^ next_hard[23] ^ next_hard[33] ^ next_hard[48] ^ next_hard[94] ^ next_hard[110];
    assign next_syn[31] = next_hard[15] ^ next_hard[24] ^ next_hard[34] ^ next_hard[49] ^ next_hard[95] ^ next_hard[111];
    assign next_syn[32] = next_hard[29] ^ next_hard[60] ^ next_hard[69] ^ next_hard[96] ^ next_hard[112];
    assign next_syn[33] = next_hard[30] ^ next_hard[61] ^ next_hard[70] ^ next_hard[97] ^ next_hard[113];
    assign next_syn[34] = next_hard[31] ^ next_hard[62] ^ next_hard[71] ^ next_hard[98] ^ next_hard[114];
    assign next_syn[35] = next_hard[16] ^ next_hard[63] ^ next_hard[72] ^ next_hard[99] ^ next_hard[115];
    assign next_syn[36] = next_hard[17] ^ next_hard[48] ^ next_hard[73] ^ next_hard[100] ^ next_hard[116];
    assign next_syn[37] = next_hard[18] ^ next_hard[49] ^ next_hard[74] ^ next_hard[101] ^ next_hard[117];
    assign next_syn[38] = next_hard[19] ^ next_hard[50] ^ next_hard[75] ^ next_hard[102] ^ next_hard[118];
    assign next_syn[39] = next_hard[20] ^ next_hard[51] ^ next_hard[76] ^ next_hard[103] ^ next_hard[119];
    assign next_syn[40] = next_hard[21] ^ next_hard[52] ^ next_hard[77] ^ next_hard[104] ^ next_hard[120];
    assign next_syn[41] = next_hard[22] ^ next_hard[53] ^ next_hard[78] ^ next_hard[105] ^ next_hard[121];
    assign next_syn[42] = next_hard[23] ^ next_hard[54] ^ next_hard[79] ^ next_hard[106] ^ next_hard[122];
    assign next_syn[43] = next_hard[24] ^ next_hard[55] ^ next_hard[64] ^ next_hard[107] ^ next_hard[123];
    assign next_syn[44] = next_hard[25] ^ next_hard[56] ^ next_hard[65] ^ next_hard[108] ^ next_hard[124];
    assign next_syn[45] = next_hard[26] ^ next_hard[57] ^ next_hard[66] ^ next_hard[109] ^ next_hard[125];
    assign next_syn[46] = next_hard[27] ^ next_hard[58] ^ next_hard[67] ^ next_hard[110] ^ next_hard[126];
    assign next_syn[47] = next_hard[28] ^ next_hard[59] ^ next_hard[68] ^ next_hard[111] ^ next_hard[127];
    assign next_syn[48] = next_hard[7] ^ next_hard[27] ^ next_hard[36] ^ next_hard[62] ^ next_hard[64] ^ next_hard[112];
    assign next_syn[49] = next_hard[8] ^ next_hard[28] ^ next_hard[37] ^ next_hard[63] ^ next_hard[65] ^ next_hard[113];
    assign next_syn[50] = next_hard[9] ^ next_hard[29] ^ next_hard[38] ^ next_hard[48] ^ next_hard[66] ^ next_hard[114];
    assign next_syn[51] = next_hard[10] ^ next_hard[30] ^ next_hard[39] ^ next_hard[49] ^ next_hard[67] ^ next_hard[115];
    assign next_syn[52] = next_hard[11] ^ next_hard[31] ^ next_hard[40] ^ next_hard[50] ^ next_hard[68] ^ next_hard[116];
    assign next_syn[53] = next_hard[12] ^ next_hard[16] ^ next_hard[41] ^ next_hard[51] ^ next_hard[69] ^ next_hard[117];
    assign next_syn[54] = next_hard[13] ^ next_hard[17] ^ next_hard[42] ^ next_hard[52] ^ next_hard[70] ^ next_hard[118];
    assign next_syn[55] = next_hard[14] ^ next_hard[18] ^ next_hard[43] ^ next_hard[53] ^ next_hard[71] ^ next_hard[119];
    assign next_syn[56] = next_hard[15] ^ next_hard[19] ^ next_hard[44] ^ next_hard[54] ^ next_hard[72] ^ next_hard[120];
    assign next_syn[57] = next_hard[0] ^ next_hard[20] ^ next_hard[45] ^ next_hard[55] ^ next_hard[73] ^ next_hard[121];
    assign next_syn[58] = next_hard[1] ^ next_hard[21] ^ next_hard[46] ^ next_hard[56] ^ next_hard[74] ^ next_hard[122];
    assign next_syn[59] = next_hard[2] ^ next_hard[22] ^ next_hard[47] ^ next_hard[57] ^ next_hard[75] ^ next_hard[123];
    assign next_syn[60] = next_hard[3] ^ next_hard[23] ^ next_hard[32] ^ next_hard[58] ^ next_hard[76] ^ next_hard[124];
    assign next_syn[61] = next_hard[4] ^ next_hard[24] ^ next_hard[33] ^ next_hard[59] ^ next_hard[77] ^ next_hard[125];
    assign next_syn[62] = next_hard[5] ^ next_hard[25] ^ next_hard[34] ^ next_hard[60] ^ next_hard[78] ^ next_hard[126];
    assign next_syn[63] = next_hard[6] ^ next_hard[26] ^ next_hard[35] ^ next_hard[61] ^ next_hard[79] ^ next_hard[127];
    wire next_has_error = |next_syn;
    wire [127:0] next_diff = next_hard ^ rx_reg;
    wire [7:0] diff_weight = calc_popcount(next_diff);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            layer_idx       <= 2'd0;
            sweep_idx       <= 4'd0;
            rx_reg          <= 128'b0;
            codeword_out    <= 128'b0;
            data_out        <= 64'b0;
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
            llr_reg_64 <= 7'sd0;
            llr_reg_65 <= 7'sd0;
            llr_reg_66 <= 7'sd0;
            llr_reg_67 <= 7'sd0;
            llr_reg_68 <= 7'sd0;
            llr_reg_69 <= 7'sd0;
            llr_reg_70 <= 7'sd0;
            llr_reg_71 <= 7'sd0;
            llr_reg_72 <= 7'sd0;
            llr_reg_73 <= 7'sd0;
            llr_reg_74 <= 7'sd0;
            llr_reg_75 <= 7'sd0;
            llr_reg_76 <= 7'sd0;
            llr_reg_77 <= 7'sd0;
            llr_reg_78 <= 7'sd0;
            llr_reg_79 <= 7'sd0;
            llr_reg_80 <= 7'sd0;
            llr_reg_81 <= 7'sd0;
            llr_reg_82 <= 7'sd0;
            llr_reg_83 <= 7'sd0;
            llr_reg_84 <= 7'sd0;
            llr_reg_85 <= 7'sd0;
            llr_reg_86 <= 7'sd0;
            llr_reg_87 <= 7'sd0;
            llr_reg_88 <= 7'sd0;
            llr_reg_89 <= 7'sd0;
            llr_reg_90 <= 7'sd0;
            llr_reg_91 <= 7'sd0;
            llr_reg_92 <= 7'sd0;
            llr_reg_93 <= 7'sd0;
            llr_reg_94 <= 7'sd0;
            llr_reg_95 <= 7'sd0;
            llr_reg_96 <= 7'sd0;
            llr_reg_97 <= 7'sd0;
            llr_reg_98 <= 7'sd0;
            llr_reg_99 <= 7'sd0;
            llr_reg_100 <= 7'sd0;
            llr_reg_101 <= 7'sd0;
            llr_reg_102 <= 7'sd0;
            llr_reg_103 <= 7'sd0;
            llr_reg_104 <= 7'sd0;
            llr_reg_105 <= 7'sd0;
            llr_reg_106 <= 7'sd0;
            llr_reg_107 <= 7'sd0;
            llr_reg_108 <= 7'sd0;
            llr_reg_109 <= 7'sd0;
            llr_reg_110 <= 7'sd0;
            llr_reg_111 <= 7'sd0;
            llr_reg_112 <= 7'sd0;
            llr_reg_113 <= 7'sd0;
            llr_reg_114 <= 7'sd0;
            llr_reg_115 <= 7'sd0;
            llr_reg_116 <= 7'sd0;
            llr_reg_117 <= 7'sd0;
            llr_reg_118 <= 7'sd0;
            llr_reg_119 <= 7'sd0;
            llr_reg_120 <= 7'sd0;
            llr_reg_121 <= 7'sd0;
            llr_reg_122 <= 7'sd0;
            llr_reg_123 <= 7'sd0;
            llr_reg_124 <= 7'sd0;
            llr_reg_125 <= 7'sd0;
            llr_reg_126 <= 7'sd0;
            llr_reg_127 <= 7'sd0;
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
            c2v_reg_176 <= 6'sd0;
            c2v_reg_177 <= 6'sd0;
            c2v_reg_178 <= 6'sd0;
            c2v_reg_179 <= 6'sd0;
            c2v_reg_180 <= 6'sd0;
            c2v_reg_181 <= 6'sd0;
            c2v_reg_182 <= 6'sd0;
            c2v_reg_183 <= 6'sd0;
            c2v_reg_184 <= 6'sd0;
            c2v_reg_185 <= 6'sd0;
            c2v_reg_186 <= 6'sd0;
            c2v_reg_187 <= 6'sd0;
            c2v_reg_188 <= 6'sd0;
            c2v_reg_189 <= 6'sd0;
            c2v_reg_190 <= 6'sd0;
            c2v_reg_191 <= 6'sd0;
            c2v_reg_192 <= 6'sd0;
            c2v_reg_193 <= 6'sd0;
            c2v_reg_194 <= 6'sd0;
            c2v_reg_195 <= 6'sd0;
            c2v_reg_196 <= 6'sd0;
            c2v_reg_197 <= 6'sd0;
            c2v_reg_198 <= 6'sd0;
            c2v_reg_199 <= 6'sd0;
            c2v_reg_200 <= 6'sd0;
            c2v_reg_201 <= 6'sd0;
            c2v_reg_202 <= 6'sd0;
            c2v_reg_203 <= 6'sd0;
            c2v_reg_204 <= 6'sd0;
            c2v_reg_205 <= 6'sd0;
            c2v_reg_206 <= 6'sd0;
            c2v_reg_207 <= 6'sd0;
            c2v_reg_208 <= 6'sd0;
            c2v_reg_209 <= 6'sd0;
            c2v_reg_210 <= 6'sd0;
            c2v_reg_211 <= 6'sd0;
            c2v_reg_212 <= 6'sd0;
            c2v_reg_213 <= 6'sd0;
            c2v_reg_214 <= 6'sd0;
            c2v_reg_215 <= 6'sd0;
            c2v_reg_216 <= 6'sd0;
            c2v_reg_217 <= 6'sd0;
            c2v_reg_218 <= 6'sd0;
            c2v_reg_219 <= 6'sd0;
            c2v_reg_220 <= 6'sd0;
            c2v_reg_221 <= 6'sd0;
            c2v_reg_222 <= 6'sd0;
            c2v_reg_223 <= 6'sd0;
            c2v_reg_224 <= 6'sd0;
            c2v_reg_225 <= 6'sd0;
            c2v_reg_226 <= 6'sd0;
            c2v_reg_227 <= 6'sd0;
            c2v_reg_228 <= 6'sd0;
            c2v_reg_229 <= 6'sd0;
            c2v_reg_230 <= 6'sd0;
            c2v_reg_231 <= 6'sd0;
            c2v_reg_232 <= 6'sd0;
            c2v_reg_233 <= 6'sd0;
            c2v_reg_234 <= 6'sd0;
            c2v_reg_235 <= 6'sd0;
            c2v_reg_236 <= 6'sd0;
            c2v_reg_237 <= 6'sd0;
            c2v_reg_238 <= 6'sd0;
            c2v_reg_239 <= 6'sd0;
            c2v_reg_240 <= 6'sd0;
            c2v_reg_241 <= 6'sd0;
            c2v_reg_242 <= 6'sd0;
            c2v_reg_243 <= 6'sd0;
            c2v_reg_244 <= 6'sd0;
            c2v_reg_245 <= 6'sd0;
            c2v_reg_246 <= 6'sd0;
            c2v_reg_247 <= 6'sd0;
            c2v_reg_248 <= 6'sd0;
            c2v_reg_249 <= 6'sd0;
            c2v_reg_250 <= 6'sd0;
            c2v_reg_251 <= 6'sd0;
            c2v_reg_252 <= 6'sd0;
            c2v_reg_253 <= 6'sd0;
            c2v_reg_254 <= 6'sd0;
            c2v_reg_255 <= 6'sd0;
            c2v_reg_256 <= 6'sd0;
            c2v_reg_257 <= 6'sd0;
            c2v_reg_258 <= 6'sd0;
            c2v_reg_259 <= 6'sd0;
            c2v_reg_260 <= 6'sd0;
            c2v_reg_261 <= 6'sd0;
            c2v_reg_262 <= 6'sd0;
            c2v_reg_263 <= 6'sd0;
            c2v_reg_264 <= 6'sd0;
            c2v_reg_265 <= 6'sd0;
            c2v_reg_266 <= 6'sd0;
            c2v_reg_267 <= 6'sd0;
            c2v_reg_268 <= 6'sd0;
            c2v_reg_269 <= 6'sd0;
            c2v_reg_270 <= 6'sd0;
            c2v_reg_271 <= 6'sd0;
            c2v_reg_272 <= 6'sd0;
            c2v_reg_273 <= 6'sd0;
            c2v_reg_274 <= 6'sd0;
            c2v_reg_275 <= 6'sd0;
            c2v_reg_276 <= 6'sd0;
            c2v_reg_277 <= 6'sd0;
            c2v_reg_278 <= 6'sd0;
            c2v_reg_279 <= 6'sd0;
            c2v_reg_280 <= 6'sd0;
            c2v_reg_281 <= 6'sd0;
            c2v_reg_282 <= 6'sd0;
            c2v_reg_283 <= 6'sd0;
            c2v_reg_284 <= 6'sd0;
            c2v_reg_285 <= 6'sd0;
            c2v_reg_286 <= 6'sd0;
            c2v_reg_287 <= 6'sd0;
            c2v_reg_288 <= 6'sd0;
            c2v_reg_289 <= 6'sd0;
            c2v_reg_290 <= 6'sd0;
            c2v_reg_291 <= 6'sd0;
            c2v_reg_292 <= 6'sd0;
            c2v_reg_293 <= 6'sd0;
            c2v_reg_294 <= 6'sd0;
            c2v_reg_295 <= 6'sd0;
            c2v_reg_296 <= 6'sd0;
            c2v_reg_297 <= 6'sd0;
            c2v_reg_298 <= 6'sd0;
            c2v_reg_299 <= 6'sd0;
            c2v_reg_300 <= 6'sd0;
            c2v_reg_301 <= 6'sd0;
            c2v_reg_302 <= 6'sd0;
            c2v_reg_303 <= 6'sd0;
            c2v_reg_304 <= 6'sd0;
            c2v_reg_305 <= 6'sd0;
            c2v_reg_306 <= 6'sd0;
            c2v_reg_307 <= 6'sd0;
            c2v_reg_308 <= 6'sd0;
            c2v_reg_309 <= 6'sd0;
            c2v_reg_310 <= 6'sd0;
            c2v_reg_311 <= 6'sd0;
            c2v_reg_312 <= 6'sd0;
            c2v_reg_313 <= 6'sd0;
            c2v_reg_314 <= 6'sd0;
            c2v_reg_315 <= 6'sd0;
            c2v_reg_316 <= 6'sd0;
            c2v_reg_317 <= 6'sd0;
            c2v_reg_318 <= 6'sd0;
            c2v_reg_319 <= 6'sd0;
            c2v_reg_320 <= 6'sd0;
            c2v_reg_321 <= 6'sd0;
            c2v_reg_322 <= 6'sd0;
            c2v_reg_323 <= 6'sd0;
            c2v_reg_324 <= 6'sd0;
            c2v_reg_325 <= 6'sd0;
            c2v_reg_326 <= 6'sd0;
            c2v_reg_327 <= 6'sd0;
            c2v_reg_328 <= 6'sd0;
            c2v_reg_329 <= 6'sd0;
            c2v_reg_330 <= 6'sd0;
            c2v_reg_331 <= 6'sd0;
            c2v_reg_332 <= 6'sd0;
            c2v_reg_333 <= 6'sd0;
            c2v_reg_334 <= 6'sd0;
            c2v_reg_335 <= 6'sd0;
            c2v_reg_336 <= 6'sd0;
            c2v_reg_337 <= 6'sd0;
            c2v_reg_338 <= 6'sd0;
            c2v_reg_339 <= 6'sd0;
            c2v_reg_340 <= 6'sd0;
            c2v_reg_341 <= 6'sd0;
            c2v_reg_342 <= 6'sd0;
            c2v_reg_343 <= 6'sd0;
            c2v_reg_344 <= 6'sd0;
            c2v_reg_345 <= 6'sd0;
            c2v_reg_346 <= 6'sd0;
            c2v_reg_347 <= 6'sd0;
            c2v_reg_348 <= 6'sd0;
            c2v_reg_349 <= 6'sd0;
            c2v_reg_350 <= 6'sd0;
            c2v_reg_351 <= 6'sd0;
        end else begin
            valid_out <= 1'b0;
            case (state)
                S_IDLE: begin
                    if (encode_en) begin
                        codeword_out    <= {parity_out, data_in};
                        data_out        <= 64'b0;
                        error_detected  <= 1'b0;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                    end else if (decode_en) begin
                        if (!init_has_error) begin
                            codeword_out    <= 128'b0;
                            data_out        <= codeword_in[63:0];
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
                            llr_reg_64 <= codeword_in[64] ? -7'sd6 : 7'sd6;
                            llr_reg_65 <= codeword_in[65] ? -7'sd6 : 7'sd6;
                            llr_reg_66 <= codeword_in[66] ? -7'sd6 : 7'sd6;
                            llr_reg_67 <= codeword_in[67] ? -7'sd6 : 7'sd6;
                            llr_reg_68 <= codeword_in[68] ? -7'sd6 : 7'sd6;
                            llr_reg_69 <= codeword_in[69] ? -7'sd6 : 7'sd6;
                            llr_reg_70 <= codeword_in[70] ? -7'sd6 : 7'sd6;
                            llr_reg_71 <= codeword_in[71] ? -7'sd6 : 7'sd6;
                            llr_reg_72 <= codeword_in[72] ? -7'sd6 : 7'sd6;
                            llr_reg_73 <= codeword_in[73] ? -7'sd6 : 7'sd6;
                            llr_reg_74 <= codeword_in[74] ? -7'sd6 : 7'sd6;
                            llr_reg_75 <= codeword_in[75] ? -7'sd6 : 7'sd6;
                            llr_reg_76 <= codeword_in[76] ? -7'sd6 : 7'sd6;
                            llr_reg_77 <= codeword_in[77] ? -7'sd6 : 7'sd6;
                            llr_reg_78 <= codeword_in[78] ? -7'sd6 : 7'sd6;
                            llr_reg_79 <= codeword_in[79] ? -7'sd6 : 7'sd6;
                            llr_reg_80 <= codeword_in[80] ? -7'sd6 : 7'sd6;
                            llr_reg_81 <= codeword_in[81] ? -7'sd6 : 7'sd6;
                            llr_reg_82 <= codeword_in[82] ? -7'sd6 : 7'sd6;
                            llr_reg_83 <= codeword_in[83] ? -7'sd6 : 7'sd6;
                            llr_reg_84 <= codeword_in[84] ? -7'sd6 : 7'sd6;
                            llr_reg_85 <= codeword_in[85] ? -7'sd6 : 7'sd6;
                            llr_reg_86 <= codeword_in[86] ? -7'sd6 : 7'sd6;
                            llr_reg_87 <= codeword_in[87] ? -7'sd6 : 7'sd6;
                            llr_reg_88 <= codeword_in[88] ? -7'sd6 : 7'sd6;
                            llr_reg_89 <= codeword_in[89] ? -7'sd6 : 7'sd6;
                            llr_reg_90 <= codeword_in[90] ? -7'sd6 : 7'sd6;
                            llr_reg_91 <= codeword_in[91] ? -7'sd6 : 7'sd6;
                            llr_reg_92 <= codeword_in[92] ? -7'sd6 : 7'sd6;
                            llr_reg_93 <= codeword_in[93] ? -7'sd6 : 7'sd6;
                            llr_reg_94 <= codeword_in[94] ? -7'sd6 : 7'sd6;
                            llr_reg_95 <= codeword_in[95] ? -7'sd6 : 7'sd6;
                            llr_reg_96 <= codeword_in[96] ? -7'sd6 : 7'sd6;
                            llr_reg_97 <= codeword_in[97] ? -7'sd6 : 7'sd6;
                            llr_reg_98 <= codeword_in[98] ? -7'sd6 : 7'sd6;
                            llr_reg_99 <= codeword_in[99] ? -7'sd6 : 7'sd6;
                            llr_reg_100 <= codeword_in[100] ? -7'sd6 : 7'sd6;
                            llr_reg_101 <= codeword_in[101] ? -7'sd6 : 7'sd6;
                            llr_reg_102 <= codeword_in[102] ? -7'sd6 : 7'sd6;
                            llr_reg_103 <= codeword_in[103] ? -7'sd6 : 7'sd6;
                            llr_reg_104 <= codeword_in[104] ? -7'sd6 : 7'sd6;
                            llr_reg_105 <= codeword_in[105] ? -7'sd6 : 7'sd6;
                            llr_reg_106 <= codeword_in[106] ? -7'sd6 : 7'sd6;
                            llr_reg_107 <= codeword_in[107] ? -7'sd6 : 7'sd6;
                            llr_reg_108 <= codeword_in[108] ? -7'sd6 : 7'sd6;
                            llr_reg_109 <= codeword_in[109] ? -7'sd6 : 7'sd6;
                            llr_reg_110 <= codeword_in[110] ? -7'sd6 : 7'sd6;
                            llr_reg_111 <= codeword_in[111] ? -7'sd6 : 7'sd6;
                            llr_reg_112 <= codeword_in[112] ? -7'sd6 : 7'sd6;
                            llr_reg_113 <= codeword_in[113] ? -7'sd6 : 7'sd6;
                            llr_reg_114 <= codeword_in[114] ? -7'sd6 : 7'sd6;
                            llr_reg_115 <= codeword_in[115] ? -7'sd6 : 7'sd6;
                            llr_reg_116 <= codeword_in[116] ? -7'sd6 : 7'sd6;
                            llr_reg_117 <= codeword_in[117] ? -7'sd6 : 7'sd6;
                            llr_reg_118 <= codeword_in[118] ? -7'sd6 : 7'sd6;
                            llr_reg_119 <= codeword_in[119] ? -7'sd6 : 7'sd6;
                            llr_reg_120 <= codeword_in[120] ? -7'sd6 : 7'sd6;
                            llr_reg_121 <= codeword_in[121] ? -7'sd6 : 7'sd6;
                            llr_reg_122 <= codeword_in[122] ? -7'sd6 : 7'sd6;
                            llr_reg_123 <= codeword_in[123] ? -7'sd6 : 7'sd6;
                            llr_reg_124 <= codeword_in[124] ? -7'sd6 : 7'sd6;
                            llr_reg_125 <= codeword_in[125] ? -7'sd6 : 7'sd6;
                            llr_reg_126 <= codeword_in[126] ? -7'sd6 : 7'sd6;
                            llr_reg_127 <= codeword_in[127] ? -7'sd6 : 7'sd6;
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
                            c2v_reg_176 <= 6'sd0;
                            c2v_reg_177 <= 6'sd0;
                            c2v_reg_178 <= 6'sd0;
                            c2v_reg_179 <= 6'sd0;
                            c2v_reg_180 <= 6'sd0;
                            c2v_reg_181 <= 6'sd0;
                            c2v_reg_182 <= 6'sd0;
                            c2v_reg_183 <= 6'sd0;
                            c2v_reg_184 <= 6'sd0;
                            c2v_reg_185 <= 6'sd0;
                            c2v_reg_186 <= 6'sd0;
                            c2v_reg_187 <= 6'sd0;
                            c2v_reg_188 <= 6'sd0;
                            c2v_reg_189 <= 6'sd0;
                            c2v_reg_190 <= 6'sd0;
                            c2v_reg_191 <= 6'sd0;
                            c2v_reg_192 <= 6'sd0;
                            c2v_reg_193 <= 6'sd0;
                            c2v_reg_194 <= 6'sd0;
                            c2v_reg_195 <= 6'sd0;
                            c2v_reg_196 <= 6'sd0;
                            c2v_reg_197 <= 6'sd0;
                            c2v_reg_198 <= 6'sd0;
                            c2v_reg_199 <= 6'sd0;
                            c2v_reg_200 <= 6'sd0;
                            c2v_reg_201 <= 6'sd0;
                            c2v_reg_202 <= 6'sd0;
                            c2v_reg_203 <= 6'sd0;
                            c2v_reg_204 <= 6'sd0;
                            c2v_reg_205 <= 6'sd0;
                            c2v_reg_206 <= 6'sd0;
                            c2v_reg_207 <= 6'sd0;
                            c2v_reg_208 <= 6'sd0;
                            c2v_reg_209 <= 6'sd0;
                            c2v_reg_210 <= 6'sd0;
                            c2v_reg_211 <= 6'sd0;
                            c2v_reg_212 <= 6'sd0;
                            c2v_reg_213 <= 6'sd0;
                            c2v_reg_214 <= 6'sd0;
                            c2v_reg_215 <= 6'sd0;
                            c2v_reg_216 <= 6'sd0;
                            c2v_reg_217 <= 6'sd0;
                            c2v_reg_218 <= 6'sd0;
                            c2v_reg_219 <= 6'sd0;
                            c2v_reg_220 <= 6'sd0;
                            c2v_reg_221 <= 6'sd0;
                            c2v_reg_222 <= 6'sd0;
                            c2v_reg_223 <= 6'sd0;
                            c2v_reg_224 <= 6'sd0;
                            c2v_reg_225 <= 6'sd0;
                            c2v_reg_226 <= 6'sd0;
                            c2v_reg_227 <= 6'sd0;
                            c2v_reg_228 <= 6'sd0;
                            c2v_reg_229 <= 6'sd0;
                            c2v_reg_230 <= 6'sd0;
                            c2v_reg_231 <= 6'sd0;
                            c2v_reg_232 <= 6'sd0;
                            c2v_reg_233 <= 6'sd0;
                            c2v_reg_234 <= 6'sd0;
                            c2v_reg_235 <= 6'sd0;
                            c2v_reg_236 <= 6'sd0;
                            c2v_reg_237 <= 6'sd0;
                            c2v_reg_238 <= 6'sd0;
                            c2v_reg_239 <= 6'sd0;
                            c2v_reg_240 <= 6'sd0;
                            c2v_reg_241 <= 6'sd0;
                            c2v_reg_242 <= 6'sd0;
                            c2v_reg_243 <= 6'sd0;
                            c2v_reg_244 <= 6'sd0;
                            c2v_reg_245 <= 6'sd0;
                            c2v_reg_246 <= 6'sd0;
                            c2v_reg_247 <= 6'sd0;
                            c2v_reg_248 <= 6'sd0;
                            c2v_reg_249 <= 6'sd0;
                            c2v_reg_250 <= 6'sd0;
                            c2v_reg_251 <= 6'sd0;
                            c2v_reg_252 <= 6'sd0;
                            c2v_reg_253 <= 6'sd0;
                            c2v_reg_254 <= 6'sd0;
                            c2v_reg_255 <= 6'sd0;
                            c2v_reg_256 <= 6'sd0;
                            c2v_reg_257 <= 6'sd0;
                            c2v_reg_258 <= 6'sd0;
                            c2v_reg_259 <= 6'sd0;
                            c2v_reg_260 <= 6'sd0;
                            c2v_reg_261 <= 6'sd0;
                            c2v_reg_262 <= 6'sd0;
                            c2v_reg_263 <= 6'sd0;
                            c2v_reg_264 <= 6'sd0;
                            c2v_reg_265 <= 6'sd0;
                            c2v_reg_266 <= 6'sd0;
                            c2v_reg_267 <= 6'sd0;
                            c2v_reg_268 <= 6'sd0;
                            c2v_reg_269 <= 6'sd0;
                            c2v_reg_270 <= 6'sd0;
                            c2v_reg_271 <= 6'sd0;
                            c2v_reg_272 <= 6'sd0;
                            c2v_reg_273 <= 6'sd0;
                            c2v_reg_274 <= 6'sd0;
                            c2v_reg_275 <= 6'sd0;
                            c2v_reg_276 <= 6'sd0;
                            c2v_reg_277 <= 6'sd0;
                            c2v_reg_278 <= 6'sd0;
                            c2v_reg_279 <= 6'sd0;
                            c2v_reg_280 <= 6'sd0;
                            c2v_reg_281 <= 6'sd0;
                            c2v_reg_282 <= 6'sd0;
                            c2v_reg_283 <= 6'sd0;
                            c2v_reg_284 <= 6'sd0;
                            c2v_reg_285 <= 6'sd0;
                            c2v_reg_286 <= 6'sd0;
                            c2v_reg_287 <= 6'sd0;
                            c2v_reg_288 <= 6'sd0;
                            c2v_reg_289 <= 6'sd0;
                            c2v_reg_290 <= 6'sd0;
                            c2v_reg_291 <= 6'sd0;
                            c2v_reg_292 <= 6'sd0;
                            c2v_reg_293 <= 6'sd0;
                            c2v_reg_294 <= 6'sd0;
                            c2v_reg_295 <= 6'sd0;
                            c2v_reg_296 <= 6'sd0;
                            c2v_reg_297 <= 6'sd0;
                            c2v_reg_298 <= 6'sd0;
                            c2v_reg_299 <= 6'sd0;
                            c2v_reg_300 <= 6'sd0;
                            c2v_reg_301 <= 6'sd0;
                            c2v_reg_302 <= 6'sd0;
                            c2v_reg_303 <= 6'sd0;
                            c2v_reg_304 <= 6'sd0;
                            c2v_reg_305 <= 6'sd0;
                            c2v_reg_306 <= 6'sd0;
                            c2v_reg_307 <= 6'sd0;
                            c2v_reg_308 <= 6'sd0;
                            c2v_reg_309 <= 6'sd0;
                            c2v_reg_310 <= 6'sd0;
                            c2v_reg_311 <= 6'sd0;
                            c2v_reg_312 <= 6'sd0;
                            c2v_reg_313 <= 6'sd0;
                            c2v_reg_314 <= 6'sd0;
                            c2v_reg_315 <= 6'sd0;
                            c2v_reg_316 <= 6'sd0;
                            c2v_reg_317 <= 6'sd0;
                            c2v_reg_318 <= 6'sd0;
                            c2v_reg_319 <= 6'sd0;
                            c2v_reg_320 <= 6'sd0;
                            c2v_reg_321 <= 6'sd0;
                            c2v_reg_322 <= 6'sd0;
                            c2v_reg_323 <= 6'sd0;
                            c2v_reg_324 <= 6'sd0;
                            c2v_reg_325 <= 6'sd0;
                            c2v_reg_326 <= 6'sd0;
                            c2v_reg_327 <= 6'sd0;
                            c2v_reg_328 <= 6'sd0;
                            c2v_reg_329 <= 6'sd0;
                            c2v_reg_330 <= 6'sd0;
                            c2v_reg_331 <= 6'sd0;
                            c2v_reg_332 <= 6'sd0;
                            c2v_reg_333 <= 6'sd0;
                            c2v_reg_334 <= 6'sd0;
                            c2v_reg_335 <= 6'sd0;
                            c2v_reg_336 <= 6'sd0;
                            c2v_reg_337 <= 6'sd0;
                            c2v_reg_338 <= 6'sd0;
                            c2v_reg_339 <= 6'sd0;
                            c2v_reg_340 <= 6'sd0;
                            c2v_reg_341 <= 6'sd0;
                            c2v_reg_342 <= 6'sd0;
                            c2v_reg_343 <= 6'sd0;
                            c2v_reg_344 <= 6'sd0;
                            c2v_reg_345 <= 6'sd0;
                            c2v_reg_346 <= 6'sd0;
                            c2v_reg_347 <= 6'sd0;
                            c2v_reg_348 <= 6'sd0;
                            c2v_reg_349 <= 6'sd0;
                            c2v_reg_350 <= 6'sd0;
                            c2v_reg_351 <= 6'sd0;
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
                    llr_reg_64 <= next_llr_64;
                    llr_reg_65 <= next_llr_65;
                    llr_reg_66 <= next_llr_66;
                    llr_reg_67 <= next_llr_67;
                    llr_reg_68 <= next_llr_68;
                    llr_reg_69 <= next_llr_69;
                    llr_reg_70 <= next_llr_70;
                    llr_reg_71 <= next_llr_71;
                    llr_reg_72 <= next_llr_72;
                    llr_reg_73 <= next_llr_73;
                    llr_reg_74 <= next_llr_74;
                    llr_reg_75 <= next_llr_75;
                    llr_reg_76 <= next_llr_76;
                    llr_reg_77 <= next_llr_77;
                    llr_reg_78 <= next_llr_78;
                    llr_reg_79 <= next_llr_79;
                    llr_reg_80 <= next_llr_80;
                    llr_reg_81 <= next_llr_81;
                    llr_reg_82 <= next_llr_82;
                    llr_reg_83 <= next_llr_83;
                    llr_reg_84 <= next_llr_84;
                    llr_reg_85 <= next_llr_85;
                    llr_reg_86 <= next_llr_86;
                    llr_reg_87 <= next_llr_87;
                    llr_reg_88 <= next_llr_88;
                    llr_reg_89 <= next_llr_89;
                    llr_reg_90 <= next_llr_90;
                    llr_reg_91 <= next_llr_91;
                    llr_reg_92 <= next_llr_92;
                    llr_reg_93 <= next_llr_93;
                    llr_reg_94 <= next_llr_94;
                    llr_reg_95 <= next_llr_95;
                    llr_reg_96 <= next_llr_96;
                    llr_reg_97 <= next_llr_97;
                    llr_reg_98 <= next_llr_98;
                    llr_reg_99 <= next_llr_99;
                    llr_reg_100 <= next_llr_100;
                    llr_reg_101 <= next_llr_101;
                    llr_reg_102 <= next_llr_102;
                    llr_reg_103 <= next_llr_103;
                    llr_reg_104 <= next_llr_104;
                    llr_reg_105 <= next_llr_105;
                    llr_reg_106 <= next_llr_106;
                    llr_reg_107 <= next_llr_107;
                    llr_reg_108 <= next_llr_108;
                    llr_reg_109 <= next_llr_109;
                    llr_reg_110 <= next_llr_110;
                    llr_reg_111 <= next_llr_111;
                    llr_reg_112 <= next_llr_112;
                    llr_reg_113 <= next_llr_113;
                    llr_reg_114 <= next_llr_114;
                    llr_reg_115 <= next_llr_115;
                    llr_reg_116 <= next_llr_116;
                    llr_reg_117 <= next_llr_117;
                    llr_reg_118 <= next_llr_118;
                    llr_reg_119 <= next_llr_119;
                    llr_reg_120 <= next_llr_120;
                    llr_reg_121 <= next_llr_121;
                    llr_reg_122 <= next_llr_122;
                    llr_reg_123 <= next_llr_123;
                    llr_reg_124 <= next_llr_124;
                    llr_reg_125 <= next_llr_125;
                    llr_reg_126 <= next_llr_126;
                    llr_reg_127 <= next_llr_127;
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
                    if (layer_idx == 2'd0) c2v_reg_40 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_41 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_42 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_43 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_44 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_45 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_46 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_47 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_48 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_49 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_50 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_51 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_52 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_53 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_54 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_55 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_56 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_57 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_58 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_59 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_60 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_61 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_62 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_63 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_64 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_65 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_66 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_67 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_68 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_69 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_70 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_71 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_72 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_73 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_74 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_75 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_76 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_77 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_78 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_79 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_80 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_81 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_82 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_83 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_84 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_85 <= slot_0_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_86 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_87 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_88 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_89 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_90 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_91 <= slot_1_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_92 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_93 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_94 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_95 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_96 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_97 <= slot_2_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_98 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_99 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_100 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_101 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_102 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_103 <= slot_3_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_104 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_105 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_106 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_107 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_108 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_109 <= slot_4_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_110 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_111 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_112 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_113 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_114 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_115 <= slot_5_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_116 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_117 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_118 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_119 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_120 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_121 <= slot_6_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_122 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_123 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_124 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_125 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_126 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_127 <= slot_7_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_128 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_129 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_130 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_131 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_132 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_133 <= slot_8_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_134 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_135 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_136 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_137 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_138 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_139 <= slot_9_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_140 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_141 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_142 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_143 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_144 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_145 <= slot_10_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_146 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_147 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_148 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_149 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_150 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_151 <= slot_11_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_152 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_153 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_154 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_155 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_156 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_157 <= slot_12_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_158 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_159 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_160 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_161 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_162 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_163 <= slot_13_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_164 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_165 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_166 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_167 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_168 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_169 <= slot_14_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_170 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_171 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_172 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_173 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_174 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_175 <= slot_15_out_c2v_5;
                    if (layer_idx == 2'd2) c2v_reg_176 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_177 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_178 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_179 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_180 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_181 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_182 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_183 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_184 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_185 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_186 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_187 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_188 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_189 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_190 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_191 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_192 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_193 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_194 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_195 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_196 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_197 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_198 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_199 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_200 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_201 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_202 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_203 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_204 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_205 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_206 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_207 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_208 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_209 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_210 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_211 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_212 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_213 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_214 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_215 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_216 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_217 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_218 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_219 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_220 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_221 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_222 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_223 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_224 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_225 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_226 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_227 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_228 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_229 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_230 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_231 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_232 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_233 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_234 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_235 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_236 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_237 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_238 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_239 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_240 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_241 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_242 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_243 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_244 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_245 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_246 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_247 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_248 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_249 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_250 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_251 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_252 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_253 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_254 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_255 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_256 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_257 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_258 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_259 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_260 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_261 <= slot_0_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_262 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_263 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_264 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_265 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_266 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_267 <= slot_1_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_268 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_269 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_270 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_271 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_272 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_273 <= slot_2_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_274 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_275 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_276 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_277 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_278 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_279 <= slot_3_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_280 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_281 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_282 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_283 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_284 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_285 <= slot_4_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_286 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_287 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_288 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_289 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_290 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_291 <= slot_5_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_292 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_293 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_294 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_295 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_296 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_297 <= slot_6_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_298 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_299 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_300 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_301 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_302 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_303 <= slot_7_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_304 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_305 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_306 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_307 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_308 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_309 <= slot_8_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_310 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_311 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_312 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_313 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_314 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_315 <= slot_9_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_316 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_317 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_318 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_319 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_320 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_321 <= slot_10_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_322 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_323 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_324 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_325 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_326 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_327 <= slot_11_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_328 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_329 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_330 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_331 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_332 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_333 <= slot_12_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_334 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_335 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_336 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_337 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_338 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_339 <= slot_13_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_340 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_341 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_342 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_343 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_344 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_345 <= slot_14_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_346 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_347 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_348 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_349 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_350 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_351 <= slot_15_out_c2v_5;
                    if (!next_has_error) begin
                        codeword_out <= 128'b0;
                        if ((diff_weight >= 8'd1) && (diff_weight <= T_ACCEPT)) begin
                            data_out        <= next_hard[63:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b1;
                        end else begin
                            data_out        <= rx_reg[63:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b0;
                        end
                        valid_out <= 1'b1;
                        state     <= S_IDLE;
                    end else if ((layer_idx == MAX_LAYER) && (sweep_idx == MAX_SWEEP)) begin
                        codeword_out    <= 128'b0;
                        data_out        <= rx_reg[63:0];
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
