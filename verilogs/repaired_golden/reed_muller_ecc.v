// Repaired Systematic Reed-Muller RM(r,m) Wrapper - Instantiates Generated Repaired Modules
// Architecture: Reed Majority-Logic Peeling Decoder + Re-Encode Bounded-Distance Flags
// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128
// Regenerate: /usr/bin/python3 src/generate_rm_repaired_verilog.py
module reed_muller_ecc #(
    parameter DATA_WIDTH = 8
) (
    input  wire                    clk,
    input  wire                    rst_n,
    input  wire                    encode_en,
    input  wire                    decode_en,
    input  wire [DATA_WIDTH-1:0]   data_in,
    input  wire [2*DATA_WIDTH-1:0] codeword_in,
    output wire [2*DATA_WIDTH-1:0] codeword_out,
    output wire [DATA_WIDTH-1:0]   data_out,
    output wire                    error_detected,
    output wire                    error_corrected,
    output wire                    valid_out
);
    generate
        if (DATA_WIDTH == 4) begin : g_w4
            reed_muller_ecc_w4 u_rm (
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
            reed_muller_ecc_w8 u_rm (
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
            reed_muller_ecc_w16 u_rm (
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
            reed_muller_ecc_w32 u_rm (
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
            reed_muller_ecc_w64 u_rm (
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
            reed_muller_ecc_w128 u_rm (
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
            assign codeword_out    = {(2*DATA_WIDTH){1'b0}};
            assign data_out        = {DATA_WIDTH{1'b0}};
            assign error_detected  = 1'b0;
            assign error_corrected = 1'b0;
            assign valid_out       = 1'b0;
        end
    endgenerate
endmodule
