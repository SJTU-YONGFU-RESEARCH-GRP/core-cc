#!/usr/bin/env python3
"""Metaprogrammed Algebraic Fire Code RTL generator for CORE-CC repaired_golden.

Generates:
  - verilogs/repaired_golden/fire_code_ecc.v                     (parameterized DATA_WIDTH wrapper)
  - verilogs/repaired_golden/generated/fire_code_ecc_w{4..128}.v (systematic XOR encoder + Meggitt burst-trapping FSM)

Every generated module is bit-exact against src/fire_code_codec.py (FireCodeCodec)
and passes `verilator --lint-only -Wall` with zero warnings.
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import List

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from fire_code_codec import FIRE_SUPPORTED_WIDTHS, FireCodeCodec  # noqa: E402

OUT_DIR = ROOT / "verilogs" / "repaired_golden"
GEN_DIR = OUT_DIR / "generated"


def emit_fire_width_module(width: int) -> str:
    """Emit standalone fire_code_ecc_w{width}.v module."""
    codec = FireCodeCodec.for_width(width)
    r = codec.r
    n = codec.n
    b = codec.b
    step_w = (n + b).bit_length()
    g_shift = codec.g_poly >> 1

    lines: List[str] = [
        f"// Repaired Systematic Cyclic Fire Code codec for DATA_WIDTH={width} "
        f"(N={n}, r={r}, b={b}, c={codec.c}, p=0x{codec.p_poly:x}, g=0x{codec.g_poly:x}, d_min={codec.d_min})",
        "// Architecture: Combinational XOR Parity Encoder + Meggitt Right-Shift Burst Error-Trapping FSM",
        "// Regenerate: /usr/bin/python3 src/generate_fire_code_repaired_verilog.py",
        "",
        f"module fire_code_ecc_w{width} (",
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
        f"    localparam [{r-1}:0] G_SHIFTED = {r}'h{g_shift:x};",
        "    localparam S_IDLE   = 1'b0;",
        "    localparam S_SEARCH = 1'b1;",
        "",
        f"    // Combinational Systematic Parity: (data_in << {r}) mod g(x)",
        f"    wire [{r-1}:0] parity_calc;",
    ]

    for j in range(r):
        taps = [f"data_in[{i}]" for i in range(width) if (codec.parity_row_masks[j] >> i) & 1]
        expr = " ^ ".join(taps) if taps else "1'b0"
        lines.append(f"    assign parity_calc[{j}] = {expr};")

    lines += [
        "",
        f"    // Combinational Syndrome: S(x) = codeword_in mod g(x)",
        f"    wire [{width-1}:0] data_rx_wire = codeword_in[{n-1}:{r}];",
        f"    wire [{r-1}:0] par_rx_wire = codeword_in[{r-1}:0];",
        f"    wire [{r-1}:0] rx_syndrome_comb;",
    ]

    for j in range(r):
        taps = [f"data_rx_wire[{i}]" for i in range(width) if (codec.parity_row_masks[j] >> i) & 1]
        terms = taps + [f"par_rx_wire[{j}]"]
        lines.append(f"    assign rx_syndrome_comb[{j}] = {' ^ '.join(terms)};")

    lines += [
        "",
        "    reg state;",
        f"    reg [{width-1}:0] data_rx_latched;",
        f"    reg [{r-1}:0] syn_reg;",
        f"    reg [{step_w-1}:0] step_cnt;",
        "",
    ]

    if b == 2:
        burst_len_expr = f"(syn_reg[1] ? {step_w}'d2 : {step_w}'d1)"
    elif b == 3:
        burst_len_expr = (
            f"(syn_reg[2] ? {step_w}'d3 : "
            f"(syn_reg[1] ? {step_w}'d2 : {step_w}'d1))"
        )
    else:
        raise ValueError(f"Unsupported burst length b={b}")

    lines += [
        f"    wire [{step_w-1}:0] trap_end_step = step_cnt + {burst_len_expr};",
        f"    wire trap_hit = syn_reg[0] && (syn_reg[{r-1}:{b}] == {r-b}'b0) && (trap_end_step <= {step_w}'d{n});",
        "",
        f"    reg [{width-1}:0] data_err_mask;",
        "    always @(*) begin",
        f"        if (step_cnt >= {step_w}'d{r}) begin",
        f"            data_err_mask = {{{{{width-b}{{1'b0}}}}, syn_reg[{b-1}:0]}} << (step_cnt - {step_w}'d{r});",
        f"        end else if (({step_w}'d{r} - step_cnt) < {step_w}'d{b}) begin",
        f"            data_err_mask = {{{{{width-b}{{1'b0}}}}, syn_reg[{b-1}:0]}} >> ({step_w}'d{r} - step_cnt);",
        "        end else begin",
        f"            data_err_mask = {width}'b0;",
        "        end",
        "    end",
        "",
        f"    wire [{r-1}:0] syn_divx_next = syn_reg[0] ? ((syn_reg >> 1) ^ G_SHIFTED) : (syn_reg >> 1);",
        "",
        "    always @(posedge clk or negedge rst_n) begin",
        "        if (!rst_n) begin",
        "            state           <= S_IDLE;",
        f"            codeword_out    <= {n}'b0;",
        f"            data_out        <= {width}'b0;",
        f"            data_rx_latched <= {width}'b0;",
        f"            syn_reg         <= {r}'b0;",
        f"            step_cnt        <= {step_w}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b0;",
        "        end else begin",
        "            valid_out <= 1'b0;",
        "            if (encode_en) begin",
        "                state           <= S_IDLE;",
        "                codeword_out    <= {data_in, parity_calc};",
        f"                data_out        <= {width}'b0;",
        "                error_detected  <= 1'b0;",
        "                error_corrected <= 1'b0;",
        "                valid_out       <= 1'b1;",
        "            end else if (state == S_SEARCH) begin",
        f"                codeword_out <= {n}'b0;",
        "                if (trap_hit) begin",
        "                    state           <= S_IDLE;",
        "                    data_out        <= data_rx_latched ^ data_err_mask;",
        "                    error_detected  <= 1'b1;",
        "                    error_corrected <= 1'b1;",
        "                    valid_out       <= 1'b1;",
        f"                end else if (step_cnt == {step_w}'d{n-1}) begin",
        "                    state           <= S_IDLE;",
        "                    data_out        <= data_rx_latched;",
        "                    error_detected  <= 1'b1;",
        "                    error_corrected <= 1'b0;",
        "                    valid_out       <= 1'b1;",
        "                end else begin",
        "                    syn_reg  <= syn_divx_next;",
        f"                    step_cnt <= step_cnt + {step_w}'d1;",
        "                end",
        "            end else if (decode_en) begin",
        f"                codeword_out <= {n}'b0;",
        f"                if (rx_syndrome_comb == {r}'b0) begin",
        "                    state           <= S_IDLE;",
        "                    data_out        <= data_rx_wire;",
        "                    error_detected  <= 1'b0;",
        "                    error_corrected <= 1'b0;",
        "                    valid_out       <= 1'b1;",
        "                end else begin",
        "                    state           <= S_SEARCH;",
        "                    data_rx_latched <= data_rx_wire;",
        "                    syn_reg         <= rx_syndrome_comb;",
        f"                    step_cnt        <= {step_w}'b0;",
        "                end",
        "            end",
        "        end",
        "    end",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def emit_fire_wrapper() -> str:
    """Emit parameterized verilogs/repaired_golden/fire_code_ecc.v."""
    lines = [
        "// Repaired Systematic Cyclic Fire Code Wrapper - Instantiates Generated Repaired Modules",
        "// Architecture: XOR Parity Encoder + Meggitt Burst Error-Trapping FSM",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128",
        "// Codeword widths: w4->10, w8->14, w16->24, w32->42, w64->74, w128->138",
        "// Regenerate: /usr/bin/python3 src/generate_fire_code_repaired_verilog.py",
        "module fire_code_ecc #(",
        "    parameter DATA_WIDTH = 8,",
        "    parameter integer CW_WIDTH = (DATA_WIDTH <= 8) ? (DATA_WIDTH + 6) :",
        "                                 ((DATA_WIDTH <= 16) ? (DATA_WIDTH + 8) : (DATA_WIDTH + 10))",
        ") (",
        "    input  wire                  clk,",
        "    input  wire                  rst_n,",
        "    input  wire                  encode_en,",
        "    input  wire                  decode_en,",
        "    input  wire [DATA_WIDTH-1:0] data_in,",
        "    input  wire [CW_WIDTH-1:0]   codeword_in,",
        "    output wire [CW_WIDTH-1:0]   codeword_out,",
        "    output wire [DATA_WIDTH-1:0] data_out,",
        "    output wire                  error_detected,",
        "    output wire                  error_corrected,",
        "    output wire                  valid_out",
        ");",
        "    generate",
    ]
    for idx, w in enumerate(FIRE_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : g_w{w}",
            f"            fire_code_ecc_w{w} u_fire (",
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
        if idx == len(FIRE_SUPPORTED_WIDTHS) - 1:
            lines += [
                "        end else begin : g_unsupported",
                "            assign codeword_out    = {CW_WIDTH{1'b0}};",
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

    wrap_path = OUT_DIR / "fire_code_ecc.v"
    wrap_path.write_text(emit_fire_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in FIRE_SUPPORTED_WIDTHS:
        codec = FireCodeCodec.for_width(w)
        out_path = GEN_DIR / f"fire_code_ecc_w{w}.v"
        out_path.write_text(emit_fire_width_module(w), encoding="utf-8")
        print(
            f"Wrote {out_path} (b={codec.b}, g=0x{codec.g_poly:x}, r={codec.r}, N={codec.n})"
        )


if __name__ == "__main__":
    main()
