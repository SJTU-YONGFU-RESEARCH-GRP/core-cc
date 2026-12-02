// Repaired Shortened Cyclic Code codec for DATA_WIDTH=16 (CRC-16-T10-DIF: N=32, r=16, g=0x18bb7, t=2, d_min>=6)
// Architecture: Combinational GF(2)[x] XOR Encoder + Meggitt Right-Shift Error-Trapping FSM
// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py

module cyclic_ecc_w16 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [15:0]    data_in,
    input  wire [31:0]    codeword_in,
    output reg  [31:0]    codeword_out,
    output reg  [15:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);

    localparam [15:0] G_SHIFTED = 16'hc5db;
    localparam S_IDLE   = 1'b0;
    localparam S_SEARCH = 1'b1;

    // Combinational Systematic Parity: (data_in << 16) mod g(x)
    wire [15:0] parity_calc;
    assign parity_calc[0] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[10] ^ data_in[12] ^ data_in[13] ^ data_in[15];
    assign parity_calc[1] = data_in[0] ^ data_in[5] ^ data_in[6] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[14] ^ data_in[15];
    assign parity_calc[2] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[4] ^ data_in[9] ^ data_in[10] ^ data_in[11];
    assign parity_calc[3] = data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[10] ^ data_in[11] ^ data_in[12];
    assign parity_calc[4] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[10] ^ data_in[11] ^ data_in[15];
    assign parity_calc[5] = data_in[0] ^ data_in[3] ^ data_in[7] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[15];
    assign parity_calc[6] = data_in[1] ^ data_in[4] ^ data_in[8] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[14];
    assign parity_calc[7] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[9];
    assign parity_calc[8] = data_in[0] ^ data_in[3] ^ data_in[5] ^ data_in[8] ^ data_in[12] ^ data_in[13] ^ data_in[15];
    assign parity_calc[9] = data_in[0] ^ data_in[2] ^ data_in[3] ^ data_in[7] ^ data_in[9] ^ data_in[10] ^ data_in[12] ^ data_in[14] ^ data_in[15];
    assign parity_calc[10] = data_in[1] ^ data_in[3] ^ data_in[4] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[15];
    assign parity_calc[11] = data_in[0] ^ data_in[1] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[7] ^ data_in[9] ^ data_in[10] ^ data_in[11] ^ data_in[13] ^ data_in[14] ^ data_in[15];
    assign parity_calc[12] = data_in[1] ^ data_in[2] ^ data_in[4] ^ data_in[6] ^ data_in[7] ^ data_in[8] ^ data_in[10] ^ data_in[11] ^ data_in[12] ^ data_in[14] ^ data_in[15];
    assign parity_calc[13] = data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[7] ^ data_in[8] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[13] ^ data_in[15];
    assign parity_calc[14] = data_in[3] ^ data_in[4] ^ data_in[6] ^ data_in[8] ^ data_in[9] ^ data_in[10] ^ data_in[12] ^ data_in[13] ^ data_in[14];
    assign parity_calc[15] = data_in[0] ^ data_in[1] ^ data_in[2] ^ data_in[3] ^ data_in[5] ^ data_in[6] ^ data_in[9] ^ data_in[11] ^ data_in[12] ^ data_in[14];

    // Combinational Syndrome: S(x) = codeword_in mod g(x)
    wire [15:0] data_rx_wire = codeword_in[31:16];
    wire [15:0] par_rx_wire = codeword_in[15:0];
    wire [15:0] rx_syndrome_comb;
    assign rx_syndrome_comb[0] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ par_rx_wire[0];
    assign rx_syndrome_comb[1] = data_rx_wire[0] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ par_rx_wire[1];
    assign rx_syndrome_comb[2] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ par_rx_wire[2];
    assign rx_syndrome_comb[3] = data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ par_rx_wire[3];
    assign rx_syndrome_comb[4] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[15] ^ par_rx_wire[4];
    assign rx_syndrome_comb[5] = data_rx_wire[0] ^ data_rx_wire[3] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ par_rx_wire[5];
    assign rx_syndrome_comb[6] = data_rx_wire[1] ^ data_rx_wire[4] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ par_rx_wire[6];
    assign rx_syndrome_comb[7] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[9] ^ par_rx_wire[7];
    assign rx_syndrome_comb[8] = data_rx_wire[0] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[8] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ par_rx_wire[8];
    assign rx_syndrome_comb[9] = data_rx_wire[0] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[7] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ par_rx_wire[9];
    assign rx_syndrome_comb[10] = data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ par_rx_wire[10];
    assign rx_syndrome_comb[11] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ par_rx_wire[11];
    assign rx_syndrome_comb[12] = data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[10] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ data_rx_wire[15] ^ par_rx_wire[12];
    assign rx_syndrome_comb[13] = data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[7] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[15] ^ par_rx_wire[13];
    assign rx_syndrome_comb[14] = data_rx_wire[3] ^ data_rx_wire[4] ^ data_rx_wire[6] ^ data_rx_wire[8] ^ data_rx_wire[9] ^ data_rx_wire[10] ^ data_rx_wire[12] ^ data_rx_wire[13] ^ data_rx_wire[14] ^ par_rx_wire[14];
    assign rx_syndrome_comb[15] = data_rx_wire[0] ^ data_rx_wire[1] ^ data_rx_wire[2] ^ data_rx_wire[3] ^ data_rx_wire[5] ^ data_rx_wire[6] ^ data_rx_wire[9] ^ data_rx_wire[11] ^ data_rx_wire[12] ^ data_rx_wire[14] ^ par_rx_wire[15];

    reg state;
    reg [15:0] data_rx_latched;
    reg [15:0] syn_reg;
    reg [6:0] step_cnt;

    reg hit_any;
    reg [6:0] hit_delta;
    always @(*) begin
        hit_any   = 1'b0;
        hit_delta = 7'd0;
        if (syn_reg == 16'h1) begin
            hit_any   = 1'b1;
            hit_delta = 7'd0;
        end else if ((syn_reg == 16'h3) && ((step_cnt + 7'd1) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd1;
        end else if ((syn_reg == 16'h5) && ((step_cnt + 7'd2) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd2;
        end else if ((syn_reg == 16'h9) && ((step_cnt + 7'd3) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd3;
        end else if ((syn_reg == 16'h11) && ((step_cnt + 7'd4) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd4;
        end else if ((syn_reg == 16'h21) && ((step_cnt + 7'd5) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd5;
        end else if ((syn_reg == 16'h41) && ((step_cnt + 7'd6) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd6;
        end else if ((syn_reg == 16'h81) && ((step_cnt + 7'd7) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd7;
        end else if ((syn_reg == 16'h101) && ((step_cnt + 7'd8) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd8;
        end else if ((syn_reg == 16'h201) && ((step_cnt + 7'd9) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd9;
        end else if ((syn_reg == 16'h401) && ((step_cnt + 7'd10) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd10;
        end else if ((syn_reg == 16'h801) && ((step_cnt + 7'd11) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd11;
        end else if ((syn_reg == 16'h1001) && ((step_cnt + 7'd12) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd12;
        end else if ((syn_reg == 16'h2001) && ((step_cnt + 7'd13) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd13;
        end else if ((syn_reg == 16'h4001) && ((step_cnt + 7'd14) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd14;
        end else if ((syn_reg == 16'h8001) && ((step_cnt + 7'd15) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd15;
        end else if ((syn_reg == 16'h8bb6) && ((step_cnt + 7'd16) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd16;
        end else if ((syn_reg == 16'h9cd8) && ((step_cnt + 7'd17) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd17;
        end else if ((syn_reg == 16'hb204) && ((step_cnt + 7'd18) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd18;
        end else if ((syn_reg == 16'hefbc) && ((step_cnt + 7'd19) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd19;
        end else if ((syn_reg == 16'h54cc) && ((step_cnt + 7'd20) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd20;
        end else if ((syn_reg == 16'ha99b) && ((step_cnt + 7'd21) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd21;
        end else if ((syn_reg == 16'hd882) && ((step_cnt + 7'd22) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd22;
        end else if ((syn_reg == 16'h3ab0) && ((step_cnt + 7'd23) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd23;
        end else if ((syn_reg == 16'h7563) && ((step_cnt + 7'd24) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd24;
        end else if ((syn_reg == 16'heac5) && ((step_cnt + 7'd25) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd25;
        end else if ((syn_reg == 16'h5e3e) && ((step_cnt + 7'd26) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd26;
        end else if ((syn_reg == 16'hbc7f) && ((step_cnt + 7'd27) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd27;
        end else if ((syn_reg == 16'hf34a) && ((step_cnt + 7'd28) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd28;
        end else if ((syn_reg == 16'h6d20) && ((step_cnt + 7'd29) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd29;
        end else if ((syn_reg == 16'hda43) && ((step_cnt + 7'd30) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd30;
        end else if ((syn_reg == 16'h3f32) && ((step_cnt + 7'd31) < 7'd32)) begin
            hit_any   = 1'b1;
            hit_delta = 7'd31;
        end
    end

    wire [6:0] pos2 = step_cnt + hit_delta;
    wire [15:0] err_mask1 = (step_cnt >= 7'd16) ? (16'd1 << (step_cnt - 7'd16)) : 16'b0;
    wire [15:0] err_mask2 = ((hit_delta != 7'd0) && (pos2 >= 7'd16)) ? (16'd1 << (pos2 - 7'd16)) : 16'b0;
    wire [15:0] data_err_mask = err_mask1 ^ err_mask2;

    wire [15:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            codeword_out    <= 32'b0;
            data_out        <= 16'b0;
            data_rx_latched <= 16'b0;
            syn_reg         <= 16'b0;
            step_cnt        <= 7'b0;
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
                codeword_out <= 32'b0;
                if (hit_any) begin
                    state           <= S_IDLE;
                    data_out        <= data_rx_latched ^ data_err_mask;
                    error_detected  <= 1'b1;
                    error_corrected <= 1'b1;
                    valid_out       <= 1'b1;
                end else if (step_cnt == 7'd31) begin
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
                codeword_out <= 32'b0;
                if (rx_syndrome_comb == 16'b0) begin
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
