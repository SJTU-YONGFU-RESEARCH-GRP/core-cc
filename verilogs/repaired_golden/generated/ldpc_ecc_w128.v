// Repaired Rate-1/2 Structured/QC-LDPC codec for DATA_WIDTH=128 (N=256, K=128)
// Algorithm: Layered Normalized Min-Sum (3/4), max_sweeps=10, l_ch=6, t_accept=10
// Regenerate: /usr/bin/python3 src/generate_ldpc_repaired_verilog.py

module ldpc_ecc_w128 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [127:0]    data_in,
    input  wire [255:0]    codeword_in,
    output reg  [255:0]    codeword_out,
    output reg  [127:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [0:0] S_IDLE = 1'b0, S_LAYER = 1'b1;
    localparam [1:0] MAX_LAYER = 2'd3;
    localparam [3:0] MAX_SWEEP = 4'd9;
    localparam [8:0] T_ACCEPT  = 9'd10;

    // Systematic Encoder: G = [I_K | P^T]
    wire [127:0] parity_out;
    assign parity_out[0] = data_in[2] ^ data_in[5] ^ data_in[26] ^ data_in[33] ^ data_in[49] ^ data_in[63] ^ data_in[66] ^ data_in[83] ^ data_in[88] ^ data_in[117] ^ data_in[121] ^ data_in[122] ^ data_in[126];
    assign parity_out[1] = data_in[3] ^ data_in[6] ^ data_in[27] ^ data_in[32] ^ data_in[34] ^ data_in[50] ^ data_in[67] ^ data_in[84] ^ data_in[89] ^ data_in[118] ^ data_in[122] ^ data_in[123] ^ data_in[127];
    assign parity_out[2] = data_in[4] ^ data_in[7] ^ data_in[28] ^ data_in[33] ^ data_in[35] ^ data_in[51] ^ data_in[68] ^ data_in[85] ^ data_in[90] ^ data_in[96] ^ data_in[119] ^ data_in[123] ^ data_in[124];
    assign parity_out[3] = data_in[5] ^ data_in[8] ^ data_in[29] ^ data_in[34] ^ data_in[36] ^ data_in[52] ^ data_in[69] ^ data_in[86] ^ data_in[91] ^ data_in[97] ^ data_in[120] ^ data_in[124] ^ data_in[125];
    assign parity_out[4] = data_in[6] ^ data_in[9] ^ data_in[30] ^ data_in[35] ^ data_in[37] ^ data_in[53] ^ data_in[70] ^ data_in[87] ^ data_in[92] ^ data_in[98] ^ data_in[121] ^ data_in[125] ^ data_in[126];
    assign parity_out[5] = data_in[7] ^ data_in[10] ^ data_in[31] ^ data_in[36] ^ data_in[38] ^ data_in[54] ^ data_in[71] ^ data_in[88] ^ data_in[93] ^ data_in[99] ^ data_in[122] ^ data_in[126] ^ data_in[127];
    assign parity_out[6] = data_in[0] ^ data_in[8] ^ data_in[11] ^ data_in[37] ^ data_in[39] ^ data_in[55] ^ data_in[72] ^ data_in[89] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[123] ^ data_in[127];
    assign parity_out[7] = data_in[1] ^ data_in[9] ^ data_in[12] ^ data_in[38] ^ data_in[40] ^ data_in[56] ^ data_in[73] ^ data_in[90] ^ data_in[95] ^ data_in[96] ^ data_in[97] ^ data_in[101] ^ data_in[124];
    assign parity_out[8] = data_in[2] ^ data_in[10] ^ data_in[13] ^ data_in[39] ^ data_in[41] ^ data_in[57] ^ data_in[64] ^ data_in[74] ^ data_in[91] ^ data_in[97] ^ data_in[98] ^ data_in[102] ^ data_in[125];
    assign parity_out[9] = data_in[3] ^ data_in[11] ^ data_in[14] ^ data_in[40] ^ data_in[42] ^ data_in[58] ^ data_in[65] ^ data_in[75] ^ data_in[92] ^ data_in[98] ^ data_in[99] ^ data_in[103] ^ data_in[126];
    assign parity_out[10] = data_in[4] ^ data_in[12] ^ data_in[15] ^ data_in[41] ^ data_in[43] ^ data_in[59] ^ data_in[66] ^ data_in[76] ^ data_in[93] ^ data_in[99] ^ data_in[100] ^ data_in[104] ^ data_in[127];
    assign parity_out[11] = data_in[5] ^ data_in[13] ^ data_in[16] ^ data_in[42] ^ data_in[44] ^ data_in[60] ^ data_in[67] ^ data_in[77] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[101] ^ data_in[105];
    assign parity_out[12] = data_in[6] ^ data_in[14] ^ data_in[17] ^ data_in[43] ^ data_in[45] ^ data_in[61] ^ data_in[68] ^ data_in[78] ^ data_in[95] ^ data_in[97] ^ data_in[101] ^ data_in[102] ^ data_in[106];
    assign parity_out[13] = data_in[7] ^ data_in[15] ^ data_in[18] ^ data_in[44] ^ data_in[46] ^ data_in[62] ^ data_in[64] ^ data_in[69] ^ data_in[79] ^ data_in[98] ^ data_in[102] ^ data_in[103] ^ data_in[107];
    assign parity_out[14] = data_in[8] ^ data_in[16] ^ data_in[19] ^ data_in[45] ^ data_in[47] ^ data_in[63] ^ data_in[65] ^ data_in[70] ^ data_in[80] ^ data_in[99] ^ data_in[103] ^ data_in[104] ^ data_in[108];
    assign parity_out[15] = data_in[9] ^ data_in[17] ^ data_in[20] ^ data_in[32] ^ data_in[46] ^ data_in[48] ^ data_in[66] ^ data_in[71] ^ data_in[81] ^ data_in[100] ^ data_in[104] ^ data_in[105] ^ data_in[109];
    assign parity_out[16] = data_in[10] ^ data_in[18] ^ data_in[21] ^ data_in[33] ^ data_in[47] ^ data_in[49] ^ data_in[67] ^ data_in[72] ^ data_in[82] ^ data_in[101] ^ data_in[105] ^ data_in[106] ^ data_in[110];
    assign parity_out[17] = data_in[11] ^ data_in[19] ^ data_in[22] ^ data_in[34] ^ data_in[48] ^ data_in[50] ^ data_in[68] ^ data_in[73] ^ data_in[83] ^ data_in[102] ^ data_in[106] ^ data_in[107] ^ data_in[111];
    assign parity_out[18] = data_in[12] ^ data_in[20] ^ data_in[23] ^ data_in[35] ^ data_in[49] ^ data_in[51] ^ data_in[69] ^ data_in[74] ^ data_in[84] ^ data_in[103] ^ data_in[107] ^ data_in[108] ^ data_in[112];
    assign parity_out[19] = data_in[13] ^ data_in[21] ^ data_in[24] ^ data_in[36] ^ data_in[50] ^ data_in[52] ^ data_in[70] ^ data_in[75] ^ data_in[85] ^ data_in[104] ^ data_in[108] ^ data_in[109] ^ data_in[113];
    assign parity_out[20] = data_in[14] ^ data_in[22] ^ data_in[25] ^ data_in[37] ^ data_in[51] ^ data_in[53] ^ data_in[71] ^ data_in[76] ^ data_in[86] ^ data_in[105] ^ data_in[109] ^ data_in[110] ^ data_in[114];
    assign parity_out[21] = data_in[15] ^ data_in[23] ^ data_in[26] ^ data_in[38] ^ data_in[52] ^ data_in[54] ^ data_in[72] ^ data_in[77] ^ data_in[87] ^ data_in[106] ^ data_in[110] ^ data_in[111] ^ data_in[115];
    assign parity_out[22] = data_in[16] ^ data_in[24] ^ data_in[27] ^ data_in[39] ^ data_in[53] ^ data_in[55] ^ data_in[73] ^ data_in[78] ^ data_in[88] ^ data_in[107] ^ data_in[111] ^ data_in[112] ^ data_in[116];
    assign parity_out[23] = data_in[17] ^ data_in[25] ^ data_in[28] ^ data_in[40] ^ data_in[54] ^ data_in[56] ^ data_in[74] ^ data_in[79] ^ data_in[89] ^ data_in[108] ^ data_in[112] ^ data_in[113] ^ data_in[117];
    assign parity_out[24] = data_in[18] ^ data_in[26] ^ data_in[29] ^ data_in[41] ^ data_in[55] ^ data_in[57] ^ data_in[75] ^ data_in[80] ^ data_in[90] ^ data_in[109] ^ data_in[113] ^ data_in[114] ^ data_in[118];
    assign parity_out[25] = data_in[19] ^ data_in[27] ^ data_in[30] ^ data_in[42] ^ data_in[56] ^ data_in[58] ^ data_in[76] ^ data_in[81] ^ data_in[91] ^ data_in[110] ^ data_in[114] ^ data_in[115] ^ data_in[119];
    assign parity_out[26] = data_in[20] ^ data_in[28] ^ data_in[31] ^ data_in[43] ^ data_in[57] ^ data_in[59] ^ data_in[77] ^ data_in[82] ^ data_in[92] ^ data_in[111] ^ data_in[115] ^ data_in[116] ^ data_in[120];
    assign parity_out[27] = data_in[0] ^ data_in[21] ^ data_in[29] ^ data_in[44] ^ data_in[58] ^ data_in[60] ^ data_in[78] ^ data_in[83] ^ data_in[93] ^ data_in[112] ^ data_in[116] ^ data_in[117] ^ data_in[121];
    assign parity_out[28] = data_in[1] ^ data_in[22] ^ data_in[30] ^ data_in[45] ^ data_in[59] ^ data_in[61] ^ data_in[79] ^ data_in[84] ^ data_in[94] ^ data_in[113] ^ data_in[117] ^ data_in[118] ^ data_in[122];
    assign parity_out[29] = data_in[2] ^ data_in[23] ^ data_in[31] ^ data_in[46] ^ data_in[60] ^ data_in[62] ^ data_in[80] ^ data_in[85] ^ data_in[95] ^ data_in[114] ^ data_in[118] ^ data_in[119] ^ data_in[123];
    assign parity_out[30] = data_in[0] ^ data_in[3] ^ data_in[24] ^ data_in[47] ^ data_in[61] ^ data_in[63] ^ data_in[64] ^ data_in[81] ^ data_in[86] ^ data_in[115] ^ data_in[119] ^ data_in[120] ^ data_in[124];
    assign parity_out[31] = data_in[1] ^ data_in[4] ^ data_in[25] ^ data_in[32] ^ data_in[48] ^ data_in[62] ^ data_in[65] ^ data_in[82] ^ data_in[87] ^ data_in[116] ^ data_in[120] ^ data_in[121] ^ data_in[125];
    assign parity_out[32] = data_in[2] ^ data_in[5] ^ data_in[9] ^ data_in[26] ^ data_in[33] ^ data_in[38] ^ data_in[49] ^ data_in[63] ^ data_in[66] ^ data_in[83] ^ data_in[88] ^ data_in[90] ^ data_in[96] ^ data_in[117] ^ data_in[121] ^ data_in[122] ^ data_in[126];
    assign parity_out[33] = data_in[3] ^ data_in[6] ^ data_in[10] ^ data_in[27] ^ data_in[32] ^ data_in[34] ^ data_in[39] ^ data_in[50] ^ data_in[67] ^ data_in[84] ^ data_in[89] ^ data_in[91] ^ data_in[97] ^ data_in[118] ^ data_in[122] ^ data_in[123] ^ data_in[127];
    assign parity_out[34] = data_in[4] ^ data_in[7] ^ data_in[11] ^ data_in[28] ^ data_in[33] ^ data_in[35] ^ data_in[40] ^ data_in[51] ^ data_in[68] ^ data_in[85] ^ data_in[90] ^ data_in[92] ^ data_in[96] ^ data_in[98] ^ data_in[119] ^ data_in[123] ^ data_in[124];
    assign parity_out[35] = data_in[5] ^ data_in[8] ^ data_in[12] ^ data_in[29] ^ data_in[34] ^ data_in[36] ^ data_in[41] ^ data_in[52] ^ data_in[69] ^ data_in[86] ^ data_in[91] ^ data_in[93] ^ data_in[97] ^ data_in[99] ^ data_in[120] ^ data_in[124] ^ data_in[125];
    assign parity_out[36] = data_in[6] ^ data_in[9] ^ data_in[13] ^ data_in[30] ^ data_in[35] ^ data_in[37] ^ data_in[42] ^ data_in[53] ^ data_in[70] ^ data_in[87] ^ data_in[92] ^ data_in[94] ^ data_in[98] ^ data_in[100] ^ data_in[121] ^ data_in[125] ^ data_in[126];
    assign parity_out[37] = data_in[7] ^ data_in[10] ^ data_in[14] ^ data_in[31] ^ data_in[36] ^ data_in[38] ^ data_in[43] ^ data_in[54] ^ data_in[71] ^ data_in[88] ^ data_in[93] ^ data_in[95] ^ data_in[99] ^ data_in[101] ^ data_in[122] ^ data_in[126] ^ data_in[127];
    assign parity_out[38] = data_in[0] ^ data_in[8] ^ data_in[11] ^ data_in[15] ^ data_in[37] ^ data_in[39] ^ data_in[44] ^ data_in[55] ^ data_in[64] ^ data_in[72] ^ data_in[89] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[102] ^ data_in[123] ^ data_in[127];
    assign parity_out[39] = data_in[1] ^ data_in[9] ^ data_in[12] ^ data_in[16] ^ data_in[38] ^ data_in[40] ^ data_in[45] ^ data_in[56] ^ data_in[65] ^ data_in[73] ^ data_in[90] ^ data_in[95] ^ data_in[96] ^ data_in[97] ^ data_in[101] ^ data_in[103] ^ data_in[124];
    assign parity_out[40] = data_in[2] ^ data_in[10] ^ data_in[13] ^ data_in[17] ^ data_in[39] ^ data_in[41] ^ data_in[46] ^ data_in[57] ^ data_in[64] ^ data_in[66] ^ data_in[74] ^ data_in[91] ^ data_in[97] ^ data_in[98] ^ data_in[102] ^ data_in[104] ^ data_in[125];
    assign parity_out[41] = data_in[3] ^ data_in[11] ^ data_in[14] ^ data_in[18] ^ data_in[40] ^ data_in[42] ^ data_in[47] ^ data_in[58] ^ data_in[65] ^ data_in[67] ^ data_in[75] ^ data_in[92] ^ data_in[98] ^ data_in[99] ^ data_in[103] ^ data_in[105] ^ data_in[126];
    assign parity_out[42] = data_in[4] ^ data_in[12] ^ data_in[15] ^ data_in[19] ^ data_in[41] ^ data_in[43] ^ data_in[48] ^ data_in[59] ^ data_in[66] ^ data_in[68] ^ data_in[76] ^ data_in[93] ^ data_in[99] ^ data_in[100] ^ data_in[104] ^ data_in[106] ^ data_in[127];
    assign parity_out[43] = data_in[5] ^ data_in[13] ^ data_in[16] ^ data_in[20] ^ data_in[42] ^ data_in[44] ^ data_in[49] ^ data_in[60] ^ data_in[67] ^ data_in[69] ^ data_in[77] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[101] ^ data_in[105] ^ data_in[107];
    assign parity_out[44] = data_in[6] ^ data_in[14] ^ data_in[17] ^ data_in[21] ^ data_in[43] ^ data_in[45] ^ data_in[50] ^ data_in[61] ^ data_in[68] ^ data_in[70] ^ data_in[78] ^ data_in[95] ^ data_in[97] ^ data_in[101] ^ data_in[102] ^ data_in[106] ^ data_in[108];
    assign parity_out[45] = data_in[7] ^ data_in[15] ^ data_in[18] ^ data_in[22] ^ data_in[44] ^ data_in[46] ^ data_in[51] ^ data_in[62] ^ data_in[64] ^ data_in[69] ^ data_in[71] ^ data_in[79] ^ data_in[98] ^ data_in[102] ^ data_in[103] ^ data_in[107] ^ data_in[109];
    assign parity_out[46] = data_in[8] ^ data_in[16] ^ data_in[19] ^ data_in[23] ^ data_in[45] ^ data_in[47] ^ data_in[52] ^ data_in[63] ^ data_in[65] ^ data_in[70] ^ data_in[72] ^ data_in[80] ^ data_in[99] ^ data_in[103] ^ data_in[104] ^ data_in[108] ^ data_in[110];
    assign parity_out[47] = data_in[9] ^ data_in[17] ^ data_in[20] ^ data_in[24] ^ data_in[32] ^ data_in[46] ^ data_in[48] ^ data_in[53] ^ data_in[66] ^ data_in[71] ^ data_in[73] ^ data_in[81] ^ data_in[100] ^ data_in[104] ^ data_in[105] ^ data_in[109] ^ data_in[111];
    assign parity_out[48] = data_in[10] ^ data_in[18] ^ data_in[21] ^ data_in[25] ^ data_in[33] ^ data_in[47] ^ data_in[49] ^ data_in[54] ^ data_in[67] ^ data_in[72] ^ data_in[74] ^ data_in[82] ^ data_in[101] ^ data_in[105] ^ data_in[106] ^ data_in[110] ^ data_in[112];
    assign parity_out[49] = data_in[11] ^ data_in[19] ^ data_in[22] ^ data_in[26] ^ data_in[34] ^ data_in[48] ^ data_in[50] ^ data_in[55] ^ data_in[68] ^ data_in[73] ^ data_in[75] ^ data_in[83] ^ data_in[102] ^ data_in[106] ^ data_in[107] ^ data_in[111] ^ data_in[113];
    assign parity_out[50] = data_in[12] ^ data_in[20] ^ data_in[23] ^ data_in[27] ^ data_in[35] ^ data_in[49] ^ data_in[51] ^ data_in[56] ^ data_in[69] ^ data_in[74] ^ data_in[76] ^ data_in[84] ^ data_in[103] ^ data_in[107] ^ data_in[108] ^ data_in[112] ^ data_in[114];
    assign parity_out[51] = data_in[13] ^ data_in[21] ^ data_in[24] ^ data_in[28] ^ data_in[36] ^ data_in[50] ^ data_in[52] ^ data_in[57] ^ data_in[70] ^ data_in[75] ^ data_in[77] ^ data_in[85] ^ data_in[104] ^ data_in[108] ^ data_in[109] ^ data_in[113] ^ data_in[115];
    assign parity_out[52] = data_in[14] ^ data_in[22] ^ data_in[25] ^ data_in[29] ^ data_in[37] ^ data_in[51] ^ data_in[53] ^ data_in[58] ^ data_in[71] ^ data_in[76] ^ data_in[78] ^ data_in[86] ^ data_in[105] ^ data_in[109] ^ data_in[110] ^ data_in[114] ^ data_in[116];
    assign parity_out[53] = data_in[15] ^ data_in[23] ^ data_in[26] ^ data_in[30] ^ data_in[38] ^ data_in[52] ^ data_in[54] ^ data_in[59] ^ data_in[72] ^ data_in[77] ^ data_in[79] ^ data_in[87] ^ data_in[106] ^ data_in[110] ^ data_in[111] ^ data_in[115] ^ data_in[117];
    assign parity_out[54] = data_in[16] ^ data_in[24] ^ data_in[27] ^ data_in[31] ^ data_in[39] ^ data_in[53] ^ data_in[55] ^ data_in[60] ^ data_in[73] ^ data_in[78] ^ data_in[80] ^ data_in[88] ^ data_in[107] ^ data_in[111] ^ data_in[112] ^ data_in[116] ^ data_in[118];
    assign parity_out[55] = data_in[0] ^ data_in[17] ^ data_in[25] ^ data_in[28] ^ data_in[40] ^ data_in[54] ^ data_in[56] ^ data_in[61] ^ data_in[74] ^ data_in[79] ^ data_in[81] ^ data_in[89] ^ data_in[108] ^ data_in[112] ^ data_in[113] ^ data_in[117] ^ data_in[119];
    assign parity_out[56] = data_in[1] ^ data_in[18] ^ data_in[26] ^ data_in[29] ^ data_in[41] ^ data_in[55] ^ data_in[57] ^ data_in[62] ^ data_in[75] ^ data_in[80] ^ data_in[82] ^ data_in[90] ^ data_in[109] ^ data_in[113] ^ data_in[114] ^ data_in[118] ^ data_in[120];
    assign parity_out[57] = data_in[2] ^ data_in[19] ^ data_in[27] ^ data_in[30] ^ data_in[42] ^ data_in[56] ^ data_in[58] ^ data_in[63] ^ data_in[76] ^ data_in[81] ^ data_in[83] ^ data_in[91] ^ data_in[110] ^ data_in[114] ^ data_in[115] ^ data_in[119] ^ data_in[121];
    assign parity_out[58] = data_in[3] ^ data_in[20] ^ data_in[28] ^ data_in[31] ^ data_in[32] ^ data_in[43] ^ data_in[57] ^ data_in[59] ^ data_in[77] ^ data_in[82] ^ data_in[84] ^ data_in[92] ^ data_in[111] ^ data_in[115] ^ data_in[116] ^ data_in[120] ^ data_in[122];
    assign parity_out[59] = data_in[0] ^ data_in[4] ^ data_in[21] ^ data_in[29] ^ data_in[33] ^ data_in[44] ^ data_in[58] ^ data_in[60] ^ data_in[78] ^ data_in[83] ^ data_in[85] ^ data_in[93] ^ data_in[112] ^ data_in[116] ^ data_in[117] ^ data_in[121] ^ data_in[123];
    assign parity_out[60] = data_in[1] ^ data_in[5] ^ data_in[22] ^ data_in[30] ^ data_in[34] ^ data_in[45] ^ data_in[59] ^ data_in[61] ^ data_in[79] ^ data_in[84] ^ data_in[86] ^ data_in[94] ^ data_in[113] ^ data_in[117] ^ data_in[118] ^ data_in[122] ^ data_in[124];
    assign parity_out[61] = data_in[2] ^ data_in[6] ^ data_in[23] ^ data_in[31] ^ data_in[35] ^ data_in[46] ^ data_in[60] ^ data_in[62] ^ data_in[80] ^ data_in[85] ^ data_in[87] ^ data_in[95] ^ data_in[114] ^ data_in[118] ^ data_in[119] ^ data_in[123] ^ data_in[125];
    assign parity_out[62] = data_in[0] ^ data_in[3] ^ data_in[7] ^ data_in[24] ^ data_in[36] ^ data_in[47] ^ data_in[61] ^ data_in[63] ^ data_in[64] ^ data_in[81] ^ data_in[86] ^ data_in[88] ^ data_in[115] ^ data_in[119] ^ data_in[120] ^ data_in[124] ^ data_in[126];
    assign parity_out[63] = data_in[1] ^ data_in[4] ^ data_in[8] ^ data_in[25] ^ data_in[32] ^ data_in[37] ^ data_in[48] ^ data_in[62] ^ data_in[65] ^ data_in[82] ^ data_in[87] ^ data_in[89] ^ data_in[116] ^ data_in[120] ^ data_in[121] ^ data_in[125] ^ data_in[127];
    assign parity_out[64] = data_in[2] ^ data_in[5] ^ data_in[9] ^ data_in[12] ^ data_in[26] ^ data_in[33] ^ data_in[38] ^ data_in[40] ^ data_in[49] ^ data_in[63] ^ data_in[66] ^ data_in[83] ^ data_in[88] ^ data_in[90] ^ data_in[96] ^ data_in[101] ^ data_in[117] ^ data_in[121] ^ data_in[122] ^ data_in[126];
    assign parity_out[65] = data_in[3] ^ data_in[6] ^ data_in[10] ^ data_in[13] ^ data_in[27] ^ data_in[32] ^ data_in[34] ^ data_in[39] ^ data_in[41] ^ data_in[50] ^ data_in[67] ^ data_in[84] ^ data_in[89] ^ data_in[91] ^ data_in[97] ^ data_in[102] ^ data_in[118] ^ data_in[122] ^ data_in[123] ^ data_in[127];
    assign parity_out[66] = data_in[4] ^ data_in[7] ^ data_in[11] ^ data_in[14] ^ data_in[28] ^ data_in[33] ^ data_in[35] ^ data_in[40] ^ data_in[42] ^ data_in[51] ^ data_in[68] ^ data_in[85] ^ data_in[90] ^ data_in[92] ^ data_in[96] ^ data_in[98] ^ data_in[103] ^ data_in[119] ^ data_in[123] ^ data_in[124];
    assign parity_out[67] = data_in[5] ^ data_in[8] ^ data_in[12] ^ data_in[15] ^ data_in[29] ^ data_in[34] ^ data_in[36] ^ data_in[41] ^ data_in[43] ^ data_in[52] ^ data_in[69] ^ data_in[86] ^ data_in[91] ^ data_in[93] ^ data_in[97] ^ data_in[99] ^ data_in[104] ^ data_in[120] ^ data_in[124] ^ data_in[125];
    assign parity_out[68] = data_in[6] ^ data_in[9] ^ data_in[13] ^ data_in[16] ^ data_in[30] ^ data_in[35] ^ data_in[37] ^ data_in[42] ^ data_in[44] ^ data_in[53] ^ data_in[70] ^ data_in[87] ^ data_in[92] ^ data_in[94] ^ data_in[98] ^ data_in[100] ^ data_in[105] ^ data_in[121] ^ data_in[125] ^ data_in[126];
    assign parity_out[69] = data_in[7] ^ data_in[10] ^ data_in[14] ^ data_in[17] ^ data_in[31] ^ data_in[36] ^ data_in[38] ^ data_in[43] ^ data_in[45] ^ data_in[54] ^ data_in[71] ^ data_in[88] ^ data_in[93] ^ data_in[95] ^ data_in[99] ^ data_in[101] ^ data_in[106] ^ data_in[122] ^ data_in[126] ^ data_in[127];
    assign parity_out[70] = data_in[0] ^ data_in[8] ^ data_in[11] ^ data_in[15] ^ data_in[18] ^ data_in[37] ^ data_in[39] ^ data_in[44] ^ data_in[46] ^ data_in[55] ^ data_in[64] ^ data_in[72] ^ data_in[89] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[102] ^ data_in[107] ^ data_in[123] ^ data_in[127];
    assign parity_out[71] = data_in[1] ^ data_in[9] ^ data_in[12] ^ data_in[16] ^ data_in[19] ^ data_in[38] ^ data_in[40] ^ data_in[45] ^ data_in[47] ^ data_in[56] ^ data_in[65] ^ data_in[73] ^ data_in[90] ^ data_in[95] ^ data_in[96] ^ data_in[97] ^ data_in[101] ^ data_in[103] ^ data_in[108] ^ data_in[124];
    assign parity_out[72] = data_in[2] ^ data_in[10] ^ data_in[13] ^ data_in[17] ^ data_in[20] ^ data_in[39] ^ data_in[41] ^ data_in[46] ^ data_in[48] ^ data_in[57] ^ data_in[64] ^ data_in[66] ^ data_in[74] ^ data_in[91] ^ data_in[97] ^ data_in[98] ^ data_in[102] ^ data_in[104] ^ data_in[109] ^ data_in[125];
    assign parity_out[73] = data_in[3] ^ data_in[11] ^ data_in[14] ^ data_in[18] ^ data_in[21] ^ data_in[40] ^ data_in[42] ^ data_in[47] ^ data_in[49] ^ data_in[58] ^ data_in[65] ^ data_in[67] ^ data_in[75] ^ data_in[92] ^ data_in[98] ^ data_in[99] ^ data_in[103] ^ data_in[105] ^ data_in[110] ^ data_in[126];
    assign parity_out[74] = data_in[4] ^ data_in[12] ^ data_in[15] ^ data_in[19] ^ data_in[22] ^ data_in[41] ^ data_in[43] ^ data_in[48] ^ data_in[50] ^ data_in[59] ^ data_in[66] ^ data_in[68] ^ data_in[76] ^ data_in[93] ^ data_in[99] ^ data_in[100] ^ data_in[104] ^ data_in[106] ^ data_in[111] ^ data_in[127];
    assign parity_out[75] = data_in[5] ^ data_in[13] ^ data_in[16] ^ data_in[20] ^ data_in[23] ^ data_in[42] ^ data_in[44] ^ data_in[49] ^ data_in[51] ^ data_in[60] ^ data_in[67] ^ data_in[69] ^ data_in[77] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[101] ^ data_in[105] ^ data_in[107] ^ data_in[112];
    assign parity_out[76] = data_in[6] ^ data_in[14] ^ data_in[17] ^ data_in[21] ^ data_in[24] ^ data_in[43] ^ data_in[45] ^ data_in[50] ^ data_in[52] ^ data_in[61] ^ data_in[68] ^ data_in[70] ^ data_in[78] ^ data_in[95] ^ data_in[97] ^ data_in[101] ^ data_in[102] ^ data_in[106] ^ data_in[108] ^ data_in[113];
    assign parity_out[77] = data_in[7] ^ data_in[15] ^ data_in[18] ^ data_in[22] ^ data_in[25] ^ data_in[44] ^ data_in[46] ^ data_in[51] ^ data_in[53] ^ data_in[62] ^ data_in[64] ^ data_in[69] ^ data_in[71] ^ data_in[79] ^ data_in[98] ^ data_in[102] ^ data_in[103] ^ data_in[107] ^ data_in[109] ^ data_in[114];
    assign parity_out[78] = data_in[8] ^ data_in[16] ^ data_in[19] ^ data_in[23] ^ data_in[26] ^ data_in[45] ^ data_in[47] ^ data_in[52] ^ data_in[54] ^ data_in[63] ^ data_in[65] ^ data_in[70] ^ data_in[72] ^ data_in[80] ^ data_in[99] ^ data_in[103] ^ data_in[104] ^ data_in[108] ^ data_in[110] ^ data_in[115];
    assign parity_out[79] = data_in[9] ^ data_in[17] ^ data_in[20] ^ data_in[24] ^ data_in[27] ^ data_in[32] ^ data_in[46] ^ data_in[48] ^ data_in[53] ^ data_in[55] ^ data_in[66] ^ data_in[71] ^ data_in[73] ^ data_in[81] ^ data_in[100] ^ data_in[104] ^ data_in[105] ^ data_in[109] ^ data_in[111] ^ data_in[116];
    assign parity_out[80] = data_in[10] ^ data_in[18] ^ data_in[21] ^ data_in[25] ^ data_in[28] ^ data_in[33] ^ data_in[47] ^ data_in[49] ^ data_in[54] ^ data_in[56] ^ data_in[67] ^ data_in[72] ^ data_in[74] ^ data_in[82] ^ data_in[101] ^ data_in[105] ^ data_in[106] ^ data_in[110] ^ data_in[112] ^ data_in[117];
    assign parity_out[81] = data_in[11] ^ data_in[19] ^ data_in[22] ^ data_in[26] ^ data_in[29] ^ data_in[34] ^ data_in[48] ^ data_in[50] ^ data_in[55] ^ data_in[57] ^ data_in[68] ^ data_in[73] ^ data_in[75] ^ data_in[83] ^ data_in[102] ^ data_in[106] ^ data_in[107] ^ data_in[111] ^ data_in[113] ^ data_in[118];
    assign parity_out[82] = data_in[12] ^ data_in[20] ^ data_in[23] ^ data_in[27] ^ data_in[30] ^ data_in[35] ^ data_in[49] ^ data_in[51] ^ data_in[56] ^ data_in[58] ^ data_in[69] ^ data_in[74] ^ data_in[76] ^ data_in[84] ^ data_in[103] ^ data_in[107] ^ data_in[108] ^ data_in[112] ^ data_in[114] ^ data_in[119];
    assign parity_out[83] = data_in[13] ^ data_in[21] ^ data_in[24] ^ data_in[28] ^ data_in[31] ^ data_in[36] ^ data_in[50] ^ data_in[52] ^ data_in[57] ^ data_in[59] ^ data_in[70] ^ data_in[75] ^ data_in[77] ^ data_in[85] ^ data_in[104] ^ data_in[108] ^ data_in[109] ^ data_in[113] ^ data_in[115] ^ data_in[120];
    assign parity_out[84] = data_in[0] ^ data_in[14] ^ data_in[22] ^ data_in[25] ^ data_in[29] ^ data_in[37] ^ data_in[51] ^ data_in[53] ^ data_in[58] ^ data_in[60] ^ data_in[71] ^ data_in[76] ^ data_in[78] ^ data_in[86] ^ data_in[105] ^ data_in[109] ^ data_in[110] ^ data_in[114] ^ data_in[116] ^ data_in[121];
    assign parity_out[85] = data_in[1] ^ data_in[15] ^ data_in[23] ^ data_in[26] ^ data_in[30] ^ data_in[38] ^ data_in[52] ^ data_in[54] ^ data_in[59] ^ data_in[61] ^ data_in[72] ^ data_in[77] ^ data_in[79] ^ data_in[87] ^ data_in[106] ^ data_in[110] ^ data_in[111] ^ data_in[115] ^ data_in[117] ^ data_in[122];
    assign parity_out[86] = data_in[2] ^ data_in[16] ^ data_in[24] ^ data_in[27] ^ data_in[31] ^ data_in[39] ^ data_in[53] ^ data_in[55] ^ data_in[60] ^ data_in[62] ^ data_in[73] ^ data_in[78] ^ data_in[80] ^ data_in[88] ^ data_in[107] ^ data_in[111] ^ data_in[112] ^ data_in[116] ^ data_in[118] ^ data_in[123];
    assign parity_out[87] = data_in[0] ^ data_in[3] ^ data_in[17] ^ data_in[25] ^ data_in[28] ^ data_in[40] ^ data_in[54] ^ data_in[56] ^ data_in[61] ^ data_in[63] ^ data_in[74] ^ data_in[79] ^ data_in[81] ^ data_in[89] ^ data_in[108] ^ data_in[112] ^ data_in[113] ^ data_in[117] ^ data_in[119] ^ data_in[124];
    assign parity_out[88] = data_in[1] ^ data_in[4] ^ data_in[18] ^ data_in[26] ^ data_in[29] ^ data_in[32] ^ data_in[41] ^ data_in[55] ^ data_in[57] ^ data_in[62] ^ data_in[75] ^ data_in[80] ^ data_in[82] ^ data_in[90] ^ data_in[109] ^ data_in[113] ^ data_in[114] ^ data_in[118] ^ data_in[120] ^ data_in[125];
    assign parity_out[89] = data_in[2] ^ data_in[5] ^ data_in[19] ^ data_in[27] ^ data_in[30] ^ data_in[33] ^ data_in[42] ^ data_in[56] ^ data_in[58] ^ data_in[63] ^ data_in[76] ^ data_in[81] ^ data_in[83] ^ data_in[91] ^ data_in[110] ^ data_in[114] ^ data_in[115] ^ data_in[119] ^ data_in[121] ^ data_in[126];
    assign parity_out[90] = data_in[3] ^ data_in[6] ^ data_in[20] ^ data_in[28] ^ data_in[31] ^ data_in[32] ^ data_in[34] ^ data_in[43] ^ data_in[57] ^ data_in[59] ^ data_in[77] ^ data_in[82] ^ data_in[84] ^ data_in[92] ^ data_in[111] ^ data_in[115] ^ data_in[116] ^ data_in[120] ^ data_in[122] ^ data_in[127];
    assign parity_out[91] = data_in[0] ^ data_in[4] ^ data_in[7] ^ data_in[21] ^ data_in[29] ^ data_in[33] ^ data_in[35] ^ data_in[44] ^ data_in[58] ^ data_in[60] ^ data_in[78] ^ data_in[83] ^ data_in[85] ^ data_in[93] ^ data_in[96] ^ data_in[112] ^ data_in[116] ^ data_in[117] ^ data_in[121] ^ data_in[123];
    assign parity_out[92] = data_in[1] ^ data_in[5] ^ data_in[8] ^ data_in[22] ^ data_in[30] ^ data_in[34] ^ data_in[36] ^ data_in[45] ^ data_in[59] ^ data_in[61] ^ data_in[79] ^ data_in[84] ^ data_in[86] ^ data_in[94] ^ data_in[97] ^ data_in[113] ^ data_in[117] ^ data_in[118] ^ data_in[122] ^ data_in[124];
    assign parity_out[93] = data_in[2] ^ data_in[6] ^ data_in[9] ^ data_in[23] ^ data_in[31] ^ data_in[35] ^ data_in[37] ^ data_in[46] ^ data_in[60] ^ data_in[62] ^ data_in[80] ^ data_in[85] ^ data_in[87] ^ data_in[95] ^ data_in[98] ^ data_in[114] ^ data_in[118] ^ data_in[119] ^ data_in[123] ^ data_in[125];
    assign parity_out[94] = data_in[0] ^ data_in[3] ^ data_in[7] ^ data_in[10] ^ data_in[24] ^ data_in[36] ^ data_in[38] ^ data_in[47] ^ data_in[61] ^ data_in[63] ^ data_in[64] ^ data_in[81] ^ data_in[86] ^ data_in[88] ^ data_in[99] ^ data_in[115] ^ data_in[119] ^ data_in[120] ^ data_in[124] ^ data_in[126];
    assign parity_out[95] = data_in[1] ^ data_in[4] ^ data_in[8] ^ data_in[11] ^ data_in[25] ^ data_in[32] ^ data_in[37] ^ data_in[39] ^ data_in[48] ^ data_in[62] ^ data_in[65] ^ data_in[82] ^ data_in[87] ^ data_in[89] ^ data_in[100] ^ data_in[116] ^ data_in[120] ^ data_in[121] ^ data_in[125] ^ data_in[127];
    assign parity_out[96] = data_in[1] ^ data_in[2] ^ data_in[5] ^ data_in[26] ^ data_in[33] ^ data_in[49] ^ data_in[56] ^ data_in[63] ^ data_in[66] ^ data_in[83] ^ data_in[88] ^ data_in[95] ^ data_in[97] ^ data_in[117] ^ data_in[121] ^ data_in[122] ^ data_in[126];
    assign parity_out[97] = data_in[2] ^ data_in[3] ^ data_in[6] ^ data_in[27] ^ data_in[32] ^ data_in[34] ^ data_in[50] ^ data_in[57] ^ data_in[64] ^ data_in[67] ^ data_in[84] ^ data_in[89] ^ data_in[98] ^ data_in[118] ^ data_in[122] ^ data_in[123] ^ data_in[127];
    assign parity_out[98] = data_in[3] ^ data_in[4] ^ data_in[7] ^ data_in[28] ^ data_in[33] ^ data_in[35] ^ data_in[51] ^ data_in[58] ^ data_in[65] ^ data_in[68] ^ data_in[85] ^ data_in[90] ^ data_in[96] ^ data_in[99] ^ data_in[119] ^ data_in[123] ^ data_in[124];
    assign parity_out[99] = data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[29] ^ data_in[34] ^ data_in[36] ^ data_in[52] ^ data_in[59] ^ data_in[66] ^ data_in[69] ^ data_in[86] ^ data_in[91] ^ data_in[97] ^ data_in[100] ^ data_in[120] ^ data_in[124] ^ data_in[125];
    assign parity_out[100] = data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[30] ^ data_in[35] ^ data_in[37] ^ data_in[53] ^ data_in[60] ^ data_in[67] ^ data_in[70] ^ data_in[87] ^ data_in[92] ^ data_in[98] ^ data_in[101] ^ data_in[121] ^ data_in[125] ^ data_in[126];
    assign parity_out[101] = data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[31] ^ data_in[36] ^ data_in[38] ^ data_in[54] ^ data_in[61] ^ data_in[68] ^ data_in[71] ^ data_in[88] ^ data_in[93] ^ data_in[99] ^ data_in[102] ^ data_in[122] ^ data_in[126] ^ data_in[127];
    assign parity_out[102] = data_in[0] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[37] ^ data_in[39] ^ data_in[55] ^ data_in[62] ^ data_in[69] ^ data_in[72] ^ data_in[89] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[103] ^ data_in[123] ^ data_in[127];
    assign parity_out[103] = data_in[1] ^ data_in[8] ^ data_in[9] ^ data_in[12] ^ data_in[38] ^ data_in[40] ^ data_in[56] ^ data_in[63] ^ data_in[70] ^ data_in[73] ^ data_in[90] ^ data_in[95] ^ data_in[96] ^ data_in[97] ^ data_in[101] ^ data_in[104] ^ data_in[124];
    assign parity_out[104] = data_in[2] ^ data_in[9] ^ data_in[10] ^ data_in[13] ^ data_in[32] ^ data_in[39] ^ data_in[41] ^ data_in[57] ^ data_in[64] ^ data_in[71] ^ data_in[74] ^ data_in[91] ^ data_in[97] ^ data_in[98] ^ data_in[102] ^ data_in[105] ^ data_in[125];
    assign parity_out[105] = data_in[3] ^ data_in[10] ^ data_in[11] ^ data_in[14] ^ data_in[33] ^ data_in[40] ^ data_in[42] ^ data_in[58] ^ data_in[65] ^ data_in[72] ^ data_in[75] ^ data_in[92] ^ data_in[98] ^ data_in[99] ^ data_in[103] ^ data_in[106] ^ data_in[126];
    assign parity_out[106] = data_in[4] ^ data_in[11] ^ data_in[12] ^ data_in[15] ^ data_in[34] ^ data_in[41] ^ data_in[43] ^ data_in[59] ^ data_in[66] ^ data_in[73] ^ data_in[76] ^ data_in[93] ^ data_in[99] ^ data_in[100] ^ data_in[104] ^ data_in[107] ^ data_in[127];
    assign parity_out[107] = data_in[5] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[35] ^ data_in[42] ^ data_in[44] ^ data_in[60] ^ data_in[67] ^ data_in[74] ^ data_in[77] ^ data_in[94] ^ data_in[96] ^ data_in[100] ^ data_in[101] ^ data_in[105] ^ data_in[108];
    assign parity_out[108] = data_in[6] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[36] ^ data_in[43] ^ data_in[45] ^ data_in[61] ^ data_in[68] ^ data_in[75] ^ data_in[78] ^ data_in[95] ^ data_in[97] ^ data_in[101] ^ data_in[102] ^ data_in[106] ^ data_in[109];
    assign parity_out[109] = data_in[7] ^ data_in[14] ^ data_in[15] ^ data_in[18] ^ data_in[37] ^ data_in[44] ^ data_in[46] ^ data_in[62] ^ data_in[64] ^ data_in[69] ^ data_in[76] ^ data_in[79] ^ data_in[98] ^ data_in[102] ^ data_in[103] ^ data_in[107] ^ data_in[110];
    assign parity_out[110] = data_in[8] ^ data_in[15] ^ data_in[16] ^ data_in[19] ^ data_in[38] ^ data_in[45] ^ data_in[47] ^ data_in[63] ^ data_in[65] ^ data_in[70] ^ data_in[77] ^ data_in[80] ^ data_in[99] ^ data_in[103] ^ data_in[104] ^ data_in[108] ^ data_in[111];
    assign parity_out[111] = data_in[9] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[32] ^ data_in[39] ^ data_in[46] ^ data_in[48] ^ data_in[66] ^ data_in[71] ^ data_in[78] ^ data_in[81] ^ data_in[100] ^ data_in[104] ^ data_in[105] ^ data_in[109] ^ data_in[112];
    assign parity_out[112] = data_in[10] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[33] ^ data_in[40] ^ data_in[47] ^ data_in[49] ^ data_in[67] ^ data_in[72] ^ data_in[79] ^ data_in[82] ^ data_in[101] ^ data_in[105] ^ data_in[106] ^ data_in[110] ^ data_in[113];
    assign parity_out[113] = data_in[11] ^ data_in[18] ^ data_in[19] ^ data_in[22] ^ data_in[34] ^ data_in[41] ^ data_in[48] ^ data_in[50] ^ data_in[68] ^ data_in[73] ^ data_in[80] ^ data_in[83] ^ data_in[102] ^ data_in[106] ^ data_in[107] ^ data_in[111] ^ data_in[114];
    assign parity_out[114] = data_in[12] ^ data_in[19] ^ data_in[20] ^ data_in[23] ^ data_in[35] ^ data_in[42] ^ data_in[49] ^ data_in[51] ^ data_in[69] ^ data_in[74] ^ data_in[81] ^ data_in[84] ^ data_in[103] ^ data_in[107] ^ data_in[108] ^ data_in[112] ^ data_in[115];
    assign parity_out[115] = data_in[13] ^ data_in[20] ^ data_in[21] ^ data_in[24] ^ data_in[36] ^ data_in[43] ^ data_in[50] ^ data_in[52] ^ data_in[70] ^ data_in[75] ^ data_in[82] ^ data_in[85] ^ data_in[104] ^ data_in[108] ^ data_in[109] ^ data_in[113] ^ data_in[116];
    assign parity_out[116] = data_in[14] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[37] ^ data_in[44] ^ data_in[51] ^ data_in[53] ^ data_in[71] ^ data_in[76] ^ data_in[83] ^ data_in[86] ^ data_in[105] ^ data_in[109] ^ data_in[110] ^ data_in[114] ^ data_in[117];
    assign parity_out[117] = data_in[15] ^ data_in[22] ^ data_in[23] ^ data_in[26] ^ data_in[38] ^ data_in[45] ^ data_in[52] ^ data_in[54] ^ data_in[72] ^ data_in[77] ^ data_in[84] ^ data_in[87] ^ data_in[106] ^ data_in[110] ^ data_in[111] ^ data_in[115] ^ data_in[118];
    assign parity_out[118] = data_in[16] ^ data_in[23] ^ data_in[24] ^ data_in[27] ^ data_in[39] ^ data_in[46] ^ data_in[53] ^ data_in[55] ^ data_in[73] ^ data_in[78] ^ data_in[85] ^ data_in[88] ^ data_in[107] ^ data_in[111] ^ data_in[112] ^ data_in[116] ^ data_in[119];
    assign parity_out[119] = data_in[17] ^ data_in[24] ^ data_in[25] ^ data_in[28] ^ data_in[40] ^ data_in[47] ^ data_in[54] ^ data_in[56] ^ data_in[74] ^ data_in[79] ^ data_in[86] ^ data_in[89] ^ data_in[108] ^ data_in[112] ^ data_in[113] ^ data_in[117] ^ data_in[120];
    assign parity_out[120] = data_in[18] ^ data_in[25] ^ data_in[26] ^ data_in[29] ^ data_in[41] ^ data_in[48] ^ data_in[55] ^ data_in[57] ^ data_in[75] ^ data_in[80] ^ data_in[87] ^ data_in[90] ^ data_in[109] ^ data_in[113] ^ data_in[114] ^ data_in[118] ^ data_in[121];
    assign parity_out[121] = data_in[19] ^ data_in[26] ^ data_in[27] ^ data_in[30] ^ data_in[42] ^ data_in[49] ^ data_in[56] ^ data_in[58] ^ data_in[76] ^ data_in[81] ^ data_in[88] ^ data_in[91] ^ data_in[110] ^ data_in[114] ^ data_in[115] ^ data_in[119] ^ data_in[122];
    assign parity_out[122] = data_in[20] ^ data_in[27] ^ data_in[28] ^ data_in[31] ^ data_in[43] ^ data_in[50] ^ data_in[57] ^ data_in[59] ^ data_in[77] ^ data_in[82] ^ data_in[89] ^ data_in[92] ^ data_in[111] ^ data_in[115] ^ data_in[116] ^ data_in[120] ^ data_in[123];
    assign parity_out[123] = data_in[0] ^ data_in[21] ^ data_in[28] ^ data_in[29] ^ data_in[44] ^ data_in[51] ^ data_in[58] ^ data_in[60] ^ data_in[78] ^ data_in[83] ^ data_in[90] ^ data_in[93] ^ data_in[112] ^ data_in[116] ^ data_in[117] ^ data_in[121] ^ data_in[124];
    assign parity_out[124] = data_in[1] ^ data_in[22] ^ data_in[29] ^ data_in[30] ^ data_in[45] ^ data_in[52] ^ data_in[59] ^ data_in[61] ^ data_in[79] ^ data_in[84] ^ data_in[91] ^ data_in[94] ^ data_in[113] ^ data_in[117] ^ data_in[118] ^ data_in[122] ^ data_in[125];
    assign parity_out[125] = data_in[2] ^ data_in[23] ^ data_in[30] ^ data_in[31] ^ data_in[46] ^ data_in[53] ^ data_in[60] ^ data_in[62] ^ data_in[80] ^ data_in[85] ^ data_in[92] ^ data_in[95] ^ data_in[114] ^ data_in[118] ^ data_in[119] ^ data_in[123] ^ data_in[126];
    assign parity_out[126] = data_in[0] ^ data_in[3] ^ data_in[24] ^ data_in[31] ^ data_in[47] ^ data_in[54] ^ data_in[61] ^ data_in[63] ^ data_in[64] ^ data_in[81] ^ data_in[86] ^ data_in[93] ^ data_in[115] ^ data_in[119] ^ data_in[120] ^ data_in[124] ^ data_in[127];
    assign parity_out[127] = data_in[0] ^ data_in[1] ^ data_in[4] ^ data_in[25] ^ data_in[32] ^ data_in[48] ^ data_in[55] ^ data_in[62] ^ data_in[65] ^ data_in[82] ^ data_in[87] ^ data_in[94] ^ data_in[96] ^ data_in[116] ^ data_in[120] ^ data_in[121] ^ data_in[125];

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

    function automatic [8:0] calc_popcount;
        input [255:0] v;
        integer idx;
        reg [8:0] acc;
        begin
            acc = 9'd0;
            for (idx = 0; idx < 256; idx = idx + 1) begin
                acc = acc + {{8{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction

    // Combinational zero-syndrome check on codeword_in (1-cycle clean fast path)
    wire [127:0] init_syn;
    assign init_syn[0] = codeword_in[9] ^ codeword_in[38] ^ codeword_in[90] ^ codeword_in[96] ^ codeword_in[128] ^ codeword_in[160];
    assign init_syn[1] = codeword_in[10] ^ codeword_in[39] ^ codeword_in[91] ^ codeword_in[97] ^ codeword_in[129] ^ codeword_in[161];
    assign init_syn[2] = codeword_in[11] ^ codeword_in[40] ^ codeword_in[92] ^ codeword_in[98] ^ codeword_in[130] ^ codeword_in[162];
    assign init_syn[3] = codeword_in[12] ^ codeword_in[41] ^ codeword_in[93] ^ codeword_in[99] ^ codeword_in[131] ^ codeword_in[163];
    assign init_syn[4] = codeword_in[13] ^ codeword_in[42] ^ codeword_in[94] ^ codeword_in[100] ^ codeword_in[132] ^ codeword_in[164];
    assign init_syn[5] = codeword_in[14] ^ codeword_in[43] ^ codeword_in[95] ^ codeword_in[101] ^ codeword_in[133] ^ codeword_in[165];
    assign init_syn[6] = codeword_in[15] ^ codeword_in[44] ^ codeword_in[64] ^ codeword_in[102] ^ codeword_in[134] ^ codeword_in[166];
    assign init_syn[7] = codeword_in[16] ^ codeword_in[45] ^ codeword_in[65] ^ codeword_in[103] ^ codeword_in[135] ^ codeword_in[167];
    assign init_syn[8] = codeword_in[17] ^ codeword_in[46] ^ codeword_in[66] ^ codeword_in[104] ^ codeword_in[136] ^ codeword_in[168];
    assign init_syn[9] = codeword_in[18] ^ codeword_in[47] ^ codeword_in[67] ^ codeword_in[105] ^ codeword_in[137] ^ codeword_in[169];
    assign init_syn[10] = codeword_in[19] ^ codeword_in[48] ^ codeword_in[68] ^ codeword_in[106] ^ codeword_in[138] ^ codeword_in[170];
    assign init_syn[11] = codeword_in[20] ^ codeword_in[49] ^ codeword_in[69] ^ codeword_in[107] ^ codeword_in[139] ^ codeword_in[171];
    assign init_syn[12] = codeword_in[21] ^ codeword_in[50] ^ codeword_in[70] ^ codeword_in[108] ^ codeword_in[140] ^ codeword_in[172];
    assign init_syn[13] = codeword_in[22] ^ codeword_in[51] ^ codeword_in[71] ^ codeword_in[109] ^ codeword_in[141] ^ codeword_in[173];
    assign init_syn[14] = codeword_in[23] ^ codeword_in[52] ^ codeword_in[72] ^ codeword_in[110] ^ codeword_in[142] ^ codeword_in[174];
    assign init_syn[15] = codeword_in[24] ^ codeword_in[53] ^ codeword_in[73] ^ codeword_in[111] ^ codeword_in[143] ^ codeword_in[175];
    assign init_syn[16] = codeword_in[25] ^ codeword_in[54] ^ codeword_in[74] ^ codeword_in[112] ^ codeword_in[144] ^ codeword_in[176];
    assign init_syn[17] = codeword_in[26] ^ codeword_in[55] ^ codeword_in[75] ^ codeword_in[113] ^ codeword_in[145] ^ codeword_in[177];
    assign init_syn[18] = codeword_in[27] ^ codeword_in[56] ^ codeword_in[76] ^ codeword_in[114] ^ codeword_in[146] ^ codeword_in[178];
    assign init_syn[19] = codeword_in[28] ^ codeword_in[57] ^ codeword_in[77] ^ codeword_in[115] ^ codeword_in[147] ^ codeword_in[179];
    assign init_syn[20] = codeword_in[29] ^ codeword_in[58] ^ codeword_in[78] ^ codeword_in[116] ^ codeword_in[148] ^ codeword_in[180];
    assign init_syn[21] = codeword_in[30] ^ codeword_in[59] ^ codeword_in[79] ^ codeword_in[117] ^ codeword_in[149] ^ codeword_in[181];
    assign init_syn[22] = codeword_in[31] ^ codeword_in[60] ^ codeword_in[80] ^ codeword_in[118] ^ codeword_in[150] ^ codeword_in[182];
    assign init_syn[23] = codeword_in[0] ^ codeword_in[61] ^ codeword_in[81] ^ codeword_in[119] ^ codeword_in[151] ^ codeword_in[183];
    assign init_syn[24] = codeword_in[1] ^ codeword_in[62] ^ codeword_in[82] ^ codeword_in[120] ^ codeword_in[152] ^ codeword_in[184];
    assign init_syn[25] = codeword_in[2] ^ codeword_in[63] ^ codeword_in[83] ^ codeword_in[121] ^ codeword_in[153] ^ codeword_in[185];
    assign init_syn[26] = codeword_in[3] ^ codeword_in[32] ^ codeword_in[84] ^ codeword_in[122] ^ codeword_in[154] ^ codeword_in[186];
    assign init_syn[27] = codeword_in[4] ^ codeword_in[33] ^ codeword_in[85] ^ codeword_in[123] ^ codeword_in[155] ^ codeword_in[187];
    assign init_syn[28] = codeword_in[5] ^ codeword_in[34] ^ codeword_in[86] ^ codeword_in[124] ^ codeword_in[156] ^ codeword_in[188];
    assign init_syn[29] = codeword_in[6] ^ codeword_in[35] ^ codeword_in[87] ^ codeword_in[125] ^ codeword_in[157] ^ codeword_in[189];
    assign init_syn[30] = codeword_in[7] ^ codeword_in[36] ^ codeword_in[88] ^ codeword_in[126] ^ codeword_in[158] ^ codeword_in[190];
    assign init_syn[31] = codeword_in[8] ^ codeword_in[37] ^ codeword_in[89] ^ codeword_in[127] ^ codeword_in[159] ^ codeword_in[191];
    assign init_syn[32] = codeword_in[12] ^ codeword_in[40] ^ codeword_in[101] ^ codeword_in[160] ^ codeword_in[192];
    assign init_syn[33] = codeword_in[13] ^ codeword_in[41] ^ codeword_in[102] ^ codeword_in[161] ^ codeword_in[193];
    assign init_syn[34] = codeword_in[14] ^ codeword_in[42] ^ codeword_in[103] ^ codeword_in[162] ^ codeword_in[194];
    assign init_syn[35] = codeword_in[15] ^ codeword_in[43] ^ codeword_in[104] ^ codeword_in[163] ^ codeword_in[195];
    assign init_syn[36] = codeword_in[16] ^ codeword_in[44] ^ codeword_in[105] ^ codeword_in[164] ^ codeword_in[196];
    assign init_syn[37] = codeword_in[17] ^ codeword_in[45] ^ codeword_in[106] ^ codeword_in[165] ^ codeword_in[197];
    assign init_syn[38] = codeword_in[18] ^ codeword_in[46] ^ codeword_in[107] ^ codeword_in[166] ^ codeword_in[198];
    assign init_syn[39] = codeword_in[19] ^ codeword_in[47] ^ codeword_in[108] ^ codeword_in[167] ^ codeword_in[199];
    assign init_syn[40] = codeword_in[20] ^ codeword_in[48] ^ codeword_in[109] ^ codeword_in[168] ^ codeword_in[200];
    assign init_syn[41] = codeword_in[21] ^ codeword_in[49] ^ codeword_in[110] ^ codeword_in[169] ^ codeword_in[201];
    assign init_syn[42] = codeword_in[22] ^ codeword_in[50] ^ codeword_in[111] ^ codeword_in[170] ^ codeword_in[202];
    assign init_syn[43] = codeword_in[23] ^ codeword_in[51] ^ codeword_in[112] ^ codeword_in[171] ^ codeword_in[203];
    assign init_syn[44] = codeword_in[24] ^ codeword_in[52] ^ codeword_in[113] ^ codeword_in[172] ^ codeword_in[204];
    assign init_syn[45] = codeword_in[25] ^ codeword_in[53] ^ codeword_in[114] ^ codeword_in[173] ^ codeword_in[205];
    assign init_syn[46] = codeword_in[26] ^ codeword_in[54] ^ codeword_in[115] ^ codeword_in[174] ^ codeword_in[206];
    assign init_syn[47] = codeword_in[27] ^ codeword_in[55] ^ codeword_in[116] ^ codeword_in[175] ^ codeword_in[207];
    assign init_syn[48] = codeword_in[28] ^ codeword_in[56] ^ codeword_in[117] ^ codeword_in[176] ^ codeword_in[208];
    assign init_syn[49] = codeword_in[29] ^ codeword_in[57] ^ codeword_in[118] ^ codeword_in[177] ^ codeword_in[209];
    assign init_syn[50] = codeword_in[30] ^ codeword_in[58] ^ codeword_in[119] ^ codeword_in[178] ^ codeword_in[210];
    assign init_syn[51] = codeword_in[31] ^ codeword_in[59] ^ codeword_in[120] ^ codeword_in[179] ^ codeword_in[211];
    assign init_syn[52] = codeword_in[0] ^ codeword_in[60] ^ codeword_in[121] ^ codeword_in[180] ^ codeword_in[212];
    assign init_syn[53] = codeword_in[1] ^ codeword_in[61] ^ codeword_in[122] ^ codeword_in[181] ^ codeword_in[213];
    assign init_syn[54] = codeword_in[2] ^ codeword_in[62] ^ codeword_in[123] ^ codeword_in[182] ^ codeword_in[214];
    assign init_syn[55] = codeword_in[3] ^ codeword_in[63] ^ codeword_in[124] ^ codeword_in[183] ^ codeword_in[215];
    assign init_syn[56] = codeword_in[4] ^ codeword_in[32] ^ codeword_in[125] ^ codeword_in[184] ^ codeword_in[216];
    assign init_syn[57] = codeword_in[5] ^ codeword_in[33] ^ codeword_in[126] ^ codeword_in[185] ^ codeword_in[217];
    assign init_syn[58] = codeword_in[6] ^ codeword_in[34] ^ codeword_in[127] ^ codeword_in[186] ^ codeword_in[218];
    assign init_syn[59] = codeword_in[7] ^ codeword_in[35] ^ codeword_in[96] ^ codeword_in[187] ^ codeword_in[219];
    assign init_syn[60] = codeword_in[8] ^ codeword_in[36] ^ codeword_in[97] ^ codeword_in[188] ^ codeword_in[220];
    assign init_syn[61] = codeword_in[9] ^ codeword_in[37] ^ codeword_in[98] ^ codeword_in[189] ^ codeword_in[221];
    assign init_syn[62] = codeword_in[10] ^ codeword_in[38] ^ codeword_in[99] ^ codeword_in[190] ^ codeword_in[222];
    assign init_syn[63] = codeword_in[11] ^ codeword_in[39] ^ codeword_in[100] ^ codeword_in[191] ^ codeword_in[223];
    assign init_syn[64] = codeword_in[73] ^ codeword_in[124] ^ codeword_in[135] ^ codeword_in[192] ^ codeword_in[224];
    assign init_syn[65] = codeword_in[74] ^ codeword_in[125] ^ codeword_in[136] ^ codeword_in[193] ^ codeword_in[225];
    assign init_syn[66] = codeword_in[75] ^ codeword_in[126] ^ codeword_in[137] ^ codeword_in[194] ^ codeword_in[226];
    assign init_syn[67] = codeword_in[76] ^ codeword_in[127] ^ codeword_in[138] ^ codeword_in[195] ^ codeword_in[227];
    assign init_syn[68] = codeword_in[77] ^ codeword_in[96] ^ codeword_in[139] ^ codeword_in[196] ^ codeword_in[228];
    assign init_syn[69] = codeword_in[78] ^ codeword_in[97] ^ codeword_in[140] ^ codeword_in[197] ^ codeword_in[229];
    assign init_syn[70] = codeword_in[79] ^ codeword_in[98] ^ codeword_in[141] ^ codeword_in[198] ^ codeword_in[230];
    assign init_syn[71] = codeword_in[80] ^ codeword_in[99] ^ codeword_in[142] ^ codeword_in[199] ^ codeword_in[231];
    assign init_syn[72] = codeword_in[81] ^ codeword_in[100] ^ codeword_in[143] ^ codeword_in[200] ^ codeword_in[232];
    assign init_syn[73] = codeword_in[82] ^ codeword_in[101] ^ codeword_in[144] ^ codeword_in[201] ^ codeword_in[233];
    assign init_syn[74] = codeword_in[83] ^ codeword_in[102] ^ codeword_in[145] ^ codeword_in[202] ^ codeword_in[234];
    assign init_syn[75] = codeword_in[84] ^ codeword_in[103] ^ codeword_in[146] ^ codeword_in[203] ^ codeword_in[235];
    assign init_syn[76] = codeword_in[85] ^ codeword_in[104] ^ codeword_in[147] ^ codeword_in[204] ^ codeword_in[236];
    assign init_syn[77] = codeword_in[86] ^ codeword_in[105] ^ codeword_in[148] ^ codeword_in[205] ^ codeword_in[237];
    assign init_syn[78] = codeword_in[87] ^ codeword_in[106] ^ codeword_in[149] ^ codeword_in[206] ^ codeword_in[238];
    assign init_syn[79] = codeword_in[88] ^ codeword_in[107] ^ codeword_in[150] ^ codeword_in[207] ^ codeword_in[239];
    assign init_syn[80] = codeword_in[89] ^ codeword_in[108] ^ codeword_in[151] ^ codeword_in[208] ^ codeword_in[240];
    assign init_syn[81] = codeword_in[90] ^ codeword_in[109] ^ codeword_in[152] ^ codeword_in[209] ^ codeword_in[241];
    assign init_syn[82] = codeword_in[91] ^ codeword_in[110] ^ codeword_in[153] ^ codeword_in[210] ^ codeword_in[242];
    assign init_syn[83] = codeword_in[92] ^ codeword_in[111] ^ codeword_in[154] ^ codeword_in[211] ^ codeword_in[243];
    assign init_syn[84] = codeword_in[93] ^ codeword_in[112] ^ codeword_in[155] ^ codeword_in[212] ^ codeword_in[244];
    assign init_syn[85] = codeword_in[94] ^ codeword_in[113] ^ codeword_in[156] ^ codeword_in[213] ^ codeword_in[245];
    assign init_syn[86] = codeword_in[95] ^ codeword_in[114] ^ codeword_in[157] ^ codeword_in[214] ^ codeword_in[246];
    assign init_syn[87] = codeword_in[64] ^ codeword_in[115] ^ codeword_in[158] ^ codeword_in[215] ^ codeword_in[247];
    assign init_syn[88] = codeword_in[65] ^ codeword_in[116] ^ codeword_in[159] ^ codeword_in[216] ^ codeword_in[248];
    assign init_syn[89] = codeword_in[66] ^ codeword_in[117] ^ codeword_in[128] ^ codeword_in[217] ^ codeword_in[249];
    assign init_syn[90] = codeword_in[67] ^ codeword_in[118] ^ codeword_in[129] ^ codeword_in[218] ^ codeword_in[250];
    assign init_syn[91] = codeword_in[68] ^ codeword_in[119] ^ codeword_in[130] ^ codeword_in[219] ^ codeword_in[251];
    assign init_syn[92] = codeword_in[69] ^ codeword_in[120] ^ codeword_in[131] ^ codeword_in[220] ^ codeword_in[252];
    assign init_syn[93] = codeword_in[70] ^ codeword_in[121] ^ codeword_in[132] ^ codeword_in[221] ^ codeword_in[253];
    assign init_syn[94] = codeword_in[71] ^ codeword_in[122] ^ codeword_in[133] ^ codeword_in[222] ^ codeword_in[254];
    assign init_syn[95] = codeword_in[72] ^ codeword_in[123] ^ codeword_in[134] ^ codeword_in[223] ^ codeword_in[255];
    assign init_syn[96] = codeword_in[1] ^ codeword_in[56] ^ codeword_in[95] ^ codeword_in[97] ^ codeword_in[128] ^ codeword_in[224];
    assign init_syn[97] = codeword_in[2] ^ codeword_in[57] ^ codeword_in[64] ^ codeword_in[98] ^ codeword_in[129] ^ codeword_in[225];
    assign init_syn[98] = codeword_in[3] ^ codeword_in[58] ^ codeword_in[65] ^ codeword_in[99] ^ codeword_in[130] ^ codeword_in[226];
    assign init_syn[99] = codeword_in[4] ^ codeword_in[59] ^ codeword_in[66] ^ codeword_in[100] ^ codeword_in[131] ^ codeword_in[227];
    assign init_syn[100] = codeword_in[5] ^ codeword_in[60] ^ codeword_in[67] ^ codeword_in[101] ^ codeword_in[132] ^ codeword_in[228];
    assign init_syn[101] = codeword_in[6] ^ codeword_in[61] ^ codeword_in[68] ^ codeword_in[102] ^ codeword_in[133] ^ codeword_in[229];
    assign init_syn[102] = codeword_in[7] ^ codeword_in[62] ^ codeword_in[69] ^ codeword_in[103] ^ codeword_in[134] ^ codeword_in[230];
    assign init_syn[103] = codeword_in[8] ^ codeword_in[63] ^ codeword_in[70] ^ codeword_in[104] ^ codeword_in[135] ^ codeword_in[231];
    assign init_syn[104] = codeword_in[9] ^ codeword_in[32] ^ codeword_in[71] ^ codeword_in[105] ^ codeword_in[136] ^ codeword_in[232];
    assign init_syn[105] = codeword_in[10] ^ codeword_in[33] ^ codeword_in[72] ^ codeword_in[106] ^ codeword_in[137] ^ codeword_in[233];
    assign init_syn[106] = codeword_in[11] ^ codeword_in[34] ^ codeword_in[73] ^ codeword_in[107] ^ codeword_in[138] ^ codeword_in[234];
    assign init_syn[107] = codeword_in[12] ^ codeword_in[35] ^ codeword_in[74] ^ codeword_in[108] ^ codeword_in[139] ^ codeword_in[235];
    assign init_syn[108] = codeword_in[13] ^ codeword_in[36] ^ codeword_in[75] ^ codeword_in[109] ^ codeword_in[140] ^ codeword_in[236];
    assign init_syn[109] = codeword_in[14] ^ codeword_in[37] ^ codeword_in[76] ^ codeword_in[110] ^ codeword_in[141] ^ codeword_in[237];
    assign init_syn[110] = codeword_in[15] ^ codeword_in[38] ^ codeword_in[77] ^ codeword_in[111] ^ codeword_in[142] ^ codeword_in[238];
    assign init_syn[111] = codeword_in[16] ^ codeword_in[39] ^ codeword_in[78] ^ codeword_in[112] ^ codeword_in[143] ^ codeword_in[239];
    assign init_syn[112] = codeword_in[17] ^ codeword_in[40] ^ codeword_in[79] ^ codeword_in[113] ^ codeword_in[144] ^ codeword_in[240];
    assign init_syn[113] = codeword_in[18] ^ codeword_in[41] ^ codeword_in[80] ^ codeword_in[114] ^ codeword_in[145] ^ codeword_in[241];
    assign init_syn[114] = codeword_in[19] ^ codeword_in[42] ^ codeword_in[81] ^ codeword_in[115] ^ codeword_in[146] ^ codeword_in[242];
    assign init_syn[115] = codeword_in[20] ^ codeword_in[43] ^ codeword_in[82] ^ codeword_in[116] ^ codeword_in[147] ^ codeword_in[243];
    assign init_syn[116] = codeword_in[21] ^ codeword_in[44] ^ codeword_in[83] ^ codeword_in[117] ^ codeword_in[148] ^ codeword_in[244];
    assign init_syn[117] = codeword_in[22] ^ codeword_in[45] ^ codeword_in[84] ^ codeword_in[118] ^ codeword_in[149] ^ codeword_in[245];
    assign init_syn[118] = codeword_in[23] ^ codeword_in[46] ^ codeword_in[85] ^ codeword_in[119] ^ codeword_in[150] ^ codeword_in[246];
    assign init_syn[119] = codeword_in[24] ^ codeword_in[47] ^ codeword_in[86] ^ codeword_in[120] ^ codeword_in[151] ^ codeword_in[247];
    assign init_syn[120] = codeword_in[25] ^ codeword_in[48] ^ codeword_in[87] ^ codeword_in[121] ^ codeword_in[152] ^ codeword_in[248];
    assign init_syn[121] = codeword_in[26] ^ codeword_in[49] ^ codeword_in[88] ^ codeword_in[122] ^ codeword_in[153] ^ codeword_in[249];
    assign init_syn[122] = codeword_in[27] ^ codeword_in[50] ^ codeword_in[89] ^ codeword_in[123] ^ codeword_in[154] ^ codeword_in[250];
    assign init_syn[123] = codeword_in[28] ^ codeword_in[51] ^ codeword_in[90] ^ codeword_in[124] ^ codeword_in[155] ^ codeword_in[251];
    assign init_syn[124] = codeword_in[29] ^ codeword_in[52] ^ codeword_in[91] ^ codeword_in[125] ^ codeword_in[156] ^ codeword_in[252];
    assign init_syn[125] = codeword_in[30] ^ codeword_in[53] ^ codeword_in[92] ^ codeword_in[126] ^ codeword_in[157] ^ codeword_in[253];
    assign init_syn[126] = codeword_in[31] ^ codeword_in[54] ^ codeword_in[93] ^ codeword_in[127] ^ codeword_in[158] ^ codeword_in[254];
    assign init_syn[127] = codeword_in[0] ^ codeword_in[55] ^ codeword_in[94] ^ codeword_in[96] ^ codeword_in[159] ^ codeword_in[255];
    wire init_has_error = |init_syn;

    // State and LLR / C2V storage
    reg state;
    reg [1:0] layer_idx;
    reg [3:0] sweep_idx;
    reg [255:0] rx_reg;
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
    reg signed [6:0] llr_reg_128;
    reg signed [6:0] llr_reg_129;
    reg signed [6:0] llr_reg_130;
    reg signed [6:0] llr_reg_131;
    reg signed [6:0] llr_reg_132;
    reg signed [6:0] llr_reg_133;
    reg signed [6:0] llr_reg_134;
    reg signed [6:0] llr_reg_135;
    reg signed [6:0] llr_reg_136;
    reg signed [6:0] llr_reg_137;
    reg signed [6:0] llr_reg_138;
    reg signed [6:0] llr_reg_139;
    reg signed [6:0] llr_reg_140;
    reg signed [6:0] llr_reg_141;
    reg signed [6:0] llr_reg_142;
    reg signed [6:0] llr_reg_143;
    reg signed [6:0] llr_reg_144;
    reg signed [6:0] llr_reg_145;
    reg signed [6:0] llr_reg_146;
    reg signed [6:0] llr_reg_147;
    reg signed [6:0] llr_reg_148;
    reg signed [6:0] llr_reg_149;
    reg signed [6:0] llr_reg_150;
    reg signed [6:0] llr_reg_151;
    reg signed [6:0] llr_reg_152;
    reg signed [6:0] llr_reg_153;
    reg signed [6:0] llr_reg_154;
    reg signed [6:0] llr_reg_155;
    reg signed [6:0] llr_reg_156;
    reg signed [6:0] llr_reg_157;
    reg signed [6:0] llr_reg_158;
    reg signed [6:0] llr_reg_159;
    reg signed [6:0] llr_reg_160;
    reg signed [6:0] llr_reg_161;
    reg signed [6:0] llr_reg_162;
    reg signed [6:0] llr_reg_163;
    reg signed [6:0] llr_reg_164;
    reg signed [6:0] llr_reg_165;
    reg signed [6:0] llr_reg_166;
    reg signed [6:0] llr_reg_167;
    reg signed [6:0] llr_reg_168;
    reg signed [6:0] llr_reg_169;
    reg signed [6:0] llr_reg_170;
    reg signed [6:0] llr_reg_171;
    reg signed [6:0] llr_reg_172;
    reg signed [6:0] llr_reg_173;
    reg signed [6:0] llr_reg_174;
    reg signed [6:0] llr_reg_175;
    reg signed [6:0] llr_reg_176;
    reg signed [6:0] llr_reg_177;
    reg signed [6:0] llr_reg_178;
    reg signed [6:0] llr_reg_179;
    reg signed [6:0] llr_reg_180;
    reg signed [6:0] llr_reg_181;
    reg signed [6:0] llr_reg_182;
    reg signed [6:0] llr_reg_183;
    reg signed [6:0] llr_reg_184;
    reg signed [6:0] llr_reg_185;
    reg signed [6:0] llr_reg_186;
    reg signed [6:0] llr_reg_187;
    reg signed [6:0] llr_reg_188;
    reg signed [6:0] llr_reg_189;
    reg signed [6:0] llr_reg_190;
    reg signed [6:0] llr_reg_191;
    reg signed [6:0] llr_reg_192;
    reg signed [6:0] llr_reg_193;
    reg signed [6:0] llr_reg_194;
    reg signed [6:0] llr_reg_195;
    reg signed [6:0] llr_reg_196;
    reg signed [6:0] llr_reg_197;
    reg signed [6:0] llr_reg_198;
    reg signed [6:0] llr_reg_199;
    reg signed [6:0] llr_reg_200;
    reg signed [6:0] llr_reg_201;
    reg signed [6:0] llr_reg_202;
    reg signed [6:0] llr_reg_203;
    reg signed [6:0] llr_reg_204;
    reg signed [6:0] llr_reg_205;
    reg signed [6:0] llr_reg_206;
    reg signed [6:0] llr_reg_207;
    reg signed [6:0] llr_reg_208;
    reg signed [6:0] llr_reg_209;
    reg signed [6:0] llr_reg_210;
    reg signed [6:0] llr_reg_211;
    reg signed [6:0] llr_reg_212;
    reg signed [6:0] llr_reg_213;
    reg signed [6:0] llr_reg_214;
    reg signed [6:0] llr_reg_215;
    reg signed [6:0] llr_reg_216;
    reg signed [6:0] llr_reg_217;
    reg signed [6:0] llr_reg_218;
    reg signed [6:0] llr_reg_219;
    reg signed [6:0] llr_reg_220;
    reg signed [6:0] llr_reg_221;
    reg signed [6:0] llr_reg_222;
    reg signed [6:0] llr_reg_223;
    reg signed [6:0] llr_reg_224;
    reg signed [6:0] llr_reg_225;
    reg signed [6:0] llr_reg_226;
    reg signed [6:0] llr_reg_227;
    reg signed [6:0] llr_reg_228;
    reg signed [6:0] llr_reg_229;
    reg signed [6:0] llr_reg_230;
    reg signed [6:0] llr_reg_231;
    reg signed [6:0] llr_reg_232;
    reg signed [6:0] llr_reg_233;
    reg signed [6:0] llr_reg_234;
    reg signed [6:0] llr_reg_235;
    reg signed [6:0] llr_reg_236;
    reg signed [6:0] llr_reg_237;
    reg signed [6:0] llr_reg_238;
    reg signed [6:0] llr_reg_239;
    reg signed [6:0] llr_reg_240;
    reg signed [6:0] llr_reg_241;
    reg signed [6:0] llr_reg_242;
    reg signed [6:0] llr_reg_243;
    reg signed [6:0] llr_reg_244;
    reg signed [6:0] llr_reg_245;
    reg signed [6:0] llr_reg_246;
    reg signed [6:0] llr_reg_247;
    reg signed [6:0] llr_reg_248;
    reg signed [6:0] llr_reg_249;
    reg signed [6:0] llr_reg_250;
    reg signed [6:0] llr_reg_251;
    reg signed [6:0] llr_reg_252;
    reg signed [6:0] llr_reg_253;
    reg signed [6:0] llr_reg_254;
    reg signed [6:0] llr_reg_255;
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
    reg signed [5:0] c2v_reg_352;
    reg signed [5:0] c2v_reg_353;
    reg signed [5:0] c2v_reg_354;
    reg signed [5:0] c2v_reg_355;
    reg signed [5:0] c2v_reg_356;
    reg signed [5:0] c2v_reg_357;
    reg signed [5:0] c2v_reg_358;
    reg signed [5:0] c2v_reg_359;
    reg signed [5:0] c2v_reg_360;
    reg signed [5:0] c2v_reg_361;
    reg signed [5:0] c2v_reg_362;
    reg signed [5:0] c2v_reg_363;
    reg signed [5:0] c2v_reg_364;
    reg signed [5:0] c2v_reg_365;
    reg signed [5:0] c2v_reg_366;
    reg signed [5:0] c2v_reg_367;
    reg signed [5:0] c2v_reg_368;
    reg signed [5:0] c2v_reg_369;
    reg signed [5:0] c2v_reg_370;
    reg signed [5:0] c2v_reg_371;
    reg signed [5:0] c2v_reg_372;
    reg signed [5:0] c2v_reg_373;
    reg signed [5:0] c2v_reg_374;
    reg signed [5:0] c2v_reg_375;
    reg signed [5:0] c2v_reg_376;
    reg signed [5:0] c2v_reg_377;
    reg signed [5:0] c2v_reg_378;
    reg signed [5:0] c2v_reg_379;
    reg signed [5:0] c2v_reg_380;
    reg signed [5:0] c2v_reg_381;
    reg signed [5:0] c2v_reg_382;
    reg signed [5:0] c2v_reg_383;
    reg signed [5:0] c2v_reg_384;
    reg signed [5:0] c2v_reg_385;
    reg signed [5:0] c2v_reg_386;
    reg signed [5:0] c2v_reg_387;
    reg signed [5:0] c2v_reg_388;
    reg signed [5:0] c2v_reg_389;
    reg signed [5:0] c2v_reg_390;
    reg signed [5:0] c2v_reg_391;
    reg signed [5:0] c2v_reg_392;
    reg signed [5:0] c2v_reg_393;
    reg signed [5:0] c2v_reg_394;
    reg signed [5:0] c2v_reg_395;
    reg signed [5:0] c2v_reg_396;
    reg signed [5:0] c2v_reg_397;
    reg signed [5:0] c2v_reg_398;
    reg signed [5:0] c2v_reg_399;
    reg signed [5:0] c2v_reg_400;
    reg signed [5:0] c2v_reg_401;
    reg signed [5:0] c2v_reg_402;
    reg signed [5:0] c2v_reg_403;
    reg signed [5:0] c2v_reg_404;
    reg signed [5:0] c2v_reg_405;
    reg signed [5:0] c2v_reg_406;
    reg signed [5:0] c2v_reg_407;
    reg signed [5:0] c2v_reg_408;
    reg signed [5:0] c2v_reg_409;
    reg signed [5:0] c2v_reg_410;
    reg signed [5:0] c2v_reg_411;
    reg signed [5:0] c2v_reg_412;
    reg signed [5:0] c2v_reg_413;
    reg signed [5:0] c2v_reg_414;
    reg signed [5:0] c2v_reg_415;
    reg signed [5:0] c2v_reg_416;
    reg signed [5:0] c2v_reg_417;
    reg signed [5:0] c2v_reg_418;
    reg signed [5:0] c2v_reg_419;
    reg signed [5:0] c2v_reg_420;
    reg signed [5:0] c2v_reg_421;
    reg signed [5:0] c2v_reg_422;
    reg signed [5:0] c2v_reg_423;
    reg signed [5:0] c2v_reg_424;
    reg signed [5:0] c2v_reg_425;
    reg signed [5:0] c2v_reg_426;
    reg signed [5:0] c2v_reg_427;
    reg signed [5:0] c2v_reg_428;
    reg signed [5:0] c2v_reg_429;
    reg signed [5:0] c2v_reg_430;
    reg signed [5:0] c2v_reg_431;
    reg signed [5:0] c2v_reg_432;
    reg signed [5:0] c2v_reg_433;
    reg signed [5:0] c2v_reg_434;
    reg signed [5:0] c2v_reg_435;
    reg signed [5:0] c2v_reg_436;
    reg signed [5:0] c2v_reg_437;
    reg signed [5:0] c2v_reg_438;
    reg signed [5:0] c2v_reg_439;
    reg signed [5:0] c2v_reg_440;
    reg signed [5:0] c2v_reg_441;
    reg signed [5:0] c2v_reg_442;
    reg signed [5:0] c2v_reg_443;
    reg signed [5:0] c2v_reg_444;
    reg signed [5:0] c2v_reg_445;
    reg signed [5:0] c2v_reg_446;
    reg signed [5:0] c2v_reg_447;
    reg signed [5:0] c2v_reg_448;
    reg signed [5:0] c2v_reg_449;
    reg signed [5:0] c2v_reg_450;
    reg signed [5:0] c2v_reg_451;
    reg signed [5:0] c2v_reg_452;
    reg signed [5:0] c2v_reg_453;
    reg signed [5:0] c2v_reg_454;
    reg signed [5:0] c2v_reg_455;
    reg signed [5:0] c2v_reg_456;
    reg signed [5:0] c2v_reg_457;
    reg signed [5:0] c2v_reg_458;
    reg signed [5:0] c2v_reg_459;
    reg signed [5:0] c2v_reg_460;
    reg signed [5:0] c2v_reg_461;
    reg signed [5:0] c2v_reg_462;
    reg signed [5:0] c2v_reg_463;
    reg signed [5:0] c2v_reg_464;
    reg signed [5:0] c2v_reg_465;
    reg signed [5:0] c2v_reg_466;
    reg signed [5:0] c2v_reg_467;
    reg signed [5:0] c2v_reg_468;
    reg signed [5:0] c2v_reg_469;
    reg signed [5:0] c2v_reg_470;
    reg signed [5:0] c2v_reg_471;
    reg signed [5:0] c2v_reg_472;
    reg signed [5:0] c2v_reg_473;
    reg signed [5:0] c2v_reg_474;
    reg signed [5:0] c2v_reg_475;
    reg signed [5:0] c2v_reg_476;
    reg signed [5:0] c2v_reg_477;
    reg signed [5:0] c2v_reg_478;
    reg signed [5:0] c2v_reg_479;
    reg signed [5:0] c2v_reg_480;
    reg signed [5:0] c2v_reg_481;
    reg signed [5:0] c2v_reg_482;
    reg signed [5:0] c2v_reg_483;
    reg signed [5:0] c2v_reg_484;
    reg signed [5:0] c2v_reg_485;
    reg signed [5:0] c2v_reg_486;
    reg signed [5:0] c2v_reg_487;
    reg signed [5:0] c2v_reg_488;
    reg signed [5:0] c2v_reg_489;
    reg signed [5:0] c2v_reg_490;
    reg signed [5:0] c2v_reg_491;
    reg signed [5:0] c2v_reg_492;
    reg signed [5:0] c2v_reg_493;
    reg signed [5:0] c2v_reg_494;
    reg signed [5:0] c2v_reg_495;
    reg signed [5:0] c2v_reg_496;
    reg signed [5:0] c2v_reg_497;
    reg signed [5:0] c2v_reg_498;
    reg signed [5:0] c2v_reg_499;
    reg signed [5:0] c2v_reg_500;
    reg signed [5:0] c2v_reg_501;
    reg signed [5:0] c2v_reg_502;
    reg signed [5:0] c2v_reg_503;
    reg signed [5:0] c2v_reg_504;
    reg signed [5:0] c2v_reg_505;
    reg signed [5:0] c2v_reg_506;
    reg signed [5:0] c2v_reg_507;
    reg signed [5:0] c2v_reg_508;
    reg signed [5:0] c2v_reg_509;
    reg signed [5:0] c2v_reg_510;
    reg signed [5:0] c2v_reg_511;
    reg signed [5:0] c2v_reg_512;
    reg signed [5:0] c2v_reg_513;
    reg signed [5:0] c2v_reg_514;
    reg signed [5:0] c2v_reg_515;
    reg signed [5:0] c2v_reg_516;
    reg signed [5:0] c2v_reg_517;
    reg signed [5:0] c2v_reg_518;
    reg signed [5:0] c2v_reg_519;
    reg signed [5:0] c2v_reg_520;
    reg signed [5:0] c2v_reg_521;
    reg signed [5:0] c2v_reg_522;
    reg signed [5:0] c2v_reg_523;
    reg signed [5:0] c2v_reg_524;
    reg signed [5:0] c2v_reg_525;
    reg signed [5:0] c2v_reg_526;
    reg signed [5:0] c2v_reg_527;
    reg signed [5:0] c2v_reg_528;
    reg signed [5:0] c2v_reg_529;
    reg signed [5:0] c2v_reg_530;
    reg signed [5:0] c2v_reg_531;
    reg signed [5:0] c2v_reg_532;
    reg signed [5:0] c2v_reg_533;
    reg signed [5:0] c2v_reg_534;
    reg signed [5:0] c2v_reg_535;
    reg signed [5:0] c2v_reg_536;
    reg signed [5:0] c2v_reg_537;
    reg signed [5:0] c2v_reg_538;
    reg signed [5:0] c2v_reg_539;
    reg signed [5:0] c2v_reg_540;
    reg signed [5:0] c2v_reg_541;
    reg signed [5:0] c2v_reg_542;
    reg signed [5:0] c2v_reg_543;
    reg signed [5:0] c2v_reg_544;
    reg signed [5:0] c2v_reg_545;
    reg signed [5:0] c2v_reg_546;
    reg signed [5:0] c2v_reg_547;
    reg signed [5:0] c2v_reg_548;
    reg signed [5:0] c2v_reg_549;
    reg signed [5:0] c2v_reg_550;
    reg signed [5:0] c2v_reg_551;
    reg signed [5:0] c2v_reg_552;
    reg signed [5:0] c2v_reg_553;
    reg signed [5:0] c2v_reg_554;
    reg signed [5:0] c2v_reg_555;
    reg signed [5:0] c2v_reg_556;
    reg signed [5:0] c2v_reg_557;
    reg signed [5:0] c2v_reg_558;
    reg signed [5:0] c2v_reg_559;
    reg signed [5:0] c2v_reg_560;
    reg signed [5:0] c2v_reg_561;
    reg signed [5:0] c2v_reg_562;
    reg signed [5:0] c2v_reg_563;
    reg signed [5:0] c2v_reg_564;
    reg signed [5:0] c2v_reg_565;
    reg signed [5:0] c2v_reg_566;
    reg signed [5:0] c2v_reg_567;
    reg signed [5:0] c2v_reg_568;
    reg signed [5:0] c2v_reg_569;
    reg signed [5:0] c2v_reg_570;
    reg signed [5:0] c2v_reg_571;
    reg signed [5:0] c2v_reg_572;
    reg signed [5:0] c2v_reg_573;
    reg signed [5:0] c2v_reg_574;
    reg signed [5:0] c2v_reg_575;
    reg signed [5:0] c2v_reg_576;
    reg signed [5:0] c2v_reg_577;
    reg signed [5:0] c2v_reg_578;
    reg signed [5:0] c2v_reg_579;
    reg signed [5:0] c2v_reg_580;
    reg signed [5:0] c2v_reg_581;
    reg signed [5:0] c2v_reg_582;
    reg signed [5:0] c2v_reg_583;
    reg signed [5:0] c2v_reg_584;
    reg signed [5:0] c2v_reg_585;
    reg signed [5:0] c2v_reg_586;
    reg signed [5:0] c2v_reg_587;
    reg signed [5:0] c2v_reg_588;
    reg signed [5:0] c2v_reg_589;
    reg signed [5:0] c2v_reg_590;
    reg signed [5:0] c2v_reg_591;
    reg signed [5:0] c2v_reg_592;
    reg signed [5:0] c2v_reg_593;
    reg signed [5:0] c2v_reg_594;
    reg signed [5:0] c2v_reg_595;
    reg signed [5:0] c2v_reg_596;
    reg signed [5:0] c2v_reg_597;
    reg signed [5:0] c2v_reg_598;
    reg signed [5:0] c2v_reg_599;
    reg signed [5:0] c2v_reg_600;
    reg signed [5:0] c2v_reg_601;
    reg signed [5:0] c2v_reg_602;
    reg signed [5:0] c2v_reg_603;
    reg signed [5:0] c2v_reg_604;
    reg signed [5:0] c2v_reg_605;
    reg signed [5:0] c2v_reg_606;
    reg signed [5:0] c2v_reg_607;
    reg signed [5:0] c2v_reg_608;
    reg signed [5:0] c2v_reg_609;
    reg signed [5:0] c2v_reg_610;
    reg signed [5:0] c2v_reg_611;
    reg signed [5:0] c2v_reg_612;
    reg signed [5:0] c2v_reg_613;
    reg signed [5:0] c2v_reg_614;
    reg signed [5:0] c2v_reg_615;
    reg signed [5:0] c2v_reg_616;
    reg signed [5:0] c2v_reg_617;
    reg signed [5:0] c2v_reg_618;
    reg signed [5:0] c2v_reg_619;
    reg signed [5:0] c2v_reg_620;
    reg signed [5:0] c2v_reg_621;
    reg signed [5:0] c2v_reg_622;
    reg signed [5:0] c2v_reg_623;
    reg signed [5:0] c2v_reg_624;
    reg signed [5:0] c2v_reg_625;
    reg signed [5:0] c2v_reg_626;
    reg signed [5:0] c2v_reg_627;
    reg signed [5:0] c2v_reg_628;
    reg signed [5:0] c2v_reg_629;
    reg signed [5:0] c2v_reg_630;
    reg signed [5:0] c2v_reg_631;
    reg signed [5:0] c2v_reg_632;
    reg signed [5:0] c2v_reg_633;
    reg signed [5:0] c2v_reg_634;
    reg signed [5:0] c2v_reg_635;
    reg signed [5:0] c2v_reg_636;
    reg signed [5:0] c2v_reg_637;
    reg signed [5:0] c2v_reg_638;
    reg signed [5:0] c2v_reg_639;
    reg signed [5:0] c2v_reg_640;
    reg signed [5:0] c2v_reg_641;
    reg signed [5:0] c2v_reg_642;
    reg signed [5:0] c2v_reg_643;
    reg signed [5:0] c2v_reg_644;
    reg signed [5:0] c2v_reg_645;
    reg signed [5:0] c2v_reg_646;
    reg signed [5:0] c2v_reg_647;
    reg signed [5:0] c2v_reg_648;
    reg signed [5:0] c2v_reg_649;
    reg signed [5:0] c2v_reg_650;
    reg signed [5:0] c2v_reg_651;
    reg signed [5:0] c2v_reg_652;
    reg signed [5:0] c2v_reg_653;
    reg signed [5:0] c2v_reg_654;
    reg signed [5:0] c2v_reg_655;
    reg signed [5:0] c2v_reg_656;
    reg signed [5:0] c2v_reg_657;
    reg signed [5:0] c2v_reg_658;
    reg signed [5:0] c2v_reg_659;
    reg signed [5:0] c2v_reg_660;
    reg signed [5:0] c2v_reg_661;
    reg signed [5:0] c2v_reg_662;
    reg signed [5:0] c2v_reg_663;
    reg signed [5:0] c2v_reg_664;
    reg signed [5:0] c2v_reg_665;
    reg signed [5:0] c2v_reg_666;
    reg signed [5:0] c2v_reg_667;
    reg signed [5:0] c2v_reg_668;
    reg signed [5:0] c2v_reg_669;
    reg signed [5:0] c2v_reg_670;
    reg signed [5:0] c2v_reg_671;
    reg signed [5:0] c2v_reg_672;
    reg signed [5:0] c2v_reg_673;
    reg signed [5:0] c2v_reg_674;
    reg signed [5:0] c2v_reg_675;
    reg signed [5:0] c2v_reg_676;
    reg signed [5:0] c2v_reg_677;
    reg signed [5:0] c2v_reg_678;
    reg signed [5:0] c2v_reg_679;
    reg signed [5:0] c2v_reg_680;
    reg signed [5:0] c2v_reg_681;
    reg signed [5:0] c2v_reg_682;
    reg signed [5:0] c2v_reg_683;
    reg signed [5:0] c2v_reg_684;
    reg signed [5:0] c2v_reg_685;
    reg signed [5:0] c2v_reg_686;
    reg signed [5:0] c2v_reg_687;
    reg signed [5:0] c2v_reg_688;
    reg signed [5:0] c2v_reg_689;
    reg signed [5:0] c2v_reg_690;
    reg signed [5:0] c2v_reg_691;
    reg signed [5:0] c2v_reg_692;
    reg signed [5:0] c2v_reg_693;
    reg signed [5:0] c2v_reg_694;
    reg signed [5:0] c2v_reg_695;
    reg signed [5:0] c2v_reg_696;
    reg signed [5:0] c2v_reg_697;
    reg signed [5:0] c2v_reg_698;
    reg signed [5:0] c2v_reg_699;
    reg signed [5:0] c2v_reg_700;
    reg signed [5:0] c2v_reg_701;
    reg signed [5:0] c2v_reg_702;
    reg signed [5:0] c2v_reg_703;

    // Layered Normalized Min-Sum Datapath (32 parallel CNU slot(s))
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_0[5], c2v_reg_0[5], c2v_reg_0});
                v2c_arr[1] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_1[5], c2v_reg_1[5], c2v_reg_1});
                v2c_arr[2] = clip_v2c({llr_reg_90[6], llr_reg_90} - {c2v_reg_2[5], c2v_reg_2[5], c2v_reg_2});
                v2c_arr[3] = clip_v2c({llr_reg_96[6], llr_reg_96} - {c2v_reg_3[5], c2v_reg_3[5], c2v_reg_3});
                v2c_arr[4] = clip_v2c({llr_reg_128[6], llr_reg_128} - {c2v_reg_4[5], c2v_reg_4[5], c2v_reg_4});
                v2c_arr[5] = clip_v2c({llr_reg_160[6], llr_reg_160} - {c2v_reg_5[5], c2v_reg_5[5], c2v_reg_5});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_192[5], c2v_reg_192[5], c2v_reg_192});
                v2c_arr[1] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_193[5], c2v_reg_193[5], c2v_reg_193});
                v2c_arr[2] = clip_v2c({llr_reg_101[6], llr_reg_101} - {c2v_reg_194[5], c2v_reg_194[5], c2v_reg_194});
                v2c_arr[3] = clip_v2c({llr_reg_160[6], llr_reg_160} - {c2v_reg_195[5], c2v_reg_195[5], c2v_reg_195});
                v2c_arr[4] = clip_v2c({llr_reg_192[6], llr_reg_192} - {c2v_reg_196[5], c2v_reg_196[5], c2v_reg_196});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_73[6], llr_reg_73} - {c2v_reg_352[5], c2v_reg_352[5], c2v_reg_352});
                v2c_arr[1] = clip_v2c({llr_reg_124[6], llr_reg_124} - {c2v_reg_353[5], c2v_reg_353[5], c2v_reg_353});
                v2c_arr[2] = clip_v2c({llr_reg_135[6], llr_reg_135} - {c2v_reg_354[5], c2v_reg_354[5], c2v_reg_354});
                v2c_arr[3] = clip_v2c({llr_reg_192[6], llr_reg_192} - {c2v_reg_355[5], c2v_reg_355[5], c2v_reg_355});
                v2c_arr[4] = clip_v2c({llr_reg_224[6], llr_reg_224} - {c2v_reg_356[5], c2v_reg_356[5], c2v_reg_356});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_512[5], c2v_reg_512[5], c2v_reg_512});
                v2c_arr[1] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_513[5], c2v_reg_513[5], c2v_reg_513});
                v2c_arr[2] = clip_v2c({llr_reg_95[6], llr_reg_95} - {c2v_reg_514[5], c2v_reg_514[5], c2v_reg_514});
                v2c_arr[3] = clip_v2c({llr_reg_97[6], llr_reg_97} - {c2v_reg_515[5], c2v_reg_515[5], c2v_reg_515});
                v2c_arr[4] = clip_v2c({llr_reg_128[6], llr_reg_128} - {c2v_reg_516[5], c2v_reg_516[5], c2v_reg_516});
                v2c_arr[5] = clip_v2c({llr_reg_224[6], llr_reg_224} - {c2v_reg_517[5], c2v_reg_517[5], c2v_reg_517});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_6[5], c2v_reg_6[5], c2v_reg_6});
                v2c_arr[1] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_7[5], c2v_reg_7[5], c2v_reg_7});
                v2c_arr[2] = clip_v2c({llr_reg_91[6], llr_reg_91} - {c2v_reg_8[5], c2v_reg_8[5], c2v_reg_8});
                v2c_arr[3] = clip_v2c({llr_reg_97[6], llr_reg_97} - {c2v_reg_9[5], c2v_reg_9[5], c2v_reg_9});
                v2c_arr[4] = clip_v2c({llr_reg_129[6], llr_reg_129} - {c2v_reg_10[5], c2v_reg_10[5], c2v_reg_10});
                v2c_arr[5] = clip_v2c({llr_reg_161[6], llr_reg_161} - {c2v_reg_11[5], c2v_reg_11[5], c2v_reg_11});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_197[5], c2v_reg_197[5], c2v_reg_197});
                v2c_arr[1] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_198[5], c2v_reg_198[5], c2v_reg_198});
                v2c_arr[2] = clip_v2c({llr_reg_102[6], llr_reg_102} - {c2v_reg_199[5], c2v_reg_199[5], c2v_reg_199});
                v2c_arr[3] = clip_v2c({llr_reg_161[6], llr_reg_161} - {c2v_reg_200[5], c2v_reg_200[5], c2v_reg_200});
                v2c_arr[4] = clip_v2c({llr_reg_193[6], llr_reg_193} - {c2v_reg_201[5], c2v_reg_201[5], c2v_reg_201});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_74[6], llr_reg_74} - {c2v_reg_357[5], c2v_reg_357[5], c2v_reg_357});
                v2c_arr[1] = clip_v2c({llr_reg_125[6], llr_reg_125} - {c2v_reg_358[5], c2v_reg_358[5], c2v_reg_358});
                v2c_arr[2] = clip_v2c({llr_reg_136[6], llr_reg_136} - {c2v_reg_359[5], c2v_reg_359[5], c2v_reg_359});
                v2c_arr[3] = clip_v2c({llr_reg_193[6], llr_reg_193} - {c2v_reg_360[5], c2v_reg_360[5], c2v_reg_360});
                v2c_arr[4] = clip_v2c({llr_reg_225[6], llr_reg_225} - {c2v_reg_361[5], c2v_reg_361[5], c2v_reg_361});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_518[5], c2v_reg_518[5], c2v_reg_518});
                v2c_arr[1] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_519[5], c2v_reg_519[5], c2v_reg_519});
                v2c_arr[2] = clip_v2c({llr_reg_64[6], llr_reg_64} - {c2v_reg_520[5], c2v_reg_520[5], c2v_reg_520});
                v2c_arr[3] = clip_v2c({llr_reg_98[6], llr_reg_98} - {c2v_reg_521[5], c2v_reg_521[5], c2v_reg_521});
                v2c_arr[4] = clip_v2c({llr_reg_129[6], llr_reg_129} - {c2v_reg_522[5], c2v_reg_522[5], c2v_reg_522});
                v2c_arr[5] = clip_v2c({llr_reg_225[6], llr_reg_225} - {c2v_reg_523[5], c2v_reg_523[5], c2v_reg_523});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_12[5], c2v_reg_12[5], c2v_reg_12});
                v2c_arr[1] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_13[5], c2v_reg_13[5], c2v_reg_13});
                v2c_arr[2] = clip_v2c({llr_reg_92[6], llr_reg_92} - {c2v_reg_14[5], c2v_reg_14[5], c2v_reg_14});
                v2c_arr[3] = clip_v2c({llr_reg_98[6], llr_reg_98} - {c2v_reg_15[5], c2v_reg_15[5], c2v_reg_15});
                v2c_arr[4] = clip_v2c({llr_reg_130[6], llr_reg_130} - {c2v_reg_16[5], c2v_reg_16[5], c2v_reg_16});
                v2c_arr[5] = clip_v2c({llr_reg_162[6], llr_reg_162} - {c2v_reg_17[5], c2v_reg_17[5], c2v_reg_17});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_202[5], c2v_reg_202[5], c2v_reg_202});
                v2c_arr[1] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_203[5], c2v_reg_203[5], c2v_reg_203});
                v2c_arr[2] = clip_v2c({llr_reg_103[6], llr_reg_103} - {c2v_reg_204[5], c2v_reg_204[5], c2v_reg_204});
                v2c_arr[3] = clip_v2c({llr_reg_162[6], llr_reg_162} - {c2v_reg_205[5], c2v_reg_205[5], c2v_reg_205});
                v2c_arr[4] = clip_v2c({llr_reg_194[6], llr_reg_194} - {c2v_reg_206[5], c2v_reg_206[5], c2v_reg_206});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_75[6], llr_reg_75} - {c2v_reg_362[5], c2v_reg_362[5], c2v_reg_362});
                v2c_arr[1] = clip_v2c({llr_reg_126[6], llr_reg_126} - {c2v_reg_363[5], c2v_reg_363[5], c2v_reg_363});
                v2c_arr[2] = clip_v2c({llr_reg_137[6], llr_reg_137} - {c2v_reg_364[5], c2v_reg_364[5], c2v_reg_364});
                v2c_arr[3] = clip_v2c({llr_reg_194[6], llr_reg_194} - {c2v_reg_365[5], c2v_reg_365[5], c2v_reg_365});
                v2c_arr[4] = clip_v2c({llr_reg_226[6], llr_reg_226} - {c2v_reg_366[5], c2v_reg_366[5], c2v_reg_366});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_524[5], c2v_reg_524[5], c2v_reg_524});
                v2c_arr[1] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_525[5], c2v_reg_525[5], c2v_reg_525});
                v2c_arr[2] = clip_v2c({llr_reg_65[6], llr_reg_65} - {c2v_reg_526[5], c2v_reg_526[5], c2v_reg_526});
                v2c_arr[3] = clip_v2c({llr_reg_99[6], llr_reg_99} - {c2v_reg_527[5], c2v_reg_527[5], c2v_reg_527});
                v2c_arr[4] = clip_v2c({llr_reg_130[6], llr_reg_130} - {c2v_reg_528[5], c2v_reg_528[5], c2v_reg_528});
                v2c_arr[5] = clip_v2c({llr_reg_226[6], llr_reg_226} - {c2v_reg_529[5], c2v_reg_529[5], c2v_reg_529});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_18[5], c2v_reg_18[5], c2v_reg_18});
                v2c_arr[1] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_19[5], c2v_reg_19[5], c2v_reg_19});
                v2c_arr[2] = clip_v2c({llr_reg_93[6], llr_reg_93} - {c2v_reg_20[5], c2v_reg_20[5], c2v_reg_20});
                v2c_arr[3] = clip_v2c({llr_reg_99[6], llr_reg_99} - {c2v_reg_21[5], c2v_reg_21[5], c2v_reg_21});
                v2c_arr[4] = clip_v2c({llr_reg_131[6], llr_reg_131} - {c2v_reg_22[5], c2v_reg_22[5], c2v_reg_22});
                v2c_arr[5] = clip_v2c({llr_reg_163[6], llr_reg_163} - {c2v_reg_23[5], c2v_reg_23[5], c2v_reg_23});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_207[5], c2v_reg_207[5], c2v_reg_207});
                v2c_arr[1] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_208[5], c2v_reg_208[5], c2v_reg_208});
                v2c_arr[2] = clip_v2c({llr_reg_104[6], llr_reg_104} - {c2v_reg_209[5], c2v_reg_209[5], c2v_reg_209});
                v2c_arr[3] = clip_v2c({llr_reg_163[6], llr_reg_163} - {c2v_reg_210[5], c2v_reg_210[5], c2v_reg_210});
                v2c_arr[4] = clip_v2c({llr_reg_195[6], llr_reg_195} - {c2v_reg_211[5], c2v_reg_211[5], c2v_reg_211});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_76[6], llr_reg_76} - {c2v_reg_367[5], c2v_reg_367[5], c2v_reg_367});
                v2c_arr[1] = clip_v2c({llr_reg_127[6], llr_reg_127} - {c2v_reg_368[5], c2v_reg_368[5], c2v_reg_368});
                v2c_arr[2] = clip_v2c({llr_reg_138[6], llr_reg_138} - {c2v_reg_369[5], c2v_reg_369[5], c2v_reg_369});
                v2c_arr[3] = clip_v2c({llr_reg_195[6], llr_reg_195} - {c2v_reg_370[5], c2v_reg_370[5], c2v_reg_370});
                v2c_arr[4] = clip_v2c({llr_reg_227[6], llr_reg_227} - {c2v_reg_371[5], c2v_reg_371[5], c2v_reg_371});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_530[5], c2v_reg_530[5], c2v_reg_530});
                v2c_arr[1] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_531[5], c2v_reg_531[5], c2v_reg_531});
                v2c_arr[2] = clip_v2c({llr_reg_66[6], llr_reg_66} - {c2v_reg_532[5], c2v_reg_532[5], c2v_reg_532});
                v2c_arr[3] = clip_v2c({llr_reg_100[6], llr_reg_100} - {c2v_reg_533[5], c2v_reg_533[5], c2v_reg_533});
                v2c_arr[4] = clip_v2c({llr_reg_131[6], llr_reg_131} - {c2v_reg_534[5], c2v_reg_534[5], c2v_reg_534});
                v2c_arr[5] = clip_v2c({llr_reg_227[6], llr_reg_227} - {c2v_reg_535[5], c2v_reg_535[5], c2v_reg_535});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_24[5], c2v_reg_24[5], c2v_reg_24});
                v2c_arr[1] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_25[5], c2v_reg_25[5], c2v_reg_25});
                v2c_arr[2] = clip_v2c({llr_reg_94[6], llr_reg_94} - {c2v_reg_26[5], c2v_reg_26[5], c2v_reg_26});
                v2c_arr[3] = clip_v2c({llr_reg_100[6], llr_reg_100} - {c2v_reg_27[5], c2v_reg_27[5], c2v_reg_27});
                v2c_arr[4] = clip_v2c({llr_reg_132[6], llr_reg_132} - {c2v_reg_28[5], c2v_reg_28[5], c2v_reg_28});
                v2c_arr[5] = clip_v2c({llr_reg_164[6], llr_reg_164} - {c2v_reg_29[5], c2v_reg_29[5], c2v_reg_29});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_212[5], c2v_reg_212[5], c2v_reg_212});
                v2c_arr[1] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_213[5], c2v_reg_213[5], c2v_reg_213});
                v2c_arr[2] = clip_v2c({llr_reg_105[6], llr_reg_105} - {c2v_reg_214[5], c2v_reg_214[5], c2v_reg_214});
                v2c_arr[3] = clip_v2c({llr_reg_164[6], llr_reg_164} - {c2v_reg_215[5], c2v_reg_215[5], c2v_reg_215});
                v2c_arr[4] = clip_v2c({llr_reg_196[6], llr_reg_196} - {c2v_reg_216[5], c2v_reg_216[5], c2v_reg_216});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_77[6], llr_reg_77} - {c2v_reg_372[5], c2v_reg_372[5], c2v_reg_372});
                v2c_arr[1] = clip_v2c({llr_reg_96[6], llr_reg_96} - {c2v_reg_373[5], c2v_reg_373[5], c2v_reg_373});
                v2c_arr[2] = clip_v2c({llr_reg_139[6], llr_reg_139} - {c2v_reg_374[5], c2v_reg_374[5], c2v_reg_374});
                v2c_arr[3] = clip_v2c({llr_reg_196[6], llr_reg_196} - {c2v_reg_375[5], c2v_reg_375[5], c2v_reg_375});
                v2c_arr[4] = clip_v2c({llr_reg_228[6], llr_reg_228} - {c2v_reg_376[5], c2v_reg_376[5], c2v_reg_376});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_536[5], c2v_reg_536[5], c2v_reg_536});
                v2c_arr[1] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_537[5], c2v_reg_537[5], c2v_reg_537});
                v2c_arr[2] = clip_v2c({llr_reg_67[6], llr_reg_67} - {c2v_reg_538[5], c2v_reg_538[5], c2v_reg_538});
                v2c_arr[3] = clip_v2c({llr_reg_101[6], llr_reg_101} - {c2v_reg_539[5], c2v_reg_539[5], c2v_reg_539});
                v2c_arr[4] = clip_v2c({llr_reg_132[6], llr_reg_132} - {c2v_reg_540[5], c2v_reg_540[5], c2v_reg_540});
                v2c_arr[5] = clip_v2c({llr_reg_228[6], llr_reg_228} - {c2v_reg_541[5], c2v_reg_541[5], c2v_reg_541});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_30[5], c2v_reg_30[5], c2v_reg_30});
                v2c_arr[1] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_31[5], c2v_reg_31[5], c2v_reg_31});
                v2c_arr[2] = clip_v2c({llr_reg_95[6], llr_reg_95} - {c2v_reg_32[5], c2v_reg_32[5], c2v_reg_32});
                v2c_arr[3] = clip_v2c({llr_reg_101[6], llr_reg_101} - {c2v_reg_33[5], c2v_reg_33[5], c2v_reg_33});
                v2c_arr[4] = clip_v2c({llr_reg_133[6], llr_reg_133} - {c2v_reg_34[5], c2v_reg_34[5], c2v_reg_34});
                v2c_arr[5] = clip_v2c({llr_reg_165[6], llr_reg_165} - {c2v_reg_35[5], c2v_reg_35[5], c2v_reg_35});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_217[5], c2v_reg_217[5], c2v_reg_217});
                v2c_arr[1] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_218[5], c2v_reg_218[5], c2v_reg_218});
                v2c_arr[2] = clip_v2c({llr_reg_106[6], llr_reg_106} - {c2v_reg_219[5], c2v_reg_219[5], c2v_reg_219});
                v2c_arr[3] = clip_v2c({llr_reg_165[6], llr_reg_165} - {c2v_reg_220[5], c2v_reg_220[5], c2v_reg_220});
                v2c_arr[4] = clip_v2c({llr_reg_197[6], llr_reg_197} - {c2v_reg_221[5], c2v_reg_221[5], c2v_reg_221});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_78[6], llr_reg_78} - {c2v_reg_377[5], c2v_reg_377[5], c2v_reg_377});
                v2c_arr[1] = clip_v2c({llr_reg_97[6], llr_reg_97} - {c2v_reg_378[5], c2v_reg_378[5], c2v_reg_378});
                v2c_arr[2] = clip_v2c({llr_reg_140[6], llr_reg_140} - {c2v_reg_379[5], c2v_reg_379[5], c2v_reg_379});
                v2c_arr[3] = clip_v2c({llr_reg_197[6], llr_reg_197} - {c2v_reg_380[5], c2v_reg_380[5], c2v_reg_380});
                v2c_arr[4] = clip_v2c({llr_reg_229[6], llr_reg_229} - {c2v_reg_381[5], c2v_reg_381[5], c2v_reg_381});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_542[5], c2v_reg_542[5], c2v_reg_542});
                v2c_arr[1] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_543[5], c2v_reg_543[5], c2v_reg_543});
                v2c_arr[2] = clip_v2c({llr_reg_68[6], llr_reg_68} - {c2v_reg_544[5], c2v_reg_544[5], c2v_reg_544});
                v2c_arr[3] = clip_v2c({llr_reg_102[6], llr_reg_102} - {c2v_reg_545[5], c2v_reg_545[5], c2v_reg_545});
                v2c_arr[4] = clip_v2c({llr_reg_133[6], llr_reg_133} - {c2v_reg_546[5], c2v_reg_546[5], c2v_reg_546});
                v2c_arr[5] = clip_v2c({llr_reg_229[6], llr_reg_229} - {c2v_reg_547[5], c2v_reg_547[5], c2v_reg_547});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_36[5], c2v_reg_36[5], c2v_reg_36});
                v2c_arr[1] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_37[5], c2v_reg_37[5], c2v_reg_37});
                v2c_arr[2] = clip_v2c({llr_reg_64[6], llr_reg_64} - {c2v_reg_38[5], c2v_reg_38[5], c2v_reg_38});
                v2c_arr[3] = clip_v2c({llr_reg_102[6], llr_reg_102} - {c2v_reg_39[5], c2v_reg_39[5], c2v_reg_39});
                v2c_arr[4] = clip_v2c({llr_reg_134[6], llr_reg_134} - {c2v_reg_40[5], c2v_reg_40[5], c2v_reg_40});
                v2c_arr[5] = clip_v2c({llr_reg_166[6], llr_reg_166} - {c2v_reg_41[5], c2v_reg_41[5], c2v_reg_41});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_222[5], c2v_reg_222[5], c2v_reg_222});
                v2c_arr[1] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_223[5], c2v_reg_223[5], c2v_reg_223});
                v2c_arr[2] = clip_v2c({llr_reg_107[6], llr_reg_107} - {c2v_reg_224[5], c2v_reg_224[5], c2v_reg_224});
                v2c_arr[3] = clip_v2c({llr_reg_166[6], llr_reg_166} - {c2v_reg_225[5], c2v_reg_225[5], c2v_reg_225});
                v2c_arr[4] = clip_v2c({llr_reg_198[6], llr_reg_198} - {c2v_reg_226[5], c2v_reg_226[5], c2v_reg_226});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_79[6], llr_reg_79} - {c2v_reg_382[5], c2v_reg_382[5], c2v_reg_382});
                v2c_arr[1] = clip_v2c({llr_reg_98[6], llr_reg_98} - {c2v_reg_383[5], c2v_reg_383[5], c2v_reg_383});
                v2c_arr[2] = clip_v2c({llr_reg_141[6], llr_reg_141} - {c2v_reg_384[5], c2v_reg_384[5], c2v_reg_384});
                v2c_arr[3] = clip_v2c({llr_reg_198[6], llr_reg_198} - {c2v_reg_385[5], c2v_reg_385[5], c2v_reg_385});
                v2c_arr[4] = clip_v2c({llr_reg_230[6], llr_reg_230} - {c2v_reg_386[5], c2v_reg_386[5], c2v_reg_386});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_548[5], c2v_reg_548[5], c2v_reg_548});
                v2c_arr[1] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_549[5], c2v_reg_549[5], c2v_reg_549});
                v2c_arr[2] = clip_v2c({llr_reg_69[6], llr_reg_69} - {c2v_reg_550[5], c2v_reg_550[5], c2v_reg_550});
                v2c_arr[3] = clip_v2c({llr_reg_103[6], llr_reg_103} - {c2v_reg_551[5], c2v_reg_551[5], c2v_reg_551});
                v2c_arr[4] = clip_v2c({llr_reg_134[6], llr_reg_134} - {c2v_reg_552[5], c2v_reg_552[5], c2v_reg_552});
                v2c_arr[5] = clip_v2c({llr_reg_230[6], llr_reg_230} - {c2v_reg_553[5], c2v_reg_553[5], c2v_reg_553});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_42[5], c2v_reg_42[5], c2v_reg_42});
                v2c_arr[1] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_43[5], c2v_reg_43[5], c2v_reg_43});
                v2c_arr[2] = clip_v2c({llr_reg_65[6], llr_reg_65} - {c2v_reg_44[5], c2v_reg_44[5], c2v_reg_44});
                v2c_arr[3] = clip_v2c({llr_reg_103[6], llr_reg_103} - {c2v_reg_45[5], c2v_reg_45[5], c2v_reg_45});
                v2c_arr[4] = clip_v2c({llr_reg_135[6], llr_reg_135} - {c2v_reg_46[5], c2v_reg_46[5], c2v_reg_46});
                v2c_arr[5] = clip_v2c({llr_reg_167[6], llr_reg_167} - {c2v_reg_47[5], c2v_reg_47[5], c2v_reg_47});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_227[5], c2v_reg_227[5], c2v_reg_227});
                v2c_arr[1] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_228[5], c2v_reg_228[5], c2v_reg_228});
                v2c_arr[2] = clip_v2c({llr_reg_108[6], llr_reg_108} - {c2v_reg_229[5], c2v_reg_229[5], c2v_reg_229});
                v2c_arr[3] = clip_v2c({llr_reg_167[6], llr_reg_167} - {c2v_reg_230[5], c2v_reg_230[5], c2v_reg_230});
                v2c_arr[4] = clip_v2c({llr_reg_199[6], llr_reg_199} - {c2v_reg_231[5], c2v_reg_231[5], c2v_reg_231});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_80[6], llr_reg_80} - {c2v_reg_387[5], c2v_reg_387[5], c2v_reg_387});
                v2c_arr[1] = clip_v2c({llr_reg_99[6], llr_reg_99} - {c2v_reg_388[5], c2v_reg_388[5], c2v_reg_388});
                v2c_arr[2] = clip_v2c({llr_reg_142[6], llr_reg_142} - {c2v_reg_389[5], c2v_reg_389[5], c2v_reg_389});
                v2c_arr[3] = clip_v2c({llr_reg_199[6], llr_reg_199} - {c2v_reg_390[5], c2v_reg_390[5], c2v_reg_390});
                v2c_arr[4] = clip_v2c({llr_reg_231[6], llr_reg_231} - {c2v_reg_391[5], c2v_reg_391[5], c2v_reg_391});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_554[5], c2v_reg_554[5], c2v_reg_554});
                v2c_arr[1] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_555[5], c2v_reg_555[5], c2v_reg_555});
                v2c_arr[2] = clip_v2c({llr_reg_70[6], llr_reg_70} - {c2v_reg_556[5], c2v_reg_556[5], c2v_reg_556});
                v2c_arr[3] = clip_v2c({llr_reg_104[6], llr_reg_104} - {c2v_reg_557[5], c2v_reg_557[5], c2v_reg_557});
                v2c_arr[4] = clip_v2c({llr_reg_135[6], llr_reg_135} - {c2v_reg_558[5], c2v_reg_558[5], c2v_reg_558});
                v2c_arr[5] = clip_v2c({llr_reg_231[6], llr_reg_231} - {c2v_reg_559[5], c2v_reg_559[5], c2v_reg_559});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_48[5], c2v_reg_48[5], c2v_reg_48});
                v2c_arr[1] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_49[5], c2v_reg_49[5], c2v_reg_49});
                v2c_arr[2] = clip_v2c({llr_reg_66[6], llr_reg_66} - {c2v_reg_50[5], c2v_reg_50[5], c2v_reg_50});
                v2c_arr[3] = clip_v2c({llr_reg_104[6], llr_reg_104} - {c2v_reg_51[5], c2v_reg_51[5], c2v_reg_51});
                v2c_arr[4] = clip_v2c({llr_reg_136[6], llr_reg_136} - {c2v_reg_52[5], c2v_reg_52[5], c2v_reg_52});
                v2c_arr[5] = clip_v2c({llr_reg_168[6], llr_reg_168} - {c2v_reg_53[5], c2v_reg_53[5], c2v_reg_53});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_232[5], c2v_reg_232[5], c2v_reg_232});
                v2c_arr[1] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_233[5], c2v_reg_233[5], c2v_reg_233});
                v2c_arr[2] = clip_v2c({llr_reg_109[6], llr_reg_109} - {c2v_reg_234[5], c2v_reg_234[5], c2v_reg_234});
                v2c_arr[3] = clip_v2c({llr_reg_168[6], llr_reg_168} - {c2v_reg_235[5], c2v_reg_235[5], c2v_reg_235});
                v2c_arr[4] = clip_v2c({llr_reg_200[6], llr_reg_200} - {c2v_reg_236[5], c2v_reg_236[5], c2v_reg_236});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_81[6], llr_reg_81} - {c2v_reg_392[5], c2v_reg_392[5], c2v_reg_392});
                v2c_arr[1] = clip_v2c({llr_reg_100[6], llr_reg_100} - {c2v_reg_393[5], c2v_reg_393[5], c2v_reg_393});
                v2c_arr[2] = clip_v2c({llr_reg_143[6], llr_reg_143} - {c2v_reg_394[5], c2v_reg_394[5], c2v_reg_394});
                v2c_arr[3] = clip_v2c({llr_reg_200[6], llr_reg_200} - {c2v_reg_395[5], c2v_reg_395[5], c2v_reg_395});
                v2c_arr[4] = clip_v2c({llr_reg_232[6], llr_reg_232} - {c2v_reg_396[5], c2v_reg_396[5], c2v_reg_396});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_560[5], c2v_reg_560[5], c2v_reg_560});
                v2c_arr[1] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_561[5], c2v_reg_561[5], c2v_reg_561});
                v2c_arr[2] = clip_v2c({llr_reg_71[6], llr_reg_71} - {c2v_reg_562[5], c2v_reg_562[5], c2v_reg_562});
                v2c_arr[3] = clip_v2c({llr_reg_105[6], llr_reg_105} - {c2v_reg_563[5], c2v_reg_563[5], c2v_reg_563});
                v2c_arr[4] = clip_v2c({llr_reg_136[6], llr_reg_136} - {c2v_reg_564[5], c2v_reg_564[5], c2v_reg_564});
                v2c_arr[5] = clip_v2c({llr_reg_232[6], llr_reg_232} - {c2v_reg_565[5], c2v_reg_565[5], c2v_reg_565});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_54[5], c2v_reg_54[5], c2v_reg_54});
                v2c_arr[1] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_55[5], c2v_reg_55[5], c2v_reg_55});
                v2c_arr[2] = clip_v2c({llr_reg_67[6], llr_reg_67} - {c2v_reg_56[5], c2v_reg_56[5], c2v_reg_56});
                v2c_arr[3] = clip_v2c({llr_reg_105[6], llr_reg_105} - {c2v_reg_57[5], c2v_reg_57[5], c2v_reg_57});
                v2c_arr[4] = clip_v2c({llr_reg_137[6], llr_reg_137} - {c2v_reg_58[5], c2v_reg_58[5], c2v_reg_58});
                v2c_arr[5] = clip_v2c({llr_reg_169[6], llr_reg_169} - {c2v_reg_59[5], c2v_reg_59[5], c2v_reg_59});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_237[5], c2v_reg_237[5], c2v_reg_237});
                v2c_arr[1] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_238[5], c2v_reg_238[5], c2v_reg_238});
                v2c_arr[2] = clip_v2c({llr_reg_110[6], llr_reg_110} - {c2v_reg_239[5], c2v_reg_239[5], c2v_reg_239});
                v2c_arr[3] = clip_v2c({llr_reg_169[6], llr_reg_169} - {c2v_reg_240[5], c2v_reg_240[5], c2v_reg_240});
                v2c_arr[4] = clip_v2c({llr_reg_201[6], llr_reg_201} - {c2v_reg_241[5], c2v_reg_241[5], c2v_reg_241});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_82[6], llr_reg_82} - {c2v_reg_397[5], c2v_reg_397[5], c2v_reg_397});
                v2c_arr[1] = clip_v2c({llr_reg_101[6], llr_reg_101} - {c2v_reg_398[5], c2v_reg_398[5], c2v_reg_398});
                v2c_arr[2] = clip_v2c({llr_reg_144[6], llr_reg_144} - {c2v_reg_399[5], c2v_reg_399[5], c2v_reg_399});
                v2c_arr[3] = clip_v2c({llr_reg_201[6], llr_reg_201} - {c2v_reg_400[5], c2v_reg_400[5], c2v_reg_400});
                v2c_arr[4] = clip_v2c({llr_reg_233[6], llr_reg_233} - {c2v_reg_401[5], c2v_reg_401[5], c2v_reg_401});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_566[5], c2v_reg_566[5], c2v_reg_566});
                v2c_arr[1] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_567[5], c2v_reg_567[5], c2v_reg_567});
                v2c_arr[2] = clip_v2c({llr_reg_72[6], llr_reg_72} - {c2v_reg_568[5], c2v_reg_568[5], c2v_reg_568});
                v2c_arr[3] = clip_v2c({llr_reg_106[6], llr_reg_106} - {c2v_reg_569[5], c2v_reg_569[5], c2v_reg_569});
                v2c_arr[4] = clip_v2c({llr_reg_137[6], llr_reg_137} - {c2v_reg_570[5], c2v_reg_570[5], c2v_reg_570});
                v2c_arr[5] = clip_v2c({llr_reg_233[6], llr_reg_233} - {c2v_reg_571[5], c2v_reg_571[5], c2v_reg_571});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_60[5], c2v_reg_60[5], c2v_reg_60});
                v2c_arr[1] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_61[5], c2v_reg_61[5], c2v_reg_61});
                v2c_arr[2] = clip_v2c({llr_reg_68[6], llr_reg_68} - {c2v_reg_62[5], c2v_reg_62[5], c2v_reg_62});
                v2c_arr[3] = clip_v2c({llr_reg_106[6], llr_reg_106} - {c2v_reg_63[5], c2v_reg_63[5], c2v_reg_63});
                v2c_arr[4] = clip_v2c({llr_reg_138[6], llr_reg_138} - {c2v_reg_64[5], c2v_reg_64[5], c2v_reg_64});
                v2c_arr[5] = clip_v2c({llr_reg_170[6], llr_reg_170} - {c2v_reg_65[5], c2v_reg_65[5], c2v_reg_65});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_242[5], c2v_reg_242[5], c2v_reg_242});
                v2c_arr[1] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_243[5], c2v_reg_243[5], c2v_reg_243});
                v2c_arr[2] = clip_v2c({llr_reg_111[6], llr_reg_111} - {c2v_reg_244[5], c2v_reg_244[5], c2v_reg_244});
                v2c_arr[3] = clip_v2c({llr_reg_170[6], llr_reg_170} - {c2v_reg_245[5], c2v_reg_245[5], c2v_reg_245});
                v2c_arr[4] = clip_v2c({llr_reg_202[6], llr_reg_202} - {c2v_reg_246[5], c2v_reg_246[5], c2v_reg_246});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_83[6], llr_reg_83} - {c2v_reg_402[5], c2v_reg_402[5], c2v_reg_402});
                v2c_arr[1] = clip_v2c({llr_reg_102[6], llr_reg_102} - {c2v_reg_403[5], c2v_reg_403[5], c2v_reg_403});
                v2c_arr[2] = clip_v2c({llr_reg_145[6], llr_reg_145} - {c2v_reg_404[5], c2v_reg_404[5], c2v_reg_404});
                v2c_arr[3] = clip_v2c({llr_reg_202[6], llr_reg_202} - {c2v_reg_405[5], c2v_reg_405[5], c2v_reg_405});
                v2c_arr[4] = clip_v2c({llr_reg_234[6], llr_reg_234} - {c2v_reg_406[5], c2v_reg_406[5], c2v_reg_406});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_572[5], c2v_reg_572[5], c2v_reg_572});
                v2c_arr[1] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_573[5], c2v_reg_573[5], c2v_reg_573});
                v2c_arr[2] = clip_v2c({llr_reg_73[6], llr_reg_73} - {c2v_reg_574[5], c2v_reg_574[5], c2v_reg_574});
                v2c_arr[3] = clip_v2c({llr_reg_107[6], llr_reg_107} - {c2v_reg_575[5], c2v_reg_575[5], c2v_reg_575});
                v2c_arr[4] = clip_v2c({llr_reg_138[6], llr_reg_138} - {c2v_reg_576[5], c2v_reg_576[5], c2v_reg_576});
                v2c_arr[5] = clip_v2c({llr_reg_234[6], llr_reg_234} - {c2v_reg_577[5], c2v_reg_577[5], c2v_reg_577});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_66[5], c2v_reg_66[5], c2v_reg_66});
                v2c_arr[1] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_67[5], c2v_reg_67[5], c2v_reg_67});
                v2c_arr[2] = clip_v2c({llr_reg_69[6], llr_reg_69} - {c2v_reg_68[5], c2v_reg_68[5], c2v_reg_68});
                v2c_arr[3] = clip_v2c({llr_reg_107[6], llr_reg_107} - {c2v_reg_69[5], c2v_reg_69[5], c2v_reg_69});
                v2c_arr[4] = clip_v2c({llr_reg_139[6], llr_reg_139} - {c2v_reg_70[5], c2v_reg_70[5], c2v_reg_70});
                v2c_arr[5] = clip_v2c({llr_reg_171[6], llr_reg_171} - {c2v_reg_71[5], c2v_reg_71[5], c2v_reg_71});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_247[5], c2v_reg_247[5], c2v_reg_247});
                v2c_arr[1] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_248[5], c2v_reg_248[5], c2v_reg_248});
                v2c_arr[2] = clip_v2c({llr_reg_112[6], llr_reg_112} - {c2v_reg_249[5], c2v_reg_249[5], c2v_reg_249});
                v2c_arr[3] = clip_v2c({llr_reg_171[6], llr_reg_171} - {c2v_reg_250[5], c2v_reg_250[5], c2v_reg_250});
                v2c_arr[4] = clip_v2c({llr_reg_203[6], llr_reg_203} - {c2v_reg_251[5], c2v_reg_251[5], c2v_reg_251});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_84[6], llr_reg_84} - {c2v_reg_407[5], c2v_reg_407[5], c2v_reg_407});
                v2c_arr[1] = clip_v2c({llr_reg_103[6], llr_reg_103} - {c2v_reg_408[5], c2v_reg_408[5], c2v_reg_408});
                v2c_arr[2] = clip_v2c({llr_reg_146[6], llr_reg_146} - {c2v_reg_409[5], c2v_reg_409[5], c2v_reg_409});
                v2c_arr[3] = clip_v2c({llr_reg_203[6], llr_reg_203} - {c2v_reg_410[5], c2v_reg_410[5], c2v_reg_410});
                v2c_arr[4] = clip_v2c({llr_reg_235[6], llr_reg_235} - {c2v_reg_411[5], c2v_reg_411[5], c2v_reg_411});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_12[6], llr_reg_12} - {c2v_reg_578[5], c2v_reg_578[5], c2v_reg_578});
                v2c_arr[1] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_579[5], c2v_reg_579[5], c2v_reg_579});
                v2c_arr[2] = clip_v2c({llr_reg_74[6], llr_reg_74} - {c2v_reg_580[5], c2v_reg_580[5], c2v_reg_580});
                v2c_arr[3] = clip_v2c({llr_reg_108[6], llr_reg_108} - {c2v_reg_581[5], c2v_reg_581[5], c2v_reg_581});
                v2c_arr[4] = clip_v2c({llr_reg_139[6], llr_reg_139} - {c2v_reg_582[5], c2v_reg_582[5], c2v_reg_582});
                v2c_arr[5] = clip_v2c({llr_reg_235[6], llr_reg_235} - {c2v_reg_583[5], c2v_reg_583[5], c2v_reg_583});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_72[5], c2v_reg_72[5], c2v_reg_72});
                v2c_arr[1] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_73[5], c2v_reg_73[5], c2v_reg_73});
                v2c_arr[2] = clip_v2c({llr_reg_70[6], llr_reg_70} - {c2v_reg_74[5], c2v_reg_74[5], c2v_reg_74});
                v2c_arr[3] = clip_v2c({llr_reg_108[6], llr_reg_108} - {c2v_reg_75[5], c2v_reg_75[5], c2v_reg_75});
                v2c_arr[4] = clip_v2c({llr_reg_140[6], llr_reg_140} - {c2v_reg_76[5], c2v_reg_76[5], c2v_reg_76});
                v2c_arr[5] = clip_v2c({llr_reg_172[6], llr_reg_172} - {c2v_reg_77[5], c2v_reg_77[5], c2v_reg_77});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_252[5], c2v_reg_252[5], c2v_reg_252});
                v2c_arr[1] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_253[5], c2v_reg_253[5], c2v_reg_253});
                v2c_arr[2] = clip_v2c({llr_reg_113[6], llr_reg_113} - {c2v_reg_254[5], c2v_reg_254[5], c2v_reg_254});
                v2c_arr[3] = clip_v2c({llr_reg_172[6], llr_reg_172} - {c2v_reg_255[5], c2v_reg_255[5], c2v_reg_255});
                v2c_arr[4] = clip_v2c({llr_reg_204[6], llr_reg_204} - {c2v_reg_256[5], c2v_reg_256[5], c2v_reg_256});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_85[6], llr_reg_85} - {c2v_reg_412[5], c2v_reg_412[5], c2v_reg_412});
                v2c_arr[1] = clip_v2c({llr_reg_104[6], llr_reg_104} - {c2v_reg_413[5], c2v_reg_413[5], c2v_reg_413});
                v2c_arr[2] = clip_v2c({llr_reg_147[6], llr_reg_147} - {c2v_reg_414[5], c2v_reg_414[5], c2v_reg_414});
                v2c_arr[3] = clip_v2c({llr_reg_204[6], llr_reg_204} - {c2v_reg_415[5], c2v_reg_415[5], c2v_reg_415});
                v2c_arr[4] = clip_v2c({llr_reg_236[6], llr_reg_236} - {c2v_reg_416[5], c2v_reg_416[5], c2v_reg_416});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_13[6], llr_reg_13} - {c2v_reg_584[5], c2v_reg_584[5], c2v_reg_584});
                v2c_arr[1] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_585[5], c2v_reg_585[5], c2v_reg_585});
                v2c_arr[2] = clip_v2c({llr_reg_75[6], llr_reg_75} - {c2v_reg_586[5], c2v_reg_586[5], c2v_reg_586});
                v2c_arr[3] = clip_v2c({llr_reg_109[6], llr_reg_109} - {c2v_reg_587[5], c2v_reg_587[5], c2v_reg_587});
                v2c_arr[4] = clip_v2c({llr_reg_140[6], llr_reg_140} - {c2v_reg_588[5], c2v_reg_588[5], c2v_reg_588});
                v2c_arr[5] = clip_v2c({llr_reg_236[6], llr_reg_236} - {c2v_reg_589[5], c2v_reg_589[5], c2v_reg_589});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_78[5], c2v_reg_78[5], c2v_reg_78});
                v2c_arr[1] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_79[5], c2v_reg_79[5], c2v_reg_79});
                v2c_arr[2] = clip_v2c({llr_reg_71[6], llr_reg_71} - {c2v_reg_80[5], c2v_reg_80[5], c2v_reg_80});
                v2c_arr[3] = clip_v2c({llr_reg_109[6], llr_reg_109} - {c2v_reg_81[5], c2v_reg_81[5], c2v_reg_81});
                v2c_arr[4] = clip_v2c({llr_reg_141[6], llr_reg_141} - {c2v_reg_82[5], c2v_reg_82[5], c2v_reg_82});
                v2c_arr[5] = clip_v2c({llr_reg_173[6], llr_reg_173} - {c2v_reg_83[5], c2v_reg_83[5], c2v_reg_83});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_257[5], c2v_reg_257[5], c2v_reg_257});
                v2c_arr[1] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_258[5], c2v_reg_258[5], c2v_reg_258});
                v2c_arr[2] = clip_v2c({llr_reg_114[6], llr_reg_114} - {c2v_reg_259[5], c2v_reg_259[5], c2v_reg_259});
                v2c_arr[3] = clip_v2c({llr_reg_173[6], llr_reg_173} - {c2v_reg_260[5], c2v_reg_260[5], c2v_reg_260});
                v2c_arr[4] = clip_v2c({llr_reg_205[6], llr_reg_205} - {c2v_reg_261[5], c2v_reg_261[5], c2v_reg_261});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_86[6], llr_reg_86} - {c2v_reg_417[5], c2v_reg_417[5], c2v_reg_417});
                v2c_arr[1] = clip_v2c({llr_reg_105[6], llr_reg_105} - {c2v_reg_418[5], c2v_reg_418[5], c2v_reg_418});
                v2c_arr[2] = clip_v2c({llr_reg_148[6], llr_reg_148} - {c2v_reg_419[5], c2v_reg_419[5], c2v_reg_419});
                v2c_arr[3] = clip_v2c({llr_reg_205[6], llr_reg_205} - {c2v_reg_420[5], c2v_reg_420[5], c2v_reg_420});
                v2c_arr[4] = clip_v2c({llr_reg_237[6], llr_reg_237} - {c2v_reg_421[5], c2v_reg_421[5], c2v_reg_421});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_14[6], llr_reg_14} - {c2v_reg_590[5], c2v_reg_590[5], c2v_reg_590});
                v2c_arr[1] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_591[5], c2v_reg_591[5], c2v_reg_591});
                v2c_arr[2] = clip_v2c({llr_reg_76[6], llr_reg_76} - {c2v_reg_592[5], c2v_reg_592[5], c2v_reg_592});
                v2c_arr[3] = clip_v2c({llr_reg_110[6], llr_reg_110} - {c2v_reg_593[5], c2v_reg_593[5], c2v_reg_593});
                v2c_arr[4] = clip_v2c({llr_reg_141[6], llr_reg_141} - {c2v_reg_594[5], c2v_reg_594[5], c2v_reg_594});
                v2c_arr[5] = clip_v2c({llr_reg_237[6], llr_reg_237} - {c2v_reg_595[5], c2v_reg_595[5], c2v_reg_595});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_84[5], c2v_reg_84[5], c2v_reg_84});
                v2c_arr[1] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_85[5], c2v_reg_85[5], c2v_reg_85});
                v2c_arr[2] = clip_v2c({llr_reg_72[6], llr_reg_72} - {c2v_reg_86[5], c2v_reg_86[5], c2v_reg_86});
                v2c_arr[3] = clip_v2c({llr_reg_110[6], llr_reg_110} - {c2v_reg_87[5], c2v_reg_87[5], c2v_reg_87});
                v2c_arr[4] = clip_v2c({llr_reg_142[6], llr_reg_142} - {c2v_reg_88[5], c2v_reg_88[5], c2v_reg_88});
                v2c_arr[5] = clip_v2c({llr_reg_174[6], llr_reg_174} - {c2v_reg_89[5], c2v_reg_89[5], c2v_reg_89});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_262[5], c2v_reg_262[5], c2v_reg_262});
                v2c_arr[1] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_263[5], c2v_reg_263[5], c2v_reg_263});
                v2c_arr[2] = clip_v2c({llr_reg_115[6], llr_reg_115} - {c2v_reg_264[5], c2v_reg_264[5], c2v_reg_264});
                v2c_arr[3] = clip_v2c({llr_reg_174[6], llr_reg_174} - {c2v_reg_265[5], c2v_reg_265[5], c2v_reg_265});
                v2c_arr[4] = clip_v2c({llr_reg_206[6], llr_reg_206} - {c2v_reg_266[5], c2v_reg_266[5], c2v_reg_266});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_87[6], llr_reg_87} - {c2v_reg_422[5], c2v_reg_422[5], c2v_reg_422});
                v2c_arr[1] = clip_v2c({llr_reg_106[6], llr_reg_106} - {c2v_reg_423[5], c2v_reg_423[5], c2v_reg_423});
                v2c_arr[2] = clip_v2c({llr_reg_149[6], llr_reg_149} - {c2v_reg_424[5], c2v_reg_424[5], c2v_reg_424});
                v2c_arr[3] = clip_v2c({llr_reg_206[6], llr_reg_206} - {c2v_reg_425[5], c2v_reg_425[5], c2v_reg_425});
                v2c_arr[4] = clip_v2c({llr_reg_238[6], llr_reg_238} - {c2v_reg_426[5], c2v_reg_426[5], c2v_reg_426});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_15[6], llr_reg_15} - {c2v_reg_596[5], c2v_reg_596[5], c2v_reg_596});
                v2c_arr[1] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_597[5], c2v_reg_597[5], c2v_reg_597});
                v2c_arr[2] = clip_v2c({llr_reg_77[6], llr_reg_77} - {c2v_reg_598[5], c2v_reg_598[5], c2v_reg_598});
                v2c_arr[3] = clip_v2c({llr_reg_111[6], llr_reg_111} - {c2v_reg_599[5], c2v_reg_599[5], c2v_reg_599});
                v2c_arr[4] = clip_v2c({llr_reg_142[6], llr_reg_142} - {c2v_reg_600[5], c2v_reg_600[5], c2v_reg_600});
                v2c_arr[5] = clip_v2c({llr_reg_238[6], llr_reg_238} - {c2v_reg_601[5], c2v_reg_601[5], c2v_reg_601});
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_90[5], c2v_reg_90[5], c2v_reg_90});
                v2c_arr[1] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_91[5], c2v_reg_91[5], c2v_reg_91});
                v2c_arr[2] = clip_v2c({llr_reg_73[6], llr_reg_73} - {c2v_reg_92[5], c2v_reg_92[5], c2v_reg_92});
                v2c_arr[3] = clip_v2c({llr_reg_111[6], llr_reg_111} - {c2v_reg_93[5], c2v_reg_93[5], c2v_reg_93});
                v2c_arr[4] = clip_v2c({llr_reg_143[6], llr_reg_143} - {c2v_reg_94[5], c2v_reg_94[5], c2v_reg_94});
                v2c_arr[5] = clip_v2c({llr_reg_175[6], llr_reg_175} - {c2v_reg_95[5], c2v_reg_95[5], c2v_reg_95});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_267[5], c2v_reg_267[5], c2v_reg_267});
                v2c_arr[1] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_268[5], c2v_reg_268[5], c2v_reg_268});
                v2c_arr[2] = clip_v2c({llr_reg_116[6], llr_reg_116} - {c2v_reg_269[5], c2v_reg_269[5], c2v_reg_269});
                v2c_arr[3] = clip_v2c({llr_reg_175[6], llr_reg_175} - {c2v_reg_270[5], c2v_reg_270[5], c2v_reg_270});
                v2c_arr[4] = clip_v2c({llr_reg_207[6], llr_reg_207} - {c2v_reg_271[5], c2v_reg_271[5], c2v_reg_271});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_88[6], llr_reg_88} - {c2v_reg_427[5], c2v_reg_427[5], c2v_reg_427});
                v2c_arr[1] = clip_v2c({llr_reg_107[6], llr_reg_107} - {c2v_reg_428[5], c2v_reg_428[5], c2v_reg_428});
                v2c_arr[2] = clip_v2c({llr_reg_150[6], llr_reg_150} - {c2v_reg_429[5], c2v_reg_429[5], c2v_reg_429});
                v2c_arr[3] = clip_v2c({llr_reg_207[6], llr_reg_207} - {c2v_reg_430[5], c2v_reg_430[5], c2v_reg_430});
                v2c_arr[4] = clip_v2c({llr_reg_239[6], llr_reg_239} - {c2v_reg_431[5], c2v_reg_431[5], c2v_reg_431});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_16[6], llr_reg_16} - {c2v_reg_602[5], c2v_reg_602[5], c2v_reg_602});
                v2c_arr[1] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_603[5], c2v_reg_603[5], c2v_reg_603});
                v2c_arr[2] = clip_v2c({llr_reg_78[6], llr_reg_78} - {c2v_reg_604[5], c2v_reg_604[5], c2v_reg_604});
                v2c_arr[3] = clip_v2c({llr_reg_112[6], llr_reg_112} - {c2v_reg_605[5], c2v_reg_605[5], c2v_reg_605});
                v2c_arr[4] = clip_v2c({llr_reg_143[6], llr_reg_143} - {c2v_reg_606[5], c2v_reg_606[5], c2v_reg_606});
                v2c_arr[5] = clip_v2c({llr_reg_239[6], llr_reg_239} - {c2v_reg_607[5], c2v_reg_607[5], c2v_reg_607});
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

    reg signed [5:0] slot_16_out_c2v_0;
    reg signed [6:0] slot_16_out_llr_0;
    reg signed [5:0] slot_16_out_c2v_1;
    reg signed [6:0] slot_16_out_llr_1;
    reg signed [5:0] slot_16_out_c2v_2;
    reg signed [6:0] slot_16_out_llr_2;
    reg signed [5:0] slot_16_out_c2v_3;
    reg signed [6:0] slot_16_out_llr_3;
    reg signed [5:0] slot_16_out_c2v_4;
    reg signed [6:0] slot_16_out_llr_4;
    reg signed [5:0] slot_16_out_c2v_5;
    reg signed [6:0] slot_16_out_llr_5;
    always @(*) begin : blk_cnu_slot_16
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_96[5], c2v_reg_96[5], c2v_reg_96});
                v2c_arr[1] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_97[5], c2v_reg_97[5], c2v_reg_97});
                v2c_arr[2] = clip_v2c({llr_reg_74[6], llr_reg_74} - {c2v_reg_98[5], c2v_reg_98[5], c2v_reg_98});
                v2c_arr[3] = clip_v2c({llr_reg_112[6], llr_reg_112} - {c2v_reg_99[5], c2v_reg_99[5], c2v_reg_99});
                v2c_arr[4] = clip_v2c({llr_reg_144[6], llr_reg_144} - {c2v_reg_100[5], c2v_reg_100[5], c2v_reg_100});
                v2c_arr[5] = clip_v2c({llr_reg_176[6], llr_reg_176} - {c2v_reg_101[5], c2v_reg_101[5], c2v_reg_101});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_272[5], c2v_reg_272[5], c2v_reg_272});
                v2c_arr[1] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_273[5], c2v_reg_273[5], c2v_reg_273});
                v2c_arr[2] = clip_v2c({llr_reg_117[6], llr_reg_117} - {c2v_reg_274[5], c2v_reg_274[5], c2v_reg_274});
                v2c_arr[3] = clip_v2c({llr_reg_176[6], llr_reg_176} - {c2v_reg_275[5], c2v_reg_275[5], c2v_reg_275});
                v2c_arr[4] = clip_v2c({llr_reg_208[6], llr_reg_208} - {c2v_reg_276[5], c2v_reg_276[5], c2v_reg_276});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_89[6], llr_reg_89} - {c2v_reg_432[5], c2v_reg_432[5], c2v_reg_432});
                v2c_arr[1] = clip_v2c({llr_reg_108[6], llr_reg_108} - {c2v_reg_433[5], c2v_reg_433[5], c2v_reg_433});
                v2c_arr[2] = clip_v2c({llr_reg_151[6], llr_reg_151} - {c2v_reg_434[5], c2v_reg_434[5], c2v_reg_434});
                v2c_arr[3] = clip_v2c({llr_reg_208[6], llr_reg_208} - {c2v_reg_435[5], c2v_reg_435[5], c2v_reg_435});
                v2c_arr[4] = clip_v2c({llr_reg_240[6], llr_reg_240} - {c2v_reg_436[5], c2v_reg_436[5], c2v_reg_436});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_17[6], llr_reg_17} - {c2v_reg_608[5], c2v_reg_608[5], c2v_reg_608});
                v2c_arr[1] = clip_v2c({llr_reg_40[6], llr_reg_40} - {c2v_reg_609[5], c2v_reg_609[5], c2v_reg_609});
                v2c_arr[2] = clip_v2c({llr_reg_79[6], llr_reg_79} - {c2v_reg_610[5], c2v_reg_610[5], c2v_reg_610});
                v2c_arr[3] = clip_v2c({llr_reg_113[6], llr_reg_113} - {c2v_reg_611[5], c2v_reg_611[5], c2v_reg_611});
                v2c_arr[4] = clip_v2c({llr_reg_144[6], llr_reg_144} - {c2v_reg_612[5], c2v_reg_612[5], c2v_reg_612});
                v2c_arr[5] = clip_v2c({llr_reg_240[6], llr_reg_240} - {c2v_reg_613[5], c2v_reg_613[5], c2v_reg_613});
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
                    slot_16_out_c2v_0 = new_m;
                    slot_16_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_16_out_c2v_1 = new_m;
                    slot_16_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_16_out_c2v_2 = new_m;
                    slot_16_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_16_out_c2v_3 = new_m;
                    slot_16_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_16_out_c2v_4 = new_m;
                    slot_16_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_16_out_c2v_5 = new_m;
                    slot_16_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_17_out_c2v_0;
    reg signed [6:0] slot_17_out_llr_0;
    reg signed [5:0] slot_17_out_c2v_1;
    reg signed [6:0] slot_17_out_llr_1;
    reg signed [5:0] slot_17_out_c2v_2;
    reg signed [6:0] slot_17_out_llr_2;
    reg signed [5:0] slot_17_out_c2v_3;
    reg signed [6:0] slot_17_out_llr_3;
    reg signed [5:0] slot_17_out_c2v_4;
    reg signed [6:0] slot_17_out_llr_4;
    reg signed [5:0] slot_17_out_c2v_5;
    reg signed [6:0] slot_17_out_llr_5;
    always @(*) begin : blk_cnu_slot_17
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_102[5], c2v_reg_102[5], c2v_reg_102});
                v2c_arr[1] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_103[5], c2v_reg_103[5], c2v_reg_103});
                v2c_arr[2] = clip_v2c({llr_reg_75[6], llr_reg_75} - {c2v_reg_104[5], c2v_reg_104[5], c2v_reg_104});
                v2c_arr[3] = clip_v2c({llr_reg_113[6], llr_reg_113} - {c2v_reg_105[5], c2v_reg_105[5], c2v_reg_105});
                v2c_arr[4] = clip_v2c({llr_reg_145[6], llr_reg_145} - {c2v_reg_106[5], c2v_reg_106[5], c2v_reg_106});
                v2c_arr[5] = clip_v2c({llr_reg_177[6], llr_reg_177} - {c2v_reg_107[5], c2v_reg_107[5], c2v_reg_107});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_277[5], c2v_reg_277[5], c2v_reg_277});
                v2c_arr[1] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_278[5], c2v_reg_278[5], c2v_reg_278});
                v2c_arr[2] = clip_v2c({llr_reg_118[6], llr_reg_118} - {c2v_reg_279[5], c2v_reg_279[5], c2v_reg_279});
                v2c_arr[3] = clip_v2c({llr_reg_177[6], llr_reg_177} - {c2v_reg_280[5], c2v_reg_280[5], c2v_reg_280});
                v2c_arr[4] = clip_v2c({llr_reg_209[6], llr_reg_209} - {c2v_reg_281[5], c2v_reg_281[5], c2v_reg_281});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_90[6], llr_reg_90} - {c2v_reg_437[5], c2v_reg_437[5], c2v_reg_437});
                v2c_arr[1] = clip_v2c({llr_reg_109[6], llr_reg_109} - {c2v_reg_438[5], c2v_reg_438[5], c2v_reg_438});
                v2c_arr[2] = clip_v2c({llr_reg_152[6], llr_reg_152} - {c2v_reg_439[5], c2v_reg_439[5], c2v_reg_439});
                v2c_arr[3] = clip_v2c({llr_reg_209[6], llr_reg_209} - {c2v_reg_440[5], c2v_reg_440[5], c2v_reg_440});
                v2c_arr[4] = clip_v2c({llr_reg_241[6], llr_reg_241} - {c2v_reg_441[5], c2v_reg_441[5], c2v_reg_441});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_18[6], llr_reg_18} - {c2v_reg_614[5], c2v_reg_614[5], c2v_reg_614});
                v2c_arr[1] = clip_v2c({llr_reg_41[6], llr_reg_41} - {c2v_reg_615[5], c2v_reg_615[5], c2v_reg_615});
                v2c_arr[2] = clip_v2c({llr_reg_80[6], llr_reg_80} - {c2v_reg_616[5], c2v_reg_616[5], c2v_reg_616});
                v2c_arr[3] = clip_v2c({llr_reg_114[6], llr_reg_114} - {c2v_reg_617[5], c2v_reg_617[5], c2v_reg_617});
                v2c_arr[4] = clip_v2c({llr_reg_145[6], llr_reg_145} - {c2v_reg_618[5], c2v_reg_618[5], c2v_reg_618});
                v2c_arr[5] = clip_v2c({llr_reg_241[6], llr_reg_241} - {c2v_reg_619[5], c2v_reg_619[5], c2v_reg_619});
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
                    slot_17_out_c2v_0 = new_m;
                    slot_17_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_17_out_c2v_1 = new_m;
                    slot_17_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_17_out_c2v_2 = new_m;
                    slot_17_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_17_out_c2v_3 = new_m;
                    slot_17_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_17_out_c2v_4 = new_m;
                    slot_17_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_17_out_c2v_5 = new_m;
                    slot_17_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_18_out_c2v_0;
    reg signed [6:0] slot_18_out_llr_0;
    reg signed [5:0] slot_18_out_c2v_1;
    reg signed [6:0] slot_18_out_llr_1;
    reg signed [5:0] slot_18_out_c2v_2;
    reg signed [6:0] slot_18_out_llr_2;
    reg signed [5:0] slot_18_out_c2v_3;
    reg signed [6:0] slot_18_out_llr_3;
    reg signed [5:0] slot_18_out_c2v_4;
    reg signed [6:0] slot_18_out_llr_4;
    reg signed [5:0] slot_18_out_c2v_5;
    reg signed [6:0] slot_18_out_llr_5;
    always @(*) begin : blk_cnu_slot_18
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_108[5], c2v_reg_108[5], c2v_reg_108});
                v2c_arr[1] = clip_v2c({llr_reg_56[6], llr_reg_56} - {c2v_reg_109[5], c2v_reg_109[5], c2v_reg_109});
                v2c_arr[2] = clip_v2c({llr_reg_76[6], llr_reg_76} - {c2v_reg_110[5], c2v_reg_110[5], c2v_reg_110});
                v2c_arr[3] = clip_v2c({llr_reg_114[6], llr_reg_114} - {c2v_reg_111[5], c2v_reg_111[5], c2v_reg_111});
                v2c_arr[4] = clip_v2c({llr_reg_146[6], llr_reg_146} - {c2v_reg_112[5], c2v_reg_112[5], c2v_reg_112});
                v2c_arr[5] = clip_v2c({llr_reg_178[6], llr_reg_178} - {c2v_reg_113[5], c2v_reg_113[5], c2v_reg_113});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_282[5], c2v_reg_282[5], c2v_reg_282});
                v2c_arr[1] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_283[5], c2v_reg_283[5], c2v_reg_283});
                v2c_arr[2] = clip_v2c({llr_reg_119[6], llr_reg_119} - {c2v_reg_284[5], c2v_reg_284[5], c2v_reg_284});
                v2c_arr[3] = clip_v2c({llr_reg_178[6], llr_reg_178} - {c2v_reg_285[5], c2v_reg_285[5], c2v_reg_285});
                v2c_arr[4] = clip_v2c({llr_reg_210[6], llr_reg_210} - {c2v_reg_286[5], c2v_reg_286[5], c2v_reg_286});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_91[6], llr_reg_91} - {c2v_reg_442[5], c2v_reg_442[5], c2v_reg_442});
                v2c_arr[1] = clip_v2c({llr_reg_110[6], llr_reg_110} - {c2v_reg_443[5], c2v_reg_443[5], c2v_reg_443});
                v2c_arr[2] = clip_v2c({llr_reg_153[6], llr_reg_153} - {c2v_reg_444[5], c2v_reg_444[5], c2v_reg_444});
                v2c_arr[3] = clip_v2c({llr_reg_210[6], llr_reg_210} - {c2v_reg_445[5], c2v_reg_445[5], c2v_reg_445});
                v2c_arr[4] = clip_v2c({llr_reg_242[6], llr_reg_242} - {c2v_reg_446[5], c2v_reg_446[5], c2v_reg_446});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_19[6], llr_reg_19} - {c2v_reg_620[5], c2v_reg_620[5], c2v_reg_620});
                v2c_arr[1] = clip_v2c({llr_reg_42[6], llr_reg_42} - {c2v_reg_621[5], c2v_reg_621[5], c2v_reg_621});
                v2c_arr[2] = clip_v2c({llr_reg_81[6], llr_reg_81} - {c2v_reg_622[5], c2v_reg_622[5], c2v_reg_622});
                v2c_arr[3] = clip_v2c({llr_reg_115[6], llr_reg_115} - {c2v_reg_623[5], c2v_reg_623[5], c2v_reg_623});
                v2c_arr[4] = clip_v2c({llr_reg_146[6], llr_reg_146} - {c2v_reg_624[5], c2v_reg_624[5], c2v_reg_624});
                v2c_arr[5] = clip_v2c({llr_reg_242[6], llr_reg_242} - {c2v_reg_625[5], c2v_reg_625[5], c2v_reg_625});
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
                    slot_18_out_c2v_0 = new_m;
                    slot_18_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_18_out_c2v_1 = new_m;
                    slot_18_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_18_out_c2v_2 = new_m;
                    slot_18_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_18_out_c2v_3 = new_m;
                    slot_18_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_18_out_c2v_4 = new_m;
                    slot_18_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_18_out_c2v_5 = new_m;
                    slot_18_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_19_out_c2v_0;
    reg signed [6:0] slot_19_out_llr_0;
    reg signed [5:0] slot_19_out_c2v_1;
    reg signed [6:0] slot_19_out_llr_1;
    reg signed [5:0] slot_19_out_c2v_2;
    reg signed [6:0] slot_19_out_llr_2;
    reg signed [5:0] slot_19_out_c2v_3;
    reg signed [6:0] slot_19_out_llr_3;
    reg signed [5:0] slot_19_out_c2v_4;
    reg signed [6:0] slot_19_out_llr_4;
    reg signed [5:0] slot_19_out_c2v_5;
    reg signed [6:0] slot_19_out_llr_5;
    always @(*) begin : blk_cnu_slot_19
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_114[5], c2v_reg_114[5], c2v_reg_114});
                v2c_arr[1] = clip_v2c({llr_reg_57[6], llr_reg_57} - {c2v_reg_115[5], c2v_reg_115[5], c2v_reg_115});
                v2c_arr[2] = clip_v2c({llr_reg_77[6], llr_reg_77} - {c2v_reg_116[5], c2v_reg_116[5], c2v_reg_116});
                v2c_arr[3] = clip_v2c({llr_reg_115[6], llr_reg_115} - {c2v_reg_117[5], c2v_reg_117[5], c2v_reg_117});
                v2c_arr[4] = clip_v2c({llr_reg_147[6], llr_reg_147} - {c2v_reg_118[5], c2v_reg_118[5], c2v_reg_118});
                v2c_arr[5] = clip_v2c({llr_reg_179[6], llr_reg_179} - {c2v_reg_119[5], c2v_reg_119[5], c2v_reg_119});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_287[5], c2v_reg_287[5], c2v_reg_287});
                v2c_arr[1] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_288[5], c2v_reg_288[5], c2v_reg_288});
                v2c_arr[2] = clip_v2c({llr_reg_120[6], llr_reg_120} - {c2v_reg_289[5], c2v_reg_289[5], c2v_reg_289});
                v2c_arr[3] = clip_v2c({llr_reg_179[6], llr_reg_179} - {c2v_reg_290[5], c2v_reg_290[5], c2v_reg_290});
                v2c_arr[4] = clip_v2c({llr_reg_211[6], llr_reg_211} - {c2v_reg_291[5], c2v_reg_291[5], c2v_reg_291});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_92[6], llr_reg_92} - {c2v_reg_447[5], c2v_reg_447[5], c2v_reg_447});
                v2c_arr[1] = clip_v2c({llr_reg_111[6], llr_reg_111} - {c2v_reg_448[5], c2v_reg_448[5], c2v_reg_448});
                v2c_arr[2] = clip_v2c({llr_reg_154[6], llr_reg_154} - {c2v_reg_449[5], c2v_reg_449[5], c2v_reg_449});
                v2c_arr[3] = clip_v2c({llr_reg_211[6], llr_reg_211} - {c2v_reg_450[5], c2v_reg_450[5], c2v_reg_450});
                v2c_arr[4] = clip_v2c({llr_reg_243[6], llr_reg_243} - {c2v_reg_451[5], c2v_reg_451[5], c2v_reg_451});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_20[6], llr_reg_20} - {c2v_reg_626[5], c2v_reg_626[5], c2v_reg_626});
                v2c_arr[1] = clip_v2c({llr_reg_43[6], llr_reg_43} - {c2v_reg_627[5], c2v_reg_627[5], c2v_reg_627});
                v2c_arr[2] = clip_v2c({llr_reg_82[6], llr_reg_82} - {c2v_reg_628[5], c2v_reg_628[5], c2v_reg_628});
                v2c_arr[3] = clip_v2c({llr_reg_116[6], llr_reg_116} - {c2v_reg_629[5], c2v_reg_629[5], c2v_reg_629});
                v2c_arr[4] = clip_v2c({llr_reg_147[6], llr_reg_147} - {c2v_reg_630[5], c2v_reg_630[5], c2v_reg_630});
                v2c_arr[5] = clip_v2c({llr_reg_243[6], llr_reg_243} - {c2v_reg_631[5], c2v_reg_631[5], c2v_reg_631});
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
                    slot_19_out_c2v_0 = new_m;
                    slot_19_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_19_out_c2v_1 = new_m;
                    slot_19_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_19_out_c2v_2 = new_m;
                    slot_19_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_19_out_c2v_3 = new_m;
                    slot_19_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_19_out_c2v_4 = new_m;
                    slot_19_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_19_out_c2v_5 = new_m;
                    slot_19_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_20_out_c2v_0;
    reg signed [6:0] slot_20_out_llr_0;
    reg signed [5:0] slot_20_out_c2v_1;
    reg signed [6:0] slot_20_out_llr_1;
    reg signed [5:0] slot_20_out_c2v_2;
    reg signed [6:0] slot_20_out_llr_2;
    reg signed [5:0] slot_20_out_c2v_3;
    reg signed [6:0] slot_20_out_llr_3;
    reg signed [5:0] slot_20_out_c2v_4;
    reg signed [6:0] slot_20_out_llr_4;
    reg signed [5:0] slot_20_out_c2v_5;
    reg signed [6:0] slot_20_out_llr_5;
    always @(*) begin : blk_cnu_slot_20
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_120[5], c2v_reg_120[5], c2v_reg_120});
                v2c_arr[1] = clip_v2c({llr_reg_58[6], llr_reg_58} - {c2v_reg_121[5], c2v_reg_121[5], c2v_reg_121});
                v2c_arr[2] = clip_v2c({llr_reg_78[6], llr_reg_78} - {c2v_reg_122[5], c2v_reg_122[5], c2v_reg_122});
                v2c_arr[3] = clip_v2c({llr_reg_116[6], llr_reg_116} - {c2v_reg_123[5], c2v_reg_123[5], c2v_reg_123});
                v2c_arr[4] = clip_v2c({llr_reg_148[6], llr_reg_148} - {c2v_reg_124[5], c2v_reg_124[5], c2v_reg_124});
                v2c_arr[5] = clip_v2c({llr_reg_180[6], llr_reg_180} - {c2v_reg_125[5], c2v_reg_125[5], c2v_reg_125});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_292[5], c2v_reg_292[5], c2v_reg_292});
                v2c_arr[1] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_293[5], c2v_reg_293[5], c2v_reg_293});
                v2c_arr[2] = clip_v2c({llr_reg_121[6], llr_reg_121} - {c2v_reg_294[5], c2v_reg_294[5], c2v_reg_294});
                v2c_arr[3] = clip_v2c({llr_reg_180[6], llr_reg_180} - {c2v_reg_295[5], c2v_reg_295[5], c2v_reg_295});
                v2c_arr[4] = clip_v2c({llr_reg_212[6], llr_reg_212} - {c2v_reg_296[5], c2v_reg_296[5], c2v_reg_296});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_93[6], llr_reg_93} - {c2v_reg_452[5], c2v_reg_452[5], c2v_reg_452});
                v2c_arr[1] = clip_v2c({llr_reg_112[6], llr_reg_112} - {c2v_reg_453[5], c2v_reg_453[5], c2v_reg_453});
                v2c_arr[2] = clip_v2c({llr_reg_155[6], llr_reg_155} - {c2v_reg_454[5], c2v_reg_454[5], c2v_reg_454});
                v2c_arr[3] = clip_v2c({llr_reg_212[6], llr_reg_212} - {c2v_reg_455[5], c2v_reg_455[5], c2v_reg_455});
                v2c_arr[4] = clip_v2c({llr_reg_244[6], llr_reg_244} - {c2v_reg_456[5], c2v_reg_456[5], c2v_reg_456});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_21[6], llr_reg_21} - {c2v_reg_632[5], c2v_reg_632[5], c2v_reg_632});
                v2c_arr[1] = clip_v2c({llr_reg_44[6], llr_reg_44} - {c2v_reg_633[5], c2v_reg_633[5], c2v_reg_633});
                v2c_arr[2] = clip_v2c({llr_reg_83[6], llr_reg_83} - {c2v_reg_634[5], c2v_reg_634[5], c2v_reg_634});
                v2c_arr[3] = clip_v2c({llr_reg_117[6], llr_reg_117} - {c2v_reg_635[5], c2v_reg_635[5], c2v_reg_635});
                v2c_arr[4] = clip_v2c({llr_reg_148[6], llr_reg_148} - {c2v_reg_636[5], c2v_reg_636[5], c2v_reg_636});
                v2c_arr[5] = clip_v2c({llr_reg_244[6], llr_reg_244} - {c2v_reg_637[5], c2v_reg_637[5], c2v_reg_637});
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
                    slot_20_out_c2v_0 = new_m;
                    slot_20_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_20_out_c2v_1 = new_m;
                    slot_20_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_20_out_c2v_2 = new_m;
                    slot_20_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_20_out_c2v_3 = new_m;
                    slot_20_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_20_out_c2v_4 = new_m;
                    slot_20_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_20_out_c2v_5 = new_m;
                    slot_20_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_21_out_c2v_0;
    reg signed [6:0] slot_21_out_llr_0;
    reg signed [5:0] slot_21_out_c2v_1;
    reg signed [6:0] slot_21_out_llr_1;
    reg signed [5:0] slot_21_out_c2v_2;
    reg signed [6:0] slot_21_out_llr_2;
    reg signed [5:0] slot_21_out_c2v_3;
    reg signed [6:0] slot_21_out_llr_3;
    reg signed [5:0] slot_21_out_c2v_4;
    reg signed [6:0] slot_21_out_llr_4;
    reg signed [5:0] slot_21_out_c2v_5;
    reg signed [6:0] slot_21_out_llr_5;
    always @(*) begin : blk_cnu_slot_21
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_126[5], c2v_reg_126[5], c2v_reg_126});
                v2c_arr[1] = clip_v2c({llr_reg_59[6], llr_reg_59} - {c2v_reg_127[5], c2v_reg_127[5], c2v_reg_127});
                v2c_arr[2] = clip_v2c({llr_reg_79[6], llr_reg_79} - {c2v_reg_128[5], c2v_reg_128[5], c2v_reg_128});
                v2c_arr[3] = clip_v2c({llr_reg_117[6], llr_reg_117} - {c2v_reg_129[5], c2v_reg_129[5], c2v_reg_129});
                v2c_arr[4] = clip_v2c({llr_reg_149[6], llr_reg_149} - {c2v_reg_130[5], c2v_reg_130[5], c2v_reg_130});
                v2c_arr[5] = clip_v2c({llr_reg_181[6], llr_reg_181} - {c2v_reg_131[5], c2v_reg_131[5], c2v_reg_131});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_297[5], c2v_reg_297[5], c2v_reg_297});
                v2c_arr[1] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_298[5], c2v_reg_298[5], c2v_reg_298});
                v2c_arr[2] = clip_v2c({llr_reg_122[6], llr_reg_122} - {c2v_reg_299[5], c2v_reg_299[5], c2v_reg_299});
                v2c_arr[3] = clip_v2c({llr_reg_181[6], llr_reg_181} - {c2v_reg_300[5], c2v_reg_300[5], c2v_reg_300});
                v2c_arr[4] = clip_v2c({llr_reg_213[6], llr_reg_213} - {c2v_reg_301[5], c2v_reg_301[5], c2v_reg_301});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_94[6], llr_reg_94} - {c2v_reg_457[5], c2v_reg_457[5], c2v_reg_457});
                v2c_arr[1] = clip_v2c({llr_reg_113[6], llr_reg_113} - {c2v_reg_458[5], c2v_reg_458[5], c2v_reg_458});
                v2c_arr[2] = clip_v2c({llr_reg_156[6], llr_reg_156} - {c2v_reg_459[5], c2v_reg_459[5], c2v_reg_459});
                v2c_arr[3] = clip_v2c({llr_reg_213[6], llr_reg_213} - {c2v_reg_460[5], c2v_reg_460[5], c2v_reg_460});
                v2c_arr[4] = clip_v2c({llr_reg_245[6], llr_reg_245} - {c2v_reg_461[5], c2v_reg_461[5], c2v_reg_461});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_22[6], llr_reg_22} - {c2v_reg_638[5], c2v_reg_638[5], c2v_reg_638});
                v2c_arr[1] = clip_v2c({llr_reg_45[6], llr_reg_45} - {c2v_reg_639[5], c2v_reg_639[5], c2v_reg_639});
                v2c_arr[2] = clip_v2c({llr_reg_84[6], llr_reg_84} - {c2v_reg_640[5], c2v_reg_640[5], c2v_reg_640});
                v2c_arr[3] = clip_v2c({llr_reg_118[6], llr_reg_118} - {c2v_reg_641[5], c2v_reg_641[5], c2v_reg_641});
                v2c_arr[4] = clip_v2c({llr_reg_149[6], llr_reg_149} - {c2v_reg_642[5], c2v_reg_642[5], c2v_reg_642});
                v2c_arr[5] = clip_v2c({llr_reg_245[6], llr_reg_245} - {c2v_reg_643[5], c2v_reg_643[5], c2v_reg_643});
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
                    slot_21_out_c2v_0 = new_m;
                    slot_21_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_21_out_c2v_1 = new_m;
                    slot_21_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_21_out_c2v_2 = new_m;
                    slot_21_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_21_out_c2v_3 = new_m;
                    slot_21_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_21_out_c2v_4 = new_m;
                    slot_21_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_21_out_c2v_5 = new_m;
                    slot_21_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_22_out_c2v_0;
    reg signed [6:0] slot_22_out_llr_0;
    reg signed [5:0] slot_22_out_c2v_1;
    reg signed [6:0] slot_22_out_llr_1;
    reg signed [5:0] slot_22_out_c2v_2;
    reg signed [6:0] slot_22_out_llr_2;
    reg signed [5:0] slot_22_out_c2v_3;
    reg signed [6:0] slot_22_out_llr_3;
    reg signed [5:0] slot_22_out_c2v_4;
    reg signed [6:0] slot_22_out_llr_4;
    reg signed [5:0] slot_22_out_c2v_5;
    reg signed [6:0] slot_22_out_llr_5;
    always @(*) begin : blk_cnu_slot_22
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_132[5], c2v_reg_132[5], c2v_reg_132});
                v2c_arr[1] = clip_v2c({llr_reg_60[6], llr_reg_60} - {c2v_reg_133[5], c2v_reg_133[5], c2v_reg_133});
                v2c_arr[2] = clip_v2c({llr_reg_80[6], llr_reg_80} - {c2v_reg_134[5], c2v_reg_134[5], c2v_reg_134});
                v2c_arr[3] = clip_v2c({llr_reg_118[6], llr_reg_118} - {c2v_reg_135[5], c2v_reg_135[5], c2v_reg_135});
                v2c_arr[4] = clip_v2c({llr_reg_150[6], llr_reg_150} - {c2v_reg_136[5], c2v_reg_136[5], c2v_reg_136});
                v2c_arr[5] = clip_v2c({llr_reg_182[6], llr_reg_182} - {c2v_reg_137[5], c2v_reg_137[5], c2v_reg_137});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_302[5], c2v_reg_302[5], c2v_reg_302});
                v2c_arr[1] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_303[5], c2v_reg_303[5], c2v_reg_303});
                v2c_arr[2] = clip_v2c({llr_reg_123[6], llr_reg_123} - {c2v_reg_304[5], c2v_reg_304[5], c2v_reg_304});
                v2c_arr[3] = clip_v2c({llr_reg_182[6], llr_reg_182} - {c2v_reg_305[5], c2v_reg_305[5], c2v_reg_305});
                v2c_arr[4] = clip_v2c({llr_reg_214[6], llr_reg_214} - {c2v_reg_306[5], c2v_reg_306[5], c2v_reg_306});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_95[6], llr_reg_95} - {c2v_reg_462[5], c2v_reg_462[5], c2v_reg_462});
                v2c_arr[1] = clip_v2c({llr_reg_114[6], llr_reg_114} - {c2v_reg_463[5], c2v_reg_463[5], c2v_reg_463});
                v2c_arr[2] = clip_v2c({llr_reg_157[6], llr_reg_157} - {c2v_reg_464[5], c2v_reg_464[5], c2v_reg_464});
                v2c_arr[3] = clip_v2c({llr_reg_214[6], llr_reg_214} - {c2v_reg_465[5], c2v_reg_465[5], c2v_reg_465});
                v2c_arr[4] = clip_v2c({llr_reg_246[6], llr_reg_246} - {c2v_reg_466[5], c2v_reg_466[5], c2v_reg_466});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_23[6], llr_reg_23} - {c2v_reg_644[5], c2v_reg_644[5], c2v_reg_644});
                v2c_arr[1] = clip_v2c({llr_reg_46[6], llr_reg_46} - {c2v_reg_645[5], c2v_reg_645[5], c2v_reg_645});
                v2c_arr[2] = clip_v2c({llr_reg_85[6], llr_reg_85} - {c2v_reg_646[5], c2v_reg_646[5], c2v_reg_646});
                v2c_arr[3] = clip_v2c({llr_reg_119[6], llr_reg_119} - {c2v_reg_647[5], c2v_reg_647[5], c2v_reg_647});
                v2c_arr[4] = clip_v2c({llr_reg_150[6], llr_reg_150} - {c2v_reg_648[5], c2v_reg_648[5], c2v_reg_648});
                v2c_arr[5] = clip_v2c({llr_reg_246[6], llr_reg_246} - {c2v_reg_649[5], c2v_reg_649[5], c2v_reg_649});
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
                    slot_22_out_c2v_0 = new_m;
                    slot_22_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_22_out_c2v_1 = new_m;
                    slot_22_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_22_out_c2v_2 = new_m;
                    slot_22_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_22_out_c2v_3 = new_m;
                    slot_22_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_22_out_c2v_4 = new_m;
                    slot_22_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_22_out_c2v_5 = new_m;
                    slot_22_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_23_out_c2v_0;
    reg signed [6:0] slot_23_out_llr_0;
    reg signed [5:0] slot_23_out_c2v_1;
    reg signed [6:0] slot_23_out_llr_1;
    reg signed [5:0] slot_23_out_c2v_2;
    reg signed [6:0] slot_23_out_llr_2;
    reg signed [5:0] slot_23_out_c2v_3;
    reg signed [6:0] slot_23_out_llr_3;
    reg signed [5:0] slot_23_out_c2v_4;
    reg signed [6:0] slot_23_out_llr_4;
    reg signed [5:0] slot_23_out_c2v_5;
    reg signed [6:0] slot_23_out_llr_5;
    always @(*) begin : blk_cnu_slot_23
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_138[5], c2v_reg_138[5], c2v_reg_138});
                v2c_arr[1] = clip_v2c({llr_reg_61[6], llr_reg_61} - {c2v_reg_139[5], c2v_reg_139[5], c2v_reg_139});
                v2c_arr[2] = clip_v2c({llr_reg_81[6], llr_reg_81} - {c2v_reg_140[5], c2v_reg_140[5], c2v_reg_140});
                v2c_arr[3] = clip_v2c({llr_reg_119[6], llr_reg_119} - {c2v_reg_141[5], c2v_reg_141[5], c2v_reg_141});
                v2c_arr[4] = clip_v2c({llr_reg_151[6], llr_reg_151} - {c2v_reg_142[5], c2v_reg_142[5], c2v_reg_142});
                v2c_arr[5] = clip_v2c({llr_reg_183[6], llr_reg_183} - {c2v_reg_143[5], c2v_reg_143[5], c2v_reg_143});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_307[5], c2v_reg_307[5], c2v_reg_307});
                v2c_arr[1] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_308[5], c2v_reg_308[5], c2v_reg_308});
                v2c_arr[2] = clip_v2c({llr_reg_124[6], llr_reg_124} - {c2v_reg_309[5], c2v_reg_309[5], c2v_reg_309});
                v2c_arr[3] = clip_v2c({llr_reg_183[6], llr_reg_183} - {c2v_reg_310[5], c2v_reg_310[5], c2v_reg_310});
                v2c_arr[4] = clip_v2c({llr_reg_215[6], llr_reg_215} - {c2v_reg_311[5], c2v_reg_311[5], c2v_reg_311});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_64[6], llr_reg_64} - {c2v_reg_467[5], c2v_reg_467[5], c2v_reg_467});
                v2c_arr[1] = clip_v2c({llr_reg_115[6], llr_reg_115} - {c2v_reg_468[5], c2v_reg_468[5], c2v_reg_468});
                v2c_arr[2] = clip_v2c({llr_reg_158[6], llr_reg_158} - {c2v_reg_469[5], c2v_reg_469[5], c2v_reg_469});
                v2c_arr[3] = clip_v2c({llr_reg_215[6], llr_reg_215} - {c2v_reg_470[5], c2v_reg_470[5], c2v_reg_470});
                v2c_arr[4] = clip_v2c({llr_reg_247[6], llr_reg_247} - {c2v_reg_471[5], c2v_reg_471[5], c2v_reg_471});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_24[6], llr_reg_24} - {c2v_reg_650[5], c2v_reg_650[5], c2v_reg_650});
                v2c_arr[1] = clip_v2c({llr_reg_47[6], llr_reg_47} - {c2v_reg_651[5], c2v_reg_651[5], c2v_reg_651});
                v2c_arr[2] = clip_v2c({llr_reg_86[6], llr_reg_86} - {c2v_reg_652[5], c2v_reg_652[5], c2v_reg_652});
                v2c_arr[3] = clip_v2c({llr_reg_120[6], llr_reg_120} - {c2v_reg_653[5], c2v_reg_653[5], c2v_reg_653});
                v2c_arr[4] = clip_v2c({llr_reg_151[6], llr_reg_151} - {c2v_reg_654[5], c2v_reg_654[5], c2v_reg_654});
                v2c_arr[5] = clip_v2c({llr_reg_247[6], llr_reg_247} - {c2v_reg_655[5], c2v_reg_655[5], c2v_reg_655});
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
                    slot_23_out_c2v_0 = new_m;
                    slot_23_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_23_out_c2v_1 = new_m;
                    slot_23_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_23_out_c2v_2 = new_m;
                    slot_23_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_23_out_c2v_3 = new_m;
                    slot_23_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_23_out_c2v_4 = new_m;
                    slot_23_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_23_out_c2v_5 = new_m;
                    slot_23_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_24_out_c2v_0;
    reg signed [6:0] slot_24_out_llr_0;
    reg signed [5:0] slot_24_out_c2v_1;
    reg signed [6:0] slot_24_out_llr_1;
    reg signed [5:0] slot_24_out_c2v_2;
    reg signed [6:0] slot_24_out_llr_2;
    reg signed [5:0] slot_24_out_c2v_3;
    reg signed [6:0] slot_24_out_llr_3;
    reg signed [5:0] slot_24_out_c2v_4;
    reg signed [6:0] slot_24_out_llr_4;
    reg signed [5:0] slot_24_out_c2v_5;
    reg signed [6:0] slot_24_out_llr_5;
    always @(*) begin : blk_cnu_slot_24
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_1[6], llr_reg_1} - {c2v_reg_144[5], c2v_reg_144[5], c2v_reg_144});
                v2c_arr[1] = clip_v2c({llr_reg_62[6], llr_reg_62} - {c2v_reg_145[5], c2v_reg_145[5], c2v_reg_145});
                v2c_arr[2] = clip_v2c({llr_reg_82[6], llr_reg_82} - {c2v_reg_146[5], c2v_reg_146[5], c2v_reg_146});
                v2c_arr[3] = clip_v2c({llr_reg_120[6], llr_reg_120} - {c2v_reg_147[5], c2v_reg_147[5], c2v_reg_147});
                v2c_arr[4] = clip_v2c({llr_reg_152[6], llr_reg_152} - {c2v_reg_148[5], c2v_reg_148[5], c2v_reg_148});
                v2c_arr[5] = clip_v2c({llr_reg_184[6], llr_reg_184} - {c2v_reg_149[5], c2v_reg_149[5], c2v_reg_149});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_312[5], c2v_reg_312[5], c2v_reg_312});
                v2c_arr[1] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_313[5], c2v_reg_313[5], c2v_reg_313});
                v2c_arr[2] = clip_v2c({llr_reg_125[6], llr_reg_125} - {c2v_reg_314[5], c2v_reg_314[5], c2v_reg_314});
                v2c_arr[3] = clip_v2c({llr_reg_184[6], llr_reg_184} - {c2v_reg_315[5], c2v_reg_315[5], c2v_reg_315});
                v2c_arr[4] = clip_v2c({llr_reg_216[6], llr_reg_216} - {c2v_reg_316[5], c2v_reg_316[5], c2v_reg_316});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_65[6], llr_reg_65} - {c2v_reg_472[5], c2v_reg_472[5], c2v_reg_472});
                v2c_arr[1] = clip_v2c({llr_reg_116[6], llr_reg_116} - {c2v_reg_473[5], c2v_reg_473[5], c2v_reg_473});
                v2c_arr[2] = clip_v2c({llr_reg_159[6], llr_reg_159} - {c2v_reg_474[5], c2v_reg_474[5], c2v_reg_474});
                v2c_arr[3] = clip_v2c({llr_reg_216[6], llr_reg_216} - {c2v_reg_475[5], c2v_reg_475[5], c2v_reg_475});
                v2c_arr[4] = clip_v2c({llr_reg_248[6], llr_reg_248} - {c2v_reg_476[5], c2v_reg_476[5], c2v_reg_476});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_25[6], llr_reg_25} - {c2v_reg_656[5], c2v_reg_656[5], c2v_reg_656});
                v2c_arr[1] = clip_v2c({llr_reg_48[6], llr_reg_48} - {c2v_reg_657[5], c2v_reg_657[5], c2v_reg_657});
                v2c_arr[2] = clip_v2c({llr_reg_87[6], llr_reg_87} - {c2v_reg_658[5], c2v_reg_658[5], c2v_reg_658});
                v2c_arr[3] = clip_v2c({llr_reg_121[6], llr_reg_121} - {c2v_reg_659[5], c2v_reg_659[5], c2v_reg_659});
                v2c_arr[4] = clip_v2c({llr_reg_152[6], llr_reg_152} - {c2v_reg_660[5], c2v_reg_660[5], c2v_reg_660});
                v2c_arr[5] = clip_v2c({llr_reg_248[6], llr_reg_248} - {c2v_reg_661[5], c2v_reg_661[5], c2v_reg_661});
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
                    slot_24_out_c2v_0 = new_m;
                    slot_24_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_24_out_c2v_1 = new_m;
                    slot_24_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_24_out_c2v_2 = new_m;
                    slot_24_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_24_out_c2v_3 = new_m;
                    slot_24_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_24_out_c2v_4 = new_m;
                    slot_24_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_24_out_c2v_5 = new_m;
                    slot_24_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_25_out_c2v_0;
    reg signed [6:0] slot_25_out_llr_0;
    reg signed [5:0] slot_25_out_c2v_1;
    reg signed [6:0] slot_25_out_llr_1;
    reg signed [5:0] slot_25_out_c2v_2;
    reg signed [6:0] slot_25_out_llr_2;
    reg signed [5:0] slot_25_out_c2v_3;
    reg signed [6:0] slot_25_out_llr_3;
    reg signed [5:0] slot_25_out_c2v_4;
    reg signed [6:0] slot_25_out_llr_4;
    reg signed [5:0] slot_25_out_c2v_5;
    reg signed [6:0] slot_25_out_llr_5;
    always @(*) begin : blk_cnu_slot_25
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_2[6], llr_reg_2} - {c2v_reg_150[5], c2v_reg_150[5], c2v_reg_150});
                v2c_arr[1] = clip_v2c({llr_reg_63[6], llr_reg_63} - {c2v_reg_151[5], c2v_reg_151[5], c2v_reg_151});
                v2c_arr[2] = clip_v2c({llr_reg_83[6], llr_reg_83} - {c2v_reg_152[5], c2v_reg_152[5], c2v_reg_152});
                v2c_arr[3] = clip_v2c({llr_reg_121[6], llr_reg_121} - {c2v_reg_153[5], c2v_reg_153[5], c2v_reg_153});
                v2c_arr[4] = clip_v2c({llr_reg_153[6], llr_reg_153} - {c2v_reg_154[5], c2v_reg_154[5], c2v_reg_154});
                v2c_arr[5] = clip_v2c({llr_reg_185[6], llr_reg_185} - {c2v_reg_155[5], c2v_reg_155[5], c2v_reg_155});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_317[5], c2v_reg_317[5], c2v_reg_317});
                v2c_arr[1] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_318[5], c2v_reg_318[5], c2v_reg_318});
                v2c_arr[2] = clip_v2c({llr_reg_126[6], llr_reg_126} - {c2v_reg_319[5], c2v_reg_319[5], c2v_reg_319});
                v2c_arr[3] = clip_v2c({llr_reg_185[6], llr_reg_185} - {c2v_reg_320[5], c2v_reg_320[5], c2v_reg_320});
                v2c_arr[4] = clip_v2c({llr_reg_217[6], llr_reg_217} - {c2v_reg_321[5], c2v_reg_321[5], c2v_reg_321});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_66[6], llr_reg_66} - {c2v_reg_477[5], c2v_reg_477[5], c2v_reg_477});
                v2c_arr[1] = clip_v2c({llr_reg_117[6], llr_reg_117} - {c2v_reg_478[5], c2v_reg_478[5], c2v_reg_478});
                v2c_arr[2] = clip_v2c({llr_reg_128[6], llr_reg_128} - {c2v_reg_479[5], c2v_reg_479[5], c2v_reg_479});
                v2c_arr[3] = clip_v2c({llr_reg_217[6], llr_reg_217} - {c2v_reg_480[5], c2v_reg_480[5], c2v_reg_480});
                v2c_arr[4] = clip_v2c({llr_reg_249[6], llr_reg_249} - {c2v_reg_481[5], c2v_reg_481[5], c2v_reg_481});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_26[6], llr_reg_26} - {c2v_reg_662[5], c2v_reg_662[5], c2v_reg_662});
                v2c_arr[1] = clip_v2c({llr_reg_49[6], llr_reg_49} - {c2v_reg_663[5], c2v_reg_663[5], c2v_reg_663});
                v2c_arr[2] = clip_v2c({llr_reg_88[6], llr_reg_88} - {c2v_reg_664[5], c2v_reg_664[5], c2v_reg_664});
                v2c_arr[3] = clip_v2c({llr_reg_122[6], llr_reg_122} - {c2v_reg_665[5], c2v_reg_665[5], c2v_reg_665});
                v2c_arr[4] = clip_v2c({llr_reg_153[6], llr_reg_153} - {c2v_reg_666[5], c2v_reg_666[5], c2v_reg_666});
                v2c_arr[5] = clip_v2c({llr_reg_249[6], llr_reg_249} - {c2v_reg_667[5], c2v_reg_667[5], c2v_reg_667});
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
                    slot_25_out_c2v_0 = new_m;
                    slot_25_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_25_out_c2v_1 = new_m;
                    slot_25_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_25_out_c2v_2 = new_m;
                    slot_25_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_25_out_c2v_3 = new_m;
                    slot_25_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_25_out_c2v_4 = new_m;
                    slot_25_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_25_out_c2v_5 = new_m;
                    slot_25_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_26_out_c2v_0;
    reg signed [6:0] slot_26_out_llr_0;
    reg signed [5:0] slot_26_out_c2v_1;
    reg signed [6:0] slot_26_out_llr_1;
    reg signed [5:0] slot_26_out_c2v_2;
    reg signed [6:0] slot_26_out_llr_2;
    reg signed [5:0] slot_26_out_c2v_3;
    reg signed [6:0] slot_26_out_llr_3;
    reg signed [5:0] slot_26_out_c2v_4;
    reg signed [6:0] slot_26_out_llr_4;
    reg signed [5:0] slot_26_out_c2v_5;
    reg signed [6:0] slot_26_out_llr_5;
    always @(*) begin : blk_cnu_slot_26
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_3[6], llr_reg_3} - {c2v_reg_156[5], c2v_reg_156[5], c2v_reg_156});
                v2c_arr[1] = clip_v2c({llr_reg_32[6], llr_reg_32} - {c2v_reg_157[5], c2v_reg_157[5], c2v_reg_157});
                v2c_arr[2] = clip_v2c({llr_reg_84[6], llr_reg_84} - {c2v_reg_158[5], c2v_reg_158[5], c2v_reg_158});
                v2c_arr[3] = clip_v2c({llr_reg_122[6], llr_reg_122} - {c2v_reg_159[5], c2v_reg_159[5], c2v_reg_159});
                v2c_arr[4] = clip_v2c({llr_reg_154[6], llr_reg_154} - {c2v_reg_160[5], c2v_reg_160[5], c2v_reg_160});
                v2c_arr[5] = clip_v2c({llr_reg_186[6], llr_reg_186} - {c2v_reg_161[5], c2v_reg_161[5], c2v_reg_161});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_322[5], c2v_reg_322[5], c2v_reg_322});
                v2c_arr[1] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_323[5], c2v_reg_323[5], c2v_reg_323});
                v2c_arr[2] = clip_v2c({llr_reg_127[6], llr_reg_127} - {c2v_reg_324[5], c2v_reg_324[5], c2v_reg_324});
                v2c_arr[3] = clip_v2c({llr_reg_186[6], llr_reg_186} - {c2v_reg_325[5], c2v_reg_325[5], c2v_reg_325});
                v2c_arr[4] = clip_v2c({llr_reg_218[6], llr_reg_218} - {c2v_reg_326[5], c2v_reg_326[5], c2v_reg_326});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_67[6], llr_reg_67} - {c2v_reg_482[5], c2v_reg_482[5], c2v_reg_482});
                v2c_arr[1] = clip_v2c({llr_reg_118[6], llr_reg_118} - {c2v_reg_483[5], c2v_reg_483[5], c2v_reg_483});
                v2c_arr[2] = clip_v2c({llr_reg_129[6], llr_reg_129} - {c2v_reg_484[5], c2v_reg_484[5], c2v_reg_484});
                v2c_arr[3] = clip_v2c({llr_reg_218[6], llr_reg_218} - {c2v_reg_485[5], c2v_reg_485[5], c2v_reg_485});
                v2c_arr[4] = clip_v2c({llr_reg_250[6], llr_reg_250} - {c2v_reg_486[5], c2v_reg_486[5], c2v_reg_486});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_27[6], llr_reg_27} - {c2v_reg_668[5], c2v_reg_668[5], c2v_reg_668});
                v2c_arr[1] = clip_v2c({llr_reg_50[6], llr_reg_50} - {c2v_reg_669[5], c2v_reg_669[5], c2v_reg_669});
                v2c_arr[2] = clip_v2c({llr_reg_89[6], llr_reg_89} - {c2v_reg_670[5], c2v_reg_670[5], c2v_reg_670});
                v2c_arr[3] = clip_v2c({llr_reg_123[6], llr_reg_123} - {c2v_reg_671[5], c2v_reg_671[5], c2v_reg_671});
                v2c_arr[4] = clip_v2c({llr_reg_154[6], llr_reg_154} - {c2v_reg_672[5], c2v_reg_672[5], c2v_reg_672});
                v2c_arr[5] = clip_v2c({llr_reg_250[6], llr_reg_250} - {c2v_reg_673[5], c2v_reg_673[5], c2v_reg_673});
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
                    slot_26_out_c2v_0 = new_m;
                    slot_26_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_26_out_c2v_1 = new_m;
                    slot_26_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_26_out_c2v_2 = new_m;
                    slot_26_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_26_out_c2v_3 = new_m;
                    slot_26_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_26_out_c2v_4 = new_m;
                    slot_26_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_26_out_c2v_5 = new_m;
                    slot_26_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_27_out_c2v_0;
    reg signed [6:0] slot_27_out_llr_0;
    reg signed [5:0] slot_27_out_c2v_1;
    reg signed [6:0] slot_27_out_llr_1;
    reg signed [5:0] slot_27_out_c2v_2;
    reg signed [6:0] slot_27_out_llr_2;
    reg signed [5:0] slot_27_out_c2v_3;
    reg signed [6:0] slot_27_out_llr_3;
    reg signed [5:0] slot_27_out_c2v_4;
    reg signed [6:0] slot_27_out_llr_4;
    reg signed [5:0] slot_27_out_c2v_5;
    reg signed [6:0] slot_27_out_llr_5;
    always @(*) begin : blk_cnu_slot_27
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_4[6], llr_reg_4} - {c2v_reg_162[5], c2v_reg_162[5], c2v_reg_162});
                v2c_arr[1] = clip_v2c({llr_reg_33[6], llr_reg_33} - {c2v_reg_163[5], c2v_reg_163[5], c2v_reg_163});
                v2c_arr[2] = clip_v2c({llr_reg_85[6], llr_reg_85} - {c2v_reg_164[5], c2v_reg_164[5], c2v_reg_164});
                v2c_arr[3] = clip_v2c({llr_reg_123[6], llr_reg_123} - {c2v_reg_165[5], c2v_reg_165[5], c2v_reg_165});
                v2c_arr[4] = clip_v2c({llr_reg_155[6], llr_reg_155} - {c2v_reg_166[5], c2v_reg_166[5], c2v_reg_166});
                v2c_arr[5] = clip_v2c({llr_reg_187[6], llr_reg_187} - {c2v_reg_167[5], c2v_reg_167[5], c2v_reg_167});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_327[5], c2v_reg_327[5], c2v_reg_327});
                v2c_arr[1] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_328[5], c2v_reg_328[5], c2v_reg_328});
                v2c_arr[2] = clip_v2c({llr_reg_96[6], llr_reg_96} - {c2v_reg_329[5], c2v_reg_329[5], c2v_reg_329});
                v2c_arr[3] = clip_v2c({llr_reg_187[6], llr_reg_187} - {c2v_reg_330[5], c2v_reg_330[5], c2v_reg_330});
                v2c_arr[4] = clip_v2c({llr_reg_219[6], llr_reg_219} - {c2v_reg_331[5], c2v_reg_331[5], c2v_reg_331});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_68[6], llr_reg_68} - {c2v_reg_487[5], c2v_reg_487[5], c2v_reg_487});
                v2c_arr[1] = clip_v2c({llr_reg_119[6], llr_reg_119} - {c2v_reg_488[5], c2v_reg_488[5], c2v_reg_488});
                v2c_arr[2] = clip_v2c({llr_reg_130[6], llr_reg_130} - {c2v_reg_489[5], c2v_reg_489[5], c2v_reg_489});
                v2c_arr[3] = clip_v2c({llr_reg_219[6], llr_reg_219} - {c2v_reg_490[5], c2v_reg_490[5], c2v_reg_490});
                v2c_arr[4] = clip_v2c({llr_reg_251[6], llr_reg_251} - {c2v_reg_491[5], c2v_reg_491[5], c2v_reg_491});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_28[6], llr_reg_28} - {c2v_reg_674[5], c2v_reg_674[5], c2v_reg_674});
                v2c_arr[1] = clip_v2c({llr_reg_51[6], llr_reg_51} - {c2v_reg_675[5], c2v_reg_675[5], c2v_reg_675});
                v2c_arr[2] = clip_v2c({llr_reg_90[6], llr_reg_90} - {c2v_reg_676[5], c2v_reg_676[5], c2v_reg_676});
                v2c_arr[3] = clip_v2c({llr_reg_124[6], llr_reg_124} - {c2v_reg_677[5], c2v_reg_677[5], c2v_reg_677});
                v2c_arr[4] = clip_v2c({llr_reg_155[6], llr_reg_155} - {c2v_reg_678[5], c2v_reg_678[5], c2v_reg_678});
                v2c_arr[5] = clip_v2c({llr_reg_251[6], llr_reg_251} - {c2v_reg_679[5], c2v_reg_679[5], c2v_reg_679});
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
                    slot_27_out_c2v_0 = new_m;
                    slot_27_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_27_out_c2v_1 = new_m;
                    slot_27_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_27_out_c2v_2 = new_m;
                    slot_27_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_27_out_c2v_3 = new_m;
                    slot_27_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_27_out_c2v_4 = new_m;
                    slot_27_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_27_out_c2v_5 = new_m;
                    slot_27_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_28_out_c2v_0;
    reg signed [6:0] slot_28_out_llr_0;
    reg signed [5:0] slot_28_out_c2v_1;
    reg signed [6:0] slot_28_out_llr_1;
    reg signed [5:0] slot_28_out_c2v_2;
    reg signed [6:0] slot_28_out_llr_2;
    reg signed [5:0] slot_28_out_c2v_3;
    reg signed [6:0] slot_28_out_llr_3;
    reg signed [5:0] slot_28_out_c2v_4;
    reg signed [6:0] slot_28_out_llr_4;
    reg signed [5:0] slot_28_out_c2v_5;
    reg signed [6:0] slot_28_out_llr_5;
    always @(*) begin : blk_cnu_slot_28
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_5[6], llr_reg_5} - {c2v_reg_168[5], c2v_reg_168[5], c2v_reg_168});
                v2c_arr[1] = clip_v2c({llr_reg_34[6], llr_reg_34} - {c2v_reg_169[5], c2v_reg_169[5], c2v_reg_169});
                v2c_arr[2] = clip_v2c({llr_reg_86[6], llr_reg_86} - {c2v_reg_170[5], c2v_reg_170[5], c2v_reg_170});
                v2c_arr[3] = clip_v2c({llr_reg_124[6], llr_reg_124} - {c2v_reg_171[5], c2v_reg_171[5], c2v_reg_171});
                v2c_arr[4] = clip_v2c({llr_reg_156[6], llr_reg_156} - {c2v_reg_172[5], c2v_reg_172[5], c2v_reg_172});
                v2c_arr[5] = clip_v2c({llr_reg_188[6], llr_reg_188} - {c2v_reg_173[5], c2v_reg_173[5], c2v_reg_173});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_332[5], c2v_reg_332[5], c2v_reg_332});
                v2c_arr[1] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_333[5], c2v_reg_333[5], c2v_reg_333});
                v2c_arr[2] = clip_v2c({llr_reg_97[6], llr_reg_97} - {c2v_reg_334[5], c2v_reg_334[5], c2v_reg_334});
                v2c_arr[3] = clip_v2c({llr_reg_188[6], llr_reg_188} - {c2v_reg_335[5], c2v_reg_335[5], c2v_reg_335});
                v2c_arr[4] = clip_v2c({llr_reg_220[6], llr_reg_220} - {c2v_reg_336[5], c2v_reg_336[5], c2v_reg_336});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_69[6], llr_reg_69} - {c2v_reg_492[5], c2v_reg_492[5], c2v_reg_492});
                v2c_arr[1] = clip_v2c({llr_reg_120[6], llr_reg_120} - {c2v_reg_493[5], c2v_reg_493[5], c2v_reg_493});
                v2c_arr[2] = clip_v2c({llr_reg_131[6], llr_reg_131} - {c2v_reg_494[5], c2v_reg_494[5], c2v_reg_494});
                v2c_arr[3] = clip_v2c({llr_reg_220[6], llr_reg_220} - {c2v_reg_495[5], c2v_reg_495[5], c2v_reg_495});
                v2c_arr[4] = clip_v2c({llr_reg_252[6], llr_reg_252} - {c2v_reg_496[5], c2v_reg_496[5], c2v_reg_496});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_29[6], llr_reg_29} - {c2v_reg_680[5], c2v_reg_680[5], c2v_reg_680});
                v2c_arr[1] = clip_v2c({llr_reg_52[6], llr_reg_52} - {c2v_reg_681[5], c2v_reg_681[5], c2v_reg_681});
                v2c_arr[2] = clip_v2c({llr_reg_91[6], llr_reg_91} - {c2v_reg_682[5], c2v_reg_682[5], c2v_reg_682});
                v2c_arr[3] = clip_v2c({llr_reg_125[6], llr_reg_125} - {c2v_reg_683[5], c2v_reg_683[5], c2v_reg_683});
                v2c_arr[4] = clip_v2c({llr_reg_156[6], llr_reg_156} - {c2v_reg_684[5], c2v_reg_684[5], c2v_reg_684});
                v2c_arr[5] = clip_v2c({llr_reg_252[6], llr_reg_252} - {c2v_reg_685[5], c2v_reg_685[5], c2v_reg_685});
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
                    slot_28_out_c2v_0 = new_m;
                    slot_28_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_28_out_c2v_1 = new_m;
                    slot_28_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_28_out_c2v_2 = new_m;
                    slot_28_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_28_out_c2v_3 = new_m;
                    slot_28_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_28_out_c2v_4 = new_m;
                    slot_28_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_28_out_c2v_5 = new_m;
                    slot_28_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_29_out_c2v_0;
    reg signed [6:0] slot_29_out_llr_0;
    reg signed [5:0] slot_29_out_c2v_1;
    reg signed [6:0] slot_29_out_llr_1;
    reg signed [5:0] slot_29_out_c2v_2;
    reg signed [6:0] slot_29_out_llr_2;
    reg signed [5:0] slot_29_out_c2v_3;
    reg signed [6:0] slot_29_out_llr_3;
    reg signed [5:0] slot_29_out_c2v_4;
    reg signed [6:0] slot_29_out_llr_4;
    reg signed [5:0] slot_29_out_c2v_5;
    reg signed [6:0] slot_29_out_llr_5;
    always @(*) begin : blk_cnu_slot_29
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_6[6], llr_reg_6} - {c2v_reg_174[5], c2v_reg_174[5], c2v_reg_174});
                v2c_arr[1] = clip_v2c({llr_reg_35[6], llr_reg_35} - {c2v_reg_175[5], c2v_reg_175[5], c2v_reg_175});
                v2c_arr[2] = clip_v2c({llr_reg_87[6], llr_reg_87} - {c2v_reg_176[5], c2v_reg_176[5], c2v_reg_176});
                v2c_arr[3] = clip_v2c({llr_reg_125[6], llr_reg_125} - {c2v_reg_177[5], c2v_reg_177[5], c2v_reg_177});
                v2c_arr[4] = clip_v2c({llr_reg_157[6], llr_reg_157} - {c2v_reg_178[5], c2v_reg_178[5], c2v_reg_178});
                v2c_arr[5] = clip_v2c({llr_reg_189[6], llr_reg_189} - {c2v_reg_179[5], c2v_reg_179[5], c2v_reg_179});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_9[6], llr_reg_9} - {c2v_reg_337[5], c2v_reg_337[5], c2v_reg_337});
                v2c_arr[1] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_338[5], c2v_reg_338[5], c2v_reg_338});
                v2c_arr[2] = clip_v2c({llr_reg_98[6], llr_reg_98} - {c2v_reg_339[5], c2v_reg_339[5], c2v_reg_339});
                v2c_arr[3] = clip_v2c({llr_reg_189[6], llr_reg_189} - {c2v_reg_340[5], c2v_reg_340[5], c2v_reg_340});
                v2c_arr[4] = clip_v2c({llr_reg_221[6], llr_reg_221} - {c2v_reg_341[5], c2v_reg_341[5], c2v_reg_341});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_70[6], llr_reg_70} - {c2v_reg_497[5], c2v_reg_497[5], c2v_reg_497});
                v2c_arr[1] = clip_v2c({llr_reg_121[6], llr_reg_121} - {c2v_reg_498[5], c2v_reg_498[5], c2v_reg_498});
                v2c_arr[2] = clip_v2c({llr_reg_132[6], llr_reg_132} - {c2v_reg_499[5], c2v_reg_499[5], c2v_reg_499});
                v2c_arr[3] = clip_v2c({llr_reg_221[6], llr_reg_221} - {c2v_reg_500[5], c2v_reg_500[5], c2v_reg_500});
                v2c_arr[4] = clip_v2c({llr_reg_253[6], llr_reg_253} - {c2v_reg_501[5], c2v_reg_501[5], c2v_reg_501});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_30[6], llr_reg_30} - {c2v_reg_686[5], c2v_reg_686[5], c2v_reg_686});
                v2c_arr[1] = clip_v2c({llr_reg_53[6], llr_reg_53} - {c2v_reg_687[5], c2v_reg_687[5], c2v_reg_687});
                v2c_arr[2] = clip_v2c({llr_reg_92[6], llr_reg_92} - {c2v_reg_688[5], c2v_reg_688[5], c2v_reg_688});
                v2c_arr[3] = clip_v2c({llr_reg_126[6], llr_reg_126} - {c2v_reg_689[5], c2v_reg_689[5], c2v_reg_689});
                v2c_arr[4] = clip_v2c({llr_reg_157[6], llr_reg_157} - {c2v_reg_690[5], c2v_reg_690[5], c2v_reg_690});
                v2c_arr[5] = clip_v2c({llr_reg_253[6], llr_reg_253} - {c2v_reg_691[5], c2v_reg_691[5], c2v_reg_691});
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
                    slot_29_out_c2v_0 = new_m;
                    slot_29_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_29_out_c2v_1 = new_m;
                    slot_29_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_29_out_c2v_2 = new_m;
                    slot_29_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_29_out_c2v_3 = new_m;
                    slot_29_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_29_out_c2v_4 = new_m;
                    slot_29_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_29_out_c2v_5 = new_m;
                    slot_29_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_30_out_c2v_0;
    reg signed [6:0] slot_30_out_llr_0;
    reg signed [5:0] slot_30_out_c2v_1;
    reg signed [6:0] slot_30_out_llr_1;
    reg signed [5:0] slot_30_out_c2v_2;
    reg signed [6:0] slot_30_out_llr_2;
    reg signed [5:0] slot_30_out_c2v_3;
    reg signed [6:0] slot_30_out_llr_3;
    reg signed [5:0] slot_30_out_c2v_4;
    reg signed [6:0] slot_30_out_llr_4;
    reg signed [5:0] slot_30_out_c2v_5;
    reg signed [6:0] slot_30_out_llr_5;
    always @(*) begin : blk_cnu_slot_30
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_7[6], llr_reg_7} - {c2v_reg_180[5], c2v_reg_180[5], c2v_reg_180});
                v2c_arr[1] = clip_v2c({llr_reg_36[6], llr_reg_36} - {c2v_reg_181[5], c2v_reg_181[5], c2v_reg_181});
                v2c_arr[2] = clip_v2c({llr_reg_88[6], llr_reg_88} - {c2v_reg_182[5], c2v_reg_182[5], c2v_reg_182});
                v2c_arr[3] = clip_v2c({llr_reg_126[6], llr_reg_126} - {c2v_reg_183[5], c2v_reg_183[5], c2v_reg_183});
                v2c_arr[4] = clip_v2c({llr_reg_158[6], llr_reg_158} - {c2v_reg_184[5], c2v_reg_184[5], c2v_reg_184});
                v2c_arr[5] = clip_v2c({llr_reg_190[6], llr_reg_190} - {c2v_reg_185[5], c2v_reg_185[5], c2v_reg_185});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_10[6], llr_reg_10} - {c2v_reg_342[5], c2v_reg_342[5], c2v_reg_342});
                v2c_arr[1] = clip_v2c({llr_reg_38[6], llr_reg_38} - {c2v_reg_343[5], c2v_reg_343[5], c2v_reg_343});
                v2c_arr[2] = clip_v2c({llr_reg_99[6], llr_reg_99} - {c2v_reg_344[5], c2v_reg_344[5], c2v_reg_344});
                v2c_arr[3] = clip_v2c({llr_reg_190[6], llr_reg_190} - {c2v_reg_345[5], c2v_reg_345[5], c2v_reg_345});
                v2c_arr[4] = clip_v2c({llr_reg_222[6], llr_reg_222} - {c2v_reg_346[5], c2v_reg_346[5], c2v_reg_346});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_71[6], llr_reg_71} - {c2v_reg_502[5], c2v_reg_502[5], c2v_reg_502});
                v2c_arr[1] = clip_v2c({llr_reg_122[6], llr_reg_122} - {c2v_reg_503[5], c2v_reg_503[5], c2v_reg_503});
                v2c_arr[2] = clip_v2c({llr_reg_133[6], llr_reg_133} - {c2v_reg_504[5], c2v_reg_504[5], c2v_reg_504});
                v2c_arr[3] = clip_v2c({llr_reg_222[6], llr_reg_222} - {c2v_reg_505[5], c2v_reg_505[5], c2v_reg_505});
                v2c_arr[4] = clip_v2c({llr_reg_254[6], llr_reg_254} - {c2v_reg_506[5], c2v_reg_506[5], c2v_reg_506});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_31[6], llr_reg_31} - {c2v_reg_692[5], c2v_reg_692[5], c2v_reg_692});
                v2c_arr[1] = clip_v2c({llr_reg_54[6], llr_reg_54} - {c2v_reg_693[5], c2v_reg_693[5], c2v_reg_693});
                v2c_arr[2] = clip_v2c({llr_reg_93[6], llr_reg_93} - {c2v_reg_694[5], c2v_reg_694[5], c2v_reg_694});
                v2c_arr[3] = clip_v2c({llr_reg_127[6], llr_reg_127} - {c2v_reg_695[5], c2v_reg_695[5], c2v_reg_695});
                v2c_arr[4] = clip_v2c({llr_reg_158[6], llr_reg_158} - {c2v_reg_696[5], c2v_reg_696[5], c2v_reg_696});
                v2c_arr[5] = clip_v2c({llr_reg_254[6], llr_reg_254} - {c2v_reg_697[5], c2v_reg_697[5], c2v_reg_697});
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
                    slot_30_out_c2v_0 = new_m;
                    slot_30_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_30_out_c2v_1 = new_m;
                    slot_30_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_30_out_c2v_2 = new_m;
                    slot_30_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_30_out_c2v_3 = new_m;
                    slot_30_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_30_out_c2v_4 = new_m;
                    slot_30_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_30_out_c2v_5 = new_m;
                    slot_30_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
                end
                default: begin end
            endcase
        end
    end

    reg signed [5:0] slot_31_out_c2v_0;
    reg signed [6:0] slot_31_out_llr_0;
    reg signed [5:0] slot_31_out_c2v_1;
    reg signed [6:0] slot_31_out_llr_1;
    reg signed [5:0] slot_31_out_c2v_2;
    reg signed [6:0] slot_31_out_llr_2;
    reg signed [5:0] slot_31_out_c2v_3;
    reg signed [6:0] slot_31_out_llr_3;
    reg signed [5:0] slot_31_out_c2v_4;
    reg signed [6:0] slot_31_out_llr_4;
    reg signed [5:0] slot_31_out_c2v_5;
    reg signed [6:0] slot_31_out_llr_5;
    always @(*) begin : blk_cnu_slot_31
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
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_8[6], llr_reg_8} - {c2v_reg_186[5], c2v_reg_186[5], c2v_reg_186});
                v2c_arr[1] = clip_v2c({llr_reg_37[6], llr_reg_37} - {c2v_reg_187[5], c2v_reg_187[5], c2v_reg_187});
                v2c_arr[2] = clip_v2c({llr_reg_89[6], llr_reg_89} - {c2v_reg_188[5], c2v_reg_188[5], c2v_reg_188});
                v2c_arr[3] = clip_v2c({llr_reg_127[6], llr_reg_127} - {c2v_reg_189[5], c2v_reg_189[5], c2v_reg_189});
                v2c_arr[4] = clip_v2c({llr_reg_159[6], llr_reg_159} - {c2v_reg_190[5], c2v_reg_190[5], c2v_reg_190});
                v2c_arr[5] = clip_v2c({llr_reg_191[6], llr_reg_191} - {c2v_reg_191[5], c2v_reg_191[5], c2v_reg_191});
            end
            2'd1: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_11[6], llr_reg_11} - {c2v_reg_347[5], c2v_reg_347[5], c2v_reg_347});
                v2c_arr[1] = clip_v2c({llr_reg_39[6], llr_reg_39} - {c2v_reg_348[5], c2v_reg_348[5], c2v_reg_348});
                v2c_arr[2] = clip_v2c({llr_reg_100[6], llr_reg_100} - {c2v_reg_349[5], c2v_reg_349[5], c2v_reg_349});
                v2c_arr[3] = clip_v2c({llr_reg_191[6], llr_reg_191} - {c2v_reg_350[5], c2v_reg_350[5], c2v_reg_350});
                v2c_arr[4] = clip_v2c({llr_reg_223[6], llr_reg_223} - {c2v_reg_351[5], c2v_reg_351[5], c2v_reg_351});
            end
            2'd2: begin
                act_deg = 4'd5;
                v2c_arr[0] = clip_v2c({llr_reg_72[6], llr_reg_72} - {c2v_reg_507[5], c2v_reg_507[5], c2v_reg_507});
                v2c_arr[1] = clip_v2c({llr_reg_123[6], llr_reg_123} - {c2v_reg_508[5], c2v_reg_508[5], c2v_reg_508});
                v2c_arr[2] = clip_v2c({llr_reg_134[6], llr_reg_134} - {c2v_reg_509[5], c2v_reg_509[5], c2v_reg_509});
                v2c_arr[3] = clip_v2c({llr_reg_223[6], llr_reg_223} - {c2v_reg_510[5], c2v_reg_510[5], c2v_reg_510});
                v2c_arr[4] = clip_v2c({llr_reg_255[6], llr_reg_255} - {c2v_reg_511[5], c2v_reg_511[5], c2v_reg_511});
            end
            2'd3: begin
                act_deg = 4'd6;
                v2c_arr[0] = clip_v2c({llr_reg_0[6], llr_reg_0} - {c2v_reg_698[5], c2v_reg_698[5], c2v_reg_698});
                v2c_arr[1] = clip_v2c({llr_reg_55[6], llr_reg_55} - {c2v_reg_699[5], c2v_reg_699[5], c2v_reg_699});
                v2c_arr[2] = clip_v2c({llr_reg_94[6], llr_reg_94} - {c2v_reg_700[5], c2v_reg_700[5], c2v_reg_700});
                v2c_arr[3] = clip_v2c({llr_reg_96[6], llr_reg_96} - {c2v_reg_701[5], c2v_reg_701[5], c2v_reg_701});
                v2c_arr[4] = clip_v2c({llr_reg_159[6], llr_reg_159} - {c2v_reg_702[5], c2v_reg_702[5], c2v_reg_702});
                v2c_arr[5] = clip_v2c({llr_reg_255[6], llr_reg_255} - {c2v_reg_703[5], c2v_reg_703[5], c2v_reg_703});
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
                    slot_31_out_c2v_0 = new_m;
                    slot_31_out_llr_0 = sat_llr({v2c_arr[0][5], v2c_arr[0][5], v2c_arr[0]} + {new_m[5], new_m[5], new_m});
                end
                1: begin
                    slot_31_out_c2v_1 = new_m;
                    slot_31_out_llr_1 = sat_llr({v2c_arr[1][5], v2c_arr[1][5], v2c_arr[1]} + {new_m[5], new_m[5], new_m});
                end
                2: begin
                    slot_31_out_c2v_2 = new_m;
                    slot_31_out_llr_2 = sat_llr({v2c_arr[2][5], v2c_arr[2][5], v2c_arr[2]} + {new_m[5], new_m[5], new_m});
                end
                3: begin
                    slot_31_out_c2v_3 = new_m;
                    slot_31_out_llr_3 = sat_llr({v2c_arr[3][5], v2c_arr[3][5], v2c_arr[3]} + {new_m[5], new_m[5], new_m});
                end
                4: begin
                    slot_31_out_c2v_4 = new_m;
                    slot_31_out_llr_4 = sat_llr({v2c_arr[4][5], v2c_arr[4][5], v2c_arr[4]} + {new_m[5], new_m[5], new_m});
                end
                5: begin
                    slot_31_out_c2v_5 = new_m;
                    slot_31_out_llr_5 = sat_llr({v2c_arr[5][5], v2c_arr[5][5], v2c_arr[5]} + {new_m[5], new_m[5], new_m});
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
            2'd0: next_llr_0 = slot_23_out_llr_0;
            2'd1: next_llr_0 = slot_20_out_llr_0;
            2'd3: next_llr_0 = slot_31_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_1;
    always @(*) begin
        next_llr_1 = llr_reg_1;
        case (layer_idx)
            2'd0: next_llr_1 = slot_24_out_llr_0;
            2'd1: next_llr_1 = slot_21_out_llr_0;
            2'd3: next_llr_1 = slot_0_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_2;
    always @(*) begin
        next_llr_2 = llr_reg_2;
        case (layer_idx)
            2'd0: next_llr_2 = slot_25_out_llr_0;
            2'd1: next_llr_2 = slot_22_out_llr_0;
            2'd3: next_llr_2 = slot_1_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_3;
    always @(*) begin
        next_llr_3 = llr_reg_3;
        case (layer_idx)
            2'd0: next_llr_3 = slot_26_out_llr_0;
            2'd1: next_llr_3 = slot_23_out_llr_0;
            2'd3: next_llr_3 = slot_2_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_4;
    always @(*) begin
        next_llr_4 = llr_reg_4;
        case (layer_idx)
            2'd0: next_llr_4 = slot_27_out_llr_0;
            2'd1: next_llr_4 = slot_24_out_llr_0;
            2'd3: next_llr_4 = slot_3_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_5;
    always @(*) begin
        next_llr_5 = llr_reg_5;
        case (layer_idx)
            2'd0: next_llr_5 = slot_28_out_llr_0;
            2'd1: next_llr_5 = slot_25_out_llr_0;
            2'd3: next_llr_5 = slot_4_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_6;
    always @(*) begin
        next_llr_6 = llr_reg_6;
        case (layer_idx)
            2'd0: next_llr_6 = slot_29_out_llr_0;
            2'd1: next_llr_6 = slot_26_out_llr_0;
            2'd3: next_llr_6 = slot_5_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_7;
    always @(*) begin
        next_llr_7 = llr_reg_7;
        case (layer_idx)
            2'd0: next_llr_7 = slot_30_out_llr_0;
            2'd1: next_llr_7 = slot_27_out_llr_0;
            2'd3: next_llr_7 = slot_6_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_8;
    always @(*) begin
        next_llr_8 = llr_reg_8;
        case (layer_idx)
            2'd0: next_llr_8 = slot_31_out_llr_0;
            2'd1: next_llr_8 = slot_28_out_llr_0;
            2'd3: next_llr_8 = slot_7_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_9;
    always @(*) begin
        next_llr_9 = llr_reg_9;
        case (layer_idx)
            2'd0: next_llr_9 = slot_0_out_llr_0;
            2'd1: next_llr_9 = slot_29_out_llr_0;
            2'd3: next_llr_9 = slot_8_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_10;
    always @(*) begin
        next_llr_10 = llr_reg_10;
        case (layer_idx)
            2'd0: next_llr_10 = slot_1_out_llr_0;
            2'd1: next_llr_10 = slot_30_out_llr_0;
            2'd3: next_llr_10 = slot_9_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_11;
    always @(*) begin
        next_llr_11 = llr_reg_11;
        case (layer_idx)
            2'd0: next_llr_11 = slot_2_out_llr_0;
            2'd1: next_llr_11 = slot_31_out_llr_0;
            2'd3: next_llr_11 = slot_10_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_12;
    always @(*) begin
        next_llr_12 = llr_reg_12;
        case (layer_idx)
            2'd0: next_llr_12 = slot_3_out_llr_0;
            2'd1: next_llr_12 = slot_0_out_llr_0;
            2'd3: next_llr_12 = slot_11_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_13;
    always @(*) begin
        next_llr_13 = llr_reg_13;
        case (layer_idx)
            2'd0: next_llr_13 = slot_4_out_llr_0;
            2'd1: next_llr_13 = slot_1_out_llr_0;
            2'd3: next_llr_13 = slot_12_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_14;
    always @(*) begin
        next_llr_14 = llr_reg_14;
        case (layer_idx)
            2'd0: next_llr_14 = slot_5_out_llr_0;
            2'd1: next_llr_14 = slot_2_out_llr_0;
            2'd3: next_llr_14 = slot_13_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_15;
    always @(*) begin
        next_llr_15 = llr_reg_15;
        case (layer_idx)
            2'd0: next_llr_15 = slot_6_out_llr_0;
            2'd1: next_llr_15 = slot_3_out_llr_0;
            2'd3: next_llr_15 = slot_14_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_16;
    always @(*) begin
        next_llr_16 = llr_reg_16;
        case (layer_idx)
            2'd0: next_llr_16 = slot_7_out_llr_0;
            2'd1: next_llr_16 = slot_4_out_llr_0;
            2'd3: next_llr_16 = slot_15_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_17;
    always @(*) begin
        next_llr_17 = llr_reg_17;
        case (layer_idx)
            2'd0: next_llr_17 = slot_8_out_llr_0;
            2'd1: next_llr_17 = slot_5_out_llr_0;
            2'd3: next_llr_17 = slot_16_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_18;
    always @(*) begin
        next_llr_18 = llr_reg_18;
        case (layer_idx)
            2'd0: next_llr_18 = slot_9_out_llr_0;
            2'd1: next_llr_18 = slot_6_out_llr_0;
            2'd3: next_llr_18 = slot_17_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_19;
    always @(*) begin
        next_llr_19 = llr_reg_19;
        case (layer_idx)
            2'd0: next_llr_19 = slot_10_out_llr_0;
            2'd1: next_llr_19 = slot_7_out_llr_0;
            2'd3: next_llr_19 = slot_18_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_20;
    always @(*) begin
        next_llr_20 = llr_reg_20;
        case (layer_idx)
            2'd0: next_llr_20 = slot_11_out_llr_0;
            2'd1: next_llr_20 = slot_8_out_llr_0;
            2'd3: next_llr_20 = slot_19_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_21;
    always @(*) begin
        next_llr_21 = llr_reg_21;
        case (layer_idx)
            2'd0: next_llr_21 = slot_12_out_llr_0;
            2'd1: next_llr_21 = slot_9_out_llr_0;
            2'd3: next_llr_21 = slot_20_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_22;
    always @(*) begin
        next_llr_22 = llr_reg_22;
        case (layer_idx)
            2'd0: next_llr_22 = slot_13_out_llr_0;
            2'd1: next_llr_22 = slot_10_out_llr_0;
            2'd3: next_llr_22 = slot_21_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_23;
    always @(*) begin
        next_llr_23 = llr_reg_23;
        case (layer_idx)
            2'd0: next_llr_23 = slot_14_out_llr_0;
            2'd1: next_llr_23 = slot_11_out_llr_0;
            2'd3: next_llr_23 = slot_22_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_24;
    always @(*) begin
        next_llr_24 = llr_reg_24;
        case (layer_idx)
            2'd0: next_llr_24 = slot_15_out_llr_0;
            2'd1: next_llr_24 = slot_12_out_llr_0;
            2'd3: next_llr_24 = slot_23_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_25;
    always @(*) begin
        next_llr_25 = llr_reg_25;
        case (layer_idx)
            2'd0: next_llr_25 = slot_16_out_llr_0;
            2'd1: next_llr_25 = slot_13_out_llr_0;
            2'd3: next_llr_25 = slot_24_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_26;
    always @(*) begin
        next_llr_26 = llr_reg_26;
        case (layer_idx)
            2'd0: next_llr_26 = slot_17_out_llr_0;
            2'd1: next_llr_26 = slot_14_out_llr_0;
            2'd3: next_llr_26 = slot_25_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_27;
    always @(*) begin
        next_llr_27 = llr_reg_27;
        case (layer_idx)
            2'd0: next_llr_27 = slot_18_out_llr_0;
            2'd1: next_llr_27 = slot_15_out_llr_0;
            2'd3: next_llr_27 = slot_26_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_28;
    always @(*) begin
        next_llr_28 = llr_reg_28;
        case (layer_idx)
            2'd0: next_llr_28 = slot_19_out_llr_0;
            2'd1: next_llr_28 = slot_16_out_llr_0;
            2'd3: next_llr_28 = slot_27_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_29;
    always @(*) begin
        next_llr_29 = llr_reg_29;
        case (layer_idx)
            2'd0: next_llr_29 = slot_20_out_llr_0;
            2'd1: next_llr_29 = slot_17_out_llr_0;
            2'd3: next_llr_29 = slot_28_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_30;
    always @(*) begin
        next_llr_30 = llr_reg_30;
        case (layer_idx)
            2'd0: next_llr_30 = slot_21_out_llr_0;
            2'd1: next_llr_30 = slot_18_out_llr_0;
            2'd3: next_llr_30 = slot_29_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_31;
    always @(*) begin
        next_llr_31 = llr_reg_31;
        case (layer_idx)
            2'd0: next_llr_31 = slot_22_out_llr_0;
            2'd1: next_llr_31 = slot_19_out_llr_0;
            2'd3: next_llr_31 = slot_30_out_llr_0;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_32;
    always @(*) begin
        next_llr_32 = llr_reg_32;
        case (layer_idx)
            2'd0: next_llr_32 = slot_26_out_llr_1;
            2'd1: next_llr_32 = slot_24_out_llr_1;
            2'd3: next_llr_32 = slot_8_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_33;
    always @(*) begin
        next_llr_33 = llr_reg_33;
        case (layer_idx)
            2'd0: next_llr_33 = slot_27_out_llr_1;
            2'd1: next_llr_33 = slot_25_out_llr_1;
            2'd3: next_llr_33 = slot_9_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_34;
    always @(*) begin
        next_llr_34 = llr_reg_34;
        case (layer_idx)
            2'd0: next_llr_34 = slot_28_out_llr_1;
            2'd1: next_llr_34 = slot_26_out_llr_1;
            2'd3: next_llr_34 = slot_10_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_35;
    always @(*) begin
        next_llr_35 = llr_reg_35;
        case (layer_idx)
            2'd0: next_llr_35 = slot_29_out_llr_1;
            2'd1: next_llr_35 = slot_27_out_llr_1;
            2'd3: next_llr_35 = slot_11_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_36;
    always @(*) begin
        next_llr_36 = llr_reg_36;
        case (layer_idx)
            2'd0: next_llr_36 = slot_30_out_llr_1;
            2'd1: next_llr_36 = slot_28_out_llr_1;
            2'd3: next_llr_36 = slot_12_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_37;
    always @(*) begin
        next_llr_37 = llr_reg_37;
        case (layer_idx)
            2'd0: next_llr_37 = slot_31_out_llr_1;
            2'd1: next_llr_37 = slot_29_out_llr_1;
            2'd3: next_llr_37 = slot_13_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_38;
    always @(*) begin
        next_llr_38 = llr_reg_38;
        case (layer_idx)
            2'd0: next_llr_38 = slot_0_out_llr_1;
            2'd1: next_llr_38 = slot_30_out_llr_1;
            2'd3: next_llr_38 = slot_14_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_39;
    always @(*) begin
        next_llr_39 = llr_reg_39;
        case (layer_idx)
            2'd0: next_llr_39 = slot_1_out_llr_1;
            2'd1: next_llr_39 = slot_31_out_llr_1;
            2'd3: next_llr_39 = slot_15_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_40;
    always @(*) begin
        next_llr_40 = llr_reg_40;
        case (layer_idx)
            2'd0: next_llr_40 = slot_2_out_llr_1;
            2'd1: next_llr_40 = slot_0_out_llr_1;
            2'd3: next_llr_40 = slot_16_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_41;
    always @(*) begin
        next_llr_41 = llr_reg_41;
        case (layer_idx)
            2'd0: next_llr_41 = slot_3_out_llr_1;
            2'd1: next_llr_41 = slot_1_out_llr_1;
            2'd3: next_llr_41 = slot_17_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_42;
    always @(*) begin
        next_llr_42 = llr_reg_42;
        case (layer_idx)
            2'd0: next_llr_42 = slot_4_out_llr_1;
            2'd1: next_llr_42 = slot_2_out_llr_1;
            2'd3: next_llr_42 = slot_18_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_43;
    always @(*) begin
        next_llr_43 = llr_reg_43;
        case (layer_idx)
            2'd0: next_llr_43 = slot_5_out_llr_1;
            2'd1: next_llr_43 = slot_3_out_llr_1;
            2'd3: next_llr_43 = slot_19_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_44;
    always @(*) begin
        next_llr_44 = llr_reg_44;
        case (layer_idx)
            2'd0: next_llr_44 = slot_6_out_llr_1;
            2'd1: next_llr_44 = slot_4_out_llr_1;
            2'd3: next_llr_44 = slot_20_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_45;
    always @(*) begin
        next_llr_45 = llr_reg_45;
        case (layer_idx)
            2'd0: next_llr_45 = slot_7_out_llr_1;
            2'd1: next_llr_45 = slot_5_out_llr_1;
            2'd3: next_llr_45 = slot_21_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_46;
    always @(*) begin
        next_llr_46 = llr_reg_46;
        case (layer_idx)
            2'd0: next_llr_46 = slot_8_out_llr_1;
            2'd1: next_llr_46 = slot_6_out_llr_1;
            2'd3: next_llr_46 = slot_22_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_47;
    always @(*) begin
        next_llr_47 = llr_reg_47;
        case (layer_idx)
            2'd0: next_llr_47 = slot_9_out_llr_1;
            2'd1: next_llr_47 = slot_7_out_llr_1;
            2'd3: next_llr_47 = slot_23_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_48;
    always @(*) begin
        next_llr_48 = llr_reg_48;
        case (layer_idx)
            2'd0: next_llr_48 = slot_10_out_llr_1;
            2'd1: next_llr_48 = slot_8_out_llr_1;
            2'd3: next_llr_48 = slot_24_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_49;
    always @(*) begin
        next_llr_49 = llr_reg_49;
        case (layer_idx)
            2'd0: next_llr_49 = slot_11_out_llr_1;
            2'd1: next_llr_49 = slot_9_out_llr_1;
            2'd3: next_llr_49 = slot_25_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_50;
    always @(*) begin
        next_llr_50 = llr_reg_50;
        case (layer_idx)
            2'd0: next_llr_50 = slot_12_out_llr_1;
            2'd1: next_llr_50 = slot_10_out_llr_1;
            2'd3: next_llr_50 = slot_26_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_51;
    always @(*) begin
        next_llr_51 = llr_reg_51;
        case (layer_idx)
            2'd0: next_llr_51 = slot_13_out_llr_1;
            2'd1: next_llr_51 = slot_11_out_llr_1;
            2'd3: next_llr_51 = slot_27_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_52;
    always @(*) begin
        next_llr_52 = llr_reg_52;
        case (layer_idx)
            2'd0: next_llr_52 = slot_14_out_llr_1;
            2'd1: next_llr_52 = slot_12_out_llr_1;
            2'd3: next_llr_52 = slot_28_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_53;
    always @(*) begin
        next_llr_53 = llr_reg_53;
        case (layer_idx)
            2'd0: next_llr_53 = slot_15_out_llr_1;
            2'd1: next_llr_53 = slot_13_out_llr_1;
            2'd3: next_llr_53 = slot_29_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_54;
    always @(*) begin
        next_llr_54 = llr_reg_54;
        case (layer_idx)
            2'd0: next_llr_54 = slot_16_out_llr_1;
            2'd1: next_llr_54 = slot_14_out_llr_1;
            2'd3: next_llr_54 = slot_30_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_55;
    always @(*) begin
        next_llr_55 = llr_reg_55;
        case (layer_idx)
            2'd0: next_llr_55 = slot_17_out_llr_1;
            2'd1: next_llr_55 = slot_15_out_llr_1;
            2'd3: next_llr_55 = slot_31_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_56;
    always @(*) begin
        next_llr_56 = llr_reg_56;
        case (layer_idx)
            2'd0: next_llr_56 = slot_18_out_llr_1;
            2'd1: next_llr_56 = slot_16_out_llr_1;
            2'd3: next_llr_56 = slot_0_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_57;
    always @(*) begin
        next_llr_57 = llr_reg_57;
        case (layer_idx)
            2'd0: next_llr_57 = slot_19_out_llr_1;
            2'd1: next_llr_57 = slot_17_out_llr_1;
            2'd3: next_llr_57 = slot_1_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_58;
    always @(*) begin
        next_llr_58 = llr_reg_58;
        case (layer_idx)
            2'd0: next_llr_58 = slot_20_out_llr_1;
            2'd1: next_llr_58 = slot_18_out_llr_1;
            2'd3: next_llr_58 = slot_2_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_59;
    always @(*) begin
        next_llr_59 = llr_reg_59;
        case (layer_idx)
            2'd0: next_llr_59 = slot_21_out_llr_1;
            2'd1: next_llr_59 = slot_19_out_llr_1;
            2'd3: next_llr_59 = slot_3_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_60;
    always @(*) begin
        next_llr_60 = llr_reg_60;
        case (layer_idx)
            2'd0: next_llr_60 = slot_22_out_llr_1;
            2'd1: next_llr_60 = slot_20_out_llr_1;
            2'd3: next_llr_60 = slot_4_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_61;
    always @(*) begin
        next_llr_61 = llr_reg_61;
        case (layer_idx)
            2'd0: next_llr_61 = slot_23_out_llr_1;
            2'd1: next_llr_61 = slot_21_out_llr_1;
            2'd3: next_llr_61 = slot_5_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_62;
    always @(*) begin
        next_llr_62 = llr_reg_62;
        case (layer_idx)
            2'd0: next_llr_62 = slot_24_out_llr_1;
            2'd1: next_llr_62 = slot_22_out_llr_1;
            2'd3: next_llr_62 = slot_6_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_63;
    always @(*) begin
        next_llr_63 = llr_reg_63;
        case (layer_idx)
            2'd0: next_llr_63 = slot_25_out_llr_1;
            2'd1: next_llr_63 = slot_23_out_llr_1;
            2'd3: next_llr_63 = slot_7_out_llr_1;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_64;
    always @(*) begin
        next_llr_64 = llr_reg_64;
        case (layer_idx)
            2'd0: next_llr_64 = slot_6_out_llr_2;
            2'd2: next_llr_64 = slot_23_out_llr_0;
            2'd3: next_llr_64 = slot_1_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_65;
    always @(*) begin
        next_llr_65 = llr_reg_65;
        case (layer_idx)
            2'd0: next_llr_65 = slot_7_out_llr_2;
            2'd2: next_llr_65 = slot_24_out_llr_0;
            2'd3: next_llr_65 = slot_2_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_66;
    always @(*) begin
        next_llr_66 = llr_reg_66;
        case (layer_idx)
            2'd0: next_llr_66 = slot_8_out_llr_2;
            2'd2: next_llr_66 = slot_25_out_llr_0;
            2'd3: next_llr_66 = slot_3_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_67;
    always @(*) begin
        next_llr_67 = llr_reg_67;
        case (layer_idx)
            2'd0: next_llr_67 = slot_9_out_llr_2;
            2'd2: next_llr_67 = slot_26_out_llr_0;
            2'd3: next_llr_67 = slot_4_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_68;
    always @(*) begin
        next_llr_68 = llr_reg_68;
        case (layer_idx)
            2'd0: next_llr_68 = slot_10_out_llr_2;
            2'd2: next_llr_68 = slot_27_out_llr_0;
            2'd3: next_llr_68 = slot_5_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_69;
    always @(*) begin
        next_llr_69 = llr_reg_69;
        case (layer_idx)
            2'd0: next_llr_69 = slot_11_out_llr_2;
            2'd2: next_llr_69 = slot_28_out_llr_0;
            2'd3: next_llr_69 = slot_6_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_70;
    always @(*) begin
        next_llr_70 = llr_reg_70;
        case (layer_idx)
            2'd0: next_llr_70 = slot_12_out_llr_2;
            2'd2: next_llr_70 = slot_29_out_llr_0;
            2'd3: next_llr_70 = slot_7_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_71;
    always @(*) begin
        next_llr_71 = llr_reg_71;
        case (layer_idx)
            2'd0: next_llr_71 = slot_13_out_llr_2;
            2'd2: next_llr_71 = slot_30_out_llr_0;
            2'd3: next_llr_71 = slot_8_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_72;
    always @(*) begin
        next_llr_72 = llr_reg_72;
        case (layer_idx)
            2'd0: next_llr_72 = slot_14_out_llr_2;
            2'd2: next_llr_72 = slot_31_out_llr_0;
            2'd3: next_llr_72 = slot_9_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_73;
    always @(*) begin
        next_llr_73 = llr_reg_73;
        case (layer_idx)
            2'd0: next_llr_73 = slot_15_out_llr_2;
            2'd2: next_llr_73 = slot_0_out_llr_0;
            2'd3: next_llr_73 = slot_10_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_74;
    always @(*) begin
        next_llr_74 = llr_reg_74;
        case (layer_idx)
            2'd0: next_llr_74 = slot_16_out_llr_2;
            2'd2: next_llr_74 = slot_1_out_llr_0;
            2'd3: next_llr_74 = slot_11_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_75;
    always @(*) begin
        next_llr_75 = llr_reg_75;
        case (layer_idx)
            2'd0: next_llr_75 = slot_17_out_llr_2;
            2'd2: next_llr_75 = slot_2_out_llr_0;
            2'd3: next_llr_75 = slot_12_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_76;
    always @(*) begin
        next_llr_76 = llr_reg_76;
        case (layer_idx)
            2'd0: next_llr_76 = slot_18_out_llr_2;
            2'd2: next_llr_76 = slot_3_out_llr_0;
            2'd3: next_llr_76 = slot_13_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_77;
    always @(*) begin
        next_llr_77 = llr_reg_77;
        case (layer_idx)
            2'd0: next_llr_77 = slot_19_out_llr_2;
            2'd2: next_llr_77 = slot_4_out_llr_0;
            2'd3: next_llr_77 = slot_14_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_78;
    always @(*) begin
        next_llr_78 = llr_reg_78;
        case (layer_idx)
            2'd0: next_llr_78 = slot_20_out_llr_2;
            2'd2: next_llr_78 = slot_5_out_llr_0;
            2'd3: next_llr_78 = slot_15_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_79;
    always @(*) begin
        next_llr_79 = llr_reg_79;
        case (layer_idx)
            2'd0: next_llr_79 = slot_21_out_llr_2;
            2'd2: next_llr_79 = slot_6_out_llr_0;
            2'd3: next_llr_79 = slot_16_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_80;
    always @(*) begin
        next_llr_80 = llr_reg_80;
        case (layer_idx)
            2'd0: next_llr_80 = slot_22_out_llr_2;
            2'd2: next_llr_80 = slot_7_out_llr_0;
            2'd3: next_llr_80 = slot_17_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_81;
    always @(*) begin
        next_llr_81 = llr_reg_81;
        case (layer_idx)
            2'd0: next_llr_81 = slot_23_out_llr_2;
            2'd2: next_llr_81 = slot_8_out_llr_0;
            2'd3: next_llr_81 = slot_18_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_82;
    always @(*) begin
        next_llr_82 = llr_reg_82;
        case (layer_idx)
            2'd0: next_llr_82 = slot_24_out_llr_2;
            2'd2: next_llr_82 = slot_9_out_llr_0;
            2'd3: next_llr_82 = slot_19_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_83;
    always @(*) begin
        next_llr_83 = llr_reg_83;
        case (layer_idx)
            2'd0: next_llr_83 = slot_25_out_llr_2;
            2'd2: next_llr_83 = slot_10_out_llr_0;
            2'd3: next_llr_83 = slot_20_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_84;
    always @(*) begin
        next_llr_84 = llr_reg_84;
        case (layer_idx)
            2'd0: next_llr_84 = slot_26_out_llr_2;
            2'd2: next_llr_84 = slot_11_out_llr_0;
            2'd3: next_llr_84 = slot_21_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_85;
    always @(*) begin
        next_llr_85 = llr_reg_85;
        case (layer_idx)
            2'd0: next_llr_85 = slot_27_out_llr_2;
            2'd2: next_llr_85 = slot_12_out_llr_0;
            2'd3: next_llr_85 = slot_22_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_86;
    always @(*) begin
        next_llr_86 = llr_reg_86;
        case (layer_idx)
            2'd0: next_llr_86 = slot_28_out_llr_2;
            2'd2: next_llr_86 = slot_13_out_llr_0;
            2'd3: next_llr_86 = slot_23_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_87;
    always @(*) begin
        next_llr_87 = llr_reg_87;
        case (layer_idx)
            2'd0: next_llr_87 = slot_29_out_llr_2;
            2'd2: next_llr_87 = slot_14_out_llr_0;
            2'd3: next_llr_87 = slot_24_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_88;
    always @(*) begin
        next_llr_88 = llr_reg_88;
        case (layer_idx)
            2'd0: next_llr_88 = slot_30_out_llr_2;
            2'd2: next_llr_88 = slot_15_out_llr_0;
            2'd3: next_llr_88 = slot_25_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_89;
    always @(*) begin
        next_llr_89 = llr_reg_89;
        case (layer_idx)
            2'd0: next_llr_89 = slot_31_out_llr_2;
            2'd2: next_llr_89 = slot_16_out_llr_0;
            2'd3: next_llr_89 = slot_26_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_90;
    always @(*) begin
        next_llr_90 = llr_reg_90;
        case (layer_idx)
            2'd0: next_llr_90 = slot_0_out_llr_2;
            2'd2: next_llr_90 = slot_17_out_llr_0;
            2'd3: next_llr_90 = slot_27_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_91;
    always @(*) begin
        next_llr_91 = llr_reg_91;
        case (layer_idx)
            2'd0: next_llr_91 = slot_1_out_llr_2;
            2'd2: next_llr_91 = slot_18_out_llr_0;
            2'd3: next_llr_91 = slot_28_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_92;
    always @(*) begin
        next_llr_92 = llr_reg_92;
        case (layer_idx)
            2'd0: next_llr_92 = slot_2_out_llr_2;
            2'd2: next_llr_92 = slot_19_out_llr_0;
            2'd3: next_llr_92 = slot_29_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_93;
    always @(*) begin
        next_llr_93 = llr_reg_93;
        case (layer_idx)
            2'd0: next_llr_93 = slot_3_out_llr_2;
            2'd2: next_llr_93 = slot_20_out_llr_0;
            2'd3: next_llr_93 = slot_30_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_94;
    always @(*) begin
        next_llr_94 = llr_reg_94;
        case (layer_idx)
            2'd0: next_llr_94 = slot_4_out_llr_2;
            2'd2: next_llr_94 = slot_21_out_llr_0;
            2'd3: next_llr_94 = slot_31_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_95;
    always @(*) begin
        next_llr_95 = llr_reg_95;
        case (layer_idx)
            2'd0: next_llr_95 = slot_5_out_llr_2;
            2'd2: next_llr_95 = slot_22_out_llr_0;
            2'd3: next_llr_95 = slot_0_out_llr_2;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_96;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_96 = slot_0_out_llr_3;
            2'd1: next_llr_96 = slot_27_out_llr_2;
            2'd2: next_llr_96 = slot_4_out_llr_1;
            2'd3: next_llr_96 = slot_31_out_llr_3;
            default: next_llr_96 = llr_reg_96;
        endcase
    end
    reg signed [6:0] next_llr_97;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_97 = slot_1_out_llr_3;
            2'd1: next_llr_97 = slot_28_out_llr_2;
            2'd2: next_llr_97 = slot_5_out_llr_1;
            2'd3: next_llr_97 = slot_0_out_llr_3;
            default: next_llr_97 = llr_reg_97;
        endcase
    end
    reg signed [6:0] next_llr_98;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_98 = slot_2_out_llr_3;
            2'd1: next_llr_98 = slot_29_out_llr_2;
            2'd2: next_llr_98 = slot_6_out_llr_1;
            2'd3: next_llr_98 = slot_1_out_llr_3;
            default: next_llr_98 = llr_reg_98;
        endcase
    end
    reg signed [6:0] next_llr_99;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_99 = slot_3_out_llr_3;
            2'd1: next_llr_99 = slot_30_out_llr_2;
            2'd2: next_llr_99 = slot_7_out_llr_1;
            2'd3: next_llr_99 = slot_2_out_llr_3;
            default: next_llr_99 = llr_reg_99;
        endcase
    end
    reg signed [6:0] next_llr_100;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_100 = slot_4_out_llr_3;
            2'd1: next_llr_100 = slot_31_out_llr_2;
            2'd2: next_llr_100 = slot_8_out_llr_1;
            2'd3: next_llr_100 = slot_3_out_llr_3;
            default: next_llr_100 = llr_reg_100;
        endcase
    end
    reg signed [6:0] next_llr_101;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_101 = slot_5_out_llr_3;
            2'd1: next_llr_101 = slot_0_out_llr_2;
            2'd2: next_llr_101 = slot_9_out_llr_1;
            2'd3: next_llr_101 = slot_4_out_llr_3;
            default: next_llr_101 = llr_reg_101;
        endcase
    end
    reg signed [6:0] next_llr_102;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_102 = slot_6_out_llr_3;
            2'd1: next_llr_102 = slot_1_out_llr_2;
            2'd2: next_llr_102 = slot_10_out_llr_1;
            2'd3: next_llr_102 = slot_5_out_llr_3;
            default: next_llr_102 = llr_reg_102;
        endcase
    end
    reg signed [6:0] next_llr_103;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_103 = slot_7_out_llr_3;
            2'd1: next_llr_103 = slot_2_out_llr_2;
            2'd2: next_llr_103 = slot_11_out_llr_1;
            2'd3: next_llr_103 = slot_6_out_llr_3;
            default: next_llr_103 = llr_reg_103;
        endcase
    end
    reg signed [6:0] next_llr_104;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_104 = slot_8_out_llr_3;
            2'd1: next_llr_104 = slot_3_out_llr_2;
            2'd2: next_llr_104 = slot_12_out_llr_1;
            2'd3: next_llr_104 = slot_7_out_llr_3;
            default: next_llr_104 = llr_reg_104;
        endcase
    end
    reg signed [6:0] next_llr_105;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_105 = slot_9_out_llr_3;
            2'd1: next_llr_105 = slot_4_out_llr_2;
            2'd2: next_llr_105 = slot_13_out_llr_1;
            2'd3: next_llr_105 = slot_8_out_llr_3;
            default: next_llr_105 = llr_reg_105;
        endcase
    end
    reg signed [6:0] next_llr_106;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_106 = slot_10_out_llr_3;
            2'd1: next_llr_106 = slot_5_out_llr_2;
            2'd2: next_llr_106 = slot_14_out_llr_1;
            2'd3: next_llr_106 = slot_9_out_llr_3;
            default: next_llr_106 = llr_reg_106;
        endcase
    end
    reg signed [6:0] next_llr_107;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_107 = slot_11_out_llr_3;
            2'd1: next_llr_107 = slot_6_out_llr_2;
            2'd2: next_llr_107 = slot_15_out_llr_1;
            2'd3: next_llr_107 = slot_10_out_llr_3;
            default: next_llr_107 = llr_reg_107;
        endcase
    end
    reg signed [6:0] next_llr_108;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_108 = slot_12_out_llr_3;
            2'd1: next_llr_108 = slot_7_out_llr_2;
            2'd2: next_llr_108 = slot_16_out_llr_1;
            2'd3: next_llr_108 = slot_11_out_llr_3;
            default: next_llr_108 = llr_reg_108;
        endcase
    end
    reg signed [6:0] next_llr_109;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_109 = slot_13_out_llr_3;
            2'd1: next_llr_109 = slot_8_out_llr_2;
            2'd2: next_llr_109 = slot_17_out_llr_1;
            2'd3: next_llr_109 = slot_12_out_llr_3;
            default: next_llr_109 = llr_reg_109;
        endcase
    end
    reg signed [6:0] next_llr_110;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_110 = slot_14_out_llr_3;
            2'd1: next_llr_110 = slot_9_out_llr_2;
            2'd2: next_llr_110 = slot_18_out_llr_1;
            2'd3: next_llr_110 = slot_13_out_llr_3;
            default: next_llr_110 = llr_reg_110;
        endcase
    end
    reg signed [6:0] next_llr_111;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_111 = slot_15_out_llr_3;
            2'd1: next_llr_111 = slot_10_out_llr_2;
            2'd2: next_llr_111 = slot_19_out_llr_1;
            2'd3: next_llr_111 = slot_14_out_llr_3;
            default: next_llr_111 = llr_reg_111;
        endcase
    end
    reg signed [6:0] next_llr_112;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_112 = slot_16_out_llr_3;
            2'd1: next_llr_112 = slot_11_out_llr_2;
            2'd2: next_llr_112 = slot_20_out_llr_1;
            2'd3: next_llr_112 = slot_15_out_llr_3;
            default: next_llr_112 = llr_reg_112;
        endcase
    end
    reg signed [6:0] next_llr_113;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_113 = slot_17_out_llr_3;
            2'd1: next_llr_113 = slot_12_out_llr_2;
            2'd2: next_llr_113 = slot_21_out_llr_1;
            2'd3: next_llr_113 = slot_16_out_llr_3;
            default: next_llr_113 = llr_reg_113;
        endcase
    end
    reg signed [6:0] next_llr_114;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_114 = slot_18_out_llr_3;
            2'd1: next_llr_114 = slot_13_out_llr_2;
            2'd2: next_llr_114 = slot_22_out_llr_1;
            2'd3: next_llr_114 = slot_17_out_llr_3;
            default: next_llr_114 = llr_reg_114;
        endcase
    end
    reg signed [6:0] next_llr_115;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_115 = slot_19_out_llr_3;
            2'd1: next_llr_115 = slot_14_out_llr_2;
            2'd2: next_llr_115 = slot_23_out_llr_1;
            2'd3: next_llr_115 = slot_18_out_llr_3;
            default: next_llr_115 = llr_reg_115;
        endcase
    end
    reg signed [6:0] next_llr_116;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_116 = slot_20_out_llr_3;
            2'd1: next_llr_116 = slot_15_out_llr_2;
            2'd2: next_llr_116 = slot_24_out_llr_1;
            2'd3: next_llr_116 = slot_19_out_llr_3;
            default: next_llr_116 = llr_reg_116;
        endcase
    end
    reg signed [6:0] next_llr_117;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_117 = slot_21_out_llr_3;
            2'd1: next_llr_117 = slot_16_out_llr_2;
            2'd2: next_llr_117 = slot_25_out_llr_1;
            2'd3: next_llr_117 = slot_20_out_llr_3;
            default: next_llr_117 = llr_reg_117;
        endcase
    end
    reg signed [6:0] next_llr_118;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_118 = slot_22_out_llr_3;
            2'd1: next_llr_118 = slot_17_out_llr_2;
            2'd2: next_llr_118 = slot_26_out_llr_1;
            2'd3: next_llr_118 = slot_21_out_llr_3;
            default: next_llr_118 = llr_reg_118;
        endcase
    end
    reg signed [6:0] next_llr_119;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_119 = slot_23_out_llr_3;
            2'd1: next_llr_119 = slot_18_out_llr_2;
            2'd2: next_llr_119 = slot_27_out_llr_1;
            2'd3: next_llr_119 = slot_22_out_llr_3;
            default: next_llr_119 = llr_reg_119;
        endcase
    end
    reg signed [6:0] next_llr_120;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_120 = slot_24_out_llr_3;
            2'd1: next_llr_120 = slot_19_out_llr_2;
            2'd2: next_llr_120 = slot_28_out_llr_1;
            2'd3: next_llr_120 = slot_23_out_llr_3;
            default: next_llr_120 = llr_reg_120;
        endcase
    end
    reg signed [6:0] next_llr_121;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_121 = slot_25_out_llr_3;
            2'd1: next_llr_121 = slot_20_out_llr_2;
            2'd2: next_llr_121 = slot_29_out_llr_1;
            2'd3: next_llr_121 = slot_24_out_llr_3;
            default: next_llr_121 = llr_reg_121;
        endcase
    end
    reg signed [6:0] next_llr_122;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_122 = slot_26_out_llr_3;
            2'd1: next_llr_122 = slot_21_out_llr_2;
            2'd2: next_llr_122 = slot_30_out_llr_1;
            2'd3: next_llr_122 = slot_25_out_llr_3;
            default: next_llr_122 = llr_reg_122;
        endcase
    end
    reg signed [6:0] next_llr_123;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_123 = slot_27_out_llr_3;
            2'd1: next_llr_123 = slot_22_out_llr_2;
            2'd2: next_llr_123 = slot_31_out_llr_1;
            2'd3: next_llr_123 = slot_26_out_llr_3;
            default: next_llr_123 = llr_reg_123;
        endcase
    end
    reg signed [6:0] next_llr_124;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_124 = slot_28_out_llr_3;
            2'd1: next_llr_124 = slot_23_out_llr_2;
            2'd2: next_llr_124 = slot_0_out_llr_1;
            2'd3: next_llr_124 = slot_27_out_llr_3;
            default: next_llr_124 = llr_reg_124;
        endcase
    end
    reg signed [6:0] next_llr_125;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_125 = slot_29_out_llr_3;
            2'd1: next_llr_125 = slot_24_out_llr_2;
            2'd2: next_llr_125 = slot_1_out_llr_1;
            2'd3: next_llr_125 = slot_28_out_llr_3;
            default: next_llr_125 = llr_reg_125;
        endcase
    end
    reg signed [6:0] next_llr_126;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_126 = slot_30_out_llr_3;
            2'd1: next_llr_126 = slot_25_out_llr_2;
            2'd2: next_llr_126 = slot_2_out_llr_1;
            2'd3: next_llr_126 = slot_29_out_llr_3;
            default: next_llr_126 = llr_reg_126;
        endcase
    end
    reg signed [6:0] next_llr_127;
    always @(*) begin
        case (layer_idx)
            2'd0: next_llr_127 = slot_31_out_llr_3;
            2'd1: next_llr_127 = slot_26_out_llr_2;
            2'd2: next_llr_127 = slot_3_out_llr_1;
            2'd3: next_llr_127 = slot_30_out_llr_3;
            default: next_llr_127 = llr_reg_127;
        endcase
    end
    reg signed [6:0] next_llr_128;
    always @(*) begin
        next_llr_128 = llr_reg_128;
        case (layer_idx)
            2'd0: next_llr_128 = slot_0_out_llr_4;
            2'd2: next_llr_128 = slot_25_out_llr_2;
            2'd3: next_llr_128 = slot_0_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_129;
    always @(*) begin
        next_llr_129 = llr_reg_129;
        case (layer_idx)
            2'd0: next_llr_129 = slot_1_out_llr_4;
            2'd2: next_llr_129 = slot_26_out_llr_2;
            2'd3: next_llr_129 = slot_1_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_130;
    always @(*) begin
        next_llr_130 = llr_reg_130;
        case (layer_idx)
            2'd0: next_llr_130 = slot_2_out_llr_4;
            2'd2: next_llr_130 = slot_27_out_llr_2;
            2'd3: next_llr_130 = slot_2_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_131;
    always @(*) begin
        next_llr_131 = llr_reg_131;
        case (layer_idx)
            2'd0: next_llr_131 = slot_3_out_llr_4;
            2'd2: next_llr_131 = slot_28_out_llr_2;
            2'd3: next_llr_131 = slot_3_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_132;
    always @(*) begin
        next_llr_132 = llr_reg_132;
        case (layer_idx)
            2'd0: next_llr_132 = slot_4_out_llr_4;
            2'd2: next_llr_132 = slot_29_out_llr_2;
            2'd3: next_llr_132 = slot_4_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_133;
    always @(*) begin
        next_llr_133 = llr_reg_133;
        case (layer_idx)
            2'd0: next_llr_133 = slot_5_out_llr_4;
            2'd2: next_llr_133 = slot_30_out_llr_2;
            2'd3: next_llr_133 = slot_5_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_134;
    always @(*) begin
        next_llr_134 = llr_reg_134;
        case (layer_idx)
            2'd0: next_llr_134 = slot_6_out_llr_4;
            2'd2: next_llr_134 = slot_31_out_llr_2;
            2'd3: next_llr_134 = slot_6_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_135;
    always @(*) begin
        next_llr_135 = llr_reg_135;
        case (layer_idx)
            2'd0: next_llr_135 = slot_7_out_llr_4;
            2'd2: next_llr_135 = slot_0_out_llr_2;
            2'd3: next_llr_135 = slot_7_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_136;
    always @(*) begin
        next_llr_136 = llr_reg_136;
        case (layer_idx)
            2'd0: next_llr_136 = slot_8_out_llr_4;
            2'd2: next_llr_136 = slot_1_out_llr_2;
            2'd3: next_llr_136 = slot_8_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_137;
    always @(*) begin
        next_llr_137 = llr_reg_137;
        case (layer_idx)
            2'd0: next_llr_137 = slot_9_out_llr_4;
            2'd2: next_llr_137 = slot_2_out_llr_2;
            2'd3: next_llr_137 = slot_9_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_138;
    always @(*) begin
        next_llr_138 = llr_reg_138;
        case (layer_idx)
            2'd0: next_llr_138 = slot_10_out_llr_4;
            2'd2: next_llr_138 = slot_3_out_llr_2;
            2'd3: next_llr_138 = slot_10_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_139;
    always @(*) begin
        next_llr_139 = llr_reg_139;
        case (layer_idx)
            2'd0: next_llr_139 = slot_11_out_llr_4;
            2'd2: next_llr_139 = slot_4_out_llr_2;
            2'd3: next_llr_139 = slot_11_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_140;
    always @(*) begin
        next_llr_140 = llr_reg_140;
        case (layer_idx)
            2'd0: next_llr_140 = slot_12_out_llr_4;
            2'd2: next_llr_140 = slot_5_out_llr_2;
            2'd3: next_llr_140 = slot_12_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_141;
    always @(*) begin
        next_llr_141 = llr_reg_141;
        case (layer_idx)
            2'd0: next_llr_141 = slot_13_out_llr_4;
            2'd2: next_llr_141 = slot_6_out_llr_2;
            2'd3: next_llr_141 = slot_13_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_142;
    always @(*) begin
        next_llr_142 = llr_reg_142;
        case (layer_idx)
            2'd0: next_llr_142 = slot_14_out_llr_4;
            2'd2: next_llr_142 = slot_7_out_llr_2;
            2'd3: next_llr_142 = slot_14_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_143;
    always @(*) begin
        next_llr_143 = llr_reg_143;
        case (layer_idx)
            2'd0: next_llr_143 = slot_15_out_llr_4;
            2'd2: next_llr_143 = slot_8_out_llr_2;
            2'd3: next_llr_143 = slot_15_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_144;
    always @(*) begin
        next_llr_144 = llr_reg_144;
        case (layer_idx)
            2'd0: next_llr_144 = slot_16_out_llr_4;
            2'd2: next_llr_144 = slot_9_out_llr_2;
            2'd3: next_llr_144 = slot_16_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_145;
    always @(*) begin
        next_llr_145 = llr_reg_145;
        case (layer_idx)
            2'd0: next_llr_145 = slot_17_out_llr_4;
            2'd2: next_llr_145 = slot_10_out_llr_2;
            2'd3: next_llr_145 = slot_17_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_146;
    always @(*) begin
        next_llr_146 = llr_reg_146;
        case (layer_idx)
            2'd0: next_llr_146 = slot_18_out_llr_4;
            2'd2: next_llr_146 = slot_11_out_llr_2;
            2'd3: next_llr_146 = slot_18_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_147;
    always @(*) begin
        next_llr_147 = llr_reg_147;
        case (layer_idx)
            2'd0: next_llr_147 = slot_19_out_llr_4;
            2'd2: next_llr_147 = slot_12_out_llr_2;
            2'd3: next_llr_147 = slot_19_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_148;
    always @(*) begin
        next_llr_148 = llr_reg_148;
        case (layer_idx)
            2'd0: next_llr_148 = slot_20_out_llr_4;
            2'd2: next_llr_148 = slot_13_out_llr_2;
            2'd3: next_llr_148 = slot_20_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_149;
    always @(*) begin
        next_llr_149 = llr_reg_149;
        case (layer_idx)
            2'd0: next_llr_149 = slot_21_out_llr_4;
            2'd2: next_llr_149 = slot_14_out_llr_2;
            2'd3: next_llr_149 = slot_21_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_150;
    always @(*) begin
        next_llr_150 = llr_reg_150;
        case (layer_idx)
            2'd0: next_llr_150 = slot_22_out_llr_4;
            2'd2: next_llr_150 = slot_15_out_llr_2;
            2'd3: next_llr_150 = slot_22_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_151;
    always @(*) begin
        next_llr_151 = llr_reg_151;
        case (layer_idx)
            2'd0: next_llr_151 = slot_23_out_llr_4;
            2'd2: next_llr_151 = slot_16_out_llr_2;
            2'd3: next_llr_151 = slot_23_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_152;
    always @(*) begin
        next_llr_152 = llr_reg_152;
        case (layer_idx)
            2'd0: next_llr_152 = slot_24_out_llr_4;
            2'd2: next_llr_152 = slot_17_out_llr_2;
            2'd3: next_llr_152 = slot_24_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_153;
    always @(*) begin
        next_llr_153 = llr_reg_153;
        case (layer_idx)
            2'd0: next_llr_153 = slot_25_out_llr_4;
            2'd2: next_llr_153 = slot_18_out_llr_2;
            2'd3: next_llr_153 = slot_25_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_154;
    always @(*) begin
        next_llr_154 = llr_reg_154;
        case (layer_idx)
            2'd0: next_llr_154 = slot_26_out_llr_4;
            2'd2: next_llr_154 = slot_19_out_llr_2;
            2'd3: next_llr_154 = slot_26_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_155;
    always @(*) begin
        next_llr_155 = llr_reg_155;
        case (layer_idx)
            2'd0: next_llr_155 = slot_27_out_llr_4;
            2'd2: next_llr_155 = slot_20_out_llr_2;
            2'd3: next_llr_155 = slot_27_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_156;
    always @(*) begin
        next_llr_156 = llr_reg_156;
        case (layer_idx)
            2'd0: next_llr_156 = slot_28_out_llr_4;
            2'd2: next_llr_156 = slot_21_out_llr_2;
            2'd3: next_llr_156 = slot_28_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_157;
    always @(*) begin
        next_llr_157 = llr_reg_157;
        case (layer_idx)
            2'd0: next_llr_157 = slot_29_out_llr_4;
            2'd2: next_llr_157 = slot_22_out_llr_2;
            2'd3: next_llr_157 = slot_29_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_158;
    always @(*) begin
        next_llr_158 = llr_reg_158;
        case (layer_idx)
            2'd0: next_llr_158 = slot_30_out_llr_4;
            2'd2: next_llr_158 = slot_23_out_llr_2;
            2'd3: next_llr_158 = slot_30_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_159;
    always @(*) begin
        next_llr_159 = llr_reg_159;
        case (layer_idx)
            2'd0: next_llr_159 = slot_31_out_llr_4;
            2'd2: next_llr_159 = slot_24_out_llr_2;
            2'd3: next_llr_159 = slot_31_out_llr_4;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_160;
    always @(*) begin
        next_llr_160 = llr_reg_160;
        case (layer_idx)
            2'd0: next_llr_160 = slot_0_out_llr_5;
            2'd1: next_llr_160 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_161;
    always @(*) begin
        next_llr_161 = llr_reg_161;
        case (layer_idx)
            2'd0: next_llr_161 = slot_1_out_llr_5;
            2'd1: next_llr_161 = slot_1_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_162;
    always @(*) begin
        next_llr_162 = llr_reg_162;
        case (layer_idx)
            2'd0: next_llr_162 = slot_2_out_llr_5;
            2'd1: next_llr_162 = slot_2_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_163;
    always @(*) begin
        next_llr_163 = llr_reg_163;
        case (layer_idx)
            2'd0: next_llr_163 = slot_3_out_llr_5;
            2'd1: next_llr_163 = slot_3_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_164;
    always @(*) begin
        next_llr_164 = llr_reg_164;
        case (layer_idx)
            2'd0: next_llr_164 = slot_4_out_llr_5;
            2'd1: next_llr_164 = slot_4_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_165;
    always @(*) begin
        next_llr_165 = llr_reg_165;
        case (layer_idx)
            2'd0: next_llr_165 = slot_5_out_llr_5;
            2'd1: next_llr_165 = slot_5_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_166;
    always @(*) begin
        next_llr_166 = llr_reg_166;
        case (layer_idx)
            2'd0: next_llr_166 = slot_6_out_llr_5;
            2'd1: next_llr_166 = slot_6_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_167;
    always @(*) begin
        next_llr_167 = llr_reg_167;
        case (layer_idx)
            2'd0: next_llr_167 = slot_7_out_llr_5;
            2'd1: next_llr_167 = slot_7_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_168;
    always @(*) begin
        next_llr_168 = llr_reg_168;
        case (layer_idx)
            2'd0: next_llr_168 = slot_8_out_llr_5;
            2'd1: next_llr_168 = slot_8_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_169;
    always @(*) begin
        next_llr_169 = llr_reg_169;
        case (layer_idx)
            2'd0: next_llr_169 = slot_9_out_llr_5;
            2'd1: next_llr_169 = slot_9_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_170;
    always @(*) begin
        next_llr_170 = llr_reg_170;
        case (layer_idx)
            2'd0: next_llr_170 = slot_10_out_llr_5;
            2'd1: next_llr_170 = slot_10_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_171;
    always @(*) begin
        next_llr_171 = llr_reg_171;
        case (layer_idx)
            2'd0: next_llr_171 = slot_11_out_llr_5;
            2'd1: next_llr_171 = slot_11_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_172;
    always @(*) begin
        next_llr_172 = llr_reg_172;
        case (layer_idx)
            2'd0: next_llr_172 = slot_12_out_llr_5;
            2'd1: next_llr_172 = slot_12_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_173;
    always @(*) begin
        next_llr_173 = llr_reg_173;
        case (layer_idx)
            2'd0: next_llr_173 = slot_13_out_llr_5;
            2'd1: next_llr_173 = slot_13_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_174;
    always @(*) begin
        next_llr_174 = llr_reg_174;
        case (layer_idx)
            2'd0: next_llr_174 = slot_14_out_llr_5;
            2'd1: next_llr_174 = slot_14_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_175;
    always @(*) begin
        next_llr_175 = llr_reg_175;
        case (layer_idx)
            2'd0: next_llr_175 = slot_15_out_llr_5;
            2'd1: next_llr_175 = slot_15_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_176;
    always @(*) begin
        next_llr_176 = llr_reg_176;
        case (layer_idx)
            2'd0: next_llr_176 = slot_16_out_llr_5;
            2'd1: next_llr_176 = slot_16_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_177;
    always @(*) begin
        next_llr_177 = llr_reg_177;
        case (layer_idx)
            2'd0: next_llr_177 = slot_17_out_llr_5;
            2'd1: next_llr_177 = slot_17_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_178;
    always @(*) begin
        next_llr_178 = llr_reg_178;
        case (layer_idx)
            2'd0: next_llr_178 = slot_18_out_llr_5;
            2'd1: next_llr_178 = slot_18_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_179;
    always @(*) begin
        next_llr_179 = llr_reg_179;
        case (layer_idx)
            2'd0: next_llr_179 = slot_19_out_llr_5;
            2'd1: next_llr_179 = slot_19_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_180;
    always @(*) begin
        next_llr_180 = llr_reg_180;
        case (layer_idx)
            2'd0: next_llr_180 = slot_20_out_llr_5;
            2'd1: next_llr_180 = slot_20_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_181;
    always @(*) begin
        next_llr_181 = llr_reg_181;
        case (layer_idx)
            2'd0: next_llr_181 = slot_21_out_llr_5;
            2'd1: next_llr_181 = slot_21_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_182;
    always @(*) begin
        next_llr_182 = llr_reg_182;
        case (layer_idx)
            2'd0: next_llr_182 = slot_22_out_llr_5;
            2'd1: next_llr_182 = slot_22_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_183;
    always @(*) begin
        next_llr_183 = llr_reg_183;
        case (layer_idx)
            2'd0: next_llr_183 = slot_23_out_llr_5;
            2'd1: next_llr_183 = slot_23_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_184;
    always @(*) begin
        next_llr_184 = llr_reg_184;
        case (layer_idx)
            2'd0: next_llr_184 = slot_24_out_llr_5;
            2'd1: next_llr_184 = slot_24_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_185;
    always @(*) begin
        next_llr_185 = llr_reg_185;
        case (layer_idx)
            2'd0: next_llr_185 = slot_25_out_llr_5;
            2'd1: next_llr_185 = slot_25_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_186;
    always @(*) begin
        next_llr_186 = llr_reg_186;
        case (layer_idx)
            2'd0: next_llr_186 = slot_26_out_llr_5;
            2'd1: next_llr_186 = slot_26_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_187;
    always @(*) begin
        next_llr_187 = llr_reg_187;
        case (layer_idx)
            2'd0: next_llr_187 = slot_27_out_llr_5;
            2'd1: next_llr_187 = slot_27_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_188;
    always @(*) begin
        next_llr_188 = llr_reg_188;
        case (layer_idx)
            2'd0: next_llr_188 = slot_28_out_llr_5;
            2'd1: next_llr_188 = slot_28_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_189;
    always @(*) begin
        next_llr_189 = llr_reg_189;
        case (layer_idx)
            2'd0: next_llr_189 = slot_29_out_llr_5;
            2'd1: next_llr_189 = slot_29_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_190;
    always @(*) begin
        next_llr_190 = llr_reg_190;
        case (layer_idx)
            2'd0: next_llr_190 = slot_30_out_llr_5;
            2'd1: next_llr_190 = slot_30_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_191;
    always @(*) begin
        next_llr_191 = llr_reg_191;
        case (layer_idx)
            2'd0: next_llr_191 = slot_31_out_llr_5;
            2'd1: next_llr_191 = slot_31_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_192;
    always @(*) begin
        next_llr_192 = llr_reg_192;
        case (layer_idx)
            2'd1: next_llr_192 = slot_0_out_llr_4;
            2'd2: next_llr_192 = slot_0_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_193;
    always @(*) begin
        next_llr_193 = llr_reg_193;
        case (layer_idx)
            2'd1: next_llr_193 = slot_1_out_llr_4;
            2'd2: next_llr_193 = slot_1_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_194;
    always @(*) begin
        next_llr_194 = llr_reg_194;
        case (layer_idx)
            2'd1: next_llr_194 = slot_2_out_llr_4;
            2'd2: next_llr_194 = slot_2_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_195;
    always @(*) begin
        next_llr_195 = llr_reg_195;
        case (layer_idx)
            2'd1: next_llr_195 = slot_3_out_llr_4;
            2'd2: next_llr_195 = slot_3_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_196;
    always @(*) begin
        next_llr_196 = llr_reg_196;
        case (layer_idx)
            2'd1: next_llr_196 = slot_4_out_llr_4;
            2'd2: next_llr_196 = slot_4_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_197;
    always @(*) begin
        next_llr_197 = llr_reg_197;
        case (layer_idx)
            2'd1: next_llr_197 = slot_5_out_llr_4;
            2'd2: next_llr_197 = slot_5_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_198;
    always @(*) begin
        next_llr_198 = llr_reg_198;
        case (layer_idx)
            2'd1: next_llr_198 = slot_6_out_llr_4;
            2'd2: next_llr_198 = slot_6_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_199;
    always @(*) begin
        next_llr_199 = llr_reg_199;
        case (layer_idx)
            2'd1: next_llr_199 = slot_7_out_llr_4;
            2'd2: next_llr_199 = slot_7_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_200;
    always @(*) begin
        next_llr_200 = llr_reg_200;
        case (layer_idx)
            2'd1: next_llr_200 = slot_8_out_llr_4;
            2'd2: next_llr_200 = slot_8_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_201;
    always @(*) begin
        next_llr_201 = llr_reg_201;
        case (layer_idx)
            2'd1: next_llr_201 = slot_9_out_llr_4;
            2'd2: next_llr_201 = slot_9_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_202;
    always @(*) begin
        next_llr_202 = llr_reg_202;
        case (layer_idx)
            2'd1: next_llr_202 = slot_10_out_llr_4;
            2'd2: next_llr_202 = slot_10_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_203;
    always @(*) begin
        next_llr_203 = llr_reg_203;
        case (layer_idx)
            2'd1: next_llr_203 = slot_11_out_llr_4;
            2'd2: next_llr_203 = slot_11_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_204;
    always @(*) begin
        next_llr_204 = llr_reg_204;
        case (layer_idx)
            2'd1: next_llr_204 = slot_12_out_llr_4;
            2'd2: next_llr_204 = slot_12_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_205;
    always @(*) begin
        next_llr_205 = llr_reg_205;
        case (layer_idx)
            2'd1: next_llr_205 = slot_13_out_llr_4;
            2'd2: next_llr_205 = slot_13_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_206;
    always @(*) begin
        next_llr_206 = llr_reg_206;
        case (layer_idx)
            2'd1: next_llr_206 = slot_14_out_llr_4;
            2'd2: next_llr_206 = slot_14_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_207;
    always @(*) begin
        next_llr_207 = llr_reg_207;
        case (layer_idx)
            2'd1: next_llr_207 = slot_15_out_llr_4;
            2'd2: next_llr_207 = slot_15_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_208;
    always @(*) begin
        next_llr_208 = llr_reg_208;
        case (layer_idx)
            2'd1: next_llr_208 = slot_16_out_llr_4;
            2'd2: next_llr_208 = slot_16_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_209;
    always @(*) begin
        next_llr_209 = llr_reg_209;
        case (layer_idx)
            2'd1: next_llr_209 = slot_17_out_llr_4;
            2'd2: next_llr_209 = slot_17_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_210;
    always @(*) begin
        next_llr_210 = llr_reg_210;
        case (layer_idx)
            2'd1: next_llr_210 = slot_18_out_llr_4;
            2'd2: next_llr_210 = slot_18_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_211;
    always @(*) begin
        next_llr_211 = llr_reg_211;
        case (layer_idx)
            2'd1: next_llr_211 = slot_19_out_llr_4;
            2'd2: next_llr_211 = slot_19_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_212;
    always @(*) begin
        next_llr_212 = llr_reg_212;
        case (layer_idx)
            2'd1: next_llr_212 = slot_20_out_llr_4;
            2'd2: next_llr_212 = slot_20_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_213;
    always @(*) begin
        next_llr_213 = llr_reg_213;
        case (layer_idx)
            2'd1: next_llr_213 = slot_21_out_llr_4;
            2'd2: next_llr_213 = slot_21_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_214;
    always @(*) begin
        next_llr_214 = llr_reg_214;
        case (layer_idx)
            2'd1: next_llr_214 = slot_22_out_llr_4;
            2'd2: next_llr_214 = slot_22_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_215;
    always @(*) begin
        next_llr_215 = llr_reg_215;
        case (layer_idx)
            2'd1: next_llr_215 = slot_23_out_llr_4;
            2'd2: next_llr_215 = slot_23_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_216;
    always @(*) begin
        next_llr_216 = llr_reg_216;
        case (layer_idx)
            2'd1: next_llr_216 = slot_24_out_llr_4;
            2'd2: next_llr_216 = slot_24_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_217;
    always @(*) begin
        next_llr_217 = llr_reg_217;
        case (layer_idx)
            2'd1: next_llr_217 = slot_25_out_llr_4;
            2'd2: next_llr_217 = slot_25_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_218;
    always @(*) begin
        next_llr_218 = llr_reg_218;
        case (layer_idx)
            2'd1: next_llr_218 = slot_26_out_llr_4;
            2'd2: next_llr_218 = slot_26_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_219;
    always @(*) begin
        next_llr_219 = llr_reg_219;
        case (layer_idx)
            2'd1: next_llr_219 = slot_27_out_llr_4;
            2'd2: next_llr_219 = slot_27_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_220;
    always @(*) begin
        next_llr_220 = llr_reg_220;
        case (layer_idx)
            2'd1: next_llr_220 = slot_28_out_llr_4;
            2'd2: next_llr_220 = slot_28_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_221;
    always @(*) begin
        next_llr_221 = llr_reg_221;
        case (layer_idx)
            2'd1: next_llr_221 = slot_29_out_llr_4;
            2'd2: next_llr_221 = slot_29_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_222;
    always @(*) begin
        next_llr_222 = llr_reg_222;
        case (layer_idx)
            2'd1: next_llr_222 = slot_30_out_llr_4;
            2'd2: next_llr_222 = slot_30_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_223;
    always @(*) begin
        next_llr_223 = llr_reg_223;
        case (layer_idx)
            2'd1: next_llr_223 = slot_31_out_llr_4;
            2'd2: next_llr_223 = slot_31_out_llr_3;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_224;
    always @(*) begin
        next_llr_224 = llr_reg_224;
        case (layer_idx)
            2'd2: next_llr_224 = slot_0_out_llr_4;
            2'd3: next_llr_224 = slot_0_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_225;
    always @(*) begin
        next_llr_225 = llr_reg_225;
        case (layer_idx)
            2'd2: next_llr_225 = slot_1_out_llr_4;
            2'd3: next_llr_225 = slot_1_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_226;
    always @(*) begin
        next_llr_226 = llr_reg_226;
        case (layer_idx)
            2'd2: next_llr_226 = slot_2_out_llr_4;
            2'd3: next_llr_226 = slot_2_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_227;
    always @(*) begin
        next_llr_227 = llr_reg_227;
        case (layer_idx)
            2'd2: next_llr_227 = slot_3_out_llr_4;
            2'd3: next_llr_227 = slot_3_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_228;
    always @(*) begin
        next_llr_228 = llr_reg_228;
        case (layer_idx)
            2'd2: next_llr_228 = slot_4_out_llr_4;
            2'd3: next_llr_228 = slot_4_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_229;
    always @(*) begin
        next_llr_229 = llr_reg_229;
        case (layer_idx)
            2'd2: next_llr_229 = slot_5_out_llr_4;
            2'd3: next_llr_229 = slot_5_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_230;
    always @(*) begin
        next_llr_230 = llr_reg_230;
        case (layer_idx)
            2'd2: next_llr_230 = slot_6_out_llr_4;
            2'd3: next_llr_230 = slot_6_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_231;
    always @(*) begin
        next_llr_231 = llr_reg_231;
        case (layer_idx)
            2'd2: next_llr_231 = slot_7_out_llr_4;
            2'd3: next_llr_231 = slot_7_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_232;
    always @(*) begin
        next_llr_232 = llr_reg_232;
        case (layer_idx)
            2'd2: next_llr_232 = slot_8_out_llr_4;
            2'd3: next_llr_232 = slot_8_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_233;
    always @(*) begin
        next_llr_233 = llr_reg_233;
        case (layer_idx)
            2'd2: next_llr_233 = slot_9_out_llr_4;
            2'd3: next_llr_233 = slot_9_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_234;
    always @(*) begin
        next_llr_234 = llr_reg_234;
        case (layer_idx)
            2'd2: next_llr_234 = slot_10_out_llr_4;
            2'd3: next_llr_234 = slot_10_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_235;
    always @(*) begin
        next_llr_235 = llr_reg_235;
        case (layer_idx)
            2'd2: next_llr_235 = slot_11_out_llr_4;
            2'd3: next_llr_235 = slot_11_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_236;
    always @(*) begin
        next_llr_236 = llr_reg_236;
        case (layer_idx)
            2'd2: next_llr_236 = slot_12_out_llr_4;
            2'd3: next_llr_236 = slot_12_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_237;
    always @(*) begin
        next_llr_237 = llr_reg_237;
        case (layer_idx)
            2'd2: next_llr_237 = slot_13_out_llr_4;
            2'd3: next_llr_237 = slot_13_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_238;
    always @(*) begin
        next_llr_238 = llr_reg_238;
        case (layer_idx)
            2'd2: next_llr_238 = slot_14_out_llr_4;
            2'd3: next_llr_238 = slot_14_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_239;
    always @(*) begin
        next_llr_239 = llr_reg_239;
        case (layer_idx)
            2'd2: next_llr_239 = slot_15_out_llr_4;
            2'd3: next_llr_239 = slot_15_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_240;
    always @(*) begin
        next_llr_240 = llr_reg_240;
        case (layer_idx)
            2'd2: next_llr_240 = slot_16_out_llr_4;
            2'd3: next_llr_240 = slot_16_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_241;
    always @(*) begin
        next_llr_241 = llr_reg_241;
        case (layer_idx)
            2'd2: next_llr_241 = slot_17_out_llr_4;
            2'd3: next_llr_241 = slot_17_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_242;
    always @(*) begin
        next_llr_242 = llr_reg_242;
        case (layer_idx)
            2'd2: next_llr_242 = slot_18_out_llr_4;
            2'd3: next_llr_242 = slot_18_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_243;
    always @(*) begin
        next_llr_243 = llr_reg_243;
        case (layer_idx)
            2'd2: next_llr_243 = slot_19_out_llr_4;
            2'd3: next_llr_243 = slot_19_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_244;
    always @(*) begin
        next_llr_244 = llr_reg_244;
        case (layer_idx)
            2'd2: next_llr_244 = slot_20_out_llr_4;
            2'd3: next_llr_244 = slot_20_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_245;
    always @(*) begin
        next_llr_245 = llr_reg_245;
        case (layer_idx)
            2'd2: next_llr_245 = slot_21_out_llr_4;
            2'd3: next_llr_245 = slot_21_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_246;
    always @(*) begin
        next_llr_246 = llr_reg_246;
        case (layer_idx)
            2'd2: next_llr_246 = slot_22_out_llr_4;
            2'd3: next_llr_246 = slot_22_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_247;
    always @(*) begin
        next_llr_247 = llr_reg_247;
        case (layer_idx)
            2'd2: next_llr_247 = slot_23_out_llr_4;
            2'd3: next_llr_247 = slot_23_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_248;
    always @(*) begin
        next_llr_248 = llr_reg_248;
        case (layer_idx)
            2'd2: next_llr_248 = slot_24_out_llr_4;
            2'd3: next_llr_248 = slot_24_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_249;
    always @(*) begin
        next_llr_249 = llr_reg_249;
        case (layer_idx)
            2'd2: next_llr_249 = slot_25_out_llr_4;
            2'd3: next_llr_249 = slot_25_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_250;
    always @(*) begin
        next_llr_250 = llr_reg_250;
        case (layer_idx)
            2'd2: next_llr_250 = slot_26_out_llr_4;
            2'd3: next_llr_250 = slot_26_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_251;
    always @(*) begin
        next_llr_251 = llr_reg_251;
        case (layer_idx)
            2'd2: next_llr_251 = slot_27_out_llr_4;
            2'd3: next_llr_251 = slot_27_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_252;
    always @(*) begin
        next_llr_252 = llr_reg_252;
        case (layer_idx)
            2'd2: next_llr_252 = slot_28_out_llr_4;
            2'd3: next_llr_252 = slot_28_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_253;
    always @(*) begin
        next_llr_253 = llr_reg_253;
        case (layer_idx)
            2'd2: next_llr_253 = slot_29_out_llr_4;
            2'd3: next_llr_253 = slot_29_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_254;
    always @(*) begin
        next_llr_254 = llr_reg_254;
        case (layer_idx)
            2'd2: next_llr_254 = slot_30_out_llr_4;
            2'd3: next_llr_254 = slot_30_out_llr_5;
            default: begin end
        endcase
    end
    reg signed [6:0] next_llr_255;
    always @(*) begin
        next_llr_255 = llr_reg_255;
        case (layer_idx)
            2'd2: next_llr_255 = slot_31_out_llr_4;
            2'd3: next_llr_255 = slot_31_out_llr_5;
            default: begin end
        endcase
    end
    wire [255:0] next_hard;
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
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_128 = next_llr_128;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[128] = next_llr_s_128[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_129 = next_llr_129;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[129] = next_llr_s_129[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_130 = next_llr_130;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[130] = next_llr_s_130[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_131 = next_llr_131;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[131] = next_llr_s_131[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_132 = next_llr_132;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[132] = next_llr_s_132[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_133 = next_llr_133;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[133] = next_llr_s_133[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_134 = next_llr_134;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[134] = next_llr_s_134[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_135 = next_llr_135;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[135] = next_llr_s_135[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_136 = next_llr_136;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[136] = next_llr_s_136[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_137 = next_llr_137;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[137] = next_llr_s_137[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_138 = next_llr_138;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[138] = next_llr_s_138[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_139 = next_llr_139;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[139] = next_llr_s_139[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_140 = next_llr_140;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[140] = next_llr_s_140[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_141 = next_llr_141;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[141] = next_llr_s_141[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_142 = next_llr_142;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[142] = next_llr_s_142[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_143 = next_llr_143;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[143] = next_llr_s_143[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_144 = next_llr_144;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[144] = next_llr_s_144[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_145 = next_llr_145;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[145] = next_llr_s_145[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_146 = next_llr_146;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[146] = next_llr_s_146[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_147 = next_llr_147;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[147] = next_llr_s_147[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_148 = next_llr_148;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[148] = next_llr_s_148[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_149 = next_llr_149;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[149] = next_llr_s_149[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_150 = next_llr_150;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[150] = next_llr_s_150[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_151 = next_llr_151;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[151] = next_llr_s_151[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_152 = next_llr_152;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[152] = next_llr_s_152[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_153 = next_llr_153;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[153] = next_llr_s_153[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_154 = next_llr_154;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[154] = next_llr_s_154[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_155 = next_llr_155;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[155] = next_llr_s_155[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_156 = next_llr_156;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[156] = next_llr_s_156[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_157 = next_llr_157;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[157] = next_llr_s_157[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_158 = next_llr_158;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[158] = next_llr_s_158[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_159 = next_llr_159;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[159] = next_llr_s_159[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_160 = next_llr_160;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[160] = next_llr_s_160[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_161 = next_llr_161;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[161] = next_llr_s_161[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_162 = next_llr_162;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[162] = next_llr_s_162[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_163 = next_llr_163;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[163] = next_llr_s_163[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_164 = next_llr_164;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[164] = next_llr_s_164[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_165 = next_llr_165;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[165] = next_llr_s_165[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_166 = next_llr_166;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[166] = next_llr_s_166[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_167 = next_llr_167;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[167] = next_llr_s_167[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_168 = next_llr_168;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[168] = next_llr_s_168[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_169 = next_llr_169;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[169] = next_llr_s_169[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_170 = next_llr_170;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[170] = next_llr_s_170[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_171 = next_llr_171;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[171] = next_llr_s_171[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_172 = next_llr_172;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[172] = next_llr_s_172[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_173 = next_llr_173;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[173] = next_llr_s_173[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_174 = next_llr_174;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[174] = next_llr_s_174[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_175 = next_llr_175;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[175] = next_llr_s_175[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_176 = next_llr_176;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[176] = next_llr_s_176[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_177 = next_llr_177;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[177] = next_llr_s_177[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_178 = next_llr_178;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[178] = next_llr_s_178[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_179 = next_llr_179;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[179] = next_llr_s_179[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_180 = next_llr_180;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[180] = next_llr_s_180[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_181 = next_llr_181;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[181] = next_llr_s_181[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_182 = next_llr_182;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[182] = next_llr_s_182[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_183 = next_llr_183;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[183] = next_llr_s_183[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_184 = next_llr_184;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[184] = next_llr_s_184[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_185 = next_llr_185;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[185] = next_llr_s_185[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_186 = next_llr_186;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[186] = next_llr_s_186[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_187 = next_llr_187;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[187] = next_llr_s_187[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_188 = next_llr_188;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[188] = next_llr_s_188[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_189 = next_llr_189;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[189] = next_llr_s_189[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_190 = next_llr_190;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[190] = next_llr_s_190[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_191 = next_llr_191;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[191] = next_llr_s_191[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_192 = next_llr_192;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[192] = next_llr_s_192[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_193 = next_llr_193;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[193] = next_llr_s_193[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_194 = next_llr_194;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[194] = next_llr_s_194[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_195 = next_llr_195;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[195] = next_llr_s_195[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_196 = next_llr_196;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[196] = next_llr_s_196[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_197 = next_llr_197;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[197] = next_llr_s_197[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_198 = next_llr_198;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[198] = next_llr_s_198[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_199 = next_llr_199;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[199] = next_llr_s_199[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_200 = next_llr_200;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[200] = next_llr_s_200[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_201 = next_llr_201;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[201] = next_llr_s_201[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_202 = next_llr_202;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[202] = next_llr_s_202[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_203 = next_llr_203;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[203] = next_llr_s_203[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_204 = next_llr_204;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[204] = next_llr_s_204[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_205 = next_llr_205;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[205] = next_llr_s_205[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_206 = next_llr_206;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[206] = next_llr_s_206[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_207 = next_llr_207;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[207] = next_llr_s_207[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_208 = next_llr_208;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[208] = next_llr_s_208[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_209 = next_llr_209;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[209] = next_llr_s_209[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_210 = next_llr_210;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[210] = next_llr_s_210[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_211 = next_llr_211;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[211] = next_llr_s_211[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_212 = next_llr_212;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[212] = next_llr_s_212[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_213 = next_llr_213;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[213] = next_llr_s_213[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_214 = next_llr_214;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[214] = next_llr_s_214[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_215 = next_llr_215;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[215] = next_llr_s_215[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_216 = next_llr_216;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[216] = next_llr_s_216[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_217 = next_llr_217;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[217] = next_llr_s_217[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_218 = next_llr_218;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[218] = next_llr_s_218[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_219 = next_llr_219;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[219] = next_llr_s_219[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_220 = next_llr_220;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[220] = next_llr_s_220[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_221 = next_llr_221;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[221] = next_llr_s_221[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_222 = next_llr_222;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[222] = next_llr_s_222[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_223 = next_llr_223;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[223] = next_llr_s_223[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_224 = next_llr_224;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[224] = next_llr_s_224[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_225 = next_llr_225;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[225] = next_llr_s_225[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_226 = next_llr_226;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[226] = next_llr_s_226[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_227 = next_llr_227;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[227] = next_llr_s_227[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_228 = next_llr_228;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[228] = next_llr_s_228[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_229 = next_llr_229;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[229] = next_llr_s_229[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_230 = next_llr_230;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[230] = next_llr_s_230[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_231 = next_llr_231;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[231] = next_llr_s_231[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_232 = next_llr_232;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[232] = next_llr_s_232[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_233 = next_llr_233;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[233] = next_llr_s_233[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_234 = next_llr_234;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[234] = next_llr_s_234[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_235 = next_llr_235;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[235] = next_llr_s_235[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_236 = next_llr_236;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[236] = next_llr_s_236[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_237 = next_llr_237;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[237] = next_llr_s_237[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_238 = next_llr_238;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[238] = next_llr_s_238[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_239 = next_llr_239;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[239] = next_llr_s_239[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_240 = next_llr_240;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[240] = next_llr_s_240[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_241 = next_llr_241;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[241] = next_llr_s_241[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_242 = next_llr_242;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[242] = next_llr_s_242[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_243 = next_llr_243;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[243] = next_llr_s_243[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_244 = next_llr_244;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[244] = next_llr_s_244[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_245 = next_llr_245;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[245] = next_llr_s_245[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_246 = next_llr_246;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[246] = next_llr_s_246[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_247 = next_llr_247;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[247] = next_llr_s_247[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_248 = next_llr_248;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[248] = next_llr_s_248[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_249 = next_llr_249;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[249] = next_llr_s_249[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_250 = next_llr_250;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[250] = next_llr_s_250[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_251 = next_llr_251;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[251] = next_llr_s_251[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_252 = next_llr_252;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[252] = next_llr_s_252[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_253 = next_llr_253;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[253] = next_llr_s_253[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_254 = next_llr_254;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[254] = next_llr_s_254[6];
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [6:0] next_llr_s_255 = next_llr_255;
    /* verilator lint_on UNUSEDSIGNAL */
    assign next_hard[255] = next_llr_s_255[6];
    wire [127:0] next_syn;
    assign next_syn[0] = next_hard[9] ^ next_hard[38] ^ next_hard[90] ^ next_hard[96] ^ next_hard[128] ^ next_hard[160];
    assign next_syn[1] = next_hard[10] ^ next_hard[39] ^ next_hard[91] ^ next_hard[97] ^ next_hard[129] ^ next_hard[161];
    assign next_syn[2] = next_hard[11] ^ next_hard[40] ^ next_hard[92] ^ next_hard[98] ^ next_hard[130] ^ next_hard[162];
    assign next_syn[3] = next_hard[12] ^ next_hard[41] ^ next_hard[93] ^ next_hard[99] ^ next_hard[131] ^ next_hard[163];
    assign next_syn[4] = next_hard[13] ^ next_hard[42] ^ next_hard[94] ^ next_hard[100] ^ next_hard[132] ^ next_hard[164];
    assign next_syn[5] = next_hard[14] ^ next_hard[43] ^ next_hard[95] ^ next_hard[101] ^ next_hard[133] ^ next_hard[165];
    assign next_syn[6] = next_hard[15] ^ next_hard[44] ^ next_hard[64] ^ next_hard[102] ^ next_hard[134] ^ next_hard[166];
    assign next_syn[7] = next_hard[16] ^ next_hard[45] ^ next_hard[65] ^ next_hard[103] ^ next_hard[135] ^ next_hard[167];
    assign next_syn[8] = next_hard[17] ^ next_hard[46] ^ next_hard[66] ^ next_hard[104] ^ next_hard[136] ^ next_hard[168];
    assign next_syn[9] = next_hard[18] ^ next_hard[47] ^ next_hard[67] ^ next_hard[105] ^ next_hard[137] ^ next_hard[169];
    assign next_syn[10] = next_hard[19] ^ next_hard[48] ^ next_hard[68] ^ next_hard[106] ^ next_hard[138] ^ next_hard[170];
    assign next_syn[11] = next_hard[20] ^ next_hard[49] ^ next_hard[69] ^ next_hard[107] ^ next_hard[139] ^ next_hard[171];
    assign next_syn[12] = next_hard[21] ^ next_hard[50] ^ next_hard[70] ^ next_hard[108] ^ next_hard[140] ^ next_hard[172];
    assign next_syn[13] = next_hard[22] ^ next_hard[51] ^ next_hard[71] ^ next_hard[109] ^ next_hard[141] ^ next_hard[173];
    assign next_syn[14] = next_hard[23] ^ next_hard[52] ^ next_hard[72] ^ next_hard[110] ^ next_hard[142] ^ next_hard[174];
    assign next_syn[15] = next_hard[24] ^ next_hard[53] ^ next_hard[73] ^ next_hard[111] ^ next_hard[143] ^ next_hard[175];
    assign next_syn[16] = next_hard[25] ^ next_hard[54] ^ next_hard[74] ^ next_hard[112] ^ next_hard[144] ^ next_hard[176];
    assign next_syn[17] = next_hard[26] ^ next_hard[55] ^ next_hard[75] ^ next_hard[113] ^ next_hard[145] ^ next_hard[177];
    assign next_syn[18] = next_hard[27] ^ next_hard[56] ^ next_hard[76] ^ next_hard[114] ^ next_hard[146] ^ next_hard[178];
    assign next_syn[19] = next_hard[28] ^ next_hard[57] ^ next_hard[77] ^ next_hard[115] ^ next_hard[147] ^ next_hard[179];
    assign next_syn[20] = next_hard[29] ^ next_hard[58] ^ next_hard[78] ^ next_hard[116] ^ next_hard[148] ^ next_hard[180];
    assign next_syn[21] = next_hard[30] ^ next_hard[59] ^ next_hard[79] ^ next_hard[117] ^ next_hard[149] ^ next_hard[181];
    assign next_syn[22] = next_hard[31] ^ next_hard[60] ^ next_hard[80] ^ next_hard[118] ^ next_hard[150] ^ next_hard[182];
    assign next_syn[23] = next_hard[0] ^ next_hard[61] ^ next_hard[81] ^ next_hard[119] ^ next_hard[151] ^ next_hard[183];
    assign next_syn[24] = next_hard[1] ^ next_hard[62] ^ next_hard[82] ^ next_hard[120] ^ next_hard[152] ^ next_hard[184];
    assign next_syn[25] = next_hard[2] ^ next_hard[63] ^ next_hard[83] ^ next_hard[121] ^ next_hard[153] ^ next_hard[185];
    assign next_syn[26] = next_hard[3] ^ next_hard[32] ^ next_hard[84] ^ next_hard[122] ^ next_hard[154] ^ next_hard[186];
    assign next_syn[27] = next_hard[4] ^ next_hard[33] ^ next_hard[85] ^ next_hard[123] ^ next_hard[155] ^ next_hard[187];
    assign next_syn[28] = next_hard[5] ^ next_hard[34] ^ next_hard[86] ^ next_hard[124] ^ next_hard[156] ^ next_hard[188];
    assign next_syn[29] = next_hard[6] ^ next_hard[35] ^ next_hard[87] ^ next_hard[125] ^ next_hard[157] ^ next_hard[189];
    assign next_syn[30] = next_hard[7] ^ next_hard[36] ^ next_hard[88] ^ next_hard[126] ^ next_hard[158] ^ next_hard[190];
    assign next_syn[31] = next_hard[8] ^ next_hard[37] ^ next_hard[89] ^ next_hard[127] ^ next_hard[159] ^ next_hard[191];
    assign next_syn[32] = next_hard[12] ^ next_hard[40] ^ next_hard[101] ^ next_hard[160] ^ next_hard[192];
    assign next_syn[33] = next_hard[13] ^ next_hard[41] ^ next_hard[102] ^ next_hard[161] ^ next_hard[193];
    assign next_syn[34] = next_hard[14] ^ next_hard[42] ^ next_hard[103] ^ next_hard[162] ^ next_hard[194];
    assign next_syn[35] = next_hard[15] ^ next_hard[43] ^ next_hard[104] ^ next_hard[163] ^ next_hard[195];
    assign next_syn[36] = next_hard[16] ^ next_hard[44] ^ next_hard[105] ^ next_hard[164] ^ next_hard[196];
    assign next_syn[37] = next_hard[17] ^ next_hard[45] ^ next_hard[106] ^ next_hard[165] ^ next_hard[197];
    assign next_syn[38] = next_hard[18] ^ next_hard[46] ^ next_hard[107] ^ next_hard[166] ^ next_hard[198];
    assign next_syn[39] = next_hard[19] ^ next_hard[47] ^ next_hard[108] ^ next_hard[167] ^ next_hard[199];
    assign next_syn[40] = next_hard[20] ^ next_hard[48] ^ next_hard[109] ^ next_hard[168] ^ next_hard[200];
    assign next_syn[41] = next_hard[21] ^ next_hard[49] ^ next_hard[110] ^ next_hard[169] ^ next_hard[201];
    assign next_syn[42] = next_hard[22] ^ next_hard[50] ^ next_hard[111] ^ next_hard[170] ^ next_hard[202];
    assign next_syn[43] = next_hard[23] ^ next_hard[51] ^ next_hard[112] ^ next_hard[171] ^ next_hard[203];
    assign next_syn[44] = next_hard[24] ^ next_hard[52] ^ next_hard[113] ^ next_hard[172] ^ next_hard[204];
    assign next_syn[45] = next_hard[25] ^ next_hard[53] ^ next_hard[114] ^ next_hard[173] ^ next_hard[205];
    assign next_syn[46] = next_hard[26] ^ next_hard[54] ^ next_hard[115] ^ next_hard[174] ^ next_hard[206];
    assign next_syn[47] = next_hard[27] ^ next_hard[55] ^ next_hard[116] ^ next_hard[175] ^ next_hard[207];
    assign next_syn[48] = next_hard[28] ^ next_hard[56] ^ next_hard[117] ^ next_hard[176] ^ next_hard[208];
    assign next_syn[49] = next_hard[29] ^ next_hard[57] ^ next_hard[118] ^ next_hard[177] ^ next_hard[209];
    assign next_syn[50] = next_hard[30] ^ next_hard[58] ^ next_hard[119] ^ next_hard[178] ^ next_hard[210];
    assign next_syn[51] = next_hard[31] ^ next_hard[59] ^ next_hard[120] ^ next_hard[179] ^ next_hard[211];
    assign next_syn[52] = next_hard[0] ^ next_hard[60] ^ next_hard[121] ^ next_hard[180] ^ next_hard[212];
    assign next_syn[53] = next_hard[1] ^ next_hard[61] ^ next_hard[122] ^ next_hard[181] ^ next_hard[213];
    assign next_syn[54] = next_hard[2] ^ next_hard[62] ^ next_hard[123] ^ next_hard[182] ^ next_hard[214];
    assign next_syn[55] = next_hard[3] ^ next_hard[63] ^ next_hard[124] ^ next_hard[183] ^ next_hard[215];
    assign next_syn[56] = next_hard[4] ^ next_hard[32] ^ next_hard[125] ^ next_hard[184] ^ next_hard[216];
    assign next_syn[57] = next_hard[5] ^ next_hard[33] ^ next_hard[126] ^ next_hard[185] ^ next_hard[217];
    assign next_syn[58] = next_hard[6] ^ next_hard[34] ^ next_hard[127] ^ next_hard[186] ^ next_hard[218];
    assign next_syn[59] = next_hard[7] ^ next_hard[35] ^ next_hard[96] ^ next_hard[187] ^ next_hard[219];
    assign next_syn[60] = next_hard[8] ^ next_hard[36] ^ next_hard[97] ^ next_hard[188] ^ next_hard[220];
    assign next_syn[61] = next_hard[9] ^ next_hard[37] ^ next_hard[98] ^ next_hard[189] ^ next_hard[221];
    assign next_syn[62] = next_hard[10] ^ next_hard[38] ^ next_hard[99] ^ next_hard[190] ^ next_hard[222];
    assign next_syn[63] = next_hard[11] ^ next_hard[39] ^ next_hard[100] ^ next_hard[191] ^ next_hard[223];
    assign next_syn[64] = next_hard[73] ^ next_hard[124] ^ next_hard[135] ^ next_hard[192] ^ next_hard[224];
    assign next_syn[65] = next_hard[74] ^ next_hard[125] ^ next_hard[136] ^ next_hard[193] ^ next_hard[225];
    assign next_syn[66] = next_hard[75] ^ next_hard[126] ^ next_hard[137] ^ next_hard[194] ^ next_hard[226];
    assign next_syn[67] = next_hard[76] ^ next_hard[127] ^ next_hard[138] ^ next_hard[195] ^ next_hard[227];
    assign next_syn[68] = next_hard[77] ^ next_hard[96] ^ next_hard[139] ^ next_hard[196] ^ next_hard[228];
    assign next_syn[69] = next_hard[78] ^ next_hard[97] ^ next_hard[140] ^ next_hard[197] ^ next_hard[229];
    assign next_syn[70] = next_hard[79] ^ next_hard[98] ^ next_hard[141] ^ next_hard[198] ^ next_hard[230];
    assign next_syn[71] = next_hard[80] ^ next_hard[99] ^ next_hard[142] ^ next_hard[199] ^ next_hard[231];
    assign next_syn[72] = next_hard[81] ^ next_hard[100] ^ next_hard[143] ^ next_hard[200] ^ next_hard[232];
    assign next_syn[73] = next_hard[82] ^ next_hard[101] ^ next_hard[144] ^ next_hard[201] ^ next_hard[233];
    assign next_syn[74] = next_hard[83] ^ next_hard[102] ^ next_hard[145] ^ next_hard[202] ^ next_hard[234];
    assign next_syn[75] = next_hard[84] ^ next_hard[103] ^ next_hard[146] ^ next_hard[203] ^ next_hard[235];
    assign next_syn[76] = next_hard[85] ^ next_hard[104] ^ next_hard[147] ^ next_hard[204] ^ next_hard[236];
    assign next_syn[77] = next_hard[86] ^ next_hard[105] ^ next_hard[148] ^ next_hard[205] ^ next_hard[237];
    assign next_syn[78] = next_hard[87] ^ next_hard[106] ^ next_hard[149] ^ next_hard[206] ^ next_hard[238];
    assign next_syn[79] = next_hard[88] ^ next_hard[107] ^ next_hard[150] ^ next_hard[207] ^ next_hard[239];
    assign next_syn[80] = next_hard[89] ^ next_hard[108] ^ next_hard[151] ^ next_hard[208] ^ next_hard[240];
    assign next_syn[81] = next_hard[90] ^ next_hard[109] ^ next_hard[152] ^ next_hard[209] ^ next_hard[241];
    assign next_syn[82] = next_hard[91] ^ next_hard[110] ^ next_hard[153] ^ next_hard[210] ^ next_hard[242];
    assign next_syn[83] = next_hard[92] ^ next_hard[111] ^ next_hard[154] ^ next_hard[211] ^ next_hard[243];
    assign next_syn[84] = next_hard[93] ^ next_hard[112] ^ next_hard[155] ^ next_hard[212] ^ next_hard[244];
    assign next_syn[85] = next_hard[94] ^ next_hard[113] ^ next_hard[156] ^ next_hard[213] ^ next_hard[245];
    assign next_syn[86] = next_hard[95] ^ next_hard[114] ^ next_hard[157] ^ next_hard[214] ^ next_hard[246];
    assign next_syn[87] = next_hard[64] ^ next_hard[115] ^ next_hard[158] ^ next_hard[215] ^ next_hard[247];
    assign next_syn[88] = next_hard[65] ^ next_hard[116] ^ next_hard[159] ^ next_hard[216] ^ next_hard[248];
    assign next_syn[89] = next_hard[66] ^ next_hard[117] ^ next_hard[128] ^ next_hard[217] ^ next_hard[249];
    assign next_syn[90] = next_hard[67] ^ next_hard[118] ^ next_hard[129] ^ next_hard[218] ^ next_hard[250];
    assign next_syn[91] = next_hard[68] ^ next_hard[119] ^ next_hard[130] ^ next_hard[219] ^ next_hard[251];
    assign next_syn[92] = next_hard[69] ^ next_hard[120] ^ next_hard[131] ^ next_hard[220] ^ next_hard[252];
    assign next_syn[93] = next_hard[70] ^ next_hard[121] ^ next_hard[132] ^ next_hard[221] ^ next_hard[253];
    assign next_syn[94] = next_hard[71] ^ next_hard[122] ^ next_hard[133] ^ next_hard[222] ^ next_hard[254];
    assign next_syn[95] = next_hard[72] ^ next_hard[123] ^ next_hard[134] ^ next_hard[223] ^ next_hard[255];
    assign next_syn[96] = next_hard[1] ^ next_hard[56] ^ next_hard[95] ^ next_hard[97] ^ next_hard[128] ^ next_hard[224];
    assign next_syn[97] = next_hard[2] ^ next_hard[57] ^ next_hard[64] ^ next_hard[98] ^ next_hard[129] ^ next_hard[225];
    assign next_syn[98] = next_hard[3] ^ next_hard[58] ^ next_hard[65] ^ next_hard[99] ^ next_hard[130] ^ next_hard[226];
    assign next_syn[99] = next_hard[4] ^ next_hard[59] ^ next_hard[66] ^ next_hard[100] ^ next_hard[131] ^ next_hard[227];
    assign next_syn[100] = next_hard[5] ^ next_hard[60] ^ next_hard[67] ^ next_hard[101] ^ next_hard[132] ^ next_hard[228];
    assign next_syn[101] = next_hard[6] ^ next_hard[61] ^ next_hard[68] ^ next_hard[102] ^ next_hard[133] ^ next_hard[229];
    assign next_syn[102] = next_hard[7] ^ next_hard[62] ^ next_hard[69] ^ next_hard[103] ^ next_hard[134] ^ next_hard[230];
    assign next_syn[103] = next_hard[8] ^ next_hard[63] ^ next_hard[70] ^ next_hard[104] ^ next_hard[135] ^ next_hard[231];
    assign next_syn[104] = next_hard[9] ^ next_hard[32] ^ next_hard[71] ^ next_hard[105] ^ next_hard[136] ^ next_hard[232];
    assign next_syn[105] = next_hard[10] ^ next_hard[33] ^ next_hard[72] ^ next_hard[106] ^ next_hard[137] ^ next_hard[233];
    assign next_syn[106] = next_hard[11] ^ next_hard[34] ^ next_hard[73] ^ next_hard[107] ^ next_hard[138] ^ next_hard[234];
    assign next_syn[107] = next_hard[12] ^ next_hard[35] ^ next_hard[74] ^ next_hard[108] ^ next_hard[139] ^ next_hard[235];
    assign next_syn[108] = next_hard[13] ^ next_hard[36] ^ next_hard[75] ^ next_hard[109] ^ next_hard[140] ^ next_hard[236];
    assign next_syn[109] = next_hard[14] ^ next_hard[37] ^ next_hard[76] ^ next_hard[110] ^ next_hard[141] ^ next_hard[237];
    assign next_syn[110] = next_hard[15] ^ next_hard[38] ^ next_hard[77] ^ next_hard[111] ^ next_hard[142] ^ next_hard[238];
    assign next_syn[111] = next_hard[16] ^ next_hard[39] ^ next_hard[78] ^ next_hard[112] ^ next_hard[143] ^ next_hard[239];
    assign next_syn[112] = next_hard[17] ^ next_hard[40] ^ next_hard[79] ^ next_hard[113] ^ next_hard[144] ^ next_hard[240];
    assign next_syn[113] = next_hard[18] ^ next_hard[41] ^ next_hard[80] ^ next_hard[114] ^ next_hard[145] ^ next_hard[241];
    assign next_syn[114] = next_hard[19] ^ next_hard[42] ^ next_hard[81] ^ next_hard[115] ^ next_hard[146] ^ next_hard[242];
    assign next_syn[115] = next_hard[20] ^ next_hard[43] ^ next_hard[82] ^ next_hard[116] ^ next_hard[147] ^ next_hard[243];
    assign next_syn[116] = next_hard[21] ^ next_hard[44] ^ next_hard[83] ^ next_hard[117] ^ next_hard[148] ^ next_hard[244];
    assign next_syn[117] = next_hard[22] ^ next_hard[45] ^ next_hard[84] ^ next_hard[118] ^ next_hard[149] ^ next_hard[245];
    assign next_syn[118] = next_hard[23] ^ next_hard[46] ^ next_hard[85] ^ next_hard[119] ^ next_hard[150] ^ next_hard[246];
    assign next_syn[119] = next_hard[24] ^ next_hard[47] ^ next_hard[86] ^ next_hard[120] ^ next_hard[151] ^ next_hard[247];
    assign next_syn[120] = next_hard[25] ^ next_hard[48] ^ next_hard[87] ^ next_hard[121] ^ next_hard[152] ^ next_hard[248];
    assign next_syn[121] = next_hard[26] ^ next_hard[49] ^ next_hard[88] ^ next_hard[122] ^ next_hard[153] ^ next_hard[249];
    assign next_syn[122] = next_hard[27] ^ next_hard[50] ^ next_hard[89] ^ next_hard[123] ^ next_hard[154] ^ next_hard[250];
    assign next_syn[123] = next_hard[28] ^ next_hard[51] ^ next_hard[90] ^ next_hard[124] ^ next_hard[155] ^ next_hard[251];
    assign next_syn[124] = next_hard[29] ^ next_hard[52] ^ next_hard[91] ^ next_hard[125] ^ next_hard[156] ^ next_hard[252];
    assign next_syn[125] = next_hard[30] ^ next_hard[53] ^ next_hard[92] ^ next_hard[126] ^ next_hard[157] ^ next_hard[253];
    assign next_syn[126] = next_hard[31] ^ next_hard[54] ^ next_hard[93] ^ next_hard[127] ^ next_hard[158] ^ next_hard[254];
    assign next_syn[127] = next_hard[0] ^ next_hard[55] ^ next_hard[94] ^ next_hard[96] ^ next_hard[159] ^ next_hard[255];
    wire next_has_error = |next_syn;
    wire [255:0] next_diff = next_hard ^ rx_reg;
    wire [8:0] diff_weight = calc_popcount(next_diff);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            layer_idx       <= 2'd0;
            sweep_idx       <= 4'd0;
            rx_reg          <= 256'b0;
            codeword_out    <= 256'b0;
            data_out        <= 128'b0;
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
            llr_reg_128 <= 7'sd0;
            llr_reg_129 <= 7'sd0;
            llr_reg_130 <= 7'sd0;
            llr_reg_131 <= 7'sd0;
            llr_reg_132 <= 7'sd0;
            llr_reg_133 <= 7'sd0;
            llr_reg_134 <= 7'sd0;
            llr_reg_135 <= 7'sd0;
            llr_reg_136 <= 7'sd0;
            llr_reg_137 <= 7'sd0;
            llr_reg_138 <= 7'sd0;
            llr_reg_139 <= 7'sd0;
            llr_reg_140 <= 7'sd0;
            llr_reg_141 <= 7'sd0;
            llr_reg_142 <= 7'sd0;
            llr_reg_143 <= 7'sd0;
            llr_reg_144 <= 7'sd0;
            llr_reg_145 <= 7'sd0;
            llr_reg_146 <= 7'sd0;
            llr_reg_147 <= 7'sd0;
            llr_reg_148 <= 7'sd0;
            llr_reg_149 <= 7'sd0;
            llr_reg_150 <= 7'sd0;
            llr_reg_151 <= 7'sd0;
            llr_reg_152 <= 7'sd0;
            llr_reg_153 <= 7'sd0;
            llr_reg_154 <= 7'sd0;
            llr_reg_155 <= 7'sd0;
            llr_reg_156 <= 7'sd0;
            llr_reg_157 <= 7'sd0;
            llr_reg_158 <= 7'sd0;
            llr_reg_159 <= 7'sd0;
            llr_reg_160 <= 7'sd0;
            llr_reg_161 <= 7'sd0;
            llr_reg_162 <= 7'sd0;
            llr_reg_163 <= 7'sd0;
            llr_reg_164 <= 7'sd0;
            llr_reg_165 <= 7'sd0;
            llr_reg_166 <= 7'sd0;
            llr_reg_167 <= 7'sd0;
            llr_reg_168 <= 7'sd0;
            llr_reg_169 <= 7'sd0;
            llr_reg_170 <= 7'sd0;
            llr_reg_171 <= 7'sd0;
            llr_reg_172 <= 7'sd0;
            llr_reg_173 <= 7'sd0;
            llr_reg_174 <= 7'sd0;
            llr_reg_175 <= 7'sd0;
            llr_reg_176 <= 7'sd0;
            llr_reg_177 <= 7'sd0;
            llr_reg_178 <= 7'sd0;
            llr_reg_179 <= 7'sd0;
            llr_reg_180 <= 7'sd0;
            llr_reg_181 <= 7'sd0;
            llr_reg_182 <= 7'sd0;
            llr_reg_183 <= 7'sd0;
            llr_reg_184 <= 7'sd0;
            llr_reg_185 <= 7'sd0;
            llr_reg_186 <= 7'sd0;
            llr_reg_187 <= 7'sd0;
            llr_reg_188 <= 7'sd0;
            llr_reg_189 <= 7'sd0;
            llr_reg_190 <= 7'sd0;
            llr_reg_191 <= 7'sd0;
            llr_reg_192 <= 7'sd0;
            llr_reg_193 <= 7'sd0;
            llr_reg_194 <= 7'sd0;
            llr_reg_195 <= 7'sd0;
            llr_reg_196 <= 7'sd0;
            llr_reg_197 <= 7'sd0;
            llr_reg_198 <= 7'sd0;
            llr_reg_199 <= 7'sd0;
            llr_reg_200 <= 7'sd0;
            llr_reg_201 <= 7'sd0;
            llr_reg_202 <= 7'sd0;
            llr_reg_203 <= 7'sd0;
            llr_reg_204 <= 7'sd0;
            llr_reg_205 <= 7'sd0;
            llr_reg_206 <= 7'sd0;
            llr_reg_207 <= 7'sd0;
            llr_reg_208 <= 7'sd0;
            llr_reg_209 <= 7'sd0;
            llr_reg_210 <= 7'sd0;
            llr_reg_211 <= 7'sd0;
            llr_reg_212 <= 7'sd0;
            llr_reg_213 <= 7'sd0;
            llr_reg_214 <= 7'sd0;
            llr_reg_215 <= 7'sd0;
            llr_reg_216 <= 7'sd0;
            llr_reg_217 <= 7'sd0;
            llr_reg_218 <= 7'sd0;
            llr_reg_219 <= 7'sd0;
            llr_reg_220 <= 7'sd0;
            llr_reg_221 <= 7'sd0;
            llr_reg_222 <= 7'sd0;
            llr_reg_223 <= 7'sd0;
            llr_reg_224 <= 7'sd0;
            llr_reg_225 <= 7'sd0;
            llr_reg_226 <= 7'sd0;
            llr_reg_227 <= 7'sd0;
            llr_reg_228 <= 7'sd0;
            llr_reg_229 <= 7'sd0;
            llr_reg_230 <= 7'sd0;
            llr_reg_231 <= 7'sd0;
            llr_reg_232 <= 7'sd0;
            llr_reg_233 <= 7'sd0;
            llr_reg_234 <= 7'sd0;
            llr_reg_235 <= 7'sd0;
            llr_reg_236 <= 7'sd0;
            llr_reg_237 <= 7'sd0;
            llr_reg_238 <= 7'sd0;
            llr_reg_239 <= 7'sd0;
            llr_reg_240 <= 7'sd0;
            llr_reg_241 <= 7'sd0;
            llr_reg_242 <= 7'sd0;
            llr_reg_243 <= 7'sd0;
            llr_reg_244 <= 7'sd0;
            llr_reg_245 <= 7'sd0;
            llr_reg_246 <= 7'sd0;
            llr_reg_247 <= 7'sd0;
            llr_reg_248 <= 7'sd0;
            llr_reg_249 <= 7'sd0;
            llr_reg_250 <= 7'sd0;
            llr_reg_251 <= 7'sd0;
            llr_reg_252 <= 7'sd0;
            llr_reg_253 <= 7'sd0;
            llr_reg_254 <= 7'sd0;
            llr_reg_255 <= 7'sd0;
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
            c2v_reg_352 <= 6'sd0;
            c2v_reg_353 <= 6'sd0;
            c2v_reg_354 <= 6'sd0;
            c2v_reg_355 <= 6'sd0;
            c2v_reg_356 <= 6'sd0;
            c2v_reg_357 <= 6'sd0;
            c2v_reg_358 <= 6'sd0;
            c2v_reg_359 <= 6'sd0;
            c2v_reg_360 <= 6'sd0;
            c2v_reg_361 <= 6'sd0;
            c2v_reg_362 <= 6'sd0;
            c2v_reg_363 <= 6'sd0;
            c2v_reg_364 <= 6'sd0;
            c2v_reg_365 <= 6'sd0;
            c2v_reg_366 <= 6'sd0;
            c2v_reg_367 <= 6'sd0;
            c2v_reg_368 <= 6'sd0;
            c2v_reg_369 <= 6'sd0;
            c2v_reg_370 <= 6'sd0;
            c2v_reg_371 <= 6'sd0;
            c2v_reg_372 <= 6'sd0;
            c2v_reg_373 <= 6'sd0;
            c2v_reg_374 <= 6'sd0;
            c2v_reg_375 <= 6'sd0;
            c2v_reg_376 <= 6'sd0;
            c2v_reg_377 <= 6'sd0;
            c2v_reg_378 <= 6'sd0;
            c2v_reg_379 <= 6'sd0;
            c2v_reg_380 <= 6'sd0;
            c2v_reg_381 <= 6'sd0;
            c2v_reg_382 <= 6'sd0;
            c2v_reg_383 <= 6'sd0;
            c2v_reg_384 <= 6'sd0;
            c2v_reg_385 <= 6'sd0;
            c2v_reg_386 <= 6'sd0;
            c2v_reg_387 <= 6'sd0;
            c2v_reg_388 <= 6'sd0;
            c2v_reg_389 <= 6'sd0;
            c2v_reg_390 <= 6'sd0;
            c2v_reg_391 <= 6'sd0;
            c2v_reg_392 <= 6'sd0;
            c2v_reg_393 <= 6'sd0;
            c2v_reg_394 <= 6'sd0;
            c2v_reg_395 <= 6'sd0;
            c2v_reg_396 <= 6'sd0;
            c2v_reg_397 <= 6'sd0;
            c2v_reg_398 <= 6'sd0;
            c2v_reg_399 <= 6'sd0;
            c2v_reg_400 <= 6'sd0;
            c2v_reg_401 <= 6'sd0;
            c2v_reg_402 <= 6'sd0;
            c2v_reg_403 <= 6'sd0;
            c2v_reg_404 <= 6'sd0;
            c2v_reg_405 <= 6'sd0;
            c2v_reg_406 <= 6'sd0;
            c2v_reg_407 <= 6'sd0;
            c2v_reg_408 <= 6'sd0;
            c2v_reg_409 <= 6'sd0;
            c2v_reg_410 <= 6'sd0;
            c2v_reg_411 <= 6'sd0;
            c2v_reg_412 <= 6'sd0;
            c2v_reg_413 <= 6'sd0;
            c2v_reg_414 <= 6'sd0;
            c2v_reg_415 <= 6'sd0;
            c2v_reg_416 <= 6'sd0;
            c2v_reg_417 <= 6'sd0;
            c2v_reg_418 <= 6'sd0;
            c2v_reg_419 <= 6'sd0;
            c2v_reg_420 <= 6'sd0;
            c2v_reg_421 <= 6'sd0;
            c2v_reg_422 <= 6'sd0;
            c2v_reg_423 <= 6'sd0;
            c2v_reg_424 <= 6'sd0;
            c2v_reg_425 <= 6'sd0;
            c2v_reg_426 <= 6'sd0;
            c2v_reg_427 <= 6'sd0;
            c2v_reg_428 <= 6'sd0;
            c2v_reg_429 <= 6'sd0;
            c2v_reg_430 <= 6'sd0;
            c2v_reg_431 <= 6'sd0;
            c2v_reg_432 <= 6'sd0;
            c2v_reg_433 <= 6'sd0;
            c2v_reg_434 <= 6'sd0;
            c2v_reg_435 <= 6'sd0;
            c2v_reg_436 <= 6'sd0;
            c2v_reg_437 <= 6'sd0;
            c2v_reg_438 <= 6'sd0;
            c2v_reg_439 <= 6'sd0;
            c2v_reg_440 <= 6'sd0;
            c2v_reg_441 <= 6'sd0;
            c2v_reg_442 <= 6'sd0;
            c2v_reg_443 <= 6'sd0;
            c2v_reg_444 <= 6'sd0;
            c2v_reg_445 <= 6'sd0;
            c2v_reg_446 <= 6'sd0;
            c2v_reg_447 <= 6'sd0;
            c2v_reg_448 <= 6'sd0;
            c2v_reg_449 <= 6'sd0;
            c2v_reg_450 <= 6'sd0;
            c2v_reg_451 <= 6'sd0;
            c2v_reg_452 <= 6'sd0;
            c2v_reg_453 <= 6'sd0;
            c2v_reg_454 <= 6'sd0;
            c2v_reg_455 <= 6'sd0;
            c2v_reg_456 <= 6'sd0;
            c2v_reg_457 <= 6'sd0;
            c2v_reg_458 <= 6'sd0;
            c2v_reg_459 <= 6'sd0;
            c2v_reg_460 <= 6'sd0;
            c2v_reg_461 <= 6'sd0;
            c2v_reg_462 <= 6'sd0;
            c2v_reg_463 <= 6'sd0;
            c2v_reg_464 <= 6'sd0;
            c2v_reg_465 <= 6'sd0;
            c2v_reg_466 <= 6'sd0;
            c2v_reg_467 <= 6'sd0;
            c2v_reg_468 <= 6'sd0;
            c2v_reg_469 <= 6'sd0;
            c2v_reg_470 <= 6'sd0;
            c2v_reg_471 <= 6'sd0;
            c2v_reg_472 <= 6'sd0;
            c2v_reg_473 <= 6'sd0;
            c2v_reg_474 <= 6'sd0;
            c2v_reg_475 <= 6'sd0;
            c2v_reg_476 <= 6'sd0;
            c2v_reg_477 <= 6'sd0;
            c2v_reg_478 <= 6'sd0;
            c2v_reg_479 <= 6'sd0;
            c2v_reg_480 <= 6'sd0;
            c2v_reg_481 <= 6'sd0;
            c2v_reg_482 <= 6'sd0;
            c2v_reg_483 <= 6'sd0;
            c2v_reg_484 <= 6'sd0;
            c2v_reg_485 <= 6'sd0;
            c2v_reg_486 <= 6'sd0;
            c2v_reg_487 <= 6'sd0;
            c2v_reg_488 <= 6'sd0;
            c2v_reg_489 <= 6'sd0;
            c2v_reg_490 <= 6'sd0;
            c2v_reg_491 <= 6'sd0;
            c2v_reg_492 <= 6'sd0;
            c2v_reg_493 <= 6'sd0;
            c2v_reg_494 <= 6'sd0;
            c2v_reg_495 <= 6'sd0;
            c2v_reg_496 <= 6'sd0;
            c2v_reg_497 <= 6'sd0;
            c2v_reg_498 <= 6'sd0;
            c2v_reg_499 <= 6'sd0;
            c2v_reg_500 <= 6'sd0;
            c2v_reg_501 <= 6'sd0;
            c2v_reg_502 <= 6'sd0;
            c2v_reg_503 <= 6'sd0;
            c2v_reg_504 <= 6'sd0;
            c2v_reg_505 <= 6'sd0;
            c2v_reg_506 <= 6'sd0;
            c2v_reg_507 <= 6'sd0;
            c2v_reg_508 <= 6'sd0;
            c2v_reg_509 <= 6'sd0;
            c2v_reg_510 <= 6'sd0;
            c2v_reg_511 <= 6'sd0;
            c2v_reg_512 <= 6'sd0;
            c2v_reg_513 <= 6'sd0;
            c2v_reg_514 <= 6'sd0;
            c2v_reg_515 <= 6'sd0;
            c2v_reg_516 <= 6'sd0;
            c2v_reg_517 <= 6'sd0;
            c2v_reg_518 <= 6'sd0;
            c2v_reg_519 <= 6'sd0;
            c2v_reg_520 <= 6'sd0;
            c2v_reg_521 <= 6'sd0;
            c2v_reg_522 <= 6'sd0;
            c2v_reg_523 <= 6'sd0;
            c2v_reg_524 <= 6'sd0;
            c2v_reg_525 <= 6'sd0;
            c2v_reg_526 <= 6'sd0;
            c2v_reg_527 <= 6'sd0;
            c2v_reg_528 <= 6'sd0;
            c2v_reg_529 <= 6'sd0;
            c2v_reg_530 <= 6'sd0;
            c2v_reg_531 <= 6'sd0;
            c2v_reg_532 <= 6'sd0;
            c2v_reg_533 <= 6'sd0;
            c2v_reg_534 <= 6'sd0;
            c2v_reg_535 <= 6'sd0;
            c2v_reg_536 <= 6'sd0;
            c2v_reg_537 <= 6'sd0;
            c2v_reg_538 <= 6'sd0;
            c2v_reg_539 <= 6'sd0;
            c2v_reg_540 <= 6'sd0;
            c2v_reg_541 <= 6'sd0;
            c2v_reg_542 <= 6'sd0;
            c2v_reg_543 <= 6'sd0;
            c2v_reg_544 <= 6'sd0;
            c2v_reg_545 <= 6'sd0;
            c2v_reg_546 <= 6'sd0;
            c2v_reg_547 <= 6'sd0;
            c2v_reg_548 <= 6'sd0;
            c2v_reg_549 <= 6'sd0;
            c2v_reg_550 <= 6'sd0;
            c2v_reg_551 <= 6'sd0;
            c2v_reg_552 <= 6'sd0;
            c2v_reg_553 <= 6'sd0;
            c2v_reg_554 <= 6'sd0;
            c2v_reg_555 <= 6'sd0;
            c2v_reg_556 <= 6'sd0;
            c2v_reg_557 <= 6'sd0;
            c2v_reg_558 <= 6'sd0;
            c2v_reg_559 <= 6'sd0;
            c2v_reg_560 <= 6'sd0;
            c2v_reg_561 <= 6'sd0;
            c2v_reg_562 <= 6'sd0;
            c2v_reg_563 <= 6'sd0;
            c2v_reg_564 <= 6'sd0;
            c2v_reg_565 <= 6'sd0;
            c2v_reg_566 <= 6'sd0;
            c2v_reg_567 <= 6'sd0;
            c2v_reg_568 <= 6'sd0;
            c2v_reg_569 <= 6'sd0;
            c2v_reg_570 <= 6'sd0;
            c2v_reg_571 <= 6'sd0;
            c2v_reg_572 <= 6'sd0;
            c2v_reg_573 <= 6'sd0;
            c2v_reg_574 <= 6'sd0;
            c2v_reg_575 <= 6'sd0;
            c2v_reg_576 <= 6'sd0;
            c2v_reg_577 <= 6'sd0;
            c2v_reg_578 <= 6'sd0;
            c2v_reg_579 <= 6'sd0;
            c2v_reg_580 <= 6'sd0;
            c2v_reg_581 <= 6'sd0;
            c2v_reg_582 <= 6'sd0;
            c2v_reg_583 <= 6'sd0;
            c2v_reg_584 <= 6'sd0;
            c2v_reg_585 <= 6'sd0;
            c2v_reg_586 <= 6'sd0;
            c2v_reg_587 <= 6'sd0;
            c2v_reg_588 <= 6'sd0;
            c2v_reg_589 <= 6'sd0;
            c2v_reg_590 <= 6'sd0;
            c2v_reg_591 <= 6'sd0;
            c2v_reg_592 <= 6'sd0;
            c2v_reg_593 <= 6'sd0;
            c2v_reg_594 <= 6'sd0;
            c2v_reg_595 <= 6'sd0;
            c2v_reg_596 <= 6'sd0;
            c2v_reg_597 <= 6'sd0;
            c2v_reg_598 <= 6'sd0;
            c2v_reg_599 <= 6'sd0;
            c2v_reg_600 <= 6'sd0;
            c2v_reg_601 <= 6'sd0;
            c2v_reg_602 <= 6'sd0;
            c2v_reg_603 <= 6'sd0;
            c2v_reg_604 <= 6'sd0;
            c2v_reg_605 <= 6'sd0;
            c2v_reg_606 <= 6'sd0;
            c2v_reg_607 <= 6'sd0;
            c2v_reg_608 <= 6'sd0;
            c2v_reg_609 <= 6'sd0;
            c2v_reg_610 <= 6'sd0;
            c2v_reg_611 <= 6'sd0;
            c2v_reg_612 <= 6'sd0;
            c2v_reg_613 <= 6'sd0;
            c2v_reg_614 <= 6'sd0;
            c2v_reg_615 <= 6'sd0;
            c2v_reg_616 <= 6'sd0;
            c2v_reg_617 <= 6'sd0;
            c2v_reg_618 <= 6'sd0;
            c2v_reg_619 <= 6'sd0;
            c2v_reg_620 <= 6'sd0;
            c2v_reg_621 <= 6'sd0;
            c2v_reg_622 <= 6'sd0;
            c2v_reg_623 <= 6'sd0;
            c2v_reg_624 <= 6'sd0;
            c2v_reg_625 <= 6'sd0;
            c2v_reg_626 <= 6'sd0;
            c2v_reg_627 <= 6'sd0;
            c2v_reg_628 <= 6'sd0;
            c2v_reg_629 <= 6'sd0;
            c2v_reg_630 <= 6'sd0;
            c2v_reg_631 <= 6'sd0;
            c2v_reg_632 <= 6'sd0;
            c2v_reg_633 <= 6'sd0;
            c2v_reg_634 <= 6'sd0;
            c2v_reg_635 <= 6'sd0;
            c2v_reg_636 <= 6'sd0;
            c2v_reg_637 <= 6'sd0;
            c2v_reg_638 <= 6'sd0;
            c2v_reg_639 <= 6'sd0;
            c2v_reg_640 <= 6'sd0;
            c2v_reg_641 <= 6'sd0;
            c2v_reg_642 <= 6'sd0;
            c2v_reg_643 <= 6'sd0;
            c2v_reg_644 <= 6'sd0;
            c2v_reg_645 <= 6'sd0;
            c2v_reg_646 <= 6'sd0;
            c2v_reg_647 <= 6'sd0;
            c2v_reg_648 <= 6'sd0;
            c2v_reg_649 <= 6'sd0;
            c2v_reg_650 <= 6'sd0;
            c2v_reg_651 <= 6'sd0;
            c2v_reg_652 <= 6'sd0;
            c2v_reg_653 <= 6'sd0;
            c2v_reg_654 <= 6'sd0;
            c2v_reg_655 <= 6'sd0;
            c2v_reg_656 <= 6'sd0;
            c2v_reg_657 <= 6'sd0;
            c2v_reg_658 <= 6'sd0;
            c2v_reg_659 <= 6'sd0;
            c2v_reg_660 <= 6'sd0;
            c2v_reg_661 <= 6'sd0;
            c2v_reg_662 <= 6'sd0;
            c2v_reg_663 <= 6'sd0;
            c2v_reg_664 <= 6'sd0;
            c2v_reg_665 <= 6'sd0;
            c2v_reg_666 <= 6'sd0;
            c2v_reg_667 <= 6'sd0;
            c2v_reg_668 <= 6'sd0;
            c2v_reg_669 <= 6'sd0;
            c2v_reg_670 <= 6'sd0;
            c2v_reg_671 <= 6'sd0;
            c2v_reg_672 <= 6'sd0;
            c2v_reg_673 <= 6'sd0;
            c2v_reg_674 <= 6'sd0;
            c2v_reg_675 <= 6'sd0;
            c2v_reg_676 <= 6'sd0;
            c2v_reg_677 <= 6'sd0;
            c2v_reg_678 <= 6'sd0;
            c2v_reg_679 <= 6'sd0;
            c2v_reg_680 <= 6'sd0;
            c2v_reg_681 <= 6'sd0;
            c2v_reg_682 <= 6'sd0;
            c2v_reg_683 <= 6'sd0;
            c2v_reg_684 <= 6'sd0;
            c2v_reg_685 <= 6'sd0;
            c2v_reg_686 <= 6'sd0;
            c2v_reg_687 <= 6'sd0;
            c2v_reg_688 <= 6'sd0;
            c2v_reg_689 <= 6'sd0;
            c2v_reg_690 <= 6'sd0;
            c2v_reg_691 <= 6'sd0;
            c2v_reg_692 <= 6'sd0;
            c2v_reg_693 <= 6'sd0;
            c2v_reg_694 <= 6'sd0;
            c2v_reg_695 <= 6'sd0;
            c2v_reg_696 <= 6'sd0;
            c2v_reg_697 <= 6'sd0;
            c2v_reg_698 <= 6'sd0;
            c2v_reg_699 <= 6'sd0;
            c2v_reg_700 <= 6'sd0;
            c2v_reg_701 <= 6'sd0;
            c2v_reg_702 <= 6'sd0;
            c2v_reg_703 <= 6'sd0;
        end else begin
            valid_out <= 1'b0;
            case (state)
                S_IDLE: begin
                    if (encode_en) begin
                        codeword_out    <= {parity_out, data_in};
                        data_out        <= 128'b0;
                        error_detected  <= 1'b0;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                    end else if (decode_en) begin
                        if (!init_has_error) begin
                            codeword_out    <= 256'b0;
                            data_out        <= codeword_in[127:0];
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
                            llr_reg_128 <= codeword_in[128] ? -7'sd6 : 7'sd6;
                            llr_reg_129 <= codeword_in[129] ? -7'sd6 : 7'sd6;
                            llr_reg_130 <= codeword_in[130] ? -7'sd6 : 7'sd6;
                            llr_reg_131 <= codeword_in[131] ? -7'sd6 : 7'sd6;
                            llr_reg_132 <= codeword_in[132] ? -7'sd6 : 7'sd6;
                            llr_reg_133 <= codeword_in[133] ? -7'sd6 : 7'sd6;
                            llr_reg_134 <= codeword_in[134] ? -7'sd6 : 7'sd6;
                            llr_reg_135 <= codeword_in[135] ? -7'sd6 : 7'sd6;
                            llr_reg_136 <= codeword_in[136] ? -7'sd6 : 7'sd6;
                            llr_reg_137 <= codeword_in[137] ? -7'sd6 : 7'sd6;
                            llr_reg_138 <= codeword_in[138] ? -7'sd6 : 7'sd6;
                            llr_reg_139 <= codeword_in[139] ? -7'sd6 : 7'sd6;
                            llr_reg_140 <= codeword_in[140] ? -7'sd6 : 7'sd6;
                            llr_reg_141 <= codeword_in[141] ? -7'sd6 : 7'sd6;
                            llr_reg_142 <= codeword_in[142] ? -7'sd6 : 7'sd6;
                            llr_reg_143 <= codeword_in[143] ? -7'sd6 : 7'sd6;
                            llr_reg_144 <= codeword_in[144] ? -7'sd6 : 7'sd6;
                            llr_reg_145 <= codeword_in[145] ? -7'sd6 : 7'sd6;
                            llr_reg_146 <= codeword_in[146] ? -7'sd6 : 7'sd6;
                            llr_reg_147 <= codeword_in[147] ? -7'sd6 : 7'sd6;
                            llr_reg_148 <= codeword_in[148] ? -7'sd6 : 7'sd6;
                            llr_reg_149 <= codeword_in[149] ? -7'sd6 : 7'sd6;
                            llr_reg_150 <= codeword_in[150] ? -7'sd6 : 7'sd6;
                            llr_reg_151 <= codeword_in[151] ? -7'sd6 : 7'sd6;
                            llr_reg_152 <= codeword_in[152] ? -7'sd6 : 7'sd6;
                            llr_reg_153 <= codeword_in[153] ? -7'sd6 : 7'sd6;
                            llr_reg_154 <= codeword_in[154] ? -7'sd6 : 7'sd6;
                            llr_reg_155 <= codeword_in[155] ? -7'sd6 : 7'sd6;
                            llr_reg_156 <= codeword_in[156] ? -7'sd6 : 7'sd6;
                            llr_reg_157 <= codeword_in[157] ? -7'sd6 : 7'sd6;
                            llr_reg_158 <= codeword_in[158] ? -7'sd6 : 7'sd6;
                            llr_reg_159 <= codeword_in[159] ? -7'sd6 : 7'sd6;
                            llr_reg_160 <= codeword_in[160] ? -7'sd6 : 7'sd6;
                            llr_reg_161 <= codeword_in[161] ? -7'sd6 : 7'sd6;
                            llr_reg_162 <= codeword_in[162] ? -7'sd6 : 7'sd6;
                            llr_reg_163 <= codeword_in[163] ? -7'sd6 : 7'sd6;
                            llr_reg_164 <= codeword_in[164] ? -7'sd6 : 7'sd6;
                            llr_reg_165 <= codeword_in[165] ? -7'sd6 : 7'sd6;
                            llr_reg_166 <= codeword_in[166] ? -7'sd6 : 7'sd6;
                            llr_reg_167 <= codeword_in[167] ? -7'sd6 : 7'sd6;
                            llr_reg_168 <= codeword_in[168] ? -7'sd6 : 7'sd6;
                            llr_reg_169 <= codeword_in[169] ? -7'sd6 : 7'sd6;
                            llr_reg_170 <= codeword_in[170] ? -7'sd6 : 7'sd6;
                            llr_reg_171 <= codeword_in[171] ? -7'sd6 : 7'sd6;
                            llr_reg_172 <= codeword_in[172] ? -7'sd6 : 7'sd6;
                            llr_reg_173 <= codeword_in[173] ? -7'sd6 : 7'sd6;
                            llr_reg_174 <= codeword_in[174] ? -7'sd6 : 7'sd6;
                            llr_reg_175 <= codeword_in[175] ? -7'sd6 : 7'sd6;
                            llr_reg_176 <= codeword_in[176] ? -7'sd6 : 7'sd6;
                            llr_reg_177 <= codeword_in[177] ? -7'sd6 : 7'sd6;
                            llr_reg_178 <= codeword_in[178] ? -7'sd6 : 7'sd6;
                            llr_reg_179 <= codeword_in[179] ? -7'sd6 : 7'sd6;
                            llr_reg_180 <= codeword_in[180] ? -7'sd6 : 7'sd6;
                            llr_reg_181 <= codeword_in[181] ? -7'sd6 : 7'sd6;
                            llr_reg_182 <= codeword_in[182] ? -7'sd6 : 7'sd6;
                            llr_reg_183 <= codeword_in[183] ? -7'sd6 : 7'sd6;
                            llr_reg_184 <= codeword_in[184] ? -7'sd6 : 7'sd6;
                            llr_reg_185 <= codeword_in[185] ? -7'sd6 : 7'sd6;
                            llr_reg_186 <= codeword_in[186] ? -7'sd6 : 7'sd6;
                            llr_reg_187 <= codeword_in[187] ? -7'sd6 : 7'sd6;
                            llr_reg_188 <= codeword_in[188] ? -7'sd6 : 7'sd6;
                            llr_reg_189 <= codeword_in[189] ? -7'sd6 : 7'sd6;
                            llr_reg_190 <= codeword_in[190] ? -7'sd6 : 7'sd6;
                            llr_reg_191 <= codeword_in[191] ? -7'sd6 : 7'sd6;
                            llr_reg_192 <= codeword_in[192] ? -7'sd6 : 7'sd6;
                            llr_reg_193 <= codeword_in[193] ? -7'sd6 : 7'sd6;
                            llr_reg_194 <= codeword_in[194] ? -7'sd6 : 7'sd6;
                            llr_reg_195 <= codeword_in[195] ? -7'sd6 : 7'sd6;
                            llr_reg_196 <= codeword_in[196] ? -7'sd6 : 7'sd6;
                            llr_reg_197 <= codeword_in[197] ? -7'sd6 : 7'sd6;
                            llr_reg_198 <= codeword_in[198] ? -7'sd6 : 7'sd6;
                            llr_reg_199 <= codeword_in[199] ? -7'sd6 : 7'sd6;
                            llr_reg_200 <= codeword_in[200] ? -7'sd6 : 7'sd6;
                            llr_reg_201 <= codeword_in[201] ? -7'sd6 : 7'sd6;
                            llr_reg_202 <= codeword_in[202] ? -7'sd6 : 7'sd6;
                            llr_reg_203 <= codeword_in[203] ? -7'sd6 : 7'sd6;
                            llr_reg_204 <= codeword_in[204] ? -7'sd6 : 7'sd6;
                            llr_reg_205 <= codeword_in[205] ? -7'sd6 : 7'sd6;
                            llr_reg_206 <= codeword_in[206] ? -7'sd6 : 7'sd6;
                            llr_reg_207 <= codeword_in[207] ? -7'sd6 : 7'sd6;
                            llr_reg_208 <= codeword_in[208] ? -7'sd6 : 7'sd6;
                            llr_reg_209 <= codeword_in[209] ? -7'sd6 : 7'sd6;
                            llr_reg_210 <= codeword_in[210] ? -7'sd6 : 7'sd6;
                            llr_reg_211 <= codeword_in[211] ? -7'sd6 : 7'sd6;
                            llr_reg_212 <= codeword_in[212] ? -7'sd6 : 7'sd6;
                            llr_reg_213 <= codeword_in[213] ? -7'sd6 : 7'sd6;
                            llr_reg_214 <= codeword_in[214] ? -7'sd6 : 7'sd6;
                            llr_reg_215 <= codeword_in[215] ? -7'sd6 : 7'sd6;
                            llr_reg_216 <= codeword_in[216] ? -7'sd6 : 7'sd6;
                            llr_reg_217 <= codeword_in[217] ? -7'sd6 : 7'sd6;
                            llr_reg_218 <= codeword_in[218] ? -7'sd6 : 7'sd6;
                            llr_reg_219 <= codeword_in[219] ? -7'sd6 : 7'sd6;
                            llr_reg_220 <= codeword_in[220] ? -7'sd6 : 7'sd6;
                            llr_reg_221 <= codeword_in[221] ? -7'sd6 : 7'sd6;
                            llr_reg_222 <= codeword_in[222] ? -7'sd6 : 7'sd6;
                            llr_reg_223 <= codeword_in[223] ? -7'sd6 : 7'sd6;
                            llr_reg_224 <= codeword_in[224] ? -7'sd6 : 7'sd6;
                            llr_reg_225 <= codeword_in[225] ? -7'sd6 : 7'sd6;
                            llr_reg_226 <= codeword_in[226] ? -7'sd6 : 7'sd6;
                            llr_reg_227 <= codeword_in[227] ? -7'sd6 : 7'sd6;
                            llr_reg_228 <= codeword_in[228] ? -7'sd6 : 7'sd6;
                            llr_reg_229 <= codeword_in[229] ? -7'sd6 : 7'sd6;
                            llr_reg_230 <= codeword_in[230] ? -7'sd6 : 7'sd6;
                            llr_reg_231 <= codeword_in[231] ? -7'sd6 : 7'sd6;
                            llr_reg_232 <= codeword_in[232] ? -7'sd6 : 7'sd6;
                            llr_reg_233 <= codeword_in[233] ? -7'sd6 : 7'sd6;
                            llr_reg_234 <= codeword_in[234] ? -7'sd6 : 7'sd6;
                            llr_reg_235 <= codeword_in[235] ? -7'sd6 : 7'sd6;
                            llr_reg_236 <= codeword_in[236] ? -7'sd6 : 7'sd6;
                            llr_reg_237 <= codeword_in[237] ? -7'sd6 : 7'sd6;
                            llr_reg_238 <= codeword_in[238] ? -7'sd6 : 7'sd6;
                            llr_reg_239 <= codeword_in[239] ? -7'sd6 : 7'sd6;
                            llr_reg_240 <= codeword_in[240] ? -7'sd6 : 7'sd6;
                            llr_reg_241 <= codeword_in[241] ? -7'sd6 : 7'sd6;
                            llr_reg_242 <= codeword_in[242] ? -7'sd6 : 7'sd6;
                            llr_reg_243 <= codeword_in[243] ? -7'sd6 : 7'sd6;
                            llr_reg_244 <= codeword_in[244] ? -7'sd6 : 7'sd6;
                            llr_reg_245 <= codeword_in[245] ? -7'sd6 : 7'sd6;
                            llr_reg_246 <= codeword_in[246] ? -7'sd6 : 7'sd6;
                            llr_reg_247 <= codeword_in[247] ? -7'sd6 : 7'sd6;
                            llr_reg_248 <= codeword_in[248] ? -7'sd6 : 7'sd6;
                            llr_reg_249 <= codeword_in[249] ? -7'sd6 : 7'sd6;
                            llr_reg_250 <= codeword_in[250] ? -7'sd6 : 7'sd6;
                            llr_reg_251 <= codeword_in[251] ? -7'sd6 : 7'sd6;
                            llr_reg_252 <= codeword_in[252] ? -7'sd6 : 7'sd6;
                            llr_reg_253 <= codeword_in[253] ? -7'sd6 : 7'sd6;
                            llr_reg_254 <= codeword_in[254] ? -7'sd6 : 7'sd6;
                            llr_reg_255 <= codeword_in[255] ? -7'sd6 : 7'sd6;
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
                            c2v_reg_352 <= 6'sd0;
                            c2v_reg_353 <= 6'sd0;
                            c2v_reg_354 <= 6'sd0;
                            c2v_reg_355 <= 6'sd0;
                            c2v_reg_356 <= 6'sd0;
                            c2v_reg_357 <= 6'sd0;
                            c2v_reg_358 <= 6'sd0;
                            c2v_reg_359 <= 6'sd0;
                            c2v_reg_360 <= 6'sd0;
                            c2v_reg_361 <= 6'sd0;
                            c2v_reg_362 <= 6'sd0;
                            c2v_reg_363 <= 6'sd0;
                            c2v_reg_364 <= 6'sd0;
                            c2v_reg_365 <= 6'sd0;
                            c2v_reg_366 <= 6'sd0;
                            c2v_reg_367 <= 6'sd0;
                            c2v_reg_368 <= 6'sd0;
                            c2v_reg_369 <= 6'sd0;
                            c2v_reg_370 <= 6'sd0;
                            c2v_reg_371 <= 6'sd0;
                            c2v_reg_372 <= 6'sd0;
                            c2v_reg_373 <= 6'sd0;
                            c2v_reg_374 <= 6'sd0;
                            c2v_reg_375 <= 6'sd0;
                            c2v_reg_376 <= 6'sd0;
                            c2v_reg_377 <= 6'sd0;
                            c2v_reg_378 <= 6'sd0;
                            c2v_reg_379 <= 6'sd0;
                            c2v_reg_380 <= 6'sd0;
                            c2v_reg_381 <= 6'sd0;
                            c2v_reg_382 <= 6'sd0;
                            c2v_reg_383 <= 6'sd0;
                            c2v_reg_384 <= 6'sd0;
                            c2v_reg_385 <= 6'sd0;
                            c2v_reg_386 <= 6'sd0;
                            c2v_reg_387 <= 6'sd0;
                            c2v_reg_388 <= 6'sd0;
                            c2v_reg_389 <= 6'sd0;
                            c2v_reg_390 <= 6'sd0;
                            c2v_reg_391 <= 6'sd0;
                            c2v_reg_392 <= 6'sd0;
                            c2v_reg_393 <= 6'sd0;
                            c2v_reg_394 <= 6'sd0;
                            c2v_reg_395 <= 6'sd0;
                            c2v_reg_396 <= 6'sd0;
                            c2v_reg_397 <= 6'sd0;
                            c2v_reg_398 <= 6'sd0;
                            c2v_reg_399 <= 6'sd0;
                            c2v_reg_400 <= 6'sd0;
                            c2v_reg_401 <= 6'sd0;
                            c2v_reg_402 <= 6'sd0;
                            c2v_reg_403 <= 6'sd0;
                            c2v_reg_404 <= 6'sd0;
                            c2v_reg_405 <= 6'sd0;
                            c2v_reg_406 <= 6'sd0;
                            c2v_reg_407 <= 6'sd0;
                            c2v_reg_408 <= 6'sd0;
                            c2v_reg_409 <= 6'sd0;
                            c2v_reg_410 <= 6'sd0;
                            c2v_reg_411 <= 6'sd0;
                            c2v_reg_412 <= 6'sd0;
                            c2v_reg_413 <= 6'sd0;
                            c2v_reg_414 <= 6'sd0;
                            c2v_reg_415 <= 6'sd0;
                            c2v_reg_416 <= 6'sd0;
                            c2v_reg_417 <= 6'sd0;
                            c2v_reg_418 <= 6'sd0;
                            c2v_reg_419 <= 6'sd0;
                            c2v_reg_420 <= 6'sd0;
                            c2v_reg_421 <= 6'sd0;
                            c2v_reg_422 <= 6'sd0;
                            c2v_reg_423 <= 6'sd0;
                            c2v_reg_424 <= 6'sd0;
                            c2v_reg_425 <= 6'sd0;
                            c2v_reg_426 <= 6'sd0;
                            c2v_reg_427 <= 6'sd0;
                            c2v_reg_428 <= 6'sd0;
                            c2v_reg_429 <= 6'sd0;
                            c2v_reg_430 <= 6'sd0;
                            c2v_reg_431 <= 6'sd0;
                            c2v_reg_432 <= 6'sd0;
                            c2v_reg_433 <= 6'sd0;
                            c2v_reg_434 <= 6'sd0;
                            c2v_reg_435 <= 6'sd0;
                            c2v_reg_436 <= 6'sd0;
                            c2v_reg_437 <= 6'sd0;
                            c2v_reg_438 <= 6'sd0;
                            c2v_reg_439 <= 6'sd0;
                            c2v_reg_440 <= 6'sd0;
                            c2v_reg_441 <= 6'sd0;
                            c2v_reg_442 <= 6'sd0;
                            c2v_reg_443 <= 6'sd0;
                            c2v_reg_444 <= 6'sd0;
                            c2v_reg_445 <= 6'sd0;
                            c2v_reg_446 <= 6'sd0;
                            c2v_reg_447 <= 6'sd0;
                            c2v_reg_448 <= 6'sd0;
                            c2v_reg_449 <= 6'sd0;
                            c2v_reg_450 <= 6'sd0;
                            c2v_reg_451 <= 6'sd0;
                            c2v_reg_452 <= 6'sd0;
                            c2v_reg_453 <= 6'sd0;
                            c2v_reg_454 <= 6'sd0;
                            c2v_reg_455 <= 6'sd0;
                            c2v_reg_456 <= 6'sd0;
                            c2v_reg_457 <= 6'sd0;
                            c2v_reg_458 <= 6'sd0;
                            c2v_reg_459 <= 6'sd0;
                            c2v_reg_460 <= 6'sd0;
                            c2v_reg_461 <= 6'sd0;
                            c2v_reg_462 <= 6'sd0;
                            c2v_reg_463 <= 6'sd0;
                            c2v_reg_464 <= 6'sd0;
                            c2v_reg_465 <= 6'sd0;
                            c2v_reg_466 <= 6'sd0;
                            c2v_reg_467 <= 6'sd0;
                            c2v_reg_468 <= 6'sd0;
                            c2v_reg_469 <= 6'sd0;
                            c2v_reg_470 <= 6'sd0;
                            c2v_reg_471 <= 6'sd0;
                            c2v_reg_472 <= 6'sd0;
                            c2v_reg_473 <= 6'sd0;
                            c2v_reg_474 <= 6'sd0;
                            c2v_reg_475 <= 6'sd0;
                            c2v_reg_476 <= 6'sd0;
                            c2v_reg_477 <= 6'sd0;
                            c2v_reg_478 <= 6'sd0;
                            c2v_reg_479 <= 6'sd0;
                            c2v_reg_480 <= 6'sd0;
                            c2v_reg_481 <= 6'sd0;
                            c2v_reg_482 <= 6'sd0;
                            c2v_reg_483 <= 6'sd0;
                            c2v_reg_484 <= 6'sd0;
                            c2v_reg_485 <= 6'sd0;
                            c2v_reg_486 <= 6'sd0;
                            c2v_reg_487 <= 6'sd0;
                            c2v_reg_488 <= 6'sd0;
                            c2v_reg_489 <= 6'sd0;
                            c2v_reg_490 <= 6'sd0;
                            c2v_reg_491 <= 6'sd0;
                            c2v_reg_492 <= 6'sd0;
                            c2v_reg_493 <= 6'sd0;
                            c2v_reg_494 <= 6'sd0;
                            c2v_reg_495 <= 6'sd0;
                            c2v_reg_496 <= 6'sd0;
                            c2v_reg_497 <= 6'sd0;
                            c2v_reg_498 <= 6'sd0;
                            c2v_reg_499 <= 6'sd0;
                            c2v_reg_500 <= 6'sd0;
                            c2v_reg_501 <= 6'sd0;
                            c2v_reg_502 <= 6'sd0;
                            c2v_reg_503 <= 6'sd0;
                            c2v_reg_504 <= 6'sd0;
                            c2v_reg_505 <= 6'sd0;
                            c2v_reg_506 <= 6'sd0;
                            c2v_reg_507 <= 6'sd0;
                            c2v_reg_508 <= 6'sd0;
                            c2v_reg_509 <= 6'sd0;
                            c2v_reg_510 <= 6'sd0;
                            c2v_reg_511 <= 6'sd0;
                            c2v_reg_512 <= 6'sd0;
                            c2v_reg_513 <= 6'sd0;
                            c2v_reg_514 <= 6'sd0;
                            c2v_reg_515 <= 6'sd0;
                            c2v_reg_516 <= 6'sd0;
                            c2v_reg_517 <= 6'sd0;
                            c2v_reg_518 <= 6'sd0;
                            c2v_reg_519 <= 6'sd0;
                            c2v_reg_520 <= 6'sd0;
                            c2v_reg_521 <= 6'sd0;
                            c2v_reg_522 <= 6'sd0;
                            c2v_reg_523 <= 6'sd0;
                            c2v_reg_524 <= 6'sd0;
                            c2v_reg_525 <= 6'sd0;
                            c2v_reg_526 <= 6'sd0;
                            c2v_reg_527 <= 6'sd0;
                            c2v_reg_528 <= 6'sd0;
                            c2v_reg_529 <= 6'sd0;
                            c2v_reg_530 <= 6'sd0;
                            c2v_reg_531 <= 6'sd0;
                            c2v_reg_532 <= 6'sd0;
                            c2v_reg_533 <= 6'sd0;
                            c2v_reg_534 <= 6'sd0;
                            c2v_reg_535 <= 6'sd0;
                            c2v_reg_536 <= 6'sd0;
                            c2v_reg_537 <= 6'sd0;
                            c2v_reg_538 <= 6'sd0;
                            c2v_reg_539 <= 6'sd0;
                            c2v_reg_540 <= 6'sd0;
                            c2v_reg_541 <= 6'sd0;
                            c2v_reg_542 <= 6'sd0;
                            c2v_reg_543 <= 6'sd0;
                            c2v_reg_544 <= 6'sd0;
                            c2v_reg_545 <= 6'sd0;
                            c2v_reg_546 <= 6'sd0;
                            c2v_reg_547 <= 6'sd0;
                            c2v_reg_548 <= 6'sd0;
                            c2v_reg_549 <= 6'sd0;
                            c2v_reg_550 <= 6'sd0;
                            c2v_reg_551 <= 6'sd0;
                            c2v_reg_552 <= 6'sd0;
                            c2v_reg_553 <= 6'sd0;
                            c2v_reg_554 <= 6'sd0;
                            c2v_reg_555 <= 6'sd0;
                            c2v_reg_556 <= 6'sd0;
                            c2v_reg_557 <= 6'sd0;
                            c2v_reg_558 <= 6'sd0;
                            c2v_reg_559 <= 6'sd0;
                            c2v_reg_560 <= 6'sd0;
                            c2v_reg_561 <= 6'sd0;
                            c2v_reg_562 <= 6'sd0;
                            c2v_reg_563 <= 6'sd0;
                            c2v_reg_564 <= 6'sd0;
                            c2v_reg_565 <= 6'sd0;
                            c2v_reg_566 <= 6'sd0;
                            c2v_reg_567 <= 6'sd0;
                            c2v_reg_568 <= 6'sd0;
                            c2v_reg_569 <= 6'sd0;
                            c2v_reg_570 <= 6'sd0;
                            c2v_reg_571 <= 6'sd0;
                            c2v_reg_572 <= 6'sd0;
                            c2v_reg_573 <= 6'sd0;
                            c2v_reg_574 <= 6'sd0;
                            c2v_reg_575 <= 6'sd0;
                            c2v_reg_576 <= 6'sd0;
                            c2v_reg_577 <= 6'sd0;
                            c2v_reg_578 <= 6'sd0;
                            c2v_reg_579 <= 6'sd0;
                            c2v_reg_580 <= 6'sd0;
                            c2v_reg_581 <= 6'sd0;
                            c2v_reg_582 <= 6'sd0;
                            c2v_reg_583 <= 6'sd0;
                            c2v_reg_584 <= 6'sd0;
                            c2v_reg_585 <= 6'sd0;
                            c2v_reg_586 <= 6'sd0;
                            c2v_reg_587 <= 6'sd0;
                            c2v_reg_588 <= 6'sd0;
                            c2v_reg_589 <= 6'sd0;
                            c2v_reg_590 <= 6'sd0;
                            c2v_reg_591 <= 6'sd0;
                            c2v_reg_592 <= 6'sd0;
                            c2v_reg_593 <= 6'sd0;
                            c2v_reg_594 <= 6'sd0;
                            c2v_reg_595 <= 6'sd0;
                            c2v_reg_596 <= 6'sd0;
                            c2v_reg_597 <= 6'sd0;
                            c2v_reg_598 <= 6'sd0;
                            c2v_reg_599 <= 6'sd0;
                            c2v_reg_600 <= 6'sd0;
                            c2v_reg_601 <= 6'sd0;
                            c2v_reg_602 <= 6'sd0;
                            c2v_reg_603 <= 6'sd0;
                            c2v_reg_604 <= 6'sd0;
                            c2v_reg_605 <= 6'sd0;
                            c2v_reg_606 <= 6'sd0;
                            c2v_reg_607 <= 6'sd0;
                            c2v_reg_608 <= 6'sd0;
                            c2v_reg_609 <= 6'sd0;
                            c2v_reg_610 <= 6'sd0;
                            c2v_reg_611 <= 6'sd0;
                            c2v_reg_612 <= 6'sd0;
                            c2v_reg_613 <= 6'sd0;
                            c2v_reg_614 <= 6'sd0;
                            c2v_reg_615 <= 6'sd0;
                            c2v_reg_616 <= 6'sd0;
                            c2v_reg_617 <= 6'sd0;
                            c2v_reg_618 <= 6'sd0;
                            c2v_reg_619 <= 6'sd0;
                            c2v_reg_620 <= 6'sd0;
                            c2v_reg_621 <= 6'sd0;
                            c2v_reg_622 <= 6'sd0;
                            c2v_reg_623 <= 6'sd0;
                            c2v_reg_624 <= 6'sd0;
                            c2v_reg_625 <= 6'sd0;
                            c2v_reg_626 <= 6'sd0;
                            c2v_reg_627 <= 6'sd0;
                            c2v_reg_628 <= 6'sd0;
                            c2v_reg_629 <= 6'sd0;
                            c2v_reg_630 <= 6'sd0;
                            c2v_reg_631 <= 6'sd0;
                            c2v_reg_632 <= 6'sd0;
                            c2v_reg_633 <= 6'sd0;
                            c2v_reg_634 <= 6'sd0;
                            c2v_reg_635 <= 6'sd0;
                            c2v_reg_636 <= 6'sd0;
                            c2v_reg_637 <= 6'sd0;
                            c2v_reg_638 <= 6'sd0;
                            c2v_reg_639 <= 6'sd0;
                            c2v_reg_640 <= 6'sd0;
                            c2v_reg_641 <= 6'sd0;
                            c2v_reg_642 <= 6'sd0;
                            c2v_reg_643 <= 6'sd0;
                            c2v_reg_644 <= 6'sd0;
                            c2v_reg_645 <= 6'sd0;
                            c2v_reg_646 <= 6'sd0;
                            c2v_reg_647 <= 6'sd0;
                            c2v_reg_648 <= 6'sd0;
                            c2v_reg_649 <= 6'sd0;
                            c2v_reg_650 <= 6'sd0;
                            c2v_reg_651 <= 6'sd0;
                            c2v_reg_652 <= 6'sd0;
                            c2v_reg_653 <= 6'sd0;
                            c2v_reg_654 <= 6'sd0;
                            c2v_reg_655 <= 6'sd0;
                            c2v_reg_656 <= 6'sd0;
                            c2v_reg_657 <= 6'sd0;
                            c2v_reg_658 <= 6'sd0;
                            c2v_reg_659 <= 6'sd0;
                            c2v_reg_660 <= 6'sd0;
                            c2v_reg_661 <= 6'sd0;
                            c2v_reg_662 <= 6'sd0;
                            c2v_reg_663 <= 6'sd0;
                            c2v_reg_664 <= 6'sd0;
                            c2v_reg_665 <= 6'sd0;
                            c2v_reg_666 <= 6'sd0;
                            c2v_reg_667 <= 6'sd0;
                            c2v_reg_668 <= 6'sd0;
                            c2v_reg_669 <= 6'sd0;
                            c2v_reg_670 <= 6'sd0;
                            c2v_reg_671 <= 6'sd0;
                            c2v_reg_672 <= 6'sd0;
                            c2v_reg_673 <= 6'sd0;
                            c2v_reg_674 <= 6'sd0;
                            c2v_reg_675 <= 6'sd0;
                            c2v_reg_676 <= 6'sd0;
                            c2v_reg_677 <= 6'sd0;
                            c2v_reg_678 <= 6'sd0;
                            c2v_reg_679 <= 6'sd0;
                            c2v_reg_680 <= 6'sd0;
                            c2v_reg_681 <= 6'sd0;
                            c2v_reg_682 <= 6'sd0;
                            c2v_reg_683 <= 6'sd0;
                            c2v_reg_684 <= 6'sd0;
                            c2v_reg_685 <= 6'sd0;
                            c2v_reg_686 <= 6'sd0;
                            c2v_reg_687 <= 6'sd0;
                            c2v_reg_688 <= 6'sd0;
                            c2v_reg_689 <= 6'sd0;
                            c2v_reg_690 <= 6'sd0;
                            c2v_reg_691 <= 6'sd0;
                            c2v_reg_692 <= 6'sd0;
                            c2v_reg_693 <= 6'sd0;
                            c2v_reg_694 <= 6'sd0;
                            c2v_reg_695 <= 6'sd0;
                            c2v_reg_696 <= 6'sd0;
                            c2v_reg_697 <= 6'sd0;
                            c2v_reg_698 <= 6'sd0;
                            c2v_reg_699 <= 6'sd0;
                            c2v_reg_700 <= 6'sd0;
                            c2v_reg_701 <= 6'sd0;
                            c2v_reg_702 <= 6'sd0;
                            c2v_reg_703 <= 6'sd0;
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
                    llr_reg_128 <= next_llr_128;
                    llr_reg_129 <= next_llr_129;
                    llr_reg_130 <= next_llr_130;
                    llr_reg_131 <= next_llr_131;
                    llr_reg_132 <= next_llr_132;
                    llr_reg_133 <= next_llr_133;
                    llr_reg_134 <= next_llr_134;
                    llr_reg_135 <= next_llr_135;
                    llr_reg_136 <= next_llr_136;
                    llr_reg_137 <= next_llr_137;
                    llr_reg_138 <= next_llr_138;
                    llr_reg_139 <= next_llr_139;
                    llr_reg_140 <= next_llr_140;
                    llr_reg_141 <= next_llr_141;
                    llr_reg_142 <= next_llr_142;
                    llr_reg_143 <= next_llr_143;
                    llr_reg_144 <= next_llr_144;
                    llr_reg_145 <= next_llr_145;
                    llr_reg_146 <= next_llr_146;
                    llr_reg_147 <= next_llr_147;
                    llr_reg_148 <= next_llr_148;
                    llr_reg_149 <= next_llr_149;
                    llr_reg_150 <= next_llr_150;
                    llr_reg_151 <= next_llr_151;
                    llr_reg_152 <= next_llr_152;
                    llr_reg_153 <= next_llr_153;
                    llr_reg_154 <= next_llr_154;
                    llr_reg_155 <= next_llr_155;
                    llr_reg_156 <= next_llr_156;
                    llr_reg_157 <= next_llr_157;
                    llr_reg_158 <= next_llr_158;
                    llr_reg_159 <= next_llr_159;
                    llr_reg_160 <= next_llr_160;
                    llr_reg_161 <= next_llr_161;
                    llr_reg_162 <= next_llr_162;
                    llr_reg_163 <= next_llr_163;
                    llr_reg_164 <= next_llr_164;
                    llr_reg_165 <= next_llr_165;
                    llr_reg_166 <= next_llr_166;
                    llr_reg_167 <= next_llr_167;
                    llr_reg_168 <= next_llr_168;
                    llr_reg_169 <= next_llr_169;
                    llr_reg_170 <= next_llr_170;
                    llr_reg_171 <= next_llr_171;
                    llr_reg_172 <= next_llr_172;
                    llr_reg_173 <= next_llr_173;
                    llr_reg_174 <= next_llr_174;
                    llr_reg_175 <= next_llr_175;
                    llr_reg_176 <= next_llr_176;
                    llr_reg_177 <= next_llr_177;
                    llr_reg_178 <= next_llr_178;
                    llr_reg_179 <= next_llr_179;
                    llr_reg_180 <= next_llr_180;
                    llr_reg_181 <= next_llr_181;
                    llr_reg_182 <= next_llr_182;
                    llr_reg_183 <= next_llr_183;
                    llr_reg_184 <= next_llr_184;
                    llr_reg_185 <= next_llr_185;
                    llr_reg_186 <= next_llr_186;
                    llr_reg_187 <= next_llr_187;
                    llr_reg_188 <= next_llr_188;
                    llr_reg_189 <= next_llr_189;
                    llr_reg_190 <= next_llr_190;
                    llr_reg_191 <= next_llr_191;
                    llr_reg_192 <= next_llr_192;
                    llr_reg_193 <= next_llr_193;
                    llr_reg_194 <= next_llr_194;
                    llr_reg_195 <= next_llr_195;
                    llr_reg_196 <= next_llr_196;
                    llr_reg_197 <= next_llr_197;
                    llr_reg_198 <= next_llr_198;
                    llr_reg_199 <= next_llr_199;
                    llr_reg_200 <= next_llr_200;
                    llr_reg_201 <= next_llr_201;
                    llr_reg_202 <= next_llr_202;
                    llr_reg_203 <= next_llr_203;
                    llr_reg_204 <= next_llr_204;
                    llr_reg_205 <= next_llr_205;
                    llr_reg_206 <= next_llr_206;
                    llr_reg_207 <= next_llr_207;
                    llr_reg_208 <= next_llr_208;
                    llr_reg_209 <= next_llr_209;
                    llr_reg_210 <= next_llr_210;
                    llr_reg_211 <= next_llr_211;
                    llr_reg_212 <= next_llr_212;
                    llr_reg_213 <= next_llr_213;
                    llr_reg_214 <= next_llr_214;
                    llr_reg_215 <= next_llr_215;
                    llr_reg_216 <= next_llr_216;
                    llr_reg_217 <= next_llr_217;
                    llr_reg_218 <= next_llr_218;
                    llr_reg_219 <= next_llr_219;
                    llr_reg_220 <= next_llr_220;
                    llr_reg_221 <= next_llr_221;
                    llr_reg_222 <= next_llr_222;
                    llr_reg_223 <= next_llr_223;
                    llr_reg_224 <= next_llr_224;
                    llr_reg_225 <= next_llr_225;
                    llr_reg_226 <= next_llr_226;
                    llr_reg_227 <= next_llr_227;
                    llr_reg_228 <= next_llr_228;
                    llr_reg_229 <= next_llr_229;
                    llr_reg_230 <= next_llr_230;
                    llr_reg_231 <= next_llr_231;
                    llr_reg_232 <= next_llr_232;
                    llr_reg_233 <= next_llr_233;
                    llr_reg_234 <= next_llr_234;
                    llr_reg_235 <= next_llr_235;
                    llr_reg_236 <= next_llr_236;
                    llr_reg_237 <= next_llr_237;
                    llr_reg_238 <= next_llr_238;
                    llr_reg_239 <= next_llr_239;
                    llr_reg_240 <= next_llr_240;
                    llr_reg_241 <= next_llr_241;
                    llr_reg_242 <= next_llr_242;
                    llr_reg_243 <= next_llr_243;
                    llr_reg_244 <= next_llr_244;
                    llr_reg_245 <= next_llr_245;
                    llr_reg_246 <= next_llr_246;
                    llr_reg_247 <= next_llr_247;
                    llr_reg_248 <= next_llr_248;
                    llr_reg_249 <= next_llr_249;
                    llr_reg_250 <= next_llr_250;
                    llr_reg_251 <= next_llr_251;
                    llr_reg_252 <= next_llr_252;
                    llr_reg_253 <= next_llr_253;
                    llr_reg_254 <= next_llr_254;
                    llr_reg_255 <= next_llr_255;
                    if (layer_idx == 2'd0) c2v_reg_0 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_1 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_2 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_3 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_4 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_5 <= slot_0_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_6 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_7 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_8 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_9 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_10 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_11 <= slot_1_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_12 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_13 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_14 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_15 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_16 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_17 <= slot_2_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_18 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_19 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_20 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_21 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_22 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_23 <= slot_3_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_24 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_25 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_26 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_27 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_28 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_29 <= slot_4_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_30 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_31 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_32 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_33 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_34 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_35 <= slot_5_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_36 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_37 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_38 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_39 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_40 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_41 <= slot_6_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_42 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_43 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_44 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_45 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_46 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_47 <= slot_7_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_48 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_49 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_50 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_51 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_52 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_53 <= slot_8_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_54 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_55 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_56 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_57 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_58 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_59 <= slot_9_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_60 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_61 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_62 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_63 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_64 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_65 <= slot_10_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_66 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_67 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_68 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_69 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_70 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_71 <= slot_11_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_72 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_73 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_74 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_75 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_76 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_77 <= slot_12_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_78 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_79 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_80 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_81 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_82 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_83 <= slot_13_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_84 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_85 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_86 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_87 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_88 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_89 <= slot_14_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_90 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_91 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_92 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_93 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_94 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_95 <= slot_15_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_96 <= slot_16_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_97 <= slot_16_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_98 <= slot_16_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_99 <= slot_16_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_100 <= slot_16_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_101 <= slot_16_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_102 <= slot_17_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_103 <= slot_17_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_104 <= slot_17_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_105 <= slot_17_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_106 <= slot_17_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_107 <= slot_17_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_108 <= slot_18_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_109 <= slot_18_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_110 <= slot_18_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_111 <= slot_18_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_112 <= slot_18_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_113 <= slot_18_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_114 <= slot_19_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_115 <= slot_19_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_116 <= slot_19_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_117 <= slot_19_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_118 <= slot_19_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_119 <= slot_19_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_120 <= slot_20_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_121 <= slot_20_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_122 <= slot_20_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_123 <= slot_20_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_124 <= slot_20_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_125 <= slot_20_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_126 <= slot_21_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_127 <= slot_21_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_128 <= slot_21_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_129 <= slot_21_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_130 <= slot_21_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_131 <= slot_21_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_132 <= slot_22_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_133 <= slot_22_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_134 <= slot_22_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_135 <= slot_22_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_136 <= slot_22_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_137 <= slot_22_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_138 <= slot_23_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_139 <= slot_23_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_140 <= slot_23_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_141 <= slot_23_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_142 <= slot_23_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_143 <= slot_23_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_144 <= slot_24_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_145 <= slot_24_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_146 <= slot_24_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_147 <= slot_24_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_148 <= slot_24_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_149 <= slot_24_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_150 <= slot_25_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_151 <= slot_25_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_152 <= slot_25_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_153 <= slot_25_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_154 <= slot_25_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_155 <= slot_25_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_156 <= slot_26_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_157 <= slot_26_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_158 <= slot_26_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_159 <= slot_26_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_160 <= slot_26_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_161 <= slot_26_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_162 <= slot_27_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_163 <= slot_27_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_164 <= slot_27_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_165 <= slot_27_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_166 <= slot_27_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_167 <= slot_27_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_168 <= slot_28_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_169 <= slot_28_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_170 <= slot_28_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_171 <= slot_28_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_172 <= slot_28_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_173 <= slot_28_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_174 <= slot_29_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_175 <= slot_29_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_176 <= slot_29_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_177 <= slot_29_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_178 <= slot_29_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_179 <= slot_29_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_180 <= slot_30_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_181 <= slot_30_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_182 <= slot_30_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_183 <= slot_30_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_184 <= slot_30_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_185 <= slot_30_out_c2v_5;
                    if (layer_idx == 2'd0) c2v_reg_186 <= slot_31_out_c2v_0;
                    if (layer_idx == 2'd0) c2v_reg_187 <= slot_31_out_c2v_1;
                    if (layer_idx == 2'd0) c2v_reg_188 <= slot_31_out_c2v_2;
                    if (layer_idx == 2'd0) c2v_reg_189 <= slot_31_out_c2v_3;
                    if (layer_idx == 2'd0) c2v_reg_190 <= slot_31_out_c2v_4;
                    if (layer_idx == 2'd0) c2v_reg_191 <= slot_31_out_c2v_5;
                    if (layer_idx == 2'd1) c2v_reg_192 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_193 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_194 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_195 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_196 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_197 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_198 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_199 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_200 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_201 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_202 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_203 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_204 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_205 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_206 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_207 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_208 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_209 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_210 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_211 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_212 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_213 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_214 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_215 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_216 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_217 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_218 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_219 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_220 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_221 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_222 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_223 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_224 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_225 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_226 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_227 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_228 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_229 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_230 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_231 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_232 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_233 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_234 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_235 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_236 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_237 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_238 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_239 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_240 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_241 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_242 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_243 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_244 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_245 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_246 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_247 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_248 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_249 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_250 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_251 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_252 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_253 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_254 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_255 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_256 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_257 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_258 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_259 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_260 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_261 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_262 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_263 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_264 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_265 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_266 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_267 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_268 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_269 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_270 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_271 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_272 <= slot_16_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_273 <= slot_16_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_274 <= slot_16_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_275 <= slot_16_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_276 <= slot_16_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_277 <= slot_17_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_278 <= slot_17_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_279 <= slot_17_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_280 <= slot_17_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_281 <= slot_17_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_282 <= slot_18_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_283 <= slot_18_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_284 <= slot_18_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_285 <= slot_18_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_286 <= slot_18_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_287 <= slot_19_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_288 <= slot_19_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_289 <= slot_19_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_290 <= slot_19_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_291 <= slot_19_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_292 <= slot_20_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_293 <= slot_20_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_294 <= slot_20_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_295 <= slot_20_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_296 <= slot_20_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_297 <= slot_21_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_298 <= slot_21_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_299 <= slot_21_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_300 <= slot_21_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_301 <= slot_21_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_302 <= slot_22_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_303 <= slot_22_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_304 <= slot_22_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_305 <= slot_22_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_306 <= slot_22_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_307 <= slot_23_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_308 <= slot_23_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_309 <= slot_23_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_310 <= slot_23_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_311 <= slot_23_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_312 <= slot_24_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_313 <= slot_24_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_314 <= slot_24_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_315 <= slot_24_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_316 <= slot_24_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_317 <= slot_25_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_318 <= slot_25_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_319 <= slot_25_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_320 <= slot_25_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_321 <= slot_25_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_322 <= slot_26_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_323 <= slot_26_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_324 <= slot_26_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_325 <= slot_26_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_326 <= slot_26_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_327 <= slot_27_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_328 <= slot_27_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_329 <= slot_27_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_330 <= slot_27_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_331 <= slot_27_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_332 <= slot_28_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_333 <= slot_28_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_334 <= slot_28_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_335 <= slot_28_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_336 <= slot_28_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_337 <= slot_29_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_338 <= slot_29_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_339 <= slot_29_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_340 <= slot_29_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_341 <= slot_29_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_342 <= slot_30_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_343 <= slot_30_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_344 <= slot_30_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_345 <= slot_30_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_346 <= slot_30_out_c2v_4;
                    if (layer_idx == 2'd1) c2v_reg_347 <= slot_31_out_c2v_0;
                    if (layer_idx == 2'd1) c2v_reg_348 <= slot_31_out_c2v_1;
                    if (layer_idx == 2'd1) c2v_reg_349 <= slot_31_out_c2v_2;
                    if (layer_idx == 2'd1) c2v_reg_350 <= slot_31_out_c2v_3;
                    if (layer_idx == 2'd1) c2v_reg_351 <= slot_31_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_352 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_353 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_354 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_355 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_356 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_357 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_358 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_359 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_360 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_361 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_362 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_363 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_364 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_365 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_366 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_367 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_368 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_369 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_370 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_371 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_372 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_373 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_374 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_375 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_376 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_377 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_378 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_379 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_380 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_381 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_382 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_383 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_384 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_385 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_386 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_387 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_388 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_389 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_390 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_391 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_392 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_393 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_394 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_395 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_396 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_397 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_398 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_399 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_400 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_401 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_402 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_403 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_404 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_405 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_406 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_407 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_408 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_409 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_410 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_411 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_412 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_413 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_414 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_415 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_416 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_417 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_418 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_419 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_420 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_421 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_422 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_423 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_424 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_425 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_426 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_427 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_428 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_429 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_430 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_431 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_432 <= slot_16_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_433 <= slot_16_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_434 <= slot_16_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_435 <= slot_16_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_436 <= slot_16_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_437 <= slot_17_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_438 <= slot_17_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_439 <= slot_17_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_440 <= slot_17_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_441 <= slot_17_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_442 <= slot_18_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_443 <= slot_18_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_444 <= slot_18_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_445 <= slot_18_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_446 <= slot_18_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_447 <= slot_19_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_448 <= slot_19_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_449 <= slot_19_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_450 <= slot_19_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_451 <= slot_19_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_452 <= slot_20_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_453 <= slot_20_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_454 <= slot_20_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_455 <= slot_20_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_456 <= slot_20_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_457 <= slot_21_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_458 <= slot_21_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_459 <= slot_21_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_460 <= slot_21_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_461 <= slot_21_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_462 <= slot_22_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_463 <= slot_22_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_464 <= slot_22_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_465 <= slot_22_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_466 <= slot_22_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_467 <= slot_23_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_468 <= slot_23_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_469 <= slot_23_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_470 <= slot_23_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_471 <= slot_23_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_472 <= slot_24_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_473 <= slot_24_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_474 <= slot_24_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_475 <= slot_24_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_476 <= slot_24_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_477 <= slot_25_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_478 <= slot_25_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_479 <= slot_25_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_480 <= slot_25_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_481 <= slot_25_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_482 <= slot_26_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_483 <= slot_26_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_484 <= slot_26_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_485 <= slot_26_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_486 <= slot_26_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_487 <= slot_27_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_488 <= slot_27_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_489 <= slot_27_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_490 <= slot_27_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_491 <= slot_27_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_492 <= slot_28_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_493 <= slot_28_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_494 <= slot_28_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_495 <= slot_28_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_496 <= slot_28_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_497 <= slot_29_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_498 <= slot_29_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_499 <= slot_29_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_500 <= slot_29_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_501 <= slot_29_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_502 <= slot_30_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_503 <= slot_30_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_504 <= slot_30_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_505 <= slot_30_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_506 <= slot_30_out_c2v_4;
                    if (layer_idx == 2'd2) c2v_reg_507 <= slot_31_out_c2v_0;
                    if (layer_idx == 2'd2) c2v_reg_508 <= slot_31_out_c2v_1;
                    if (layer_idx == 2'd2) c2v_reg_509 <= slot_31_out_c2v_2;
                    if (layer_idx == 2'd2) c2v_reg_510 <= slot_31_out_c2v_3;
                    if (layer_idx == 2'd2) c2v_reg_511 <= slot_31_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_512 <= slot_0_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_513 <= slot_0_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_514 <= slot_0_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_515 <= slot_0_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_516 <= slot_0_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_517 <= slot_0_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_518 <= slot_1_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_519 <= slot_1_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_520 <= slot_1_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_521 <= slot_1_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_522 <= slot_1_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_523 <= slot_1_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_524 <= slot_2_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_525 <= slot_2_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_526 <= slot_2_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_527 <= slot_2_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_528 <= slot_2_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_529 <= slot_2_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_530 <= slot_3_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_531 <= slot_3_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_532 <= slot_3_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_533 <= slot_3_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_534 <= slot_3_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_535 <= slot_3_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_536 <= slot_4_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_537 <= slot_4_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_538 <= slot_4_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_539 <= slot_4_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_540 <= slot_4_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_541 <= slot_4_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_542 <= slot_5_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_543 <= slot_5_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_544 <= slot_5_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_545 <= slot_5_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_546 <= slot_5_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_547 <= slot_5_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_548 <= slot_6_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_549 <= slot_6_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_550 <= slot_6_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_551 <= slot_6_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_552 <= slot_6_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_553 <= slot_6_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_554 <= slot_7_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_555 <= slot_7_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_556 <= slot_7_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_557 <= slot_7_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_558 <= slot_7_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_559 <= slot_7_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_560 <= slot_8_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_561 <= slot_8_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_562 <= slot_8_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_563 <= slot_8_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_564 <= slot_8_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_565 <= slot_8_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_566 <= slot_9_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_567 <= slot_9_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_568 <= slot_9_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_569 <= slot_9_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_570 <= slot_9_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_571 <= slot_9_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_572 <= slot_10_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_573 <= slot_10_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_574 <= slot_10_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_575 <= slot_10_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_576 <= slot_10_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_577 <= slot_10_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_578 <= slot_11_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_579 <= slot_11_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_580 <= slot_11_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_581 <= slot_11_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_582 <= slot_11_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_583 <= slot_11_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_584 <= slot_12_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_585 <= slot_12_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_586 <= slot_12_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_587 <= slot_12_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_588 <= slot_12_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_589 <= slot_12_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_590 <= slot_13_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_591 <= slot_13_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_592 <= slot_13_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_593 <= slot_13_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_594 <= slot_13_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_595 <= slot_13_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_596 <= slot_14_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_597 <= slot_14_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_598 <= slot_14_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_599 <= slot_14_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_600 <= slot_14_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_601 <= slot_14_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_602 <= slot_15_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_603 <= slot_15_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_604 <= slot_15_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_605 <= slot_15_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_606 <= slot_15_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_607 <= slot_15_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_608 <= slot_16_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_609 <= slot_16_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_610 <= slot_16_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_611 <= slot_16_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_612 <= slot_16_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_613 <= slot_16_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_614 <= slot_17_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_615 <= slot_17_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_616 <= slot_17_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_617 <= slot_17_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_618 <= slot_17_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_619 <= slot_17_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_620 <= slot_18_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_621 <= slot_18_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_622 <= slot_18_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_623 <= slot_18_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_624 <= slot_18_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_625 <= slot_18_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_626 <= slot_19_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_627 <= slot_19_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_628 <= slot_19_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_629 <= slot_19_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_630 <= slot_19_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_631 <= slot_19_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_632 <= slot_20_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_633 <= slot_20_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_634 <= slot_20_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_635 <= slot_20_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_636 <= slot_20_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_637 <= slot_20_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_638 <= slot_21_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_639 <= slot_21_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_640 <= slot_21_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_641 <= slot_21_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_642 <= slot_21_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_643 <= slot_21_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_644 <= slot_22_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_645 <= slot_22_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_646 <= slot_22_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_647 <= slot_22_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_648 <= slot_22_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_649 <= slot_22_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_650 <= slot_23_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_651 <= slot_23_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_652 <= slot_23_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_653 <= slot_23_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_654 <= slot_23_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_655 <= slot_23_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_656 <= slot_24_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_657 <= slot_24_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_658 <= slot_24_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_659 <= slot_24_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_660 <= slot_24_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_661 <= slot_24_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_662 <= slot_25_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_663 <= slot_25_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_664 <= slot_25_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_665 <= slot_25_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_666 <= slot_25_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_667 <= slot_25_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_668 <= slot_26_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_669 <= slot_26_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_670 <= slot_26_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_671 <= slot_26_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_672 <= slot_26_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_673 <= slot_26_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_674 <= slot_27_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_675 <= slot_27_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_676 <= slot_27_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_677 <= slot_27_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_678 <= slot_27_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_679 <= slot_27_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_680 <= slot_28_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_681 <= slot_28_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_682 <= slot_28_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_683 <= slot_28_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_684 <= slot_28_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_685 <= slot_28_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_686 <= slot_29_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_687 <= slot_29_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_688 <= slot_29_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_689 <= slot_29_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_690 <= slot_29_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_691 <= slot_29_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_692 <= slot_30_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_693 <= slot_30_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_694 <= slot_30_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_695 <= slot_30_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_696 <= slot_30_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_697 <= slot_30_out_c2v_5;
                    if (layer_idx == 2'd3) c2v_reg_698 <= slot_31_out_c2v_0;
                    if (layer_idx == 2'd3) c2v_reg_699 <= slot_31_out_c2v_1;
                    if (layer_idx == 2'd3) c2v_reg_700 <= slot_31_out_c2v_2;
                    if (layer_idx == 2'd3) c2v_reg_701 <= slot_31_out_c2v_3;
                    if (layer_idx == 2'd3) c2v_reg_702 <= slot_31_out_c2v_4;
                    if (layer_idx == 2'd3) c2v_reg_703 <= slot_31_out_c2v_5;
                    if (!next_has_error) begin
                        codeword_out <= 256'b0;
                        if ((diff_weight >= 9'd1) && (diff_weight <= T_ACCEPT)) begin
                            data_out        <= next_hard[127:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b1;
                        end else begin
                            data_out        <= rx_reg[127:0];
                            error_detected  <= 1'b1;
                            error_corrected <= 1'b0;
                        end
                        valid_out <= 1'b1;
                        state     <= S_IDLE;
                    end else if ((layer_idx == MAX_LAYER) && (sweep_idx == MAX_SWEEP)) begin
                        codeword_out    <= 256'b0;
                        data_out        <= rx_reg[127:0];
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
