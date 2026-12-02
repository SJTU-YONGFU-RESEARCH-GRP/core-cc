// Repaired Systematic Cyclic Fire Code codec for DATA_WIDTH=64 (N=74, r=10, b=3, c=5, p=0x25, g=0x485, d_min=4)
// Architecture: Combinational XOR Parity Encoder + Meggitt Right-Shift Burst Error-Trapping FSM
// Regenerate: /usr/bin/python3 src/generate_fire_code_repaired_verilog.py

module fire_code_ecc_w64 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [63:0]    data_in,
    input  wire [73:0]    codeword_in,
    output reg  [73:0]    codeword_out,
    output reg  [63:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [9:0] G_SHIFTED = 10'h242;
    localparam S_IDLE   = 1'b0;
    localparam S_SEARCH = 1'b1;

    // Combinational Systematic Parity: (data_in << 10) mod g(x)
    wire [9:0] parity_calc;
    assign parity_calc[0] = data_in[0] ^ data_in[3] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[12] ^ data_in[14] ^ data_in[15] ^ data_in[18] ^ data_in[19] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[27] ^ data_in[28] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[34] ^ data_in[38] ^ data_in[39] ^ data_in[40] ^ data_in[41] ^ data_in[42] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[54] ^ data_in[57] ^ data_in[59];
    assign parity_calc[1] = data_in[1] ^ data_in[4] ^ data_in[7] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[15] ^ data_in[16] ^ data_in[19] ^ data_in[20] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[28] ^ data_in[29] ^ data_in[32] ^ data_in[33] ^ data_in[34] ^ data_in[35] ^ data_in[39] ^ data_in[40] ^ data_in[41] ^ data_in[42] ^ data_in[43] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[51] ^ data_in[55] ^ data_in[58] ^ data_in[60];
    assign parity_calc[2] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[11] ^ data_in[15] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[22] ^ data_in[24] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[35] ^ data_in[36] ^ data_in[38] ^ data_in[39] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[51] ^ data_in[52] ^ data_in[54] ^ data_in[56] ^ data_in[57] ^ data_in[61];
    assign parity_calc[3] = data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[12] ^ data_in[16] ^ data_in[17] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[23] ^ data_in[25] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[36] ^ data_in[37] ^ data_in[39] ^ data_in[40] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[52] ^ data_in[53] ^ data_in[55] ^ data_in[57] ^ data_in[58] ^ data_in[62];
    assign parity_calc[4] = data_in[2] ^ data_in[4] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[13] ^ data_in[17] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[24] ^ data_in[26] ^ data_in[27] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[34] ^ data_in[37] ^ data_in[38] ^ data_in[40] ^ data_in[41] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[53] ^ data_in[54] ^ data_in[56] ^ data_in[58] ^ data_in[59] ^ data_in[63];
    assign parity_calc[5] = data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[12] ^ data_in[14] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[25] ^ data_in[27] ^ data_in[28] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[34] ^ data_in[35] ^ data_in[38] ^ data_in[39] ^ data_in[41] ^ data_in[42] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[54] ^ data_in[55] ^ data_in[57] ^ data_in[59] ^ data_in[60];
    assign parity_calc[6] = data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[9] ^ data_in[10] ^ data_in[13] ^ data_in[15] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[23] ^ data_in[24] ^ data_in[26] ^ data_in[28] ^ data_in[29] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[34] ^ data_in[35] ^ data_in[36] ^ data_in[39] ^ data_in[40] ^ data_in[42] ^ data_in[43] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[50] ^ data_in[55] ^ data_in[56] ^ data_in[58] ^ data_in[60] ^ data_in[61];
    assign parity_calc[7] = data_in[0] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[15] ^ data_in[16] ^ data_in[18] ^ data_in[19] ^ data_in[20] ^ data_in[24] ^ data_in[25] ^ data_in[28] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[35] ^ data_in[36] ^ data_in[37] ^ data_in[38] ^ data_in[39] ^ data_in[42] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[51] ^ data_in[54] ^ data_in[56] ^ data_in[61] ^ data_in[62];
    assign parity_calc[8] = data_in[1] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[10] ^ data_in[12] ^ data_in[13] ^ data_in[16] ^ data_in[17] ^ data_in[19] ^ data_in[20] ^ data_in[21] ^ data_in[25] ^ data_in[26] ^ data_in[29] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[36] ^ data_in[37] ^ data_in[38] ^ data_in[39] ^ data_in[40] ^ data_in[43] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[52] ^ data_in[55] ^ data_in[57] ^ data_in[62] ^ data_in[63];
    assign parity_calc[9] = data_in[2] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[11] ^ data_in[13] ^ data_in[14] ^ data_in[17] ^ data_in[18] ^ data_in[20] ^ data_in[21] ^ data_in[22] ^ data_in[26] ^ data_in[27] ^ data_in[30] ^ data_in[31] ^ data_in[32] ^ data_in[33] ^ data_in[37] ^ data_in[38] ^ data_in[39] ^ data_in[40] ^ data_in[41] ^ data_in[44] ^ data_in[45] ^ data_in[46] ^ data_in[47] ^ data_in[48] ^ data_in[49] ^ data_in[53] ^ data_in[56] ^ data_in[58] ^ data_in[63];

    // Combinational Syndrome: S(x) = codeword_in mod g(x)
    wire [63:0] data_rx_wire = codeword_in[73:10];
    wire [9:0] par_rx_wire = codeword_in[9:0];
    wire [9:0] rx_syndrome_comb;
    assign rx_syndrome_comb[0] = data_rx_wire[0] ^ data_rx_wire[3] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[54] ^ data_rx_wire[57] ^ data_rx_wire[59] ^ par_rx_wire[0];
    assign rx_syndrome_comb[1] = data_rx_wire[1] ^ data_rx_wire[4] ^ data_rx_wire[7] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[51] ^ data_rx_wire[55] ^ data_rx_wire[58] ^ data_rx_wire[60] ^ par_rx_wire[1];
    assign rx_syndrome_comb[2] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[51] ^ data_rx_wire[52] ^ data_rx_wire[54] ^ data_rx_wire[56] ^ data_rx_wire[57] ^ data_rx_wire[61] ^ par_rx_wire[2];
    assign rx_syndrome_comb[3] = data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[52] ^ data_rx_wire[53] ^ data_rx_wire[55] ^ data_rx_wire[57] ^ data_rx_wire[58] ^ data_rx_wire[62] ^ par_rx_wire[3];
    assign rx_syndrome_comb[4] = data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[53] ^ data_rx_wire[54] ^ data_rx_wire[56] ^ data_rx_wire[58] ^ data_rx_wire[59] ^ data_rx_wire[63] ^ par_rx_wire[4];
    assign rx_syndrome_comb[5] = data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[25] ^ data_rx_wire[27] ^ data_rx_wire[28] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[41] ^ data_rx_wire[42] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[54] ^ data_rx_wire[55] ^ data_rx_wire[57] ^ data_rx_wire[59] ^ data_rx_wire[60] ^ par_rx_wire[5];
    assign rx_syndrome_comb[6] = data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[23] ^ data_rx_wire[24] ^ data_rx_wire[26] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[34] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[50] ^ data_rx_wire[55] ^ data_rx_wire[56] ^ data_rx_wire[58] ^ data_rx_wire[60] ^ data_rx_wire[61] ^ par_rx_wire[6];
    assign rx_syndrome_comb[7] = data_rx_wire[0] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[15] ^ data_rx_wire[16] ^ data_rx_wire[18] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[24] ^ data_rx_wire[25] ^ data_rx_wire[28] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[35] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[42] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[51] ^ data_rx_wire[54] ^ data_rx_wire[56] ^ data_rx_wire[61] ^ data_rx_wire[62] ^ par_rx_wire[7];
    assign rx_syndrome_comb[8] = data_rx_wire[1] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[16] ^ data_rx_wire[17] ^ data_rx_wire[19] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[25] ^ data_rx_wire[26] ^ data_rx_wire[29] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[36] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[43] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[52] ^ data_rx_wire[55] ^ data_rx_wire[57] ^ data_rx_wire[62] ^ data_rx_wire[63] ^ par_rx_wire[8];
    assign rx_syndrome_comb[9] = data_rx_wire[2] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[17] ^ data_rx_wire[18] ^ data_rx_wire[20] ^ data_rx_wire[21] ^ data_rx_wire[22] ^ data_rx_wire[26] ^ data_rx_wire[27] ^ data_rx_wire[30] ^ data_rx_wire[31] ^ data_rx_wire[32] ^ data_rx_wire[33] ^ data_rx_wire[37] ^ data_rx_wire[38] ^ data_rx_wire[39] ^ data_rx_wire[40] ^ data_rx_wire[41] ^ data_rx_wire[44] ^ data_rx_wire[45] ^ data_rx_wire[46] ^ data_rx_wire[47] ^ data_rx_wire[48] ^ data_rx_wire[49] ^ data_rx_wire[53] ^ data_rx_wire[56] ^ data_rx_wire[58] ^ data_rx_wire[63] ^ par_rx_wire[9];

    reg state;
    reg [63:0] data_rx_latched;
    reg [9:0] syn_reg;
    reg [6:0] step_cnt;

    wire [6:0] trap_end_step = step_cnt + (syn_reg[2] ? 7'd3 : (syn_reg[1] ? 7'd2 : 7'd1));
    wire trap_hit = syn_reg[0] && (syn_reg[9:3] == 7'b0) && (trap_end_step <= 7'd74);

    reg [63:0] data_err_mask;
    always @(*) begin
        if (step_cnt >= 7'd10) begin
            data_err_mask = {{61{1'b0}}, syn_reg[2:0]} << (step_cnt - 7'd10);
        end else if ((7'd10 - step_cnt) < 7'd3) begin
            data_err_mask = {{61{1'b0}}, syn_reg[2:0]} >> (7'd10 - step_cnt);
        end else begin
            data_err_mask = 64'b0;
        end
    end

    wire [9:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            codeword_out    <= 74'b0;
            data_out        <= 64'b0;
            data_rx_latched <= 64'b0;
            syn_reg         <= 10'b0;
            step_cnt        <= 7'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                state           <= S_IDLE;
                codeword_out    <= {data_in, parity_calc};
                data_out        <= 64'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (state == S_SEARCH) begin
                codeword_out <= 74'b0;
                if (trap_hit) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched ^ data_err_mask;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b1;
                    valid_out       <= 1'b1;
                end else if (step_cnt == 7'd73) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    syn_reg  <= syn_divx_next;
                    step_cnt <= step_cnt + 7'd1;
                end
            end else if (decode_en) begin
                codeword_out <= 74'b0;
                if (rx_syndrome_comb == 10'b0) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_wire;
                    error_detected  <= 1'b0;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    state           <= S_SEARCH;
                    data_rx_latched <= data_rx_wire;
                    syn_reg         <= rx_syndrome_comb;
                    step_cnt        <= 7'b0;
                end
            end
        end
    end
endmodule
