#!/usr/bin/env python3
"""Metaprogrammed Rate-1/2 K=3 (7, 5)_8 Convolutional Code RTL generator for CORE-CC repaired_golden.

Generates:
  - verilogs/repaired_golden/convolutional_ecc.v                     (parameterized DATA_WIDTH wrapper)
  - verilogs/repaired_golden/generated/convolutional_ecc_w{4..128}.v (XOR trellis encoder + Viterbi FSM)

Every generated module is bit-exact against src/convolutional_codec.py (ConvolutionalCodec)
and passes `verilator --lint-only -Wall` with zero warnings.
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import List

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from convolutional_codec import CONV_SUPPORTED_WIDTHS, ConvolutionalCodec  # noqa: E402

OUT_DIR = ROOT / "verilogs" / "repaired_golden"
GEN_DIR = OUT_DIR / "generated"


def emit_convolutional_width_module(width: int) -> str:
    """Emit standalone convolutional_ecc_w{width}.v module."""
    codec = ConvolutionalCodec.for_width(width)
    n = codec.n
    steps = codec.steps
    bit_idx_w = width.bit_length() - 1
    step_bits = steps.bit_length()

    lines: List[str] = [
        f"// Repaired Rate-1/2 K=3 (7,5)_8 Terminated Convolutional Code codec for DATA_WIDTH={width} "
        f"(N={n}, steps={steps}, d_min={codec.d_min}, t={codec.t})",
        "// Architecture: Combinational GF(2) Trellis Encoder + Register-Exchange Viterbi ML FSM",
        "// Regenerate: /usr/bin/python3 src/generate_convolutional_repaired_verilog.py",
        "",
        f"module convolutional_ecc_w{width} (",
        "    input  wire            clk,",
        "    input  wire            rst_n,",
        "    input  wire            encode_en,",
        "    input  wire            decode_en,",
        f"    input  wire [{width-1}:0]    data_in,",
        f"    input  wire [{n-1}:0]    codeword_in,",
        f"    output reg  [{n-1}:0]    codeword_out,",
        f"    output reg  [{width-1}:0]    data_out,",
        "    output reg             error_detected,",
        "    output reg             error_corrected,",
        "    output reg             valid_out",
        ");",
        "",
        "    localparam S_IDLE = 1'b0;",
        "    localparam S_RUN  = 1'b1;",
        "    localparam [9:0] PM_INF = 10'd300;",
        "",
        f"    // Combinational Rate-1/2 K=3 (7,5)_8 Encoder ({width} data + 2 zero tail bits)",
        f"    wire [{n-1}:0] encoded_comb;",
    ]

    for step in range(steps):
        o1_terms = [f"data_in[{t}]" for t in (step, step - 1, step - 2) if 0 <= t < width]
        o2_terms = [f"data_in[{t}]" for t in (step, step - 2) if 0 <= t < width]
        o1_expr = " ^ ".join(o1_terms) if o1_terms else "1'b0"
        o2_expr = " ^ ".join(o2_terms) if o2_terms else "1'b0"
        lines.append(f"    assign encoded_comb[{2 * step}]     = {o1_expr};")
        lines.append(f"    assign encoded_comb[{2 * step + 1}] = {o2_expr};")

    lines += [
        "",
        "    reg fsm_state;",
        f"    reg [{n-1}:0] cw_shift;",
        f"    reg [{step_bits-1}:0] step_cnt;",
        "    reg [9:0] pm0, pm1, pm2, pm3;",
        f"    reg [{width-1}:0] path0, path1, path2, path3;",
        "",
        "    wire [1:0] rx_pair = cw_shift[1:0];",
        f"    wire is_tail = (step_cnt >= {step_bits}'d{width});",
        f"    wire [{width-1}:0] step_bit_mask = is_tail ? {width}'b0 : "
        f"({{{width - 1}'b0, 1'b1}} << step_cnt[{bit_idx_w - 1}:0]);",
        "",
        "    // 2-bit Hamming branch metrics for expected output pairs (o2, o1) in {00, 11, 01, 10}",
        "    wire [9:0] bm_00 = {8'b0, ({1'b0, rx_pair[1]}  + {1'b0, rx_pair[0]})};",
        "    wire [9:0] bm_11 = {8'b0, ({1'b0, ~rx_pair[1]} + {1'b0, ~rx_pair[0]})};",
        "    wire [9:0] bm_01 = {8'b0, ({1'b0, rx_pair[1]}  + {1'b0, ~rx_pair[0]})};",
        "    wire [9:0] bm_10 = {8'b0, ({1'b0, ~rx_pair[1]} + {1'b0, rx_pair[0]})};",
        "",
        "    // 4-state ACS candidates with canonical tie-break (c0 <= c1 selects p0)",
        "    wire [9:0] c0_0 = pm0 + bm_00;",
        "    wire [9:0] c1_0 = pm2 + bm_11;",
        "    wire sel0_p0    = (c0_0 <= c1_0);",
        "    wire [9:0] next_pm0 = sel0_p0 ? c0_0 : c1_0;",
        f"    wire [{width-1}:0] next_path0 = sel0_p0 ? path0 : path2;",
        "",
        "    wire [9:0] c0_1 = pm0 + bm_11;",
        "    wire [9:0] c1_1 = pm2 + bm_00;",
        "    wire sel1_p0    = (c0_1 <= c1_1);",
        "    wire [9:0] next_pm1 = is_tail ? PM_INF : (sel1_p0 ? c0_1 : c1_1);",
        f"    wire [{width-1}:0] next_path1 = is_tail ? {width}'b0 : ((sel1_p0 ? path0 : path2) | step_bit_mask);",
        "",
        "    wire [9:0] c0_2 = pm1 + bm_01;",
        "    wire [9:0] c1_2 = pm3 + bm_10;",
        "    wire sel2_p0    = (c0_2 <= c1_2);",
        "    wire [9:0] next_pm2 = sel2_p0 ? c0_2 : c1_2;",
        f"    wire [{width-1}:0] next_path2 = sel2_p0 ? path1 : path3;",
        "",
        "    wire [9:0] c0_3 = pm1 + bm_10;",
        "    wire [9:0] c1_3 = pm3 + bm_01;",
        "    wire sel3_p0    = (c0_3 <= c1_3);",
        "    wire [9:0] next_pm3 = is_tail ? PM_INF : (sel3_p0 ? c0_3 : c1_3);",
        f"    wire [{width-1}:0] next_path3 = is_tail ? {width}'b0 : ((sel3_p0 ? path1 : path3) | step_bit_mask);",
        "",
        "    always @(posedge clk or negedge rst_n) begin",
        "        if (!rst_n) begin",
        "            fsm_state       <= S_IDLE;",
        f"            cw_shift        <= {n}'b0;",
        f"            step_cnt        <= {step_bits}'b0;",
        "            pm0             <= 10'd0;",
        "            pm1             <= PM_INF;",
        "            pm2             <= PM_INF;",
        "            pm3             <= PM_INF;",
        f"            path0           <= {width}'b0;",
        f"            path1           <= {width}'b0;",
        f"            path2           <= {width}'b0;",
        f"            path3           <= {width}'b0;",
        f"            codeword_out    <= {n}'b0;",
        f"            data_out        <= {width}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b0;",
        "        end else begin",
        "            valid_out <= 1'b0;",
        "            if (encode_en) begin",
        "                fsm_state       <= S_IDLE;",
        "                codeword_out    <= encoded_comb;",
        f"                data_out        <= {width}'b0;",
        "                error_detected  <= 1'b0;",
        "                error_corrected <= 1'b0;",
        "                valid_out       <= 1'b1;",
        "            end else if (fsm_state == S_RUN) begin",
        f"                codeword_out <= {n}'b0;",
        f"                if (step_cnt == {step_bits}'d{steps - 1}) begin",
        "                    fsm_state       <= S_IDLE;",
        "                    data_out        <= next_path0;",
        "                    error_detected  <= (next_pm0 != 10'd0);",
        "                    error_corrected <= (next_pm0 >= 10'd1) && (next_pm0 <= 10'd2);",
        "                    valid_out       <= 1'b1;",
        "                end else begin",
        f"                    cw_shift <= {{2'b00, cw_shift[{n - 1}:2]}};",
        f"                    step_cnt <= step_cnt + {step_bits}'d1;",
        "                    pm0      <= next_pm0;",
        "                    pm1      <= next_pm1;",
        "                    pm2      <= next_pm2;",
        "                    pm3      <= next_pm3;",
        "                    path0    <= next_path0;",
        "                    path1    <= next_path1;",
        "                    path2    <= next_path2;",
        "                    path3    <= next_path3;",
        "                end",
        "            end else if (decode_en) begin",
        "                fsm_state    <= S_RUN;",
        "                cw_shift     <= codeword_in;",
        f"                step_cnt     <= {step_bits}'b0;",
        "                pm0          <= 10'd0;",
        "                pm1          <= PM_INF;",
        "                pm2          <= PM_INF;",
        "                pm3          <= PM_INF;",
        f"                path0        <= {width}'b0;",
        f"                path1        <= {width}'b0;",
        f"                path2        <= {width}'b0;",
        f"                path3        <= {width}'b0;",
        f"                codeword_out <= {n}'b0;",
        "            end",
        "        end",
        "    end",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def emit_convolutional_wrapper() -> str:
    """Emit parameterized verilogs/repaired_golden/convolutional_ecc.v."""
    lines = [
        "// Repaired Convolutional Code Wrapper - Instantiates Generated Repaired Modules",
        "// Rate-1/2 K=3 (7,5)_8 terminated convolutional encoder + register-exchange Viterbi ML decoder",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128",
        "// Codeword width: CODEWORD_WIDTH = (DATA_WIDTH + 2) * 2 (w4->12, w8->20, w16->36, w32->68, w64->132, w128->260)",
        "// Regenerate: /usr/bin/python3 src/generate_convolutional_repaired_verilog.py",
        "module convolutional_ecc #(",
        "    parameter integer DATA_WIDTH = 8,",
        "    parameter integer CODEWORD_WIDTH = (DATA_WIDTH + 2) * 2",
        ") (",
        "    input  wire                      clk,",
        "    input  wire                      rst_n,",
        "    input  wire                      encode_en,",
        "    input  wire                      decode_en,",
        "    input  wire [DATA_WIDTH-1:0]     data_in,",
        "    input  wire [CODEWORD_WIDTH-1:0] codeword_in,",
        "    output wire [CODEWORD_WIDTH-1:0] codeword_out,",
        "    output wire [DATA_WIDTH-1:0]     data_out,",
        "    output wire                      error_detected,",
        "    output wire                      error_corrected,",
        "    output wire                      valid_out",
        ");",
        "    generate",
    ]
    for idx, w in enumerate(CONV_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : g_w{w}",
            f"            convolutional_ecc_w{w} u_conv (",
            "                .clk(clk),",
            "                .rst_n(rst_n),",
            "                .encode_en(encode_en),",
            "                .decode_en(decode_en),",
            "                .data_in(data_in),",
            "                .codeword_in(codeword_in),",
            "                .codeword_out(codeword_out),",
            "                .data_out(data_out),",
            "                .error_detected(error_detected),",
            "                .error_corrected(error_corrected),",
            "                .valid_out(valid_out)",
            "            );",
        ]
        if idx == len(CONV_SUPPORTED_WIDTHS) - 1:
            lines += [
                "        end else begin : g_unsupported",
                "            assign codeword_out    = {CODEWORD_WIDTH{1'b0}};",
                "            assign data_out        = {DATA_WIDTH{1'b0}};",
                "            assign error_detected  = 1'b0;",
                "            assign error_corrected = 1'b0;",
                "            assign valid_out       = 1'b0;",
                "        end",
            ]
        else:
            lines.append("        end")
    lines += ["    endgenerate", "endmodule", ""]
    return "\n".join(lines)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    GEN_DIR.mkdir(parents=True, exist_ok=True)

    wrap_path = OUT_DIR / "convolutional_ecc.v"
    wrap_path.write_text(emit_convolutional_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in CONV_SUPPORTED_WIDTHS:
        codec = ConvolutionalCodec.for_width(w)
        out_path = GEN_DIR / f"convolutional_ecc_w{w}.v"
        out_path.write_text(emit_convolutional_width_module(w), encoding="utf-8")
        print(
            f"Wrote {out_path} (Rate-1/2 K=3 (7,5)_8, N={codec.n}, steps={codec.steps}, d_min={codec.d_min}, t={codec.t})"
        )


if __name__ == "__main__":
    main()
