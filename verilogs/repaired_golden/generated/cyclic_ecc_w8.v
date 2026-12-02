// Repaired Shortened Cyclic Code codec for DATA_WIDTH=8 (CRC-8-CCITT: N=16, r=8, g=0x107, t=1, d_min>=4)
// Architecture: Combinational GF(2)[x] XOR Encoder + Meggitt Right-Shift Error-Trapping FSM
// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py

module cyclic_ecc_w8 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [7:0]    data_in,
    input  wire [15:0]    codeword_in,
    output reg  [15:0]    codeword_out,
    output reg  [7:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [7:0] G_SHIFTED = 8'h83;
    localparam S_IDLE   = 1'b0;
    localparam S_SEARCH = 1'b1;

    // Combinational Systematic Parity: (data_in << 8) mod g(x)
    wire [7:0] parity_calc;
    assign parity_calc[0] = data_in[0] ^ data_in[6] ^ data_in[7];
    assign parity_calc[1] = data_in[0] ^ data_in[1] ^ data_in[6];
    assign parity_calc[2] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[6];
    assign parity_calc[3] = data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[7];
    assign parity_calc[4] = data_in[2] ^ data_in[3] ^ data_in[4];
    assign parity_calc[5] = data_in[3] ^ data_in[4] ^ data_in[5];
    assign parity_calc[6] = data_in[4] ^ data_in[5] ^ data_in[6];
    assign parity_calc[7] = data_in[5] ^ data_in[6] ^ data_in[7];

    // Combinational Syndrome: S(x) = codeword_in mod g(x)
    wire [7:0] data_rx_wire = codeword_in[15:8];
    wire [7:0] par_rx_wire = codeword_in[7:0];
    wire [7:0] rx_syndrome_comb;
    assign rx_syndrome_comb[0] = data_rx_wire[0] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ par_rx_wire[0];
    assign rx_syndrome_comb[1] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[6] ^ par_rx_wire[1];
    assign rx_syndrome_comb[2] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[6] ^ par_rx_wire[2];
    assign rx_syndrome_comb[3] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[7] ^ par_rx_wire[3];
    assign rx_syndrome_comb[4] = data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ par_rx_wire[4];
    assign rx_syndrome_comb[5] = data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ par_rx_wire[5];
    assign rx_syndrome_comb[6] = data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ par_rx_wire[6];
    assign rx_syndrome_comb[7] = data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ par_rx_wire[7];

    reg state;
    reg [7:0] data_rx_latched;
    reg [7:0] syn_reg;
    reg [5:0] step_cnt;

    wire hit_any = (syn_reg == 8'h1);
    wire [7:0] data_err_mask = (step_cnt >= 6'd8) ? (8'd1 << (step_cnt - 6'd8)) : 8'b0;

    wire [7:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            codeword_out    <= 16'b0;
            data_out        <= 8'b0;
            data_rx_latched <= 8'b0;
            syn_reg         <= 8'b0;
            step_cnt        <= 6'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                state           <= S_IDLE;
                codeword_out    <= {data_in, parity_calc};
                data_out        <= 8'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (state == S_SEARCH) begin
                codeword_out <= 16'b0;
                if (hit_any) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched ^ data_err_mask;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b1;
                    valid_out       <= 1'b1;
                end else if (step_cnt == 6'd15) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b0;
                    valid_out       <= 1'b1;
                end else begin
                    syn_reg  <= syn_divx_next;
                    step_cnt <= step_cnt + 6'd1;
                end
            end else if (decode_en) begin
                codeword_out <= 16'b0;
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
                    step_cnt        <= 6'b0;
                end
            end
        end
    end
endmodule
