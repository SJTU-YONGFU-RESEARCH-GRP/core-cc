#!/usr/bin/env python3
"""Generate repaired_golden Golay(23,12) RTL wrapper and width modules.

Writes:
  verilogs/repaired_golden/golay_ecc.v
  verilogs/repaired_golden/generated/golay_ecc_w{4,8,16,32,64,128}.v

Fixes over raw_llm_generated Golay RTL:
  1. Drives golay_23_12_block.error_detected = (syndrome != 11'h000) (was UNDRIVEN).
  2. Registers error_detected and error_corrected synchronously inside the
     encode_en / decode_en state block instead of continuous assign on output reg,
     guaranteeing det=0, cor=0 during encode_en and clean flag isolation.
  3. Zeroes data_out during encode_en and codeword_out during decode_en.
"""

from __future__ import annotations

import sys
from pathlib import Path
from typing import List

SRC_DIR = Path(__file__).resolve().parent
ROOT_DIR = SRC_DIR.parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from golay_codec import GOLAY_N, GOLAY_SUPPORTED_WIDTHS, build_golay_syndrome_table  # noqa: E402

REPAIRED_DIR = ROOT_DIR / "verilogs" / "repaired_golden"
GEN_DIR = REPAIRED_DIR / "generated"


def emit_golay_block_module() -> List[str]:
    """Emit the shared combinational Golay(23,12) single-block codec."""
    table = build_golay_syndrome_table()
    lines = [
        "`ifndef GOLAY_23_12_BLOCK_DEF",
        "`define GOLAY_23_12_BLOCK_DEF",
        "/* verilator lint_off DECLFILENAME */",
        "module golay_23_12_block (",
        "    input  wire [7:0]  data_in,",
        "    input  wire [22:0] codeword_in,",
        "    output wire [22:0] codeword_out,",
        "    output wire [7:0]  data_out,",
        "    output wire        error_detected,",
        "    output wire        error_corrected",
        ");",
        "    function automatic [10:0] calc_remainder;",
        "        input [22:0] message;",
        "        integer i;",
        "        reg [22:0] d;",
        "        begin",
        "            d = message;",
        "            for (i = 22; i >= 11; i = i - 1) begin",
        "                if (d[i]) begin",
        "                    d[i -: 12] = d[i -: 12] ^ 12'hC75;",
        "                end",
        "            end",
        "            calc_remainder = d[10:0];",
        "        end",
        "    endfunction",
        "",
        "    wire [22:0] padded_msg = {4'b0, data_in, 11'b0};",
        "    wire [10:0] check_bits = calc_remainder(padded_msg);",
        "    assign codeword_out = padded_msg | {12'b0, check_bits};",
        "",
        "    wire [10:0] syndrome = calc_remainder(codeword_in);",
        "    reg  [22:0] error_pattern;",
        "    always @(*) begin",
        "        case (syndrome)",
        "            11'h000: error_pattern = 23'h000000;",
    ]
    for syn in sorted(k for k in table if k != 0):
        err = table[syn]
        wt = bin(err).count("1")
        lines.append(f"            11'h{syn:03X}: error_pattern = 23'h{err:06X}; // {wt}-bit error")
    lines += [
        "            default: error_pattern = 23'h000000;",
        "        endcase",
        "    end",
        "",
        "    /* verilator lint_off UNUSEDSIGNAL */",
        "    wire [22:0] corrected_cw = codeword_in ^ error_pattern;",
        "    /* verilator lint_on UNUSEDSIGNAL */",
        "    assign data_out        = corrected_cw[18:11];",
        "    assign error_detected  = (syndrome != 11'h000);",
        "    assign error_corrected = (error_pattern != 23'h000000);",
        "endmodule",
        "/* verilator lint_on DECLFILENAME */",
        "`endif",
        "",
    ]
    return lines


def emit_golay_width_module(width: int) -> str:
    """Generate golay_ecc_w<width>.v with synchronous registered outputs/flags."""
    num_blocks = (width + 7) // 8
    cw_width = num_blocks * GOLAY_N

    lines = [
        f"// Repaired Golay(23,12) t=3 hardware codec for DATA_WIDTH={width}",
        "// Generator polynomial: 0xC75 (x^11 + x^10 + x^6 + x^5 + x^4 + x^2 + 1)",
        "// Regenerate: python3 src/generate_golay_repaired_verilog.py",
        "",
    ]
    lines += emit_golay_block_module()
    lines += [
        f"module golay_ecc_w{width} (",
        "    input  wire                    clk,",
        "    input  wire                    rst_n,",
        "    input  wire                    encode_en,",
        "    input  wire                    decode_en,",
        f"    input  wire [{width-1}:0]            data_in,",
        f"    input  wire [{cw_width-1}:0]            codeword_in,",
        f"    output reg  [{cw_width-1}:0]            codeword_out,",
        f"    output reg  [{width-1}:0]            data_out,",
        "    output reg                     error_detected,",
        "    output reg                     error_corrected,",
        "    output reg                     valid_out",
        ");",
        f"    wire [{cw_width-1}:0] enc_cw_comb;",
        f"    wire [{width-1}:0] dec_data_comb;",
        f"    wire [{num_blocks-1}:0] err_det_vec;",
        f"    wire [{num_blocks-1}:0] err_corr_vec;",
        "",
    ]

    for blk in range(num_blocks):
        lo = blk * 8
        hi = min((blk + 1) * 8 - 1, width - 1)
        mapped = hi - lo + 1
        pad = 8 - mapped
        in_expr = f"data_in[{hi}:{lo}]" if pad == 0 else f"{{{pad}'b0, data_in[{hi}:{lo}]}}"
        cw_lo = blk * GOLAY_N
        cw_hi = cw_lo + GOLAY_N - 1
        if pad > 0:
            lines.append("    /* verilator lint_off UNUSEDSIGNAL */")
        lines.append(f"    wire [7:0] blk_d_out_{blk};")
        if pad > 0:
            lines.append("    /* verilator lint_on UNUSEDSIGNAL */")
        lines += [
            f"    golay_23_12_block u_blk_{blk} (",
            f"        .data_in({in_expr}),",
            f"        .codeword_in(codeword_in[{cw_hi}:{cw_lo}]),",
            f"        .codeword_out(enc_cw_comb[{cw_hi}:{cw_lo}]),",
            f"        .data_out(blk_d_out_{blk}),",
            f"        .error_detected(err_det_vec[{blk}]),",
            f"        .error_corrected(err_corr_vec[{blk}])",
            "    );",
            f"    assign dec_data_comb[{hi}:{lo}] = blk_d_out_{blk}[{mapped-1}:0];",
            "",
        ]

    lines += [
        "    always @(posedge clk or negedge rst_n) begin",
        "        if (!rst_n) begin",
        f"            codeword_out    <= {cw_width}'b0;",
        f"            data_out        <= {width}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b0;",
        "        end else if (encode_en) begin",
        "            codeword_out    <= enc_cw_comb;",
        f"            data_out        <= {width}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b1;",
        "        end else if (decode_en) begin",
        f"            codeword_out    <= {cw_width}'b0;",
        "            data_out        <= dec_data_comb;",
        "            error_detected  <= |err_det_vec;",
        "            error_corrected <= |err_corr_vec;",
        "            valid_out       <= 1'b1;",
        "        end else begin",
        "            valid_out       <= 1'b0;",
        "        end",
        "    end",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def emit_golay_wrapper() -> str:
    """Generate parameterized top-level verilogs/repaired_golden/golay_ecc.v."""
    lines = [
        "// Repaired Golay(23,12) Wrapper - Instantiates Generated Repaired Modules",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128 (codeword width = ceil(W/8) * 23)",
        "// Regenerate: python3 src/generate_golay_repaired_verilog.py",
        "/* verilator lint_off WIDTHTRUNC */",
        "/* verilator lint_off WIDTHEXPAND */",
        "module golay_ecc #(",
        "    parameter DATA_WIDTH = 8",
        ") (",
        "    input  wire                                      clk,",
        "    input  wire                                      rst_n,",
        "    input  wire                                      encode_en,",
        "    input  wire                                      decode_en,",
        "    input  wire [DATA_WIDTH-1:0]                     data_in,",
        "    input  wire [((DATA_WIDTH + 7) / 8) * 23 - 1:0]  codeword_in,",
        "    output wire [((DATA_WIDTH + 7) / 8) * 23 - 1:0]  codeword_out,",
        "    output wire [DATA_WIDTH-1:0]                     data_out,",
        "    output wire                                      error_detected,",
        "    output wire                                      error_corrected,",
        "    output wire                                      valid_out",
        ");",
        "    generate",
    ]
    for idx, w in enumerate(GOLAY_SUPPORTED_WIDTHS):
        cw_hi = ((w + 7) // 8) * GOLAY_N - 1
        kw = "if" if idx == 0 else "end else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : gen_w{w}",
            f"            golay_ecc_w{w} u_core (",
            "                .clk(clk),",
            "                .rst_n(rst_n),",
            "                .encode_en(encode_en),",
            "                .decode_en(decode_en),",
            f"                .data_in(data_in[{w-1}:0]),",
            f"                .codeword_in(codeword_in[{cw_hi}:0]),",
            f"                .codeword_out(codeword_out[{cw_hi}:0]),",
            f"                .data_out(data_out[{w-1}:0]),",
            "                .error_detected(error_detected),",
            "                .error_corrected(error_corrected),",
            "                .valid_out(valid_out)",
            "            );",
        ]
    lines += [
        "        end else begin : gen_invalid",
        "            initial $fatal(1, \"golay_ecc: unsupported DATA_WIDTH=%0d\", DATA_WIDTH);",
        "        end",
        "    endgenerate",
        "endmodule",
        "/* verilator lint_on WIDTHTRUNC */",
        "/* verilator lint_on WIDTHEXPAND */",
        "",
    ]
    return "\n".join(lines)


def main() -> None:
    REPAIRED_DIR.mkdir(parents=True, exist_ok=True)
    GEN_DIR.mkdir(parents=True, exist_ok=True)

    wrapper_path = REPAIRED_DIR / "golay_ecc.v"
    wrapper_path.write_text(emit_golay_wrapper(), encoding="utf-8")
    print(f"Wrote {wrapper_path}")

    for w in GOLAY_SUPPORTED_WIDTHS:
        out_path = GEN_DIR / f"golay_ecc_w{w}.v"
        out_path.write_text(emit_golay_width_module(w), encoding="utf-8")
        print(f"Wrote {out_path}")


if __name__ == "__main__":
    main()
