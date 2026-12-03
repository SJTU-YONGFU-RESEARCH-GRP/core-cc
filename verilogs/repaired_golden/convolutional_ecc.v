// Repaired Convolutional Code Wrapper - Instantiates Generated Repaired Modules
// Rate-1/2 K=3 (7,5)_8 terminated convolutional encoder + register-exchange Viterbi ML decoder
// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128
// Codeword width: CODEWORD_WIDTH = (DATA_WIDTH + 2) * 2 (w4->12, w8->20, w16->36, w32->68, w64->132, w128->260)
// Regenerate: /usr/bin/python3 src/generate_convolutional_repaired_verilog.py
module convolutional_ecc #(
    parameter integer DATA_WIDTH = 8,
    parameter integer CODEWORD_WIDTH = (DATA_WIDTH + 2) * 2
) (
    input  wire                      clk,
    input  wire                      rst_n,
    input  wire                      encode_en,
    input  wire                      decode_en,
    input  wire [DATA_WIDTH-1:0]     data_in,
    input  wire [CODEWORD_WIDTH-1:0] codeword_in,
    output wire [CODEWORD_WIDTH-1:0] codeword_out,
    output wire [DATA_WIDTH-1:0]     data_out,
    output wire                      error_detected,
    output wire                      error_corrected,
    output wire                      valid_out
);
    generate
        if (DATA_WIDTH == 4) begin : g_w4
            convolutional_ecc_w4 u_conv (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),  
                .data_in(data_in),
                .codeword_in(codeword_in),
                .codeword_out(codeword_out),
                .data_out(data_out),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end
        else if (DATA_WIDTH == 8) begin : g_w8
            convolutional_ecc_w8 u_conv (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in),
                .codeword_in(codeword_in),
                .codeword_out(codeword_out),
                .data_out(data_out),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end
        else if (DATA_WIDTH == 16) begin : g_w16
            convolutional_ecc_w16 u_conv (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in),
                .codeword_in(codeword_in),
                .codeword_out(codeword_out),
                .data_out(data_out),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end
        else if (DATA_WIDTH == 32) begin : g_w32
            convolutional_ecc_w32 u_conv (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in),
                .codeword_in(codeword_in),
                .codeword_out(codeword_out),
                .data_out(data_out),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end
        else if (DATA_WIDTH == 64) begin : g_w64
            convolutional_ecc_w64 u_conv (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in),
                .codeword_in(codeword_in),
                .codeword_out(codeword_out),
                .data_out(data_out),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end
        else if (DATA_WIDTH == 128) begin : g_w128
            convolutional_ecc_w128 u_conv (
                .clk(clk),
                .rst_n(rst_n),
                .encode_en(encode_en),
                .decode_en(decode_en),
                .data_in(data_in),
                .codeword_in(codeword_in),
                .codeword_out(codeword_out),
                .data_out(data_out),
                .error_detected(error_detected),
                .error_corrected(error_corrected),
                .valid_out(valid_out)
            );
        end else begin : g_unsupported
            assign codeword_out    = {CODEWORD_WIDTH{1'b0}};
            assign data_out        = {DATA_WIDTH{1'b0}};
            assign error_detected  = 1'b0;
            assign error_corrected = 1'b0;
            assign valid_out       = 1'b0;
        end
    endgenerate
endmodule
