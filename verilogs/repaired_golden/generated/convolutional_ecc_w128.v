// Repaired Rate-1/2 K=3 (7,5)_8 Terminated Convolutional Code codec for DATA_WIDTH=128 (N=260, steps=130, d_min=5, t=2)
// Architecture: Combinational GF(2) Trellis Encoder + Register-Exchange Viterbi ML FSM
// Regenerate: /usr/bin/python3 src/generate_convolutional_repaired_verilog.py

module convolutional_ecc_w128 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [127:0]    data_in,
    input  wire [259:0]    codeword_in,
    output reg  [259:0]    codeword_out,
    output reg  [127:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam S_IDLE = 1'b0;
    localparam S_RUN  = 1'b1;
    localparam [9:0] PM_INF = 10'd300;

    // Combinational Rate-1/2 K=3 (7,5)_8 Encoder (128 data + 2 zero tail bits)
    wire [259:0] encoded_comb;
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
    assign encoded_comb[128]     = data_in[64] ^ data_in[63] ^ data_in[62];
    assign encoded_comb[129] = data_in[64] ^ data_in[62];
    assign encoded_comb[130]     = data_in[65] ^ data_in[64] ^ data_in[63];
    assign encoded_comb[131] = data_in[65] ^ data_in[63];
    assign encoded_comb[132]     = data_in[66] ^ data_in[65] ^ data_in[64];
    assign encoded_comb[133] = data_in[66] ^ data_in[64];
    assign encoded_comb[134]     = data_in[67] ^ data_in[66] ^ data_in[65];
    assign encoded_comb[135] = data_in[67] ^ data_in[65];
    assign encoded_comb[136]     = data_in[68] ^ data_in[67] ^ data_in[66];
    assign encoded_comb[137] = data_in[68] ^ data_in[66];
    assign encoded_comb[138]     = data_in[69] ^ data_in[68] ^ data_in[67];
    assign encoded_comb[139] = data_in[69] ^ data_in[67];
    assign encoded_comb[140]     = data_in[70] ^ data_in[69] ^ data_in[68];
    assign encoded_comb[141] = data_in[70] ^ data_in[68];
    assign encoded_comb[142]     = data_in[71] ^ data_in[70] ^ data_in[69];
    assign encoded_comb[143] = data_in[71] ^ data_in[69];
    assign encoded_comb[144]     = data_in[72] ^ data_in[71] ^ data_in[70];
    assign encoded_comb[145] = data_in[72] ^ data_in[70];
    assign encoded_comb[146]     = data_in[73] ^ data_in[72] ^ data_in[71];
    assign encoded_comb[147] = data_in[73] ^ data_in[71];
    assign encoded_comb[148]     = data_in[74] ^ data_in[73] ^ data_in[72];
    assign encoded_comb[149] = data_in[74] ^ data_in[72];
    assign encoded_comb[150]     = data_in[75] ^ data_in[74] ^ data_in[73];
    assign encoded_comb[151] = data_in[75] ^ data_in[73];
    assign encoded_comb[152]     = data_in[76] ^ data_in[75] ^ data_in[74];
    assign encoded_comb[153] = data_in[76] ^ data_in[74];
    assign encoded_comb[154]     = data_in[77] ^ data_in[76] ^ data_in[75];
    assign encoded_comb[155] = data_in[77] ^ data_in[75];
    assign encoded_comb[156]     = data_in[78] ^ data_in[77] ^ data_in[76];
    assign encoded_comb[157] = data_in[78] ^ data_in[76];
    assign encoded_comb[158]     = data_in[79] ^ data_in[78] ^ data_in[77];
    assign encoded_comb[159] = data_in[79] ^ data_in[77];
    assign encoded_comb[160]     = data_in[80] ^ data_in[79] ^ data_in[78];
    assign encoded_comb[161] = data_in[80] ^ data_in[78];
    assign encoded_comb[162]     = data_in[81] ^ data_in[80] ^ data_in[79];
    assign encoded_comb[163] = data_in[81] ^ data_in[79];
    assign encoded_comb[164]     = data_in[82] ^ data_in[81] ^ data_in[80];
    assign encoded_comb[165] = data_in[82] ^ data_in[80];
    assign encoded_comb[166]     = data_in[83] ^ data_in[82] ^ data_in[81];
    assign encoded_comb[167] = data_in[83] ^ data_in[81];
    assign encoded_comb[168]     = data_in[84] ^ data_in[83] ^ data_in[82];
    assign encoded_comb[169] = data_in[84] ^ data_in[82];
    assign encoded_comb[170]     = data_in[85] ^ data_in[84] ^ data_in[83];
    assign encoded_comb[171] = data_in[85] ^ data_in[83];
    assign encoded_comb[172]     = data_in[86] ^ data_in[85] ^ data_in[84];
    assign encoded_comb[173] = data_in[86] ^ data_in[84];
    assign encoded_comb[174]     = data_in[87] ^ data_in[86] ^ data_in[85];
    assign encoded_comb[175] = data_in[87] ^ data_in[85];
    assign encoded_comb[176]     = data_in[88] ^ data_in[87] ^ data_in[86];
    assign encoded_comb[177] = data_in[88] ^ data_in[86];
    assign encoded_comb[178]     = data_in[89] ^ data_in[88] ^ data_in[87];
    assign encoded_comb[179] = data_in[89] ^ data_in[87];
    assign encoded_comb[180]     = data_in[90] ^ data_in[89] ^ data_in[88];
    assign encoded_comb[181] = data_in[90] ^ data_in[88];
    assign encoded_comb[182]     = data_in[91] ^ data_in[90] ^ data_in[89];
    assign encoded_comb[183] = data_in[91] ^ data_in[89];
    assign encoded_comb[184]     = data_in[92] ^ data_in[91] ^ data_in[90];
    assign encoded_comb[185] = data_in[92] ^ data_in[90];
    assign encoded_comb[186]     = data_in[93] ^ data_in[92] ^ data_in[91];
    assign encoded_comb[187] = data_in[93] ^ data_in[91];
    assign encoded_comb[188]     = data_in[94] ^ data_in[93] ^ data_in[92];
    assign encoded_comb[189] = data_in[94] ^ data_in[92];
    assign encoded_comb[190]     = data_in[95] ^ data_in[94] ^ data_in[93];
    assign encoded_comb[191] = data_in[95] ^ data_in[93];
    assign encoded_comb[192]     = data_in[96] ^ data_in[95] ^ data_in[94];
    assign encoded_comb[193] = data_in[96] ^ data_in[94];
    assign encoded_comb[194]     = data_in[97] ^ data_in[96] ^ data_in[95];
    assign encoded_comb[195] = data_in[97] ^ data_in[95];
    assign encoded_comb[196]     = data_in[98] ^ data_in[97] ^ data_in[96];
    assign encoded_comb[197] = data_in[98] ^ data_in[96];
    assign encoded_comb[198]     = data_in[99] ^ data_in[98] ^ data_in[97];
    assign encoded_comb[199] = data_in[99] ^ data_in[97];
    assign encoded_comb[200]     = data_in[100] ^ data_in[99] ^ data_in[98];
    assign encoded_comb[201] = data_in[100] ^ data_in[98];
    assign encoded_comb[202]     = data_in[101] ^ data_in[100] ^ data_in[99];
    assign encoded_comb[203] = data_in[101] ^ data_in[99];
    assign encoded_comb[204]     = data_in[102] ^ data_in[101] ^ data_in[100];
    assign encoded_comb[205] = data_in[102] ^ data_in[100];
    assign encoded_comb[206]     = data_in[103] ^ data_in[102] ^ data_in[101];
    assign encoded_comb[207] = data_in[103] ^ data_in[101];
    assign encoded_comb[208]     = data_in[104] ^ data_in[103] ^ data_in[102];
    assign encoded_comb[209] = data_in[104] ^ data_in[102];
    assign encoded_comb[210]     = data_in[105] ^ data_in[104] ^ data_in[103];
    assign encoded_comb[211] = data_in[105] ^ data_in[103];
    assign encoded_comb[212]     = data_in[106] ^ data_in[105] ^ data_in[104];
    assign encoded_comb[213] = data_in[106] ^ data_in[104];
    assign encoded_comb[214]     = data_in[107] ^ data_in[106] ^ data_in[105];
    assign encoded_comb[215] = data_in[107] ^ data_in[105];
    assign encoded_comb[216]     = data_in[108] ^ data_in[107] ^ data_in[106];
    assign encoded_comb[217] = data_in[108] ^ data_in[106];
    assign encoded_comb[218]     = data_in[109] ^ data_in[108] ^ data_in[107];
    assign encoded_comb[219] = data_in[109] ^ data_in[107];
    assign encoded_comb[220]     = data_in[110] ^ data_in[109] ^ data_in[108];
    assign encoded_comb[221] = data_in[110] ^ data_in[108];
    assign encoded_comb[222]     = data_in[111] ^ data_in[110] ^ data_in[109];
    assign encoded_comb[223] = data_in[111] ^ data_in[109];
    assign encoded_comb[224]     = data_in[112] ^ data_in[111] ^ data_in[110];
    assign encoded_comb[225] = data_in[112] ^ data_in[110];
    assign encoded_comb[226]     = data_in[113] ^ data_in[112] ^ data_in[111];
    assign encoded_comb[227] = data_in[113] ^ data_in[111];
    assign encoded_comb[228]     = data_in[114] ^ data_in[113] ^ data_in[112];
    assign encoded_comb[229] = data_in[114] ^ data_in[112];
    assign encoded_comb[230]     = data_in[115] ^ data_in[114] ^ data_in[113];
    assign encoded_comb[231] = data_in[115] ^ data_in[113];
    assign encoded_comb[232]     = data_in[116] ^ data_in[115] ^ data_in[114];
    assign encoded_comb[233] = data_in[116] ^ data_in[114];
    assign encoded_comb[234]     = data_in[117] ^ data_in[116] ^ data_in[115];
    assign encoded_comb[235] = data_in[117] ^ data_in[115];
    assign encoded_comb[236]     = data_in[118] ^ data_in[117] ^ data_in[116];
    assign encoded_comb[237] = data_in[118] ^ data_in[116];
    assign encoded_comb[238]     = data_in[119] ^ data_in[118] ^ data_in[117];
    assign encoded_comb[239] = data_in[119] ^ data_in[117];
    assign encoded_comb[240]     = data_in[120] ^ data_in[119] ^ data_in[118];
    assign encoded_comb[241] = data_in[120] ^ data_in[118];
    assign encoded_comb[242]     = data_in[121] ^ data_in[120] ^ data_in[119];
    assign encoded_comb[243] = data_in[121] ^ data_in[119];
    assign encoded_comb[244]     = data_in[122] ^ data_in[121] ^ data_in[120];
    assign encoded_comb[245] = data_in[122] ^ data_in[120];
    assign encoded_comb[246]     = data_in[123] ^ data_in[122] ^ data_in[121];
    assign encoded_comb[247] = data_in[123] ^ data_in[121];
    assign encoded_comb[248]     = data_in[124] ^ data_in[123] ^ data_in[122];
    assign encoded_comb[249] = data_in[124] ^ data_in[122];
    assign encoded_comb[250]     = data_in[125] ^ data_in[124] ^ data_in[123];
    assign encoded_comb[251] = data_in[125] ^ data_in[123];
    assign encoded_comb[252]     = data_in[126] ^ data_in[125] ^ data_in[124];
    assign encoded_comb[253] = data_in[126] ^ data_in[124];
    assign encoded_comb[254]     = data_in[127] ^ data_in[126] ^ data_in[125];
    assign encoded_comb[255] = data_in[127] ^ data_in[125];
    assign encoded_comb[256]     = data_in[127] ^ data_in[126];
    assign encoded_comb[257] = data_in[126];
    assign encoded_comb[258]     = data_in[127];
    assign encoded_comb[259] = data_in[127];

    reg fsm_state;
    reg [259:0] cw_shift;
    reg [7:0] step_cnt;
    reg [9:0] pm0, pm1, pm2, pm3;
    reg [127:0] path0, path1, path2, path3;

    wire [1:0] rx_pair = cw_shift[1:0];
    wire is_tail = (step_cnt >= 8'd128);
    wire [127:0] step_bit_mask = is_tail ? 128'b0 : ({127'b0, 1'b1} << step_cnt[6:0]);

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
    wire [127:0] next_path0 = sel0_p0 ? path0 : path2;

    wire [9:0] c0_1 = pm0 + bm_11;
    wire [9:0] c1_1 = pm2 + bm_00;
    wire sel1_p0    = (c0_1 <= c1_1);
    wire [9:0] next_pm1 = is_tail ? PM_INF : (sel1_p0 ? c0_1 : c1_1);
    wire [127:0] next_path1 = is_tail ? 128'b0 : ((sel1_p0 ? path0 : path2) | step_bit_mask);

    wire [9:0] c0_2 = pm1 + bm_01;
    wire [9:0] c1_2 = pm3 + bm_10;
    wire sel2_p0    = (c0_2 <= c1_2);
    wire [9:0] next_pm2 = sel2_p0 ? c0_2 : c1_2;
    wire [127:0] next_path2 = sel2_p0 ? path1 : path3;

    wire [9:0] c0_3 = pm1 + bm_10;
    wire [9:0] c1_3 = pm3 + bm_01;
    wire sel3_p0    = (c0_3 <= c1_3);
    wire [9:0] next_pm3 = is_tail ? PM_INF : (sel3_p0 ? c0_3 : c1_3);
    wire [127:0] next_path3 = is_tail ? 128'b0 : ((sel3_p0 ? path1 : path3) | step_bit_mask);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm_state       <= S_IDLE;
            cw_shift        <= 260'b0;
            step_cnt        <= 8'b0;
            pm0             <= 10'd0;
            pm1             <= PM_INF;
            pm2             <= PM_INF;
            pm3             <= PM_INF;
            path0           <= 128'b0;
            path1           <= 128'b0;
            path2           <= 128'b0;
            path3           <= 128'b0;
            codeword_out    <= 260'b0;
            data_out        <= 128'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                fsm_state       <= S_IDLE;
                codeword_out    <= encoded_comb;
                data_out        <= 128'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (fsm_state == S_RUN) begin
                codeword_out <= 260'b0;
                if (step_cnt == 8'd129) begin
                    fsm_state       <= S_IDLE;
                    data_out        <= next_path0;
                    error_detected  <= (next_pm0 != 10'd0);
                    error_corrected <= (next_pm0 >= 10'd1) && (next_pm0 <= 10'd2);
                    valid_out       <= 1'b1;
                end else begin
                    cw_shift <= {2'b00, cw_shift[259:2]};
                    step_cnt <= step_cnt + 8'd1;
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
                step_cnt     <= 8'b0;
                pm0          <= 10'd0;
                pm1          <= PM_INF;
                pm2          <= PM_INF;
                pm3          <= PM_INF;
                path0        <= 128'b0;
                path1        <= 128'b0;
                path2        <= 128'b0;
                path3        <= 128'b0;
                codeword_out <= 260'b0;
            end
        end
    end
endmodule
