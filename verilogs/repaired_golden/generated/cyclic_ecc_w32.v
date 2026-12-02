// Repaired Shortened Cyclic Code codec for DATA_WIDTH=32 (CRC-32C Castagnoli: N=64, r=32, g=0x11edc6f41, t=2, d_min>=6)
// Architecture: Combinational GF(2)[x] XOR Encoder + Meggitt Right-Shift Error-Trapping FSM
// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py

module cyclic_ecc_w32 (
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

    localparam [31:0] G_SHIFTED = 32'h8f6e37a0;
    localparam S_IDLE   = 1'b0;
    localparam S_SEARCH = 1'b1;

    // Combinational Systematic Parity: (data_in << 32) mod g(x)
    wire [31:0] parity_calc;
    assign parity_calc[0] = data_in[0] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[12] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_calc[1] = data_in[1] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[13] ^ data_in[17] ^ data_in[18] ^ data_in[19] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[31];
    assign parity_calc[2] = data_in[2] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[14] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[30];
    assign parity_calc[3] = data_in[3] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[15] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31];
    assign parity_calc[4] = data_in[4] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[31];
    assign parity_calc[5] = data_in[5] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[26] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_calc[6] = data_in[0] ^ data_in[4] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[21] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[30];
    assign parity_calc[7] = data_in[1] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[31];
    assign parity_calc[8] = data_in[0] ^ data_in[2] ^ data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[15] ^ data_in[19] ^ data_in[21] ^ data_in[24] ^ data_in[25];
    assign parity_calc[9] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[14] ^ data_in[17] ^ data_in[18] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_calc[10] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[6] ^ data_in[7] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[19] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30];
    assign parity_calc[11] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[12] ^ data_in[20] ^ data_in[21];
    assign parity_calc[12] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[13] ^ data_in[21] ^ data_in[22];
    assign parity_calc[13] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[14] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_calc[14] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[13] ^ data_in[15] ^ data_in[16] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[25] ^ data_in[29] ^ data_in[30];
    assign parity_calc[15] = data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[14] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[26] ^ data_in[30] ^ data_in[31];
    assign parity_calc[16] = data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[15] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[23] ^ data_in[24] ^ data_in[27] ^ data_in[31];
    assign parity_calc[17] = data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[28];
    assign parity_calc[18] = data_in[0] ^ data_in[6] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[14] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31];
    assign parity_calc[19] = data_in[0] ^ data_in[1] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[11] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29];
    assign parity_calc[20] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[8] ^ data_in[15] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[24] ^ data_in[25] ^ data_in[31];
    assign parity_calc[21] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[9] ^ data_in[16] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[25] ^ data_in[26];
    assign parity_calc[22] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[12] ^ data_in[16] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[28] ^ data_in[30] ^ data_in[31];
    assign parity_calc[23] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[30];
    assign parity_calc[24] = data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[20] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31];
    assign parity_calc[25] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[23] ^ data_in[25] ^ data_in[28] ^ data_in[29];
    assign parity_calc[26] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[6] ^ data_in[8] ^ data_in[12] ^ data_in[14] ^ data_in[15] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[31];
    assign parity_calc[27] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[12] ^ data_in[13] ^ data_in[15] ^ data_in[17] ^ data_in[18] ^ data_in[21] ^ data_in[23] ^ data_in[24] ^ data_in[27] ^ data_in[29] ^ data_in[31];
    assign parity_calc[28] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[12] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[31];
    assign parity_calc[29] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[13] ^ data_in[14] ^ data_in[15] ^ data_in[18] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28];
    assign parity_calc[30] = data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[14] ^ data_in[15] ^ data_in[16] ^ data_in[19] ^ data_in[21] ^ data_in[23] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29];
    assign parity_calc[31] = data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30];

    // Combinational Syndrome: S(x) = codeword_in mod g(x)
    wire [31:0] data_rx_wire = codeword_in[63:32];
    wire [31:0] par_rx_wire = codeword_in[31:0];
    wire [31:0] rx_syndrome_comb;
    assign rx_syndrome_comb[0] = data_rx_wire[0] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[12] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[0];
    assign rx_syndrome_comb[1] = data_rx_wire[1] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[13] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[31] ^ par_rx_wire[1];
    assign rx_syndrome_comb[2] = data_rx_wire[2] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ par_rx_wire[2];
    assign rx_syndrome_comb[3] = data_rx_wire[3] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[15] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[3];
    assign rx_syndrome_comb[4] = data_rx_wire[4] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[16] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[4];
    assign rx_syndrome_comb[5] = data_rx_wire[5] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[5];
    assign rx_syndrome_comb[6] = data_rx_wire[0] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ par_rx_wire[6];
    assign rx_syndrome_comb[7] = data_rx_wire[1] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[7];
    assign rx_syndrome_comb[8] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ par_rx_wire[8];
    assign rx_syndrome_comb[9] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[9];
    assign rx_syndrome_comb[10] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[19] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ par_rx_wire[10];
    assign rx_syndrome_comb[11] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[9] ^ data_rx_wire[12] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ par_rx_wire[11];
    assign rx_syndrome_comb[12] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[13] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ par_rx_wire[12];
    assign rx_syndrome_comb[13] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[13];
    assign rx_syndrome_comb[14] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[25] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ par_rx_wire[14];
    assign rx_syndrome_comb[15] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[26] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[15];
    assign rx_syndrome_comb[16] = data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[15] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[27] ^ data_rx_wire[31] ^ par_rx_wire[16];
    assign rx_syndrome_comb[17] = data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[28] ^ par_rx_wire[17];
    assign rx_syndrome_comb[18] = data_rx_wire[0] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[18];
    assign rx_syndrome_comb[19] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ par_rx_wire[19];
    assign rx_syndrome_comb[20] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[8] ^ data_rx_wire[15] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[31] ^ par_rx_wire[20];
    assign rx_syndrome_comb[21] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[9] ^ data_rx_wire[16] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ par_rx_wire[21];
    assign rx_syndrome_comb[22] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[22];
    assign rx_syndrome_comb[23] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ par_rx_wire[23];
    assign rx_syndrome_comb[24] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ par_rx_wire[24];
    assign rx_syndrome_comb[25] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[20] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ par_rx_wire[25];
    assign rx_syndrome_comb[26] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[31] ^ par_rx_wire[26];
    assign rx_syndrome_comb[27] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[31] ^ par_rx_wire[27];
    assign rx_syndrome_comb[28] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[8] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[31] ^ par_rx_wire[28];
    assign rx_syndrome_comb[29] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[9] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[18] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ par_rx_wire[29];
    assign rx_syndrome_comb[30] = data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ par_rx_wire[30];
    assign rx_syndrome_comb[31] = data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ par_rx_wire[31];

    reg state;
    reg [31:0] data_rx_latched;
    reg [31:0] syn_reg;
    reg [7:0] step_cnt;

    reg hit_any;
    reg [7:0] hit_delta;
    always @(*) begin
        hit_any   = 1'b0;
        hit_delta = 8'd0;
        if (syn_reg == 32'h1) begin
            hit_any   = 1'b1;
            hit_delta = 8'd0;
        end else if ((syn_reg == 32'h3) && ((step_cnt + 8'd1) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd1;
        end else if ((syn_reg == 32'h5) && ((step_cnt + 8'd2) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd2;
        end else if ((syn_reg == 32'h9) && ((step_cnt + 8'd3) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd3;
        end else if ((syn_reg == 32'h11) && ((step_cnt + 8'd4) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd4;
        end else if ((syn_reg == 32'h21) && ((step_cnt + 8'd5) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd5;
        end else if ((syn_reg == 32'h41) && ((step_cnt + 8'd6) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd6;
        end else if ((syn_reg == 32'h81) && ((step_cnt + 8'd7) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd7;
        end else if ((syn_reg == 32'h101) && ((step_cnt + 8'd8) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd8;
        end else if ((syn_reg == 32'h201) && ((step_cnt + 8'd9) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd9;
        end else if ((syn_reg == 32'h401) && ((step_cnt + 8'd10) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd10;
        end else if ((syn_reg == 32'h801) && ((step_cnt + 8'd11) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd11;
        end else if ((syn_reg == 32'h1001) && ((step_cnt + 8'd12) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd12;
        end else if ((syn_reg == 32'h2001) && ((step_cnt + 8'd13) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd13;
        end else if ((syn_reg == 32'h4001) && ((step_cnt + 8'd14) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd14;
        end else if ((syn_reg == 32'h8001) && ((step_cnt + 8'd15) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd15;
        end else if ((syn_reg == 32'h10001) && ((step_cnt + 8'd16) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd16;
        end else if ((syn_reg == 32'h20001) && ((step_cnt + 8'd17) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd17;
        end else if ((syn_reg == 32'h40001) && ((step_cnt + 8'd18) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd18;
        end else if ((syn_reg == 32'h80001) && ((step_cnt + 8'd19) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd19;
        end else if ((syn_reg == 32'h100001) && ((step_cnt + 8'd20) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd20;
        end else if ((syn_reg == 32'h200001) && ((step_cnt + 8'd21) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd21;
        end else if ((syn_reg == 32'h400001) && ((step_cnt + 8'd22) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd22;
        end else if ((syn_reg == 32'h800001) && ((step_cnt + 8'd23) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd23;
        end else if ((syn_reg == 32'h1000001) && ((step_cnt + 8'd24) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd24;
        end else if ((syn_reg == 32'h2000001) && ((step_cnt + 8'd25) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd25;
        end else if ((syn_reg == 32'h4000001) && ((step_cnt + 8'd26) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd26;
        end else if ((syn_reg == 32'h8000001) && ((step_cnt + 8'd27) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd27;
        end else if ((syn_reg == 32'h10000001) && ((step_cnt + 8'd28) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd28;
        end else if ((syn_reg == 32'h20000001) && ((step_cnt + 8'd29) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd29;
        end else if ((syn_reg == 32'h40000001) && ((step_cnt + 8'd30) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd30;
        end else if ((syn_reg == 32'h80000001) && ((step_cnt + 8'd31) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd31;
        end else if ((syn_reg == 32'h1edc6f40) && ((step_cnt + 8'd32) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd32;
        end else if ((syn_reg == 32'h3db8de83) && ((step_cnt + 8'd33) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd33;
        end else if ((syn_reg == 32'h7b71bd05) && ((step_cnt + 8'd34) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd34;
        end else if ((syn_reg == 32'hf6e37a09) && ((step_cnt + 8'd35) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd35;
        end else if ((syn_reg == 32'hf31a9b50) && ((step_cnt + 8'd36) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd36;
        end else if ((syn_reg == 32'hf8e959e2) && ((step_cnt + 8'd37) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd37;
        end else if ((syn_reg == 32'hef0edc86) && ((step_cnt + 8'd38) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd38;
        end else if ((syn_reg == 32'hc0c1d64e) && ((step_cnt + 8'd39) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd39;
        end else if ((syn_reg == 32'h9f5fc3de) && ((step_cnt + 8'd40) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd40;
        end else if ((syn_reg == 32'h2063e8fe) && ((step_cnt + 8'd41) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd41;
        end else if ((syn_reg == 32'h40c7d1ff) && ((step_cnt + 8'd42) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd42;
        end else if ((syn_reg == 32'h818fa3fd) && ((step_cnt + 8'd43) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd43;
        end else if ((syn_reg == 32'h1dc328b8) && ((step_cnt + 8'd44) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd44;
        end else if ((syn_reg == 32'h3b865173) && ((step_cnt + 8'd45) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd45;
        end else if ((syn_reg == 32'h770ca2e5) && ((step_cnt + 8'd46) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd46;
        end else if ((syn_reg == 32'hee1945c9) && ((step_cnt + 8'd47) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd47;
        end else if ((syn_reg == 32'hc2eee4d0) && ((step_cnt + 8'd48) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd48;
        end else if ((syn_reg == 32'h9b01a6e2) && ((step_cnt + 8'd49) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd49;
        end else if ((syn_reg == 32'h28df2286) && ((step_cnt + 8'd50) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd50;
        end else if ((syn_reg == 32'h51be450f) && ((step_cnt + 8'd51) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd51;
        end else if ((syn_reg == 32'ha37c8a1d) && ((step_cnt + 8'd52) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd52;
        end else if ((syn_reg == 32'h58257b78) && ((step_cnt + 8'd53) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd53;
        end else if ((syn_reg == 32'hb04af6f3) && ((step_cnt + 8'd54) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd54;
        end else if ((syn_reg == 32'h7e4982a4) && ((step_cnt + 8'd55) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd55;
        end else if ((syn_reg == 32'hfc93054b) && ((step_cnt + 8'd56) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd56;
        end else if ((syn_reg == 32'he7fa65d4) && ((step_cnt + 8'd57) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd57;
        end else if ((syn_reg == 32'hd128a4ea) && ((step_cnt + 8'd58) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd58;
        end else if ((syn_reg == 32'hbc8d2696) && ((step_cnt + 8'd59) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd59;
        end else if ((syn_reg == 32'h67c6226e) && ((step_cnt + 8'd60) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd60;
        end else if ((syn_reg == 32'hcf8c44df) && ((step_cnt + 8'd61) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd61;
        end else if ((syn_reg == 32'h81c4e6fc) && ((step_cnt + 8'd62) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd62;
        end else if ((syn_reg == 32'h1d55a2ba) && ((step_cnt + 8'd63) < 8'd64)) begin
            hit_any   = 1'b1;
            hit_delta = 8'd63;
        end
    end

    wire [7:0] pos2 = step_cnt + hit_delta;
    wire [31:0] err_mask1 = (step_cnt >= 8'd32) ? (32'd1 << (step_cnt - 8'd32)) : 32'b0;
    wire [31:0] err_mask2 = ((hit_delta != 8'd0) && (pos2 >= 8'd32)) ? (32'd1 << (pos2 - 8'd32)) : 32'b0;
    wire [31:0] data_err_mask = err_mask1 ^ err_mask2;

    wire [31:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            codeword_out    <= 64'b0;
            data_out        <= 32'b0;
            data_rx_latched <= 32'b0;
            syn_reg         <= 32'b0;
            step_cnt        <= 8'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                state           <= S_IDLE;
                codeword_out    <= {data_in, parity_calc};
                data_out        <= 32'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (state == S_SEARCH) begin
                codeword_out <= 64'b0;
                if (hit_any) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched ^ data_err_mask;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b1;
                    valid_out       <= 1'b1;
                end else if (step_cnt == 8'd63) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    syn_reg  <= syn_divx_next;
                    step_cnt <= step_cnt + 8'd1;
                end
            end else if (decode_en) begin
                codeword_out <= 64'b0;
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
                    step_cnt        <= 8'b0;
                end
            end
        end
    end
endmodule
