// Repaired Shortened Cyclic Code Wrapper - Instantiates Generated Repaired Modules
// Architecture: GF(2)[x] XOR Encoder + Meggitt Error-Trapping FSM (t=1 SEC/SEC-DED, t=2 DEC)
// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128
// Codeword widths: w4->8, w8->16, w16->32, w32->64, w64->96, w128->160
// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py
module cyclic_ecc #(
    parameter DATA_WIDTH = 8,
    parameter integer CW_WIDTH = (DATA_WIDTH <= 4) ? 8 :
                                 ((DATA_WIDTH <= 8) ? 16 :
                                 ((DATA_WIDTH <= 16) ? 32 : (DATA_WIDTH + 32)))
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
            cyclic_ecc_w4 u_cyclic (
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
            cyclic_ecc_w8 u_cyclic (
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
            cyclic_ecc_w16 u_cyclic (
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
            cyclic_ecc_w32 u_cyclic (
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
            cyclic_ecc_w64 u_cyclic (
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
            cyclic_ecc_w128 u_cyclic (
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
