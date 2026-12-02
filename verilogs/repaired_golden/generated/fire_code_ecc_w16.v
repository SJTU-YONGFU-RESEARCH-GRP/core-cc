// Repaired Systematic Cyclic Fire Code codec for DATA_WIDTH=16 (N=24, r=8, b=3, c=5, p=0xb, g=0x16b, d_min=4)
// Architecture: Combinational XOR Parity Encoder + Meggitt Right-Shift Burst Error-Trapping FSM
// Regenerate: /usr/bin/python3 src/generate_fire_code_repaired_verilog.py

module fire_code_ecc_w16 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [15:0]    data_in,
    input  wire [23:0]    codeword_in,
    output reg  [23:0]    codeword_out,
    output reg  [15:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [7:0] G_SHIFTED = 8'hb5;
    localparam S_IDLE   = 1'b0;
    localparam S_SEARCH = 1'b1;

    // Combinational Systematic Parity: (data_in << 8) mod g(x)
    wire [7:0] parity_calc;
    assign parity_calc[0] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[8] ^ data_in[11] ^ data_in[13] ^ data_in[14];
    assign parity_calc[1] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[15];
    assign parity_calc[2] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[7] ^ data_in[9] ^ data_in[10] ^ data_in[12] ^ data_in[13] ^ data_in[14];
    assign parity_calc[3] = data_in[0] ^ data_in[5] ^ data_in[10] ^ data_in[15];
    assign parity_calc[4] = data_in[1] ^ data_in[6] ^ data_in[11];
    assign parity_calc[5] = data_in[0] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[14];
    assign parity_calc[6] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[6] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[15];
    assign parity_calc[7] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[7] ^ data_in[10] ^ data_in[12] ^ data_in[13];

    // Combinational Syndrome: S(x) = codeword_in mod g(x)
    wire [15:0] data_rx_wire = codeword_in[23:8];
    wire [7:0] par_rx_wire = codeword_in[7:0];
    wire [7:0] rx_syndrome_comb;
    assign rx_syndrome_comb[0] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ par_rx_wire[0];
    assign rx_syndrome_comb[1] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ par_rx_wire[1];
    assign rx_syndrome_comb[2] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[7] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ par_rx_wire[2];
    assign rx_syndrome_comb[3] = data_rx_wire[0] ^ data_rx_wire[5] ^ data_rx_wire[10] ^ data_rx_wire[15] ^ par_rx_wire[3];
    assign rx_syndrome_comb[4] = data_rx_wire[1] ^ data_rx_wire[6] ^ data_rx_wire[11] ^ par_rx_wire[4];
    assign rx_syndrome_comb[5] = data_rx_wire[0] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ par_rx_wire[5];
    assign rx_syndrome_comb[6] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[6] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[15] ^ par_rx_wire[6];
    assign rx_syndrome_comb[7] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ par_rx_wire[7];

    reg state;
    reg [15:0] data_rx_latched;
    reg [7:0] syn_reg;
    reg [4:0] step_cnt;

    wire [4:0] trap_end_step = step_cnt + (syn_reg[2] ? 5'd3 : (syn_reg[1] ? 5'd2 : 5'd1));
    wire trap_hit = syn_reg[0] && (syn_reg[7:3] == 5'b0) && (trap_end_step <= 5'd24);

    reg [15:0] data_err_mask;
    always @(*) begin
        if (step_cnt >= 5'd8) begin
            data_err_mask = {{13{1'b0}}, syn_reg[2:0]} << (step_cnt - 5'd8);
        end else if ((5'd8 - step_cnt) < 5'd3) begin
            data_err_mask = {{13{1'b0}}, syn_reg[2:0]} >> (5'd8 - step_cnt);
        end else begin
            data_err_mask = 16'b0;
        end
    end

    wire [7:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            codeword_out    <= 24'b0;
            data_out        <= 16'b0;
            data_rx_latched <= 16'b0;
            syn_reg         <= 8'b0;
            step_cnt        <= 5'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                state           <= S_IDLE;
                codeword_out    <= {data_in, parity_calc};
                data_out        <= 16'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (state == S_SEARCH) begin
                codeword_out <= 24'b0;
                if (trap_hit) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched ^ data_err_mask;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b1;
                    valid_out       <= 1'b1;
                end else if (step_cnt == 5'd23) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    syn_reg  <= syn_divx_next;
                    step_cnt <= step_cnt + 5'd1;
                end
            end else if (decode_en) begin
                codeword_out <= 24'b0;
                if (rx_syndrome_comb == 8'b0) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_wire;
                    error_detected  <= 1'b0;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    state           <= S_SEARCH;
                    data_rx_latched <= data_rx_wire;
                    syn_reg         <= rx_syndrome_comb;
                    step_cnt        <= 5'b0;
                end
            end
        end
    end
endmodule
