#!/usr/bin/env python3
"""Metaprogrammed Shortened Cyclic Code RTL generator for CORE-CC repaired_golden.

Generates:
  - verilogs/repaired_golden/cyclic_ecc.v                     (parameterized DATA_WIDTH wrapper)
  - verilogs/repaired_golden/generated/cyclic_ecc_w{4..128}.v (systematic XOR encoder + Meggitt 1b/2b trapping FSM)

Every generated module is bit-exact against src/cyclic_codec.py (CyclicCodec)
and passes `verilator --lint-only -Wall` with zero warnings.
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import List

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from cyclic_codec import CYCLIC_SUPPORTED_WIDTHS, CyclicCodec  # noqa: E402

OUT_DIR = ROOT / "verilogs" / "repaired_golden"
GEN_DIR = OUT_DIR / "generated"


def emit_cyclic_width_module(width: int) -> str:
    """Emit standalone cyclic_ecc_w{width}.v module."""
    codec = CyclicCodec.for_width(width)
    r = codec.r
    n = codec.n
    step_w = (2 * n).bit_length()
    g_shift = codec.g_poly >> 1

    lines: List[str] = [
        f"// Repaired Shortened Cyclic Code codec for DATA_WIDTH={width} "
        f"({codec.label}: N={n}, r={r}, g=0x{codec.g_poly:x}, t={codec.t}, d_min>={codec.d_min})",
        "// Architecture: Combinational GF(2)[x] XOR Encoder + Meggitt Right-Shift Error-Trapping FSM",
        "// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py",
        "",
        f"module cyclic_ecc_w{width} (",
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

    if codec.t == 1:
        lines += [
            f"    wire hit_any = (syn_reg == {r}'h1);",
            f"    wire [{width-1}:0] data_err_mask = (step_cnt >= {step_w}'d{r}) ? "
            f"({width}'d1 << (step_cnt - {step_w}'d{r})) : {width}'b0;",
        ]
    else:
        delta_entries = sorted((d, cd) for cd, d in codec.c_delta_map.items() if d > 0)
        lines += [
            "    reg hit_any;",
            f"    reg [{step_w-1}:0] hit_delta;",
            "    always @(*) begin",
            "        hit_any   = 1'b0;",
            f"        hit_delta = {step_w}'d0;",
            f"        if (syn_reg == {r}'h1) begin",
            "            hit_any   = 1'b1;",
            f"            hit_delta = {step_w}'d0;",
        ]
        for d, cd in delta_entries:
            lines += [
                f"        end else if ((syn_reg == {r}'h{cd:x}) && "
                f"((step_cnt + {step_w}'d{d}) < {step_w}'d{n})) begin",
                "            hit_any   = 1'b1;",
                f"            hit_delta = {step_w}'d{d};",
            ]
        lines += [
            "        end",
            "    end",
            "",
            f"    wire [{step_w-1}:0] pos2 = step_cnt + hit_delta;",
            f"    wire [{width-1}:0] err_mask1 = (step_cnt >= {step_w}'d{r}) ? "
            f"({width}'d1 << (step_cnt - {step_w}'d{r})) : {width}'b0;",
            f"    wire [{width-1}:0] err_mask2 = ((hit_delta != {step_w}'d0) && (pos2 >= {step_w}'d{r})) ? "
            f"({width}'d1 << (pos2 - {step_w}'d{r})) : {width}'b0;",
            f"    wire [{width-1}:0] data_err_mask = err_mask1 ^ err_mask2;",
        ]

    lines += [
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
        "                if (hit_any) begin",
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


def emit_cyclic_wrapper() -> str:
    """Emit parameterized verilogs/repaired_golden/cyclic_ecc.v."""
    lines = [
        "// Repaired Shortened Cyclic Code Wrapper - Instantiates Generated Repaired Modules",
        "// Architecture: GF(2)[x] XOR Encoder + Meggitt Error-Trapping FSM (t=1 SEC/SEC-DED, t=2 DEC)",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128",
        "// Codeword widths: w4->8, w8->16, w16->32, w32->64, w64->96, w128->160",
        "// Regenerate: /usr/bin/python3 src/generate_cyclic_repaired_verilog.py",
        "module cyclic_ecc #(",
        "    parameter DATA_WIDTH = 8,",
        "    parameter integer CW_WIDTH = (DATA_WIDTH <= 4) ? 8 :",
        "                                 ((DATA_WIDTH <= 8) ? 16 :",
        "                                 ((DATA_WIDTH <= 16) ? 32 : (DATA_WIDTH + 32)))",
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
    for idx, w in enumerate(CYCLIC_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : g_w{w}",
            f"            cyclic_ecc_w{w} u_cyclic (",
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
        if idx == len(CYCLIC_SUPPORTED_WIDTHS) - 1:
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

    wrap_path = OUT_DIR / "cyclic_ecc.v"
    wrap_path.write_text(emit_cyclic_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in CYCLIC_SUPPORTED_WIDTHS:
        codec = CyclicCodec.for_width(w)
        out_path = GEN_DIR / f"cyclic_ecc_w{w}.v"
        out_path.write_text(emit_cyclic_width_module(w), encoding="utf-8")
        print(
            f"Wrote {out_path} ({codec.label}, g=0x{codec.g_poly:x}, r={codec.r}, N={codec.n}, t={codec.t})"
        )


if __name__ == "__main__":
    main()
