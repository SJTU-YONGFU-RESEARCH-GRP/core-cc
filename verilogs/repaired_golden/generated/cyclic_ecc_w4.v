// Repaired Shortened Cyclic Code codec for DATA_WIDTH=4 (x^4+x+1: N=8, r=4, g=0x13, t=1, d_min>=3)
// Architecture: Combinational GF(2)[x] XOR Encoder + Meggitt Right-Shift Error-Trapping FSM
// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py

module cyclic_ecc_w4 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [3:0]    data_in,
    input  wire [7:0]    codeword_in,
    output reg  [7:0]    codeword_out,
    output reg  [3:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [3:0] G_SHIFTED = 4'h9;
    localparam S_IDLE   = 1'b0;
    localparam S_SEARCH = 1'b1;

    // Combinational Systematic Parity: (data_in << 4) mod g(x)
    wire [3:0] parity_calc;
    assign parity_calc[0] = data_in[0] ^ data_in[3];
    assign parity_calc[1] = data_in[0] ^ data_in[1] ^ data_in[3];
    assign parity_calc[2] = data_in[1] ^ data_in[2];
    assign parity_calc[3] = data_in[2] ^ data_in[3];

    // Combinational Syndrome: S(x) = codeword_in mod g(x)
    wire [3:0] data_rx_wire = codeword_in[7:4];
    wire [3:0] par_rx_wire = codeword_in[3:0];
    wire [3:0] rx_syndrome_comb;
    assign rx_syndrome_comb[0] = data_rx_wire[0] ^ data_rx_wire[3] ^ par_rx_wire[0];
    assign rx_syndrome_comb[1] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ par_rx_wire[1];
    assign rx_syndrome_comb[2] = data_rx_wire[1] ^ data_rx_wire[2] ^ par_rx_wire[2];
    assign rx_syndrome_comb[3] = data_rx_wire[2] ^ data_rx_wire[3] ^ par_rx_wire[3];

    reg state;
    reg [3:0] data_rx_latched;
    reg [3:0] syn_reg;
    reg [4:0] step_cnt;

    wire hit_any = (syn_reg == 4'h1);
    wire [3:0] data_err_mask = (step_cnt >= 5'd4) ? (4'd1 << (step_cnt - 5'd4)) : 4'b0;

    wire [3:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            codeword_out    <= 8'b0;
            data_out        <= 4'b0;
            data_rx_latched <= 4'b0;
            syn_reg         <= 4'b0;
            step_cnt        <= 5'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            if (encode_en) begin
                state           <= S_IDLE;
                codeword_out    <= {data_in, parity_calc};
                data_out        <= 4'b0;
                error_detected  <= 1'b0;
                error_corrected <= 1'b0;
                valid_out       <= 1'b1;
            end else if (state == S_SEARCH) begin
                codeword_out <= 8'b0;
                if (hit_any) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched ^ data_err_mask;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b1;
                    valid_out       <= 1'b1;
                end else if (step_cnt == 5'd7) begin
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
                codeword_out <= 8'b0;
                if (rx_syndrome_comb == 4'b0) begin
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
