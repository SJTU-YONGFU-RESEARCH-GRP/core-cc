// Repaired Golay(23,12) Wrapper - Instantiates Generated Repaired Modules
// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128 (codeword width = ceil(W/8) * 23)
// Regenerate: python3 src/generate_golay_repaired_verilog.py
/* verilator lint_off WIDTHTRUNC */
/* verilator lint_off WIDTHEXPAND */
module golay_ecc #(
    parameter DATA_WIDTH = 8
) (
    input  wire                                      clk,
    input  wire                                      rst_n,
    input  wire                                      encode_en,
    input  wire                                      decode_en,
    input  wire [DATA_WIDTH-1:0]                     data_in,
    input  wire [((DATA_WIDTH + 7) / 8) * 23 - 1:0]  codeword_in,
    output wire [((DATA_WIDTH + 7) / 8) * 23 - 1:0]  codeword_out,
    output wire [DATA_WIDTH-1:0]                     data_out,
    output wire                                      error_detected,
    output wire                                      error_corrected,
    output wire                                      valid_out
);
    generate
        if (DATA_WIDTH == 4) begin : gen_w4
            golay_ecc_w4 u_core (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in[3:0]),
                .codeword_in(codeword_in[22:0]),
                .codeword_out(codeword_out[22:0]),
                .data_out(data_out[3:0]),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end else if (DATA_WIDTH == 8) begin : gen_w8
            golay_ecc_w8 u_core (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in[7:0]),
                .codeword_in(codeword_in[22:0]),
                .codeword_out(codeword_out[22:0]),
                .data_out(data_out[7:0]),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end else if (DATA_WIDTH == 16) begin : gen_w16
            golay_ecc_w16 u_core (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in[15:0]),
                .codeword_in(codeword_in[45:0]),
                .codeword_out(codeword_out[45:0]),
                .data_out(data_out[15:0]),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end else if (DATA_WIDTH == 32) begin : gen_w32
            golay_ecc_w32 u_core (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in[31:0]),
                .codeword_in(codeword_in[91:0]),
                .codeword_out(codeword_out[91:0]),
                .data_out(data_out[31:0]),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end else if (DATA_WIDTH == 64) begin : gen_w64
            golay_ecc_w64 u_core (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in[63:0]),
                .codeword_in(codeword_in[183:0]),
                .codeword_out(codeword_out[183:0]),
                .data_out(data_out[63:0]),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end else if (DATA_WIDTH == 128) begin : gen_w128
            golay_ecc_w128 u_core (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in[127:0]),
                .codeword_in(codeword_in[367:0]),
                .codeword_out(codeword_out[367:0]),
                .data_out(data_out[127:0]),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end else begin : gen_invalid
            initial $fatal(1, "golay_ecc: unsupported DATA_WIDTH=%0d", DATA_WIDTH);
        end
    endgenerate
endmodule
/* verilator lint_on WIDTHTRUNC */
/* verilator lint_on WIDTHEXPAND */
