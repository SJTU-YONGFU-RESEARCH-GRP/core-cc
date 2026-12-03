// Repaired 2D SECDED x SECDED Product Code Wrapper - Instantiates Generated Modules
// 2D matrix: w4->36, w8->48, w16->64, w32->104, w64->169, w128->286 bits (d_min=16, t=7)
// Regenerate: /usr/bin/python3 src/generate_product_code_repaired_verilog.py
module product_code_ecc #(
    parameter integer DATA_WIDTH = 8,
    parameter integer CW_WIDTH = (DATA_WIDTH <= 4)  ? 36  :
                                 ((DATA_WIDTH <= 8)  ? 48  :
                                 ((DATA_WIDTH <= 16) ? 64  :
                                 ((DATA_WIDTH <= 32) ? 104 :
                                 ((DATA_WIDTH <= 64) ? 169 : 286))))
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  encode_en,
    input  wire                  decode_en,
    input  wire [DATA_WIDTH-1:0] data_in,
    input  wire [CW_WIDTH-1:0]   codeword_in,
    output wire [CW_WIDTH-1:0]   codeword_out,
    output wire [DATA_WIDTH-1:0] data_out,
    output wire                  error_detected,
    output wire                  error_corrected,
    output wire                  valid_out
);
    generate
        if (DATA_WIDTH == 4) begin : g_w4
            product_code_ecc_w4 u_prod (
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
            product_code_ecc_w8 u_prod (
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
            product_code_ecc_w16 u_prod (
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
            product_code_ecc_w32 u_prod (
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
            product_code_ecc_w64 u_prod (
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
            product_code_ecc_w128 u_prod (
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
            assign codeword_out    = {CW_WIDTH{1'b0}};
            assign data_out        = {DATA_WIDTH{1'b0}};
            assign error_detected  = 1'b0;
            assign error_corrected = 1'b0;
            assign valid_out       = 1'b0;
        end
    endgenerate
endmodule
