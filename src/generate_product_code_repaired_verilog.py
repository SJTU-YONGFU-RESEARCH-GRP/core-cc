#!/usr/bin/env python3
"""Metaprogrammed 2D Systematic SECDED x SECDED Product Code RTL generator.

Generates:
  - verilogs/repaired_golden/product_code_ecc.v                     (parameterized wrapper)
  - verilogs/repaired_golden/generated/product_code_ecc_w{4..128}.v (2D encoder + 3-iter + 2x2 FSM)

Every generated module is bit-exact against src/product_code_codec.py (ProductCodeCodec)
and passes `verilator --lint-only -Wall` with zero warnings.
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import List, Tuple

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from product_code_codec import PRODUCT_SUPPORTED_WIDTHS, ProductCodeCodec, SecdedSpec  # noqa: E402

OUT_DIR = ROOT / "verilogs" / "repaired_golden"
GEN_DIR = OUT_DIR / "generated"


def _emit_popcount_tree(
    lines: List[str],
    prefix: str,
    terms: List[str],
    out_wire: str,
    out_w: int,
) -> None:
    """Emit an exact-width balanced binary adder tree returning out_wire[out_w-1:0]."""
    assert len(terms) >= 1
    if len(terms) == 1:
        pad = out_w - 1
        rhs = f"{{{pad}'b0, {terms[0]}}}" if pad > 0 else terms[0]
        lines.append(f"    wire [{out_w-1}:0] {out_wire} = {rhs};")
        return

    cur: List[Tuple[str, int]] = [(t, 1) for t in terms]
    lvl = 0
    while len(cur) > 1:
        nxt: List[Tuple[str, int]] = []
        idx = 0
        for i in range(0, len(cur), 2):
            if i + 1 >= len(cur):
                nxt.append(cur[i])
                continue
            a_name, wa = cur[i]
            b_name, wb = cur[i + 1]
            wsum = min(max(wa, wb) + 1, out_w)
            pa = wsum - wa
            pb = wsum - wb
            a_pad = f"{{{pa}'b0, {a_name}}}" if pa > 0 else a_name
            b_pad = f"{{{pb}'b0, {b_name}}}" if pb > 0 else b_name
            is_last = (len(cur) == 2)
            wname = out_wire if is_last else f"{prefix}_l{lvl}_{idx}"
            lines.append(f"    wire [{wsum-1}:0] {wname} = {a_pad} + {b_pad};")
            nxt.append((wname, wsum))
            idx += 1
        cur = nxt
        lvl += 1

    top_name, top_w = cur[0]
    if top_name != out_wire:
        pad = out_w - top_w
        rhs = f"{{{pad}'b0, {top_name}}}" if pad > 0 else top_name
        lines.append(f"    wire [{out_w-1}:0] {out_wire} = {rhs};")


def _emit_secded_syndrome_terms(spec: SecdedSpec, vec_bits: List[str]) -> List[str]:
    """Return XOR expression strings for each SEC syndrome bit 0..p-1."""
    exprs: List[str] = []
    for p_bit in range(spec.p):
        taps = [vec_bits[j] for j, col in enumerate(spec.cols) if (col >> p_bit) & 1]
        exprs.append(" ^ ".join(taps) if taps else "1'b0")
    return exprs


def _emit_secded_unit(
    lines: List[str],
    prefix: str,
    spec: SecdedSpec,
    in_expr: str,
    out_wire: str,
    bad_wire: str,
    declare_out: bool = False,
) -> None:
    """Emit combinational [n, k, 4] Extended Hamming SECDED decoder unit."""
    n = spec.n
    p = spec.p
    lines.append(f"    wire [{n-1}:0] {prefix}_in = {in_expr};")
    lines.append(f"    wire [{p-1}:0] {prefix}_syn;")
    for pb, expr in enumerate(_emit_secded_syndrome_terms(spec, [f"{prefix}_in[{j}]" for j in range(n)])):
        lines.append(f"    assign {prefix}_syn[{pb}] = {expr};")
    lines.append(f"    wire {prefix}_ov = ^{prefix}_in;")
    lines.append(f"    wire {prefix}_syn_nz = |{prefix}_syn;")
    lines.append(f"    wire {prefix}_hit_ov = ~{prefix}_syn_nz;")
    hit_wires: List[str] = []
    for j in range(n - 1):
        hw = f"{prefix}_hit_{j}"
        lines.append(f"    wire {hw} = ({prefix}_syn == {p}'d{spec.cols[j]});")
        hit_wires.append(hw)
    hit_wires.append(f"{prefix}_hit_ov")
    # MSB first inside concatenation: bit (n-1) is overall parity, then j=n-2..0
    cat_bits = ", ".join(reversed(hit_wires))
    lines.append(f"    wire [{n-1}:0] {prefix}_hit_vec = {{{cat_bits}}};")
    lines.append(f"    wire {prefix}_any_hit = |{prefix}_hit_vec;")
    lines.append(f"    wire [{n-1}:0] {prefix}_fix_mask = {prefix}_ov ? {prefix}_hit_vec : {n}'b0;")
    lines.append(f"    assign {bad_wire} = ({prefix}_ov & ~{prefix}_any_hit) | (~{prefix}_ov & {prefix}_syn_nz);")
    if declare_out:
        lines.append(f"    wire [{n-1}:0] {out_wire} = {prefix}_in ^ {prefix}_fix_mask;")
    else:
        lines.append(f"    assign {out_wire} = {prefix}_in ^ {prefix}_fix_mask;")


def emit_product_width_module(width: int) -> str:
    """Emit standalone product_code_ecc_w{width}.v module."""
    codec = ProductCodeCodec.for_width(width)
    kr, kc = codec.kr, codec.kc
    nr, nc = codec.nr, codec.nc
    n = codec.n
    r_spec = codec.row_spec
    c_spec = codec.col_spec
    pr = c_spec.p
    pc = r_spec.p

    lines: List[str] = [
        f"// Repaired 2D SECDED x SECDED Product Code codec for DATA_WIDTH={width} "
        f"({kr}x{kc} -> {nr}x{nc}={n}b, d_min={codec.d_min}, t={codec.t})",
        "// Architecture: Combinational 2D SECDED Encoder + 3-Iter Row/Col + 2x2 Erasure FSM",
        "// Regenerate: /usr/bin/python3 src/generate_product_code_repaired_verilog.py",
        "",
        f"module product_code_ecc_w{width} (",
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
        "    localparam [2:0] S_IDLE  = 3'd0;",
        "    localparam [2:0] S_ROW   = 3'd1;",
        "    localparam [2:0] S_COL   = 3'd2;",
        "    localparam [2:0] S_CHECK = 3'd3;",
        "    localparam [2:0] S_RECT  = 3'd4;",
        "",
        f"    // Combinational 2D Systematic SECDED x SECDED Encoder ({kr}x{kc} -> {nr}x{nc})",
        f"    wire [{n-1}:0] enc_comb;",
    ]

    enc_basis = [codec.encode(1 << b) for b in range(width)]
    for pos in range(n):
        taps = [f"data_in[{b}]" for b in range(width) if (enc_basis[b] >> pos) & 1]
        expr = " ^ ".join(taps) if taps else "1'b0"
        lines.append(f"    assign enc_comb[{pos}] = {expr};")

    lines += [
        "",
        "    reg [2:0] fsm_state;",
        "    reg [1:0] iter_cnt;",
        f"    reg [{n-1}:0] rx_latched;",
        f"    reg [{n-1}:0] work;",
        f"    reg [{nr-1}:0] row_bad_reg;",
        f"    reg [{nc-1}:0] col_bad_reg;",
        "",
        f"    // Shared zero-syndrome matrix checker across all {nr} rows and {nc} columns",
        f"    wire [{n-1}:0] chk_vec = (fsm_state == S_IDLE) ? codeword_in : work;",
    ]

    chk_ok_terms: List[str] = []
    for r in range(nr):
        rbits = [f"chk_vec[{r * nc + c}]" for c in range(nc)]
        lines.append(f"    wire [{pc-1}:0] chk_rsyn_{r};")
        for pb, expr in enumerate(_emit_secded_syndrome_terms(r_spec, rbits)):
            lines.append(f"    assign chk_rsyn_{r}[{pb}] = {expr};")
        lines.append(f"    wire chk_rov_{r} = ^chk_vec[{(r + 1) * nc - 1}:{r * nc}];")
        lines.append(f"    wire chk_rok_{r} = (chk_rsyn_{r} == {pc}'b0) && ~chk_rov_{r};")
        chk_ok_terms.append(f"chk_rok_{r}")

    for c in range(nc):
        cbits = [f"chk_vec[{r * nc + c}]" for r in range(nr)]
        lines.append(f"    wire [{pr-1}:0] chk_csyn_{c};")
        for pb, expr in enumerate(_emit_secded_syndrome_terms(c_spec, cbits)):
            lines.append(f"    assign chk_csyn_{c}[{pb}] = {expr};")
        lines.append(f"    wire chk_cov_{c} = {' ^ '.join(cbits)};")
        lines.append(f"    wire chk_cok_{c} = (chk_csyn_{c} == {pr}'b0) && ~chk_cov_{c};")
        chk_ok_terms.append(f"chk_cok_{c}")

    lines.append(f"    wire chk_all_clean = {' & '.join(chk_ok_terms)};")

    # Parallel Row-SECDED decode pass on `work`
    lines += ["", f"    // Parallel {nr}-Row SECDED decoder pass on work"]
    lines.append(f"    wire [{n-1}:0] work_after_rows;")
    lines.append(f"    wire [{nr-1}:0] row_bad_comb;")
    for r in range(nr):
        _emit_secded_unit(
            lines,
            f"rdec_{r}",
            r_spec,
            f"work[{(r + 1) * nc - 1}:{r * nc}]",
            f"work_after_rows[{(r + 1) * nc - 1}:{r * nc}]",
            f"row_bad_comb[{r}]",
        )

    # Parallel Column-SECDED decode pass on `work`
    lines += ["", f"    // Parallel {nc}-Column SECDED decoder pass on work"]
    lines.append(f"    wire [{n-1}:0] work_after_cols;")
    lines.append(f"    wire [{nc-1}:0] col_bad_comb;")
    for c in range(nc):
        col_slice = ", ".join(f"work[{r * nc + c}]" for r in range(nr - 1, -1, -1))
        _emit_secded_unit(
            lines,
            f"cdec_{c}",
            c_spec,
            f"{{{col_slice}}}",
            f"col_fixed_{c}",
            f"col_bad_comb[{c}]",
            declare_out=True,
        )
        for r in range(nr):
            lines.append(f"    assign work_after_cols[{r * nc + c}] = col_fixed_{c}[{r}];")

    # 2x2 DED rectangle erasure mask + popcounts + diff_wt against rx_latched
    lines += ["", "    // 2x2 DED rectangle intersection mask + popcount trees"]
    lines.append(f"    wire [{n-1}:0] rect_mask;")
    for r in range(nr):
        for c in range(nc):
            lines.append(f"    assign rect_mask[{r * nc + c}] = row_bad_reg[{r}] & col_bad_reg[{c}];")

    r_bad_w = nr.bit_length()
    c_bad_w = nc.bit_length()
    _emit_popcount_tree(
        lines, "pc_rbad", [f"row_bad_reg[{r}]" for r in range(nr)], "row_bad_cnt", r_bad_w
    )
    _emit_popcount_tree(
        lines, "pc_cbad", [f"col_bad_reg[{c}]" for c in range(nc)], "col_bad_cnt", c_bad_w
    )
    lines.append(
        f"    wire rect_eligible = (row_bad_cnt == {r_bad_w}'d2) && (col_bad_cnt == {c_bad_w}'d2);"
    )

    diff_w = n.bit_length()
    lines.append(f"    wire [{n-1}:0] diff_vec = work ^ rx_latched;")
    _emit_popcount_tree(
        lines, "pc_diff", [f"diff_vec[{i}]" for i in range(n)], "diff_wt", diff_w
    )
    lines.append(f"    wire diff_within_t = (diff_wt >= {diff_w}'d1) && (diff_wt <= {diff_w}'d{codec.t});")

    # Systematic data extractors for codeword_in (fast clean path), work (corrected), rx_latched (fallback)
    def pack_data_expr(vec_name: str) -> str:
        chunks = [f"{vec_name}[{r * nc + kc - 1}:{r * nc}]" for r in range(kr - 1, -1, -1)]
        return f"{{{', '.join(chunks)}}}"

    lines += [
        f"    wire [{width-1}:0] rx_comb_data = {pack_data_expr('codeword_in')};",
        f"    wire [{width-1}:0] work_data    = {pack_data_expr('work')};",
        f"    wire [{width-1}:0] rx_lat_data  = {pack_data_expr('rx_latched')};",
        "",
        "    always @(posedge clk or negedge rst_n) begin",
        "        if (!rst_n) begin",
        "            fsm_state       <= S_IDLE;",
        "            iter_cnt        <= 2'd0;",
        f"            rx_latched      <= {n}'b0;",
        f"            work            <= {n}'b0;",
        f"            row_bad_reg     <= {nr}'b0;",
        f"            col_bad_reg     <= {nc}'b0;",
        f"            codeword_out    <= {n}'b0;",
        f"            data_out        <= {width}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b0;",
        "        end else begin",
        "            valid_out <= 1'b0;",
        "            if (encode_en) begin",
        "                fsm_state       <= S_IDLE;",
        "                codeword_out    <= enc_comb;",
        f"                data_out        <= {width}'b0;",
        "                error_detected  <= 1'b0;",
        "                error_corrected <= 1'b0;",
        "                valid_out       <= 1'b1;",
        "            end else if (fsm_state == S_ROW) begin",
        f"                codeword_out <= {n}'b0;",
        "                work         <= work_after_rows;",
        "                row_bad_reg  <= row_bad_comb;",
        "                fsm_state    <= S_COL;",
        "            end else if (fsm_state == S_COL) begin",
        f"                codeword_out <= {n}'b0;",
        "                work         <= work_after_cols;",
        "                col_bad_reg  <= col_bad_comb;",
        "                fsm_state    <= S_CHECK;",
        "            end else if (fsm_state == S_CHECK) begin",
        f"                codeword_out <= {n}'b0;",
        "                if (chk_all_clean) begin",
        "                    fsm_state       <= S_IDLE;",
        "                    data_out        <= diff_within_t ? work_data : rx_lat_data;",
        "                    error_detected  <= 1'b1;",
        "                    error_corrected <= diff_within_t;",
        "                    valid_out       <= 1'b1;",
        "                end else if (rect_eligible) begin",
        "                    work      <= work ^ rect_mask;",
        "                    fsm_state <= S_RECT;",
        "                end else if (iter_cnt == 2'd2) begin",
        "                    fsm_state       <= S_IDLE;",
        "                    data_out        <= rx_lat_data;",
        "                    error_detected  <= 1'b1;",
        "                    error_corrected <= 1'b0;",
        "                    valid_out       <= 1'b1;",
        "                end else begin",
        "                    iter_cnt  <= iter_cnt + 2'd1;",
        "                    fsm_state <= S_ROW;",
        "                end",
        "            end else if (fsm_state == S_RECT) begin",
        f"                codeword_out <= {n}'b0;",
        "                if (chk_all_clean) begin",
        "                    fsm_state       <= S_IDLE;",
        "                    data_out        <= diff_within_t ? work_data : rx_lat_data;",
        "                    error_detected  <= 1'b1;",
        "                    error_corrected <= diff_within_t;",
        "                    valid_out       <= 1'b1;",
        "                end else if (iter_cnt == 2'd2) begin",
        "                    fsm_state       <= S_IDLE;",
        "                    data_out        <= rx_lat_data;",
        "                    error_detected  <= 1'b1;",
        "                    error_corrected <= 1'b0;",
        "                    valid_out       <= 1'b1;",
        "                end else begin",
        "                    work      <= work ^ rect_mask;",
        "                    iter_cnt  <= iter_cnt + 2'd1;",
        "                    fsm_state <= S_ROW;",
        "                end",
        "            end else if (decode_en) begin",
        f"                codeword_out <= {n}'b0;",
        "                if (chk_all_clean) begin",
        "                    fsm_state       <= S_IDLE;",
        "                    data_out        <= rx_comb_data;",
        "                    error_detected  <= 1'b0;",
        "                    error_corrected <= 1'b0;",
        "                    valid_out       <= 1'b1;",
        "                end else begin",
        "                    rx_latched <= codeword_in;",
        "                    work       <= codeword_in;",
        "                    iter_cnt   <= 2'd0;",
        "                    fsm_state  <= S_ROW;",
        "                end",
        "            end",
        "        end",
        "    end",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def emit_product_wrapper() -> str:
    """Emit parameterized verilogs/repaired_golden/product_code_ecc.v."""
    lines = [
        "// Repaired 2D SECDED x SECDED Product Code Wrapper - Instantiates Generated Modules",
        "// 2D matrix: w4->36, w8->48, w16->64, w32->104, w64->169, w128->286 bits (d_min=16, t=7)",
        "// Regenerate: /usr/bin/python3 src/generate_product_code_repaired_verilog.py",
        "module product_code_ecc #(",
        "    parameter integer DATA_WIDTH = 8,",
        "    parameter integer CW_WIDTH = (DATA_WIDTH <= 4)  ? 36  :",
        "                                 ((DATA_WIDTH <= 8)  ? 48  :",
        "                                 ((DATA_WIDTH <= 16) ? 64  :",
        "                                 ((DATA_WIDTH <= 32) ? 104 :",
        "                                 ((DATA_WIDTH <= 64) ? 169 : 286))))",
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
    for idx, w in enumerate(PRODUCT_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : g_w{w}",
            f"            product_code_ecc_w{w} u_prod (",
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
        if idx == len(PRODUCT_SUPPORTED_WIDTHS) - 1:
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

    wrap_path = OUT_DIR / "product_code_ecc.v"
    wrap_path.write_text(emit_product_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in PRODUCT_SUPPORTED_WIDTHS:
        codec = ProductCodeCodec.for_width(w)
        out_path = GEN_DIR / f"product_code_ecc_w{w}.v"
        out_path.write_text(emit_product_width_module(w), encoding="utf-8")
        print(
            f"Wrote {out_path} ({codec.nr}x{codec.nc}={codec.n}b, d_min={codec.d_min}, t={codec.t})"
        )


if __name__ == "__main__":
    main()
