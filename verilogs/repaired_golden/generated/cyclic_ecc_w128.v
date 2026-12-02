// Repaired Shortened Cyclic Code codec for DATA_WIDTH=128 (CRC-32C Castagnoli: N=160, r=32, g=0x11edc6f41, t=2, d_min>=6)
// Architecture: Combinational GF(2)[x] XOR Encoder + Meggitt Right-Shift Error-Trapping FSM
// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py

module cyclic_ecc_w128 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [127:0]    data_in,
    input  wire [159:0]    codeword_in,
    output reg  [159:0]    codeword_out,
    output reg  [127:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [31:0] G_SHIFTED = 32'h8f6e37a0;
    localparam S_IDLE   = 1'b0;
    localparam S_SEARCH = 1'b1;

    // Combinational Systematic Parity: (data_in << 32) mod g(x)
    wire [31:0] parity_calc;
    assign parity_calc[0] = data_in[0] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[12] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31] ^ data_in[35] ^ data_in[36] ^ data_in[37] ^ data_in[42] ^ data_in[43] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[51] ^ data_in[53] ^ data_in[54] ^ data_in[59] ^ data_in[62] ^ data_in[64] ^ data_in[65] ^ data_in[66] ^ data_in[68] ^ data_in[69] ^ data_in[70] ^ data_in[71] ^ data_in[75] ^ data_in[78] ^ data_in[79] ^ data_in[80] ^ data_in[82] ^ data_in[84] ^ data_in[87] ^ data_in[88] ^ data_in[92] ^ data_in[93] ^ data_in[100] ^ data_in[101] ^ data_in[104] ^ data_in[106] ^ data_in[108] ^ data_in[110] ^ data_in[113] ^ data_in[114] ^ data_in[117] ^ data_in[118] ^ data_in[120] ^ data_in[124] ^ data_in[125] ^ data_in[126] ^ data_in[127];
    assign parity_calc[1] = data_in[1] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[13] ^ data_in[17] ^ data_in[18] ^ data_in[19] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[31] ^ data_in[32] ^ data_in[36] ^ data_in[37] ^ data_in[38] ^ data_in[43] ^ data_in[44] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[52] ^ data_in[54] ^ data_in[55] ^ data_in[60] ^ data_in[63] ^ data_in[65] ^ data_in[66] ^ data_in[67] ^ data_in[69] ^ data_in[70] ^ data_in[71] ^ data_in[72] ^ data_in[76] ^ data_in[79] ^ data_in[80] ^ data_in[81] ^ data_in[83] ^ data_in[85] ^ data_in[88] ^ data_in[89] ^ data_in[93] ^ data_in[94] ^ data_in[101] ^ data_in[102] ^ data_in[105] ^ data_in[107] ^ data_in[109] ^ data_in[111] ^ data_in[114] ^ data_in[115] ^ data_in[118] ^ data_in[119] ^ data_in[121] ^ data_in[125] ^ data_in[126] ^ data_in[127];
    assign parity_calc[2] = data_in[2] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[14] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[32] ^ data_in[33] ^ data_in[37] ^ data_in[38] ^ data_in[39] ^ data_in[44] ^ data_in[45] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[53] ^ data_in[55] ^ data_in[56] ^ data_in[61] ^ data_in[64] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[70] ^ data_in[71] ^ data_in[72] ^ data_in[73] ^ data_in[77] ^ data_in[80] ^ data_in[81] ^ data_in[82] ^ data_in[84] ^ data_in[86] ^ data_in[89] ^ data_in[90] ^ data_in[94] ^ data_in[95] ^ data_in[102] ^ data_in[103] ^ data_in[106] ^ data_in[108] ^ data_in[110] ^ data_in[112] ^ data_in[115] ^ data_in[116] ^ data_in[119] ^ data_in[120] ^ data_in[122] ^ data_in[126] ^ data_in[127];
    assign parity_calc[3] = data_in[3] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[15] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[33] ^ data_in[34] ^ data_in[38] ^ data_in[39] ^ data_in[40] ^ data_in[45] ^ data_in[46] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[54] ^ data_in[56] ^ data_in[57] ^ data_in[62] ^ data_in[65] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[71] ^ data_in[72] ^ data_in[73] ^ data_in[74] ^ data_in[78] ^ data_in[81] ^ data_in[82] ^ data_in[83] ^ data_in[85] ^ data_in[87] ^ data_in[90] ^ data_in[91] ^ data_in[95] ^ data_in[96] ^ data_in[103] ^ data_in[104] ^ data_in[107] ^ data_in[109] ^ data_in[111] ^ data_in[113] ^ data_in[116] ^ data_in[117] ^ data_in[120] ^ data_in[121] ^ data_in[123] ^ data_in[127];
    assign parity_calc[4] = data_in[4] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[34] ^ data_in[35] ^ data_in[39] ^ data_in[40] ^ data_in[41] ^ data_in[46] ^ data_in[47] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[52] ^ data_in[55] ^ data_in[57] ^ data_in[58] ^ data_in[63] ^ data_in[66] ^ data_in[68] ^ data_in[69] ^ data_in[70] ^ data_in[72] ^ data_in[73] ^ data_in[74] ^ data_in[75] ^ data_in[79] ^ data_in[82] ^ data_in[83] ^ data_in[84] ^ data_in[86] ^ data_in[88] ^ data_in[91] ^ data_in[92] ^ data_in[96] ^ data_in[97] ^ data_in[104] ^ data_in[105] ^ data_in[108] ^ data_in[110] ^ data_in[112] ^ data_in[114] ^ data_in[117] ^ data_in[118] ^ data_in[121] ^ data_in[122] ^ data_in[124];
    assign parity_calc[5] = data_in[5] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[35] ^ data_in[36] ^ data_in[40] ^ data_in[41] ^ data_in[42] ^ data_in[47] ^ data_in[48] ^ data_in[50] ^ data_in[51] ^ data_in[52] ^ data_in[53] ^ data_in[56] ^ data_in[58] ^ data_in[59] ^ data_in[64] ^ data_in[67] ^ data_in[69] ^ data_in[70] ^ data_in[71] ^ data_in[73] ^ data_in[74] ^ data_in[75] ^ data_in[76] ^ data_in[80] ^ data_in[83] ^ data_in[84] ^ data_in[85] ^ data_in[87] ^ data_in[89] ^ data_in[92] ^ data_in[93] ^ data_in[97] ^ data_in[98] ^ data_in[105] ^ data_in[106] ^ data_in[109] ^ data_in[111] ^ data_in[113] ^ data_in[115] ^ data_in[118] ^ data_in[119] ^ data_in[122] ^ data_in[123] ^ data_in[125];
    assign parity_calc[6] = data_in[0] ^ data_in[4] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[21] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[32] ^ data_in[33] ^ data_in[34] ^ data_in[35] ^ data_in[41] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[49] ^ data_in[52] ^ data_in[57] ^ data_in[60] ^ data_in[62] ^ data_in[64] ^ data_in[66] ^ data_in[69] ^ data_in[72] ^ data_in[74] ^ data_in[76] ^ data_in[77] ^ data_in[78] ^ data_in[79] ^ data_in[80] ^ data_in[81] ^ data_in[82] ^ data_in[85] ^ data_in[86] ^ data_in[87] ^ data_in[90] ^ data_in[92] ^ data_in[94] ^ data_in[98] ^ data_in[99] ^ data_in[100] ^ data_in[101] ^ data_in[104] ^ data_in[107] ^ data_in[108] ^ data_in[112] ^ data_in[113] ^ data_in[116] ^ data_in[117] ^ data_in[118] ^ data_in[119] ^ data_in[123] ^ data_in[125] ^ data_in[127];
    assign parity_calc[7] = data_in[1] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[33] ^ data_in[34] ^ data_in[35] ^ data_in[36] ^ data_in[42] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[50] ^ data_in[53] ^ data_in[58] ^ data_in[61] ^ data_in[63] ^ data_in[65] ^ data_in[67] ^ data_in[70] ^ data_in[73] ^ data_in[75] ^ data_in[77] ^ data_in[78] ^ data_in[79] ^ data_in[80] ^ data_in[81] ^ data_in[82] ^ data_in[83] ^ data_in[86] ^ data_in[87] ^ data_in[88] ^ data_in[91] ^ data_in[93] ^ data_in[95] ^ data_in[99] ^ data_in[100] ^ data_in[101] ^ data_in[102] ^ data_in[105] ^ data_in[108] ^ data_in[109] ^ data_in[113] ^ data_in[114] ^ data_in[117] ^ data_in[118] ^ data_in[119] ^ data_in[120] ^ data_in[124] ^ data_in[126];
    assign parity_calc[8] = data_in[0] ^ data_in[2] ^ data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[15] ^ data_in[19] ^ data_in[21] ^ data_in[24] ^ data_in[25] ^ data_in[32] ^ data_in[34] ^ data_in[42] ^ data_in[45] ^ data_in[46] ^ data_in[49] ^ data_in[53] ^ data_in[65] ^ data_in[69] ^ data_in[70] ^ data_in[74] ^ data_in[75] ^ data_in[76] ^ data_in[81] ^ data_in[83] ^ data_in[89] ^ data_in[93] ^ data_in[94] ^ data_in[96] ^ data_in[102] ^ data_in[103] ^ data_in[104] ^ data_in[108] ^ data_in[109] ^ data_in[113] ^ data_in[115] ^ data_in[117] ^ data_in[119] ^ data_in[121] ^ data_in[124] ^ data_in[126];
    assign parity_calc[9] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[14] ^ data_in[17] ^ data_in[18] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31] ^ data_in[33] ^ data_in[36] ^ data_in[37] ^ data_in[42] ^ data_in[45] ^ data_in[48] ^ data_in[50] ^ data_in[51] ^ data_in[53] ^ data_in[59] ^ data_in[62] ^ data_in[64] ^ data_in[65] ^ data_in[68] ^ data_in[69] ^ data_in[76] ^ data_in[77] ^ data_in[78] ^ data_in[79] ^ data_in[80] ^ data_in[87] ^ data_in[88] ^ data_in[90] ^ data_in[92] ^ data_in[93] ^ data_in[94] ^ data_in[95] ^ data_in[97] ^ data_in[100] ^ data_in[101] ^ data_in[103] ^ data_in[105] ^ data_in[106] ^ data_in[108] ^ data_in[109] ^ data_in[113] ^ data_in[116] ^ data_in[117] ^ data_in[122] ^ data_in[124] ^ data_in[126];
    assign parity_calc[10] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[6] ^ data_in[7] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[19] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[32] ^ data_in[34] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[42] ^ data_in[45] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[52] ^ data_in[53] ^ data_in[59] ^ data_in[60] ^ data_in[62] ^ data_in[63] ^ data_in[64] ^ data_in[68] ^ data_in[71] ^ data_in[75] ^ data_in[77] ^ data_in[81] ^ data_in[82] ^ data_in[84] ^ data_in[87] ^ data_in[89] ^ data_in[91] ^ data_in[92] ^ data_in[94] ^ data_in[95] ^ data_in[96] ^ data_in[98] ^ data_in[100] ^ data_in[102] ^ data_in[107] ^ data_in[108] ^ data_in[109] ^ data_in[113] ^ data_in[120] ^ data_in[123] ^ data_in[124] ^ data_in[126];
    assign parity_calc[11] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[12] ^ data_in[20] ^ data_in[21] ^ data_in[33] ^ data_in[39] ^ data_in[42] ^ data_in[45] ^ data_in[47] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[59] ^ data_in[60] ^ data_in[61] ^ data_in[62] ^ data_in[63] ^ data_in[66] ^ data_in[68] ^ data_in[70] ^ data_in[71] ^ data_in[72] ^ data_in[75] ^ data_in[76] ^ data_in[79] ^ data_in[80] ^ data_in[83] ^ data_in[84] ^ data_in[85] ^ data_in[87] ^ data_in[90] ^ data_in[95] ^ data_in[96] ^ data_in[97] ^ data_in[99] ^ data_in[100] ^ data_in[103] ^ data_in[104] ^ data_in[106] ^ data_in[109] ^ data_in[113] ^ data_in[117] ^ data_in[118] ^ data_in[120] ^ data_in[121] ^ data_in[126];
    assign parity_calc[12] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[13] ^ data_in[21] ^ data_in[22] ^ data_in[34] ^ data_in[40] ^ data_in[43] ^ data_in[46] ^ data_in[48] ^ data_in[50] ^ data_in[51] ^ data_in[52] ^ data_in[60] ^ data_in[61] ^ data_in[62] ^ data_in[63] ^ data_in[64] ^ data_in[67] ^ data_in[69] ^ data_in[71] ^ data_in[72] ^ data_in[73] ^ data_in[76] ^ data_in[77] ^ data_in[80] ^ data_in[81] ^ data_in[84] ^ data_in[85] ^ data_in[86] ^ data_in[88] ^ data_in[91] ^ data_in[96] ^ data_in[97] ^ data_in[98] ^ data_in[100] ^ data_in[101] ^ data_in[104] ^ data_in[105] ^ data_in[107] ^ data_in[110] ^ data_in[114] ^ data_in[118] ^ data_in[119] ^ data_in[121] ^ data_in[122] ^ data_in[127];
    assign parity_calc[13] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[14] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31] ^ data_in[36] ^ data_in[37] ^ data_in[41] ^ data_in[42] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[48] ^ data_in[49] ^ data_in[52] ^ data_in[54] ^ data_in[59] ^ data_in[61] ^ data_in[63] ^ data_in[66] ^ data_in[69] ^ data_in[71] ^ data_in[72] ^ data_in[73] ^ data_in[74] ^ data_in[75] ^ data_in[77] ^ data_in[79] ^ data_in[80] ^ data_in[81] ^ data_in[84] ^ data_in[85] ^ data_in[86] ^ data_in[88] ^ data_in[89] ^ data_in[93] ^ data_in[97] ^ data_in[98] ^ data_in[99] ^ data_in[100] ^ data_in[102] ^ data_in[104] ^ data_in[105] ^ data_in[110] ^ data_in[111] ^ data_in[113] ^ data_in[114] ^ data_in[115] ^ data_in[117] ^ data_in[118] ^ data_in[119] ^ data_in[122] ^ data_in[123] ^ data_in[124] ^ data_in[125] ^ data_in[126] ^ data_in[127];
    assign parity_calc[14] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[13] ^ data_in[15] ^ data_in[16] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[29] ^ data_in[30] ^ data_in[32] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[44] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[54] ^ data_in[55] ^ data_in[59] ^ data_in[60] ^ data_in[65] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[71] ^ data_in[72] ^ data_in[73] ^ data_in[74] ^ data_in[76] ^ data_in[79] ^ data_in[81] ^ data_in[84] ^ data_in[85] ^ data_in[86] ^ data_in[88] ^ data_in[89] ^ data_in[90] ^ data_in[92] ^ data_in[93] ^ data_in[94] ^ data_in[98] ^ data_in[99] ^ data_in[103] ^ data_in[104] ^ data_in[105] ^ data_in[108] ^ data_in[110] ^ data_in[111] ^ data_in[112] ^ data_in[113] ^ data_in[115] ^ data_in[116] ^ data_in[117] ^ data_in[119] ^ data_in[123];
    assign parity_calc[15] = data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[14] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[26] ^ data_in[30] ^ data_in[31] ^ data_in[33] ^ data_in[36] ^ data_in[37] ^ data_in[39] ^ data_in[45] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[52] ^ data_in[55] ^ data_in[56] ^ data_in[60] ^ data_in[61] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[70] ^ data_in[72] ^ data_in[73] ^ data_in[74] ^ data_in[75] ^ data_in[77] ^ data_in[80] ^ data_in[82] ^ data_in[85] ^ data_in[86] ^ data_in[87] ^ data_in[89] ^ data_in[90] ^ data_in[91] ^ data_in[93] ^ data_in[94] ^ data_in[95] ^ data_in[99] ^ data_in[100] ^ data_in[104] ^ data_in[105] ^ data_in[106] ^ data_in[109] ^ data_in[111] ^ data_in[112] ^ data_in[113] ^ data_in[114] ^ data_in[116] ^ data_in[117] ^ data_in[118] ^ data_in[120] ^ data_in[124];
    assign parity_calc[16] = data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[15] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[23] ^ data_in[24] ^ data_in[27] ^ data_in[31] ^ data_in[32] ^ data_in[34] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[46] ^ data_in[50] ^ data_in[51] ^ data_in[52] ^ data_in[53] ^ data_in[56] ^ data_in[57] ^ data_in[61] ^ data_in[62] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[70] ^ data_in[71] ^ data_in[73] ^ data_in[74] ^ data_in[75] ^ data_in[76] ^ data_in[78] ^ data_in[81] ^ data_in[83] ^ data_in[86] ^ data_in[87] ^ data_in[88] ^ data_in[90] ^ data_in[91] ^ data_in[92] ^ data_in[94] ^ data_in[95] ^ data_in[96] ^ data_in[100] ^ data_in[101] ^ data_in[105] ^ data_in[106] ^ data_in[107] ^ data_in[110] ^ data_in[112] ^ data_in[113] ^ data_in[114] ^ data_in[115] ^ data_in[117] ^ data_in[118] ^ data_in[119] ^ data_in[121] ^ data_in[125];
    assign parity_calc[17] = data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[28] ^ data_in[32] ^ data_in[33] ^ data_in[35] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[47] ^ data_in[51] ^ data_in[52] ^ data_in[53] ^ data_in[54] ^ data_in[57] ^ data_in[58] ^ data_in[62] ^ data_in[63] ^ data_in[68] ^ data_in[69] ^ data_in[70] ^ data_in[71] ^ data_in[72] ^ data_in[74] ^ data_in[75] ^ data_in[76] ^ data_in[77] ^ data_in[79] ^ data_in[82] ^ data_in[84] ^ data_in[87] ^ data_in[88] ^ data_in[89] ^ data_in[91] ^ data_in[92] ^ data_in[93] ^ data_in[95] ^ data_in[96] ^ data_in[97] ^ data_in[101] ^ data_in[102] ^ data_in[106] ^ data_in[107] ^ data_in[108] ^ data_in[111] ^ data_in[113] ^ data_in[114] ^ data_in[115] ^ data_in[116] ^ data_in[118] ^ data_in[119] ^ data_in[120] ^ data_in[122] ^ data_in[126];
    assign parity_calc[18] = data_in[0] ^ data_in[6] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[14] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[33] ^ data_in[34] ^ data_in[35] ^ data_in[37] ^ data_in[39] ^ data_in[40] ^ data_in[43] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[51] ^ data_in[52] ^ data_in[55] ^ data_in[58] ^ data_in[62] ^ data_in[63] ^ data_in[65] ^ data_in[66] ^ data_in[68] ^ data_in[72] ^ data_in[73] ^ data_in[76] ^ data_in[77] ^ data_in[79] ^ data_in[82] ^ data_in[83] ^ data_in[84] ^ data_in[85] ^ data_in[87] ^ data_in[89] ^ data_in[90] ^ data_in[94] ^ data_in[96] ^ data_in[97] ^ data_in[98] ^ data_in[100] ^ data_in[101] ^ data_in[102] ^ data_in[103] ^ data_in[104] ^ data_in[106] ^ data_in[107] ^ data_in[109] ^ data_in[110] ^ data_in[112] ^ data_in[113] ^ data_in[115] ^ data_in[116] ^ data_in[118] ^ data_in[119] ^ data_in[121] ^ data_in[123] ^ data_in[124] ^ data_in[125] ^ data_in[126];
    assign parity_calc[19] = data_in[0] ^ data_in[1] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[11] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[32] ^ data_in[34] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[41] ^ data_in[42] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[51] ^ data_in[52] ^ data_in[54] ^ data_in[56] ^ data_in[62] ^ data_in[63] ^ data_in[65] ^ data_in[67] ^ data_in[68] ^ data_in[70] ^ data_in[71] ^ data_in[73] ^ data_in[74] ^ data_in[75] ^ data_in[77] ^ data_in[79] ^ data_in[82] ^ data_in[83] ^ data_in[85] ^ data_in[86] ^ data_in[87] ^ data_in[90] ^ data_in[91] ^ data_in[92] ^ data_in[93] ^ data_in[95] ^ data_in[97] ^ data_in[98] ^ data_in[99] ^ data_in[100] ^ data_in[102] ^ data_in[103] ^ data_in[105] ^ data_in[106] ^ data_in[107] ^ data_in[111] ^ data_in[116] ^ data_in[118] ^ data_in[119] ^ data_in[122];
    assign parity_calc[20] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[8] ^ data_in[15] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[24] ^ data_in[25] ^ data_in[31] ^ data_in[33] ^ data_in[36] ^ data_in[37] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[44] ^ data_in[47] ^ data_in[48] ^ data_in[51] ^ data_in[52] ^ data_in[54] ^ data_in[55] ^ data_in[57] ^ data_in[59] ^ data_in[62] ^ data_in[63] ^ data_in[65] ^ data_in[70] ^ data_in[72] ^ data_in[74] ^ data_in[76] ^ data_in[79] ^ data_in[82] ^ data_in[83] ^ data_in[86] ^ data_in[91] ^ data_in[94] ^ data_in[96] ^ data_in[98] ^ data_in[99] ^ data_in[103] ^ data_in[107] ^ data_in[110] ^ data_in[112] ^ data_in[113] ^ data_in[114] ^ data_in[118] ^ data_in[119] ^ data_in[123] ^ data_in[124] ^ data_in[125] ^ data_in[126] ^ data_in[127];
    assign parity_calc[21] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[9] ^ data_in[16] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[25] ^ data_in[26] ^ data_in[32] ^ data_in[34] ^ data_in[37] ^ data_in[38] ^ data_in[39] ^ data_in[40] ^ data_in[42] ^ data_in[45] ^ data_in[48] ^ data_in[49] ^ data_in[52] ^ data_in[53] ^ data_in[55] ^ data_in[56] ^ data_in[58] ^ data_in[60] ^ data_in[63] ^ data_in[64] ^ data_in[66] ^ data_in[71] ^ data_in[73] ^ data_in[75] ^ data_in[77] ^ data_in[80] ^ data_in[83] ^ data_in[84] ^ data_in[87] ^ data_in[92] ^ data_in[95] ^ data_in[97] ^ data_in[99] ^ data_in[100] ^ data_in[104] ^ data_in[108] ^ data_in[111] ^ data_in[113] ^ data_in[114] ^ data_in[115] ^ data_in[119] ^ data_in[120] ^ data_in[124] ^ data_in[125] ^ data_in[126] ^ data_in[127];
    assign parity_calc[22] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[12] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[28] ^ data_in[30] ^ data_in[31] ^ data_in[33] ^ data_in[36] ^ data_in[37] ^ data_in[38] ^ data_in[39] ^ data_in[40] ^ data_in[41] ^ data_in[42] ^ data_in[45] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[56] ^ data_in[57] ^ data_in[61] ^ data_in[62] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[70] ^ data_in[71] ^ data_in[72] ^ data_in[74] ^ data_in[75] ^ data_in[76] ^ data_in[79] ^ data_in[80] ^ data_in[81] ^ data_in[82] ^ data_in[85] ^ data_in[87] ^ data_in[92] ^ data_in[96] ^ data_in[98] ^ data_in[104] ^ data_in[105] ^ data_in[106] ^ data_in[108] ^ data_in[109] ^ data_in[110] ^ data_in[112] ^ data_in[113] ^ data_in[115] ^ data_in[116] ^ data_in[117] ^ data_in[118] ^ data_in[121] ^ data_in[124];
    assign parity_calc[23] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[32] ^ data_in[34] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[39] ^ data_in[40] ^ data_in[41] ^ data_in[45] ^ data_in[47] ^ data_in[49] ^ data_in[50] ^ data_in[52] ^ data_in[53] ^ data_in[54] ^ data_in[57] ^ data_in[58] ^ data_in[59] ^ data_in[63] ^ data_in[64] ^ data_in[65] ^ data_in[66] ^ data_in[67] ^ data_in[72] ^ data_in[73] ^ data_in[76] ^ data_in[77] ^ data_in[78] ^ data_in[79] ^ data_in[81] ^ data_in[83] ^ data_in[84] ^ data_in[86] ^ data_in[87] ^ data_in[92] ^ data_in[97] ^ data_in[99] ^ data_in[100] ^ data_in[101] ^ data_in[104] ^ data_in[105] ^ data_in[107] ^ data_in[108] ^ data_in[109] ^ data_in[111] ^ data_in[116] ^ data_in[119] ^ data_in[120] ^ data_in[122] ^ data_in[124] ^ data_in[126] ^ data_in[127];
    assign parity_calc[24] = data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[20] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[33] ^ data_in[35] ^ data_in[36] ^ data_in[37] ^ data_in[39] ^ data_in[40] ^ data_in[41] ^ data_in[42] ^ data_in[46] ^ data_in[48] ^ data_in[50] ^ data_in[51] ^ data_in[53] ^ data_in[54] ^ data_in[55] ^ data_in[58] ^ data_in[59] ^ data_in[60] ^ data_in[64] ^ data_in[65] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[73] ^ data_in[74] ^ data_in[77] ^ data_in[78] ^ data_in[79] ^ data_in[80] ^ data_in[82] ^ data_in[84] ^ data_in[85] ^ data_in[87] ^ data_in[88] ^ data_in[93] ^ data_in[98] ^ data_in[100] ^ data_in[101] ^ data_in[102] ^ data_in[105] ^ data_in[106] ^ data_in[108] ^ data_in[109] ^ data_in[110] ^ data_in[112] ^ data_in[117] ^ data_in[120] ^ data_in[121] ^ data_in[123] ^ data_in[125] ^ data_in[127];
    assign parity_calc[25] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[23] ^ data_in[25] ^ data_in[28] ^ data_in[29] ^ data_in[32] ^ data_in[34] ^ data_in[35] ^ data_in[38] ^ data_in[40] ^ data_in[41] ^ data_in[45] ^ data_in[46] ^ data_in[48] ^ data_in[49] ^ data_in[52] ^ data_in[53] ^ data_in[55] ^ data_in[56] ^ data_in[60] ^ data_in[61] ^ data_in[62] ^ data_in[64] ^ data_in[67] ^ data_in[70] ^ data_in[71] ^ data_in[74] ^ data_in[81] ^ data_in[82] ^ data_in[83] ^ data_in[84] ^ data_in[85] ^ data_in[86] ^ data_in[87] ^ data_in[89] ^ data_in[92] ^ data_in[93] ^ data_in[94] ^ data_in[99] ^ data_in[100] ^ data_in[102] ^ data_in[103] ^ data_in[104] ^ data_in[107] ^ data_in[108] ^ data_in[109] ^ data_in[111] ^ data_in[114] ^ data_in[117] ^ data_in[120] ^ data_in[121] ^ data_in[122] ^ data_in[125] ^ data_in[127];
    assign parity_calc[26] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[6] ^ data_in[8] ^ data_in[12] ^ data_in[14] ^ data_in[15] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[31] ^ data_in[33] ^ data_in[37] ^ data_in[39] ^ data_in[41] ^ data_in[43] ^ data_in[45] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[56] ^ data_in[57] ^ data_in[59] ^ data_in[61] ^ data_in[63] ^ data_in[64] ^ data_in[66] ^ data_in[69] ^ data_in[70] ^ data_in[72] ^ data_in[78] ^ data_in[79] ^ data_in[80] ^ data_in[83] ^ data_in[85] ^ data_in[86] ^ data_in[90] ^ data_in[92] ^ data_in[94] ^ data_in[95] ^ data_in[103] ^ data_in[105] ^ data_in[106] ^ data_in[109] ^ data_in[112] ^ data_in[113] ^ data_in[114] ^ data_in[115] ^ data_in[117] ^ data_in[120] ^ data_in[121] ^ data_in[122] ^ data_in[123] ^ data_in[124] ^ data_in[125] ^ data_in[127];
    assign parity_calc[27] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[12] ^ data_in[13] ^ data_in[15] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[23] ^ data_in[24] ^ data_in[27] ^ data_in[29] ^ data_in[31] ^ data_in[32] ^ data_in[34] ^ data_in[35] ^ data_in[36] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[52] ^ data_in[53] ^ data_in[54] ^ data_in[57] ^ data_in[58] ^ data_in[59] ^ data_in[60] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[73] ^ data_in[75] ^ data_in[78] ^ data_in[81] ^ data_in[82] ^ data_in[86] ^ data_in[88] ^ data_in[91] ^ data_in[92] ^ data_in[95] ^ data_in[96] ^ data_in[100] ^ data_in[101] ^ data_in[107] ^ data_in[108] ^ data_in[115] ^ data_in[116] ^ data_in[117] ^ data_in[120] ^ data_in[121] ^ data_in[122] ^ data_in[123] ^ data_in[127];
    assign parity_calc[28] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[42] ^ data_in[43] ^ data_in[44] ^ data_in[47] ^ data_in[49] ^ data_in[50] ^ data_in[55] ^ data_in[58] ^ data_in[60] ^ data_in[61] ^ data_in[62] ^ data_in[64] ^ data_in[65] ^ data_in[66] ^ data_in[67] ^ data_in[71] ^ data_in[74] ^ data_in[75] ^ data_in[76] ^ data_in[78] ^ data_in[80] ^ data_in[83] ^ data_in[84] ^ data_in[88] ^ data_in[89] ^ data_in[96] ^ data_in[97] ^ data_in[100] ^ data_in[102] ^ data_in[104] ^ data_in[106] ^ data_in[109] ^ data_in[110] ^ data_in[113] ^ data_in[114] ^ data_in[116] ^ data_in[120] ^ data_in[121] ^ data_in[122] ^ data_in[123] ^ data_in[125] ^ data_in[126] ^ data_in[127];
    assign parity_calc[29] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[32] ^ data_in[33] ^ data_in[34] ^ data_in[39] ^ data_in[40] ^ data_in[42] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[48] ^ data_in[50] ^ data_in[51] ^ data_in[56] ^ data_in[59] ^ data_in[61] ^ data_in[62] ^ data_in[63] ^ data_in[65] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[72] ^ data_in[75] ^ data_in[76] ^ data_in[77] ^ data_in[79] ^ data_in[81] ^ data_in[84] ^ data_in[85] ^ data_in[89] ^ data_in[90] ^ data_in[97] ^ data_in[98] ^ data_in[101] ^ data_in[103] ^ data_in[105] ^ data_in[107] ^ data_in[110] ^ data_in[111] ^ data_in[114] ^ data_in[115] ^ data_in[117] ^ data_in[121] ^ data_in[122] ^ data_in[123] ^ data_in[124] ^ data_in[126] ^ data_in[127];
    assign parity_calc[30] = data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[33] ^ data_in[34] ^ data_in[35] ^ data_in[40] ^ data_in[41] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[49] ^ data_in[51] ^ data_in[52] ^ data_in[57] ^ data_in[60] ^ data_in[62] ^ data_in[63] ^ data_in[64] ^ data_in[66] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[73] ^ data_in[76] ^ data_in[77] ^ data_in[78] ^ data_in[80] ^ data_in[82] ^ data_in[85] ^ data_in[86] ^ data_in[90] ^ data_in[91] ^ data_in[98] ^ data_in[99] ^ data_in[102] ^ data_in[104] ^ data_in[106] ^ data_in[108] ^ data_in[111] ^ data_in[112] ^ data_in[115] ^ data_in[116] ^ data_in[118] ^ data_in[122] ^ data_in[123] ^ data_in[124] ^ data_in[125] ^ data_in[127];
    assign parity_calc[31] = data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[34] ^ data_in[35] ^ data_in[36] ^ data_in[41] ^ data_in[42] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[50] ^ data_in[52] ^ data_in[53] ^ data_in[58] ^ data_in[61] ^ data_in[63] ^ data_in[64] ^ data_in[65] ^ data_in[67] ^ data_in[68] ^ data_in[69] ^ data_in[70] ^ data_in[74] ^ data_in[77] ^ data_in[78] ^ data_in[79] ^ data_in[81] ^ data_in[83] ^ data_in[86] ^ data_in[87] ^ data_in[91] ^ data_in[92] ^ data_in[99] ^ data_in[100] ^ data_in[103] ^ data_in[105] ^ data_in[107] ^ data_in[109] ^ data_in[112] ^ data_in[113] ^ data_in[116] ^ data_in[117] ^ data_in[119] ^ data_in[123] ^ data_in[124] ^ data_in[125] ^ data_in[126];

    // Combinational Syndrome: S(x) = codeword_in mod g(x)
    wire [127:0] data_rx_wire = codeword_in[159:32];
    wire [31:0] par_rx_wire = codeword_in[31:0];
    wire [31:0] rx_syndrome_comb;
    assign rx_syndrome_comb[0] = data_rx_wire[0] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[12] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[51] ^ data_rx_wire[53] ^ data_rx_wire[54] ^ data_rx_wire[59] ^ data_rx_wire[62] ^ data_rx_wire[64] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[75] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[82] ^ data_rx_wire[84] ^ data_rx_wire[87] ^ data_rx_wire[88] ^ data_rx_wire[92] ^ data_rx_wire[93] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[104] ^ data_rx_wire[106] ^ data_rx_wire[108] ^ data_rx_wire[110] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[120] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[0];
    assign rx_syndrome_comb[1] = data_rx_wire[1] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[13] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[52] ^ data_rx_wire[54] ^ data_rx_wire[55] ^ data_rx_wire[60] ^ data_rx_wire[63] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[76] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[81] ^ data_rx_wire[83] ^ data_rx_wire[85] ^ data_rx_wire[88] ^ data_rx_wire[89] ^ data_rx_wire[93] ^ data_rx_wire[94] ^ data_rx_wire[101] ^ data_rx_wire[102] ^ data_rx_wire[105] ^ data_rx_wire[107] ^ data_rx_wire[109] ^ data_rx_wire[111] ^ data_rx_wire[114] ^ data_rx_wire[115] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[121] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[1];
    assign rx_syndrome_comb[2] = data_rx_wire[2] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[53] ^ data_rx_wire[55] ^ data_rx_wire[56] ^ data_rx_wire[61] ^ data_rx_wire[64] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[77] ^ data_rx_wire[80] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[84] ^ data_rx_wire[86] ^ data_rx_wire[89] ^ data_rx_wire[90] ^ data_rx_wire[94] ^ data_rx_wire[95] ^ data_rx_wire[102] ^ data_rx_wire[103] ^ data_rx_wire[106] ^ data_rx_wire[108] ^ data_rx_wire[110] ^ data_rx_wire[112] ^ data_rx_wire[115] ^ data_rx_wire[116] ^ data_rx_wire[119] ^ data_rx_wire[120] ^ data_rx_wire[122] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[2];
    assign rx_syndrome_comb[3] = data_rx_wire[3] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[15] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[54] ^ data_rx_wire[56] ^ data_rx_wire[57] ^ data_rx_wire[62] ^ data_rx_wire[65] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[78] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[83] ^ data_rx_wire[85] ^ data_rx_wire[87] ^ data_rx_wire[90] ^ data_rx_wire[91] ^ data_rx_wire[95] ^ data_rx_wire[96] ^ data_rx_wire[103] ^ data_rx_wire[104] ^ data_rx_wire[107] ^ data_rx_wire[109] ^ data_rx_wire[111] ^ data_rx_wire[113] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[120] ^ data_rx_wire[121] ^ data_rx_wire[123] ^ data_rx_wire[127] ^ par_rx_wire[3];
    assign rx_syndrome_comb[4] = data_rx_wire[4] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[16] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[55] ^ data_rx_wire[57] ^ data_rx_wire[58] ^ data_rx_wire[63] ^ data_rx_wire[66] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[79] ^ data_rx_wire[82] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[86] ^ data_rx_wire[88] ^ data_rx_wire[91] ^ data_rx_wire[92] ^ data_rx_wire[96] ^ data_rx_wire[97] ^ data_rx_wire[104] ^ data_rx_wire[105] ^ data_rx_wire[108] ^ data_rx_wire[110] ^ data_rx_wire[112] ^ data_rx_wire[114] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[121] ^ data_rx_wire[122] ^ data_rx_wire[124] ^ par_rx_wire[4];
    assign rx_syndrome_comb[5] = data_rx_wire[5] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[56] ^ data_rx_wire[58] ^ data_rx_wire[59] ^ data_rx_wire[64] ^ data_rx_wire[67] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[80] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[87] ^ data_rx_wire[89] ^ data_rx_wire[92] ^ data_rx_wire[93] ^ data_rx_wire[97] ^ data_rx_wire[98] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[109] ^ data_rx_wire[111] ^ data_rx_wire[113] ^ data_rx_wire[115] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[122] ^ data_rx_wire[123] ^ data_rx_wire[125] ^ par_rx_wire[5];
    assign rx_syndrome_comb[6] = data_rx_wire[0] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[41] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[49] ^ data_rx_wire[52] ^ data_rx_wire[57] ^ data_rx_wire[60] ^ data_rx_wire[62] ^ data_rx_wire[64] ^ data_rx_wire[66] ^ data_rx_wire[69] ^ data_rx_wire[72] ^ data_rx_wire[74] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[90] ^ data_rx_wire[92] ^ data_rx_wire[94] ^ data_rx_wire[98] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[104] ^ data_rx_wire[107] ^ data_rx_wire[108] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[123] ^ data_rx_wire[125] ^ data_rx_wire[127] ^ par_rx_wire[6];
    assign rx_syndrome_comb[7] = data_rx_wire[1] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[42] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[50] ^ data_rx_wire[53] ^ data_rx_wire[58] ^ data_rx_wire[61] ^ data_rx_wire[63] ^ data_rx_wire[65] ^ data_rx_wire[67] ^ data_rx_wire[70] ^ data_rx_wire[73] ^ data_rx_wire[75] ^ data_rx_wire[77] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[83] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[88] ^ data_rx_wire[91] ^ data_rx_wire[93] ^ data_rx_wire[95] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[102] ^ data_rx_wire[105] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[120] ^ data_rx_wire[124] ^ data_rx_wire[126] ^ par_rx_wire[7];
    assign rx_syndrome_comb[8] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[42] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[49] ^ data_rx_wire[53] ^ data_rx_wire[65] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[81] ^ data_rx_wire[83] ^ data_rx_wire[89] ^ data_rx_wire[93] ^ data_rx_wire[94] ^ data_rx_wire[96] ^ data_rx_wire[102] ^ data_rx_wire[103] ^ data_rx_wire[104] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[113] ^ data_rx_wire[115] ^ data_rx_wire[117] ^ data_rx_wire[119] ^ data_rx_wire[121] ^ data_rx_wire[124] ^ data_rx_wire[126] ^ par_rx_wire[8];
    assign rx_syndrome_comb[9] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[42] ^ data_rx_wire[45] ^ data_rx_wire[48] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[53] ^ data_rx_wire[59] ^ data_rx_wire[62] ^ data_rx_wire[64] ^ data_rx_wire[65] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[87] ^ data_rx_wire[88] ^ data_rx_wire[90] ^ data_rx_wire[92] ^ data_rx_wire[93] ^ data_rx_wire[94] ^ data_rx_wire[95] ^ data_rx_wire[97] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[103] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[113] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[122] ^ data_rx_wire[124] ^ data_rx_wire[126] ^ par_rx_wire[9];
    assign rx_syndrome_comb[10] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[19] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[38] ^ data_rx_wire[42] ^ data_rx_wire[45] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[59] ^ data_rx_wire[60] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[64] ^ data_rx_wire[68] ^ data_rx_wire[71] ^ data_rx_wire[75] ^ data_rx_wire[77] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[84] ^ data_rx_wire[87] ^ data_rx_wire[89] ^ data_rx_wire[91] ^ data_rx_wire[92] ^ data_rx_wire[94] ^ data_rx_wire[95] ^ data_rx_wire[96] ^ data_rx_wire[98] ^ data_rx_wire[100] ^ data_rx_wire[102] ^ data_rx_wire[107] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[113] ^ data_rx_wire[120] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[126] ^ par_rx_wire[10];
    assign rx_syndrome_comb[11] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[9] ^ data_rx_wire[12] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[33] ^ data_rx_wire[39] ^ data_rx_wire[42] ^ data_rx_wire[45] ^ data_rx_wire[47] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[59] ^ data_rx_wire[60] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[66] ^ data_rx_wire[68] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[87] ^ data_rx_wire[90] ^ data_rx_wire[95] ^ data_rx_wire[96] ^ data_rx_wire[97] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[103] ^ data_rx_wire[104] ^ data_rx_wire[106] ^ data_rx_wire[109] ^ data_rx_wire[113] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[120] ^ data_rx_wire[121] ^ data_rx_wire[126] ^ par_rx_wire[11];
    assign rx_syndrome_comb[12] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[13] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[34] ^ data_rx_wire[40] ^ data_rx_wire[43] ^ data_rx_wire[46] ^ data_rx_wire[48] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[60] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[64] ^ data_rx_wire[67] ^ data_rx_wire[69] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[80] ^ data_rx_wire[81] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[88] ^ data_rx_wire[91] ^ data_rx_wire[96] ^ data_rx_wire[97] ^ data_rx_wire[98] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[104] ^ data_rx_wire[105] ^ data_rx_wire[107] ^ data_rx_wire[110] ^ data_rx_wire[114] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[121] ^ data_rx_wire[122] ^ data_rx_wire[127] ^ par_rx_wire[12];
    assign rx_syndrome_comb[13] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[52] ^ data_rx_wire[54] ^ data_rx_wire[59] ^ data_rx_wire[61] ^ data_rx_wire[63] ^ data_rx_wire[66] ^ data_rx_wire[69] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[77] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[81] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[88] ^ data_rx_wire[89] ^ data_rx_wire[93] ^ data_rx_wire[97] ^ data_rx_wire[98] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[102] ^ data_rx_wire[104] ^ data_rx_wire[105] ^ data_rx_wire[110] ^ data_rx_wire[111] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[115] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[122] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[13];
    assign rx_syndrome_comb[14] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[25] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[32] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[38] ^ data_rx_wire[44] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[54] ^ data_rx_wire[55] ^ data_rx_wire[59] ^ data_rx_wire[60] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[76] ^ data_rx_wire[79] ^ data_rx_wire[81] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[88] ^ data_rx_wire[89] ^ data_rx_wire[90] ^ data_rx_wire[92] ^ data_rx_wire[93] ^ data_rx_wire[94] ^ data_rx_wire[98] ^ data_rx_wire[99] ^ data_rx_wire[103] ^ data_rx_wire[104] ^ data_rx_wire[105] ^ data_rx_wire[108] ^ data_rx_wire[110] ^ data_rx_wire[111] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[115] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[119] ^ data_rx_wire[123] ^ par_rx_wire[14];
    assign rx_syndrome_comb[15] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[26] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[39] ^ data_rx_wire[45] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[55] ^ data_rx_wire[56] ^ data_rx_wire[60] ^ data_rx_wire[61] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[77] ^ data_rx_wire[80] ^ data_rx_wire[82] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[89] ^ data_rx_wire[90] ^ data_rx_wire[91] ^ data_rx_wire[93] ^ data_rx_wire[94] ^ data_rx_wire[95] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[104] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[109] ^ data_rx_wire[111] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[120] ^ data_rx_wire[124] ^ par_rx_wire[15];
    assign rx_syndrome_comb[16] = data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[15] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[27] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[40] ^ data_rx_wire[46] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[56] ^ data_rx_wire[57] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[78] ^ data_rx_wire[81] ^ data_rx_wire[83] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[88] ^ data_rx_wire[90] ^ data_rx_wire[91] ^ data_rx_wire[92] ^ data_rx_wire[94] ^ data_rx_wire[95] ^ data_rx_wire[96] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[107] ^ data_rx_wire[110] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[115] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[121] ^ data_rx_wire[125] ^ par_rx_wire[16];
    assign rx_syndrome_comb[17] = data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[28] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[35] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[41] ^ data_rx_wire[47] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[54] ^ data_rx_wire[57] ^ data_rx_wire[58] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[79] ^ data_rx_wire[82] ^ data_rx_wire[84] ^ data_rx_wire[87] ^ data_rx_wire[88] ^ data_rx_wire[89] ^ data_rx_wire[91] ^ data_rx_wire[92] ^ data_rx_wire[93] ^ data_rx_wire[95] ^ data_rx_wire[96] ^ data_rx_wire[97] ^ data_rx_wire[101] ^ data_rx_wire[102] ^ data_rx_wire[106] ^ data_rx_wire[107] ^ data_rx_wire[108] ^ data_rx_wire[111] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[115] ^ data_rx_wire[116] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[120] ^ data_rx_wire[122] ^ data_rx_wire[126] ^ par_rx_wire[17];
    assign rx_syndrome_comb[18] = data_rx_wire[0] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[37] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[43] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[55] ^ data_rx_wire[58] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[68] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[79] ^ data_rx_wire[82] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[87] ^ data_rx_wire[89] ^ data_rx_wire[90] ^ data_rx_wire[94] ^ data_rx_wire[96] ^ data_rx_wire[97] ^ data_rx_wire[98] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[102] ^ data_rx_wire[103] ^ data_rx_wire[104] ^ data_rx_wire[106] ^ data_rx_wire[107] ^ data_rx_wire[109] ^ data_rx_wire[110] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[115] ^ data_rx_wire[116] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[121] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ par_rx_wire[18];
    assign rx_syndrome_comb[19] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[54] ^ data_rx_wire[56] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[65] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[77] ^ data_rx_wire[79] ^ data_rx_wire[82] ^ data_rx_wire[83] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[90] ^ data_rx_wire[91] ^ data_rx_wire[92] ^ data_rx_wire[93] ^ data_rx_wire[95] ^ data_rx_wire[97] ^ data_rx_wire[98] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[102] ^ data_rx_wire[103] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[107] ^ data_rx_wire[111] ^ data_rx_wire[116] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[122] ^ par_rx_wire[19];
    assign rx_syndrome_comb[20] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[8] ^ data_rx_wire[15] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[41] ^ data_rx_wire[44] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[54] ^ data_rx_wire[55] ^ data_rx_wire[57] ^ data_rx_wire[59] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[65] ^ data_rx_wire[70] ^ data_rx_wire[72] ^ data_rx_wire[74] ^ data_rx_wire[76] ^ data_rx_wire[79] ^ data_rx_wire[82] ^ data_rx_wire[83] ^ data_rx_wire[86] ^ data_rx_wire[91] ^ data_rx_wire[94] ^ data_rx_wire[96] ^ data_rx_wire[98] ^ data_rx_wire[99] ^ data_rx_wire[103] ^ data_rx_wire[107] ^ data_rx_wire[110] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[118] ^ data_rx_wire[119] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[20];
    assign rx_syndrome_comb[21] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[9] ^ data_rx_wire[16] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[42] ^ data_rx_wire[45] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[55] ^ data_rx_wire[56] ^ data_rx_wire[58] ^ data_rx_wire[60] ^ data_rx_wire[63] ^ data_rx_wire[64] ^ data_rx_wire[66] ^ data_rx_wire[71] ^ data_rx_wire[73] ^ data_rx_wire[75] ^ data_rx_wire[77] ^ data_rx_wire[80] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[87] ^ data_rx_wire[92] ^ data_rx_wire[95] ^ data_rx_wire[97] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[104] ^ data_rx_wire[108] ^ data_rx_wire[111] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[115] ^ data_rx_wire[119] ^ data_rx_wire[120] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[21];
    assign rx_syndrome_comb[22] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[45] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[56] ^ data_rx_wire[57] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[72] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[85] ^ data_rx_wire[87] ^ data_rx_wire[92] ^ data_rx_wire[96] ^ data_rx_wire[98] ^ data_rx_wire[104] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[110] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[115] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[118] ^ data_rx_wire[121] ^ data_rx_wire[124] ^ par_rx_wire[22];
    assign rx_syndrome_comb[23] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[45] ^ data_rx_wire[47] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[54] ^ data_rx_wire[57] ^ data_rx_wire[58] ^ data_rx_wire[59] ^ data_rx_wire[63] ^ data_rx_wire[64] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[72] ^ data_rx_wire[73] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[81] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[92] ^ data_rx_wire[97] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[104] ^ data_rx_wire[105] ^ data_rx_wire[107] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[111] ^ data_rx_wire[116] ^ data_rx_wire[119] ^ data_rx_wire[120] ^ data_rx_wire[122] ^ data_rx_wire[124] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[23];
    assign rx_syndrome_comb[24] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[46] ^ data_rx_wire[48] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[53] ^ data_rx_wire[54] ^ data_rx_wire[55] ^ data_rx_wire[58] ^ data_rx_wire[59] ^ data_rx_wire[60] ^ data_rx_wire[64] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[73] ^ data_rx_wire[74] ^ data_rx_wire[77] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[82] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[87] ^ data_rx_wire[88] ^ data_rx_wire[93] ^ data_rx_wire[98] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[102] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[110] ^ data_rx_wire[112] ^ data_rx_wire[117] ^ data_rx_wire[120] ^ data_rx_wire[121] ^ data_rx_wire[123] ^ data_rx_wire[125] ^ data_rx_wire[127] ^ par_rx_wire[24];
    assign rx_syndrome_comb[25] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[20] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[38] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[55] ^ data_rx_wire[56] ^ data_rx_wire[60] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ data_rx_wire[64] ^ data_rx_wire[67] ^ data_rx_wire[70] ^ data_rx_wire[71] ^ data_rx_wire[74] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[89] ^ data_rx_wire[92] ^ data_rx_wire[93] ^ data_rx_wire[94] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[102] ^ data_rx_wire[103] ^ data_rx_wire[104] ^ data_rx_wire[107] ^ data_rx_wire[108] ^ data_rx_wire[109] ^ data_rx_wire[111] ^ data_rx_wire[114] ^ data_rx_wire[117] ^ data_rx_wire[120] ^ data_rx_wire[121] ^ data_rx_wire[122] ^ data_rx_wire[125] ^ data_rx_wire[127] ^ par_rx_wire[25];
    assign rx_syndrome_comb[26] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[31] ^ data_rx_wire[33] ^ data_rx_wire[37] ^ data_rx_wire[39] ^ data_rx_wire[41] ^ data_rx_wire[43] ^ data_rx_wire[45] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[56] ^ data_rx_wire[57] ^ data_rx_wire[59] ^ data_rx_wire[61] ^ data_rx_wire[63] ^ data_rx_wire[64] ^ data_rx_wire[66] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[72] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[80] ^ data_rx_wire[83] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[90] ^ data_rx_wire[92] ^ data_rx_wire[94] ^ data_rx_wire[95] ^ data_rx_wire[103] ^ data_rx_wire[105] ^ data_rx_wire[106] ^ data_rx_wire[109] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[115] ^ data_rx_wire[117] ^ data_rx_wire[120] ^ data_rx_wire[121] ^ data_rx_wire[122] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[127] ^ par_rx_wire[26];
    assign rx_syndrome_comb[27] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[40] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[54] ^ data_rx_wire[57] ^ data_rx_wire[58] ^ data_rx_wire[59] ^ data_rx_wire[60] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[73] ^ data_rx_wire[75] ^ data_rx_wire[78] ^ data_rx_wire[81] ^ data_rx_wire[82] ^ data_rx_wire[86] ^ data_rx_wire[88] ^ data_rx_wire[91] ^ data_rx_wire[92] ^ data_rx_wire[95] ^ data_rx_wire[96] ^ data_rx_wire[100] ^ data_rx_wire[101] ^ data_rx_wire[107] ^ data_rx_wire[108] ^ data_rx_wire[115] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[120] ^ data_rx_wire[121] ^ data_rx_wire[122] ^ data_rx_wire[123] ^ data_rx_wire[127] ^ par_rx_wire[27];
    assign rx_syndrome_comb[28] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[8] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[47] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[55] ^ data_rx_wire[58] ^ data_rx_wire[60] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ data_rx_wire[64] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[71] ^ data_rx_wire[74] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[78] ^ data_rx_wire[80] ^ data_rx_wire[83] ^ data_rx_wire[84] ^ data_rx_wire[88] ^ data_rx_wire[89] ^ data_rx_wire[96] ^ data_rx_wire[97] ^ data_rx_wire[100] ^ data_rx_wire[102] ^ data_rx_wire[104] ^ data_rx_wire[106] ^ data_rx_wire[109] ^ data_rx_wire[110] ^ data_rx_wire[113] ^ data_rx_wire[114] ^ data_rx_wire[116] ^ data_rx_wire[120] ^ data_rx_wire[121] ^ data_rx_wire[122] ^ data_rx_wire[123] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[28];
    assign rx_syndrome_comb[29] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[9] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[18] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[48] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[56] ^ data_rx_wire[59] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[65] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[72] ^ data_rx_wire[75] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[79] ^ data_rx_wire[81] ^ data_rx_wire[84] ^ data_rx_wire[85] ^ data_rx_wire[89] ^ data_rx_wire[90] ^ data_rx_wire[97] ^ data_rx_wire[98] ^ data_rx_wire[101] ^ data_rx_wire[103] ^ data_rx_wire[105] ^ data_rx_wire[107] ^ data_rx_wire[110] ^ data_rx_wire[111] ^ data_rx_wire[114] ^ data_rx_wire[115] ^ data_rx_wire[117] ^ data_rx_wire[121] ^ data_rx_wire[122] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[126] ^ data_rx_wire[127] ^ par_rx_wire[29];
    assign rx_syndrome_comb[30] = data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[49] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[57] ^ data_rx_wire[60] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ data_rx_wire[64] ^ data_rx_wire[66] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[73] ^ data_rx_wire[76] ^ data_rx_wire[77] ^ data_rx_wire[78] ^ data_rx_wire[80] ^ data_rx_wire[82] ^ data_rx_wire[85] ^ data_rx_wire[86] ^ data_rx_wire[90] ^ data_rx_wire[91] ^ data_rx_wire[98] ^ data_rx_wire[99] ^ data_rx_wire[102] ^ data_rx_wire[104] ^ data_rx_wire[106] ^ data_rx_wire[108] ^ data_rx_wire[111] ^ data_rx_wire[112] ^ data_rx_wire[115] ^ data_rx_wire[116] ^ data_rx_wire[118] ^ data_rx_wire[122] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[127] ^ par_rx_wire[30];
    assign rx_syndrome_comb[31] = data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[50] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[58] ^ data_rx_wire[61] ^ data_rx_wire[63] ^ data_rx_wire[64] ^ data_rx_wire[65] ^ data_rx_wire[67] ^ data_rx_wire[68] ^ data_rx_wire[69] ^ data_rx_wire[70] ^ data_rx_wire[74] ^ data_rx_wire[77] ^ data_rx_wire[78] ^ data_rx_wire[79] ^ data_rx_wire[81] ^ data_rx_wire[83] ^ data_rx_wire[86] ^ data_rx_wire[87] ^ data_rx_wire[91] ^ data_rx_wire[92] ^ data_rx_wire[99] ^ data_rx_wire[100] ^ data_rx_wire[103] ^ data_rx_wire[105] ^ data_rx_wire[107] ^ data_rx_wire[109] ^ data_rx_wire[112] ^ data_rx_wire[113] ^ data_rx_wire[116] ^ data_rx_wire[117] ^ data_rx_wire[119] ^ data_rx_wire[123] ^ data_rx_wire[124] ^ data_rx_wire[125] ^ data_rx_wire[126] ^ par_rx_wire[31];

    reg state;
    reg [127:0] data_rx_latched;
    reg [31:0] syn_reg;
    reg [8:0] step_cnt;

    reg hit_any;
    reg [8:0] hit_delta;
    always @(*) begin
        hit_any   = 1'b0;
        hit_delta = 9'd0;
        if (syn_reg == 32'h1) begin
            hit_any   = 1'b1;
            hit_delta = 9'd0;
        end else if ((syn_reg == 32'h3) && ((step_cnt + 9'd1) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd1;
        end else if ((syn_reg == 32'h5) && ((step_cnt + 9'd2) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd2;
        end else if ((syn_reg == 32'h9) && ((step_cnt + 9'd3) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd3;
        end else if ((syn_reg == 32'h11) && ((step_cnt + 9'd4) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd4;
        end else if ((syn_reg == 32'h21) && ((step_cnt + 9'd5) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd5;
        end else if ((syn_reg == 32'h41) && ((step_cnt + 9'd6) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd6;
        end else if ((syn_reg == 32'h81) && ((step_cnt + 9'd7) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd7;
        end else if ((syn_reg == 32'h101) && ((step_cnt + 9'd8) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd8;
        end else if ((syn_reg == 32'h201) && ((step_cnt + 9'd9) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd9;
        end else if ((syn_reg == 32'h401) && ((step_cnt + 9'd10) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd10;
        end else if ((syn_reg == 32'h801) && ((step_cnt + 9'd11) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd11;
        end else if ((syn_reg == 32'h1001) && ((step_cnt + 9'd12) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd12;
        end else if ((syn_reg == 32'h2001) && ((step_cnt + 9'd13) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd13;
        end else if ((syn_reg == 32'h4001) && ((step_cnt + 9'd14) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd14;
        end else if ((syn_reg == 32'h8001) && ((step_cnt + 9'd15) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd15;
        end else if ((syn_reg == 32'h10001) && ((step_cnt + 9'd16) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd16;
        end else if ((syn_reg == 32'h20001) && ((step_cnt + 9'd17) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd17;
        end else if ((syn_reg == 32'h40001) && ((step_cnt + 9'd18) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd18;
        end else if ((syn_reg == 32'h80001) && ((step_cnt + 9'd19) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd19;
        end else if ((syn_reg == 32'h100001) && ((step_cnt + 9'd20) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd20;
        end else if ((syn_reg == 32'h200001) && ((step_cnt + 9'd21) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd21;
        end else if ((syn_reg == 32'h400001) && ((step_cnt + 9'd22) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd22;
        end else if ((syn_reg == 32'h800001) && ((step_cnt + 9'd23) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd23;
        end else if ((syn_reg == 32'h1000001) && ((step_cnt + 9'd24) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd24;
        end else if ((syn_reg == 32'h2000001) && ((step_cnt + 9'd25) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd25;
        end else if ((syn_reg == 32'h4000001) && ((step_cnt + 9'd26) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd26;
        end else if ((syn_reg == 32'h8000001) && ((step_cnt + 9'd27) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd27;
        end else if ((syn_reg == 32'h10000001) && ((step_cnt + 9'd28) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd28;
        end else if ((syn_reg == 32'h20000001) && ((step_cnt + 9'd29) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd29;
        end else if ((syn_reg == 32'h40000001) && ((step_cnt + 9'd30) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd30;
        end else if ((syn_reg == 32'h80000001) && ((step_cnt + 9'd31) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd31;
        end else if ((syn_reg == 32'h1edc6f40) && ((step_cnt + 9'd32) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd32;
        end else if ((syn_reg == 32'h3db8de83) && ((step_cnt + 9'd33) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd33;
        end else if ((syn_reg == 32'h7b71bd05) && ((step_cnt + 9'd34) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd34;
        end else if ((syn_reg == 32'hf6e37a09) && ((step_cnt + 9'd35) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd35;
        end else if ((syn_reg == 32'hf31a9b50) && ((step_cnt + 9'd36) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd36;
        end else if ((syn_reg == 32'hf8e959e2) && ((step_cnt + 9'd37) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd37;
        end else if ((syn_reg == 32'hef0edc86) && ((step_cnt + 9'd38) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd38;
        end else if ((syn_reg == 32'hc0c1d64e) && ((step_cnt + 9'd39) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd39;
        end else if ((syn_reg == 32'h9f5fc3de) && ((step_cnt + 9'd40) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd40;
        end else if ((syn_reg == 32'h2063e8fe) && ((step_cnt + 9'd41) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd41;
        end else if ((syn_reg == 32'h40c7d1ff) && ((step_cnt + 9'd42) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd42;
        end else if ((syn_reg == 32'h818fa3fd) && ((step_cnt + 9'd43) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd43;
        end else if ((syn_reg == 32'h1dc328b8) && ((step_cnt + 9'd44) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd44;
        end else if ((syn_reg == 32'h3b865173) && ((step_cnt + 9'd45) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd45;
        end else if ((syn_reg == 32'h770ca2e5) && ((step_cnt + 9'd46) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd46;
        end else if ((syn_reg == 32'hee1945c9) && ((step_cnt + 9'd47) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd47;
        end else if ((syn_reg == 32'hc2eee4d0) && ((step_cnt + 9'd48) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd48;
        end else if ((syn_reg == 32'h9b01a6e2) && ((step_cnt + 9'd49) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd49;
        end else if ((syn_reg == 32'h28df2286) && ((step_cnt + 9'd50) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd50;
        end else if ((syn_reg == 32'h51be450f) && ((step_cnt + 9'd51) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd51;
        end else if ((syn_reg == 32'ha37c8a1d) && ((step_cnt + 9'd52) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd52;
        end else if ((syn_reg == 32'h58257b78) && ((step_cnt + 9'd53) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd53;
        end else if ((syn_reg == 32'hb04af6f3) && ((step_cnt + 9'd54) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd54;
        end else if ((syn_reg == 32'h7e4982a4) && ((step_cnt + 9'd55) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd55;
        end else if ((syn_reg == 32'hfc93054b) && ((step_cnt + 9'd56) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd56;
        end else if ((syn_reg == 32'he7fa65d4) && ((step_cnt + 9'd57) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd57;
        end else if ((syn_reg == 32'hd128a4ea) && ((step_cnt + 9'd58) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd58;
        end else if ((syn_reg == 32'hbc8d2696) && ((step_cnt + 9'd59) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd59;
        end else if ((syn_reg == 32'h67c6226e) && ((step_cnt + 9'd60) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd60;
        end else if ((syn_reg == 32'hcf8c44df) && ((step_cnt + 9'd61) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd61;
        end else if ((syn_reg == 32'h81c4e6fc) && ((step_cnt + 9'd62) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd62;
        end else if ((syn_reg == 32'h1d55a2ba) && ((step_cnt + 9'd63) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd63;
        end else if ((syn_reg == 32'h3aab4577) && ((step_cnt + 9'd64) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd64;
        end else if ((syn_reg == 32'h75568aed) && ((step_cnt + 9'd65) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd65;
        end else if ((syn_reg == 32'heaad15d9) && ((step_cnt + 9'd66) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd66;
        end else if ((syn_reg == 32'hcb8644f0) && ((step_cnt + 9'd67) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd67;
        end else if ((syn_reg == 32'h89d0e6a2) && ((step_cnt + 9'd68) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd68;
        end else if ((syn_reg == 32'hd7da206) && ((step_cnt + 9'd69) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd69;
        end else if ((syn_reg == 32'h1afb440f) && ((step_cnt + 9'd70) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd70;
        end else if ((syn_reg == 32'h35f6881d) && ((step_cnt + 9'd71) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd71;
        end else if ((syn_reg == 32'h6bed1039) && ((step_cnt + 9'd72) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd72;
        end else if ((syn_reg == 32'hd7da2071) && ((step_cnt + 9'd73) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd73;
        end else if ((syn_reg == 32'hb1682fa0) && ((step_cnt + 9'd74) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd74;
        end else if ((syn_reg == 32'h7c0c3002) && ((step_cnt + 9'd75) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd75;
        end else if ((syn_reg == 32'hf8186007) && ((step_cnt + 9'd76) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd76;
        end else if ((syn_reg == 32'heeecaf4c) && ((step_cnt + 9'd77) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd77;
        end else if ((syn_reg == 32'hc30531da) && ((step_cnt + 9'd78) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd78;
        end else if ((syn_reg == 32'h98d60cf6) && ((step_cnt + 9'd79) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd79;
        end else if ((syn_reg == 32'h2f7076ae) && ((step_cnt + 9'd80) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd80;
        end else if ((syn_reg == 32'h5ee0ed5f) && ((step_cnt + 9'd81) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd81;
        end else if ((syn_reg == 32'hbdc1dabd) && ((step_cnt + 9'd82) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd82;
        end else if ((syn_reg == 32'h655fda38) && ((step_cnt + 9'd83) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd83;
        end else if ((syn_reg == 32'hcabfb473) && ((step_cnt + 9'd84) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd84;
        end else if ((syn_reg == 32'h8ba307a4) && ((step_cnt + 9'd85) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd85;
        end else if ((syn_reg == 32'h99a600a) && ((step_cnt + 9'd86) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd86;
        end else if ((syn_reg == 32'h1334c017) && ((step_cnt + 9'd87) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd87;
        end else if ((syn_reg == 32'h2669802d) && ((step_cnt + 9'd88) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd88;
        end else if ((syn_reg == 32'h4cd30059) && ((step_cnt + 9'd89) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd89;
        end else if ((syn_reg == 32'h99a600b1) && ((step_cnt + 9'd90) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd90;
        end else if ((syn_reg == 32'h2d906e20) && ((step_cnt + 9'd91) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd91;
        end else if ((syn_reg == 32'h5b20dc43) && ((step_cnt + 9'd92) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd92;
        end else if ((syn_reg == 32'hb641b885) && ((step_cnt + 9'd93) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd93;
        end else if ((syn_reg == 32'h725f1e48) && ((step_cnt + 9'd94) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd94;
        end else if ((syn_reg == 32'he4be3c93) && ((step_cnt + 9'd95) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd95;
        end else if ((syn_reg == 32'hd7a01664) && ((step_cnt + 9'd96) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd96;
        end else if ((syn_reg == 32'hb19c438a) && ((step_cnt + 9'd97) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd97;
        end else if ((syn_reg == 32'h7de4e856) && ((step_cnt + 9'd98) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd98;
        end else if ((syn_reg == 32'hfbc9d0af) && ((step_cnt + 9'd99) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd99;
        end else if ((syn_reg == 32'he94fce1c) && ((step_cnt + 9'd100) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd100;
        end else if ((syn_reg == 32'hcc43f37a) && ((step_cnt + 9'd101) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd101;
        end else if ((syn_reg == 32'h865b89b6) && ((step_cnt + 9'd102) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd102;
        end else if ((syn_reg == 32'h126b7c2e) && ((step_cnt + 9'd103) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd103;
        end else if ((syn_reg == 32'h24d6f85f) && ((step_cnt + 9'd104) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd104;
        end else if ((syn_reg == 32'h49adf0bd) && ((step_cnt + 9'd105) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd105;
        end else if ((syn_reg == 32'h935be179) && ((step_cnt + 9'd106) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd106;
        end else if ((syn_reg == 32'h386badb0) && ((step_cnt + 9'd107) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd107;
        end else if ((syn_reg == 32'h70d75b63) && ((step_cnt + 9'd108) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd108;
        end else if ((syn_reg == 32'he1aeb6c5) && ((step_cnt + 9'd109) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd109;
        end else if ((syn_reg == 32'hdd8102c8) && ((step_cnt + 9'd110) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd110;
        end else if ((syn_reg == 32'ha5de6ad2) && ((step_cnt + 9'd111) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd111;
        end else if ((syn_reg == 32'h5560bae6) && ((step_cnt + 9'd112) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd112;
        end else if ((syn_reg == 32'haac175cf) && ((step_cnt + 9'd113) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd113;
        end else if ((syn_reg == 32'h4b5e84dc) && ((step_cnt + 9'd114) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd114;
        end else if ((syn_reg == 32'h96bd09bb) && ((step_cnt + 9'd115) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd115;
        end else if ((syn_reg == 32'h33a67c34) && ((step_cnt + 9'd116) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd116;
        end else if ((syn_reg == 32'h674cf86b) && ((step_cnt + 9'd117) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd117;
        end else if ((syn_reg == 32'hce99f0d5) && ((step_cnt + 9'd118) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd118;
        end else if ((syn_reg == 32'h83ef8ee8) && ((step_cnt + 9'd119) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd119;
        end else if ((syn_reg == 32'h19037292) && ((step_cnt + 9'd120) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd120;
        end else if ((syn_reg == 32'h3206e527) && ((step_cnt + 9'd121) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd121;
        end else if ((syn_reg == 32'h640dca4d) && ((step_cnt + 9'd122) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd122;
        end else if ((syn_reg == 32'hc81b9499) && ((step_cnt + 9'd123) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd123;
        end else if ((syn_reg == 32'h8eeb4670) && ((step_cnt + 9'd124) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd124;
        end else if ((syn_reg == 32'h30ae3a2) && ((step_cnt + 9'd125) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd125;
        end else if ((syn_reg == 32'h615c747) && ((step_cnt + 9'd126) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd126;
        end else if ((syn_reg == 32'hc2b8e8d) && ((step_cnt + 9'd127) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd127;
        end else if ((syn_reg == 32'h18571d19) && ((step_cnt + 9'd128) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd128;
        end else if ((syn_reg == 32'h30ae3a31) && ((step_cnt + 9'd129) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd129;
        end else if ((syn_reg == 32'h615c7461) && ((step_cnt + 9'd130) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd130;
        end else if ((syn_reg == 32'hc2b8e8c1) && ((step_cnt + 9'd131) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd131;
        end else if ((syn_reg == 32'h9badbec0) && ((step_cnt + 9'd132) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd132;
        end else if ((syn_reg == 32'h298712c2) && ((step_cnt + 9'd133) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd133;
        end else if ((syn_reg == 32'h530e2587) && ((step_cnt + 9'd134) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd134;
        end else if ((syn_reg == 32'ha61c4b0d) && ((step_cnt + 9'd135) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd135;
        end else if ((syn_reg == 32'h52e4f958) && ((step_cnt + 9'd136) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd136;
        end else if ((syn_reg == 32'ha5c9f2b3) && ((step_cnt + 9'd137) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd137;
        end else if ((syn_reg == 32'h554f8a24) && ((step_cnt + 9'd138) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd138;
        end else if ((syn_reg == 32'haa9f144b) && ((step_cnt + 9'd139) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd139;
        end else if ((syn_reg == 32'h4be247d4) && ((step_cnt + 9'd140) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd140;
        end else if ((syn_reg == 32'h97c48fab) && ((step_cnt + 9'd141) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd141;
        end else if ((syn_reg == 32'h31557014) && ((step_cnt + 9'd142) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd142;
        end else if ((syn_reg == 32'h62aae02b) && ((step_cnt + 9'd143) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd143;
        end else if ((syn_reg == 32'hc555c055) && ((step_cnt + 9'd144) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd144;
        end else if ((syn_reg == 32'h9477efe8) && ((step_cnt + 9'd145) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd145;
        end else if ((syn_reg == 32'h3633b092) && ((step_cnt + 9'd146) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd146;
        end else if ((syn_reg == 32'h6c676127) && ((step_cnt + 9'd147) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd147;
        end else if ((syn_reg == 32'hd8cec24d) && ((step_cnt + 9'd148) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd148;
        end else if ((syn_reg == 32'haf41ebd8) && ((step_cnt + 9'd149) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd149;
        end else if ((syn_reg == 32'h405fb8f2) && ((step_cnt + 9'd150) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd150;
        end else if ((syn_reg == 32'h80bf71e7) && ((step_cnt + 9'd151) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd151;
        end else if ((syn_reg == 32'h1fa28c8c) && ((step_cnt + 9'd152) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd152;
        end else if ((syn_reg == 32'h3f45191b) && ((step_cnt + 9'd153) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd153;
        end else if ((syn_reg == 32'h7e8a3235) && ((step_cnt + 9'd154) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd154;
        end else if ((syn_reg == 32'hfd146469) && ((step_cnt + 9'd155) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd155;
        end else if ((syn_reg == 32'he4f4a790) && ((step_cnt + 9'd156) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd156;
        end else if ((syn_reg == 32'hd7352062) && ((step_cnt + 9'd157) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd157;
        end else if ((syn_reg == 32'hb0b62f86) && ((step_cnt + 9'd158) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd158;
        end else if ((syn_reg == 32'h7fb0304e) && ((step_cnt + 9'd159) < 9'd160)) begin
            hit_any   = 1'b1;
            hit_delta = 9'd159;
        end
    end

    wire [8:0] pos2 = step_cnt + hit_delta;
    wire [127:0] err_mask1 = (step_cnt >= 9'd32) ? (128'd1 << (step_cnt - 9'd32)) : 128'b0;
    wire [127:0] err_mask2 = ((hit_delta != 9'd0) && (pos2 >= 9'd32)) ? (128'd1 << (pos2 - 9'd32)) : 128'b0;
    wire [127:0] data_err_mask = err_mask1 ^ err_mask2;

    wire [31:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            codeword_out    <= 160'b0;
            data_out        <= 128'b0;
            data_rx_latched <= 128'b0;
            syn_reg         <= 32'b0;
            step_cnt        <= 9'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                state           <= S_IDLE;
                codeword_out    <= {data_in, parity_calc};
                data_out        <= 128'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (state == S_SEARCH) begin
                codeword_out <= 160'b0;
                if (hit_any) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched ^ data_err_mask;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b1;
                    valid_out       <= 1'b1;
                end else if (step_cnt == 9'd159) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    syn_reg  <= syn_divx_next;
                    step_cnt <= step_cnt + 9'd1;
                end
            end else if (decode_en) begin
                codeword_out <= 160'b0;
                if (rx_syndrome_comb == 32'b0) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_wire;
                    error_detected  <= 1'b0;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    state           <= S_SEARCH;
                    data_rx_latched <= data_rx_wire;
                    syn_reg         <= rx_syndrome_comb;
                    step_cnt        <= 9'b0;
                end
            end
        end
    end
endmodule
