#!/usr/bin/env python3
"""
Metaprogrammed Systematic Reed-Muller RM(r, m) RTL generator for CORE-CC repaired_golden.

Generates:
  - verilogs/repaired_golden/reed_muller_ecc.v                     (parameterized DATA_WIDTH wrapper)
  - verilogs/repaired_golden/generated/reed_muller_ecc_w{4..128}.v (Reed Majority-Logic peeling + re-encode flags)

Every generated module is bit-exact against src/reed_muller_codec.py (ReedMullerCodec)
and passes `verilator --lint-only -Wall` with zero warnings.
"""

from pathlib import Path
from typing import List

from reed_muller_codec import RM_SUPPORTED_WIDTHS, ReedMullerCodec

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "verilogs" / "repaired_golden"
GEN_DIR = OUT_DIR / "generated"


def emit_rm_width_module(width: int) -> str:
    codec = ReedMullerCodec.for_width(width)
    n = codec.n
    pop_bits = n.bit_length()

    lines: List[str] = [
        f"// Repaired Systematic Reed-Muller RM({codec.r},{codec.m}) codec for DATA_WIDTH={width} (N={n}, d_min={codec.d_min}, t={codec.t})",
        "// Architecture: 1-cycle Systematic G=[I|P^T] Encoder + Reed (1954) Majority-Logic Peeling Decoder",
        "// Regenerate: /usr/bin/python3 src/generate_rm_repaired_verilog.py",
        "",
        f"module reed_muller_ecc_w{width} (",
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
        "    // Combinational Systematic Encoder: {parity_out, data_in}",
        f"    wire [{width-1}:0] parity_out;",
    ]

    for p_idx in range(width):
        taps = [f"data_in[{i}]" for i in range(width) if (codec.g_sys_parity[i] >> p_idx) & 1]
        expr = " ^ ".join(taps) if taps else "1'b0"
        lines.append(f"    assign parity_out[{p_idx}] = {expr};")

    lines += [
        "",
        "    // Permute systematic codeword_in to standard RM hypercube coordinates 0..N-1",
        f"    wire [{n-1}:0] rx_std;",
    ]
    for sys_i, std_x in enumerate(codec.perm_sys_to_std):
        lines.append(f"    assign rx_std[{std_x}] = codeword_in[{sys_i}];")

    lines += [
        "",
        f"    // Reed Majority-Logic Peeling across degrees {codec.r} down to 0",
        f"    wire [{n-1}:0] work_{codec.r} = rx_std;",
    ]

    mono_to_idx = {mask: i for i, mask in enumerate(codec.monomials)}
    vote_sigs_by_deg = {}

    for deg in range(codec.r, -1, -1):
        deg_monos = codec.by_deg[deg]
        n_chk = len(codec.checksums[deg_monos[0]])
        cnt_bits = n_chk.bit_length()  # 0..n_chk fits in cnt_bits = (m-deg)+1 bits
        half = n_chk // 2

        lines.append(f"    // --- Degree {deg}: {len(deg_monos)} monomial(s), {n_chk} disjoint checksums each (vote > {half}) ---")
        vote_sigs = []
        for mask in deg_monos:
            m_idx = mono_to_idx[mask]
            vsig = f"vote_m{m_idx}"
            vote_sigs.append((m_idx, vsig))
            chks = codec.checksums[mask]
            chk_exprs: List[str] = []
            for c_i, chk in enumerate(chks):
                bits = [f"work_{deg}[{x}]" for x in range(n) if (chk >> x) & 1]
                csig = f"chk_m{m_idx}_{c_i}"
                lines.append(f"    wire {csig} = {' ^ '.join(bits)};")
                chk_exprs.append(f"{{{cnt_bits-1}'d0, {csig}}}")
            # Balanced reduction / sum expression
            sum_expr = " + ".join(chk_exprs)
            lines.append(f"    wire [{cnt_bits-1}:0] sum_m{m_idx} = {sum_expr};")
            lines.append(f"    wire {vsig} = (sum_m{m_idx} > {cnt_bits}'d{half});")

        vote_sigs_by_deg[deg] = vote_sigs
        if deg > 0:
            lines.append(f"    wire [{n-1}:0] work_{deg-1};")
            for x in range(n):
                terms = [f"work_{deg}[{x}]"]
                for m_idx, vsig in vote_sigs:
                    if (codec.g_mono[m_idx] >> x) & 1:
                        terms.append(vsig)
                lines.append(f"    assign work_{deg-1}[{x}] = {' ^ '.join(terms)};")
        lines.append("")

    # Reconstruct full RM codeword directly from decoded monomial votes (std -> sys)
    all_votes = []
    for deg in range(codec.r, -1, -1):
        all_votes.extend(vote_sigs_by_deg[deg])
    lines.append("    // Re-encode decoded RM monomials and map back to systematic ordering")
    lines.append(f"    wire [{n-1}:0] reenc_sys;")
    for sys_i, std_x in enumerate(codec.perm_sys_to_std):
        terms = [vsig for m_idx, vsig in all_votes if (codec.g_mono[m_idx] >> std_x) & 1]
        expr = " ^ ".join(terms) if terms else "1'b0"
        lines.append(f"    assign reenc_sys[{sys_i}] = {expr};")

    lines += [
        "",
        f"    function automatic [{pop_bits-1}:0] calc_popcount;",
        f"        input [{n-1}:0] v;",
        "        integer idx;",
        f"        reg [{pop_bits-1}:0] acc;",
        "        begin",
        f"            acc = {pop_bits}'d0;",
        f"            for (idx = 0; idx < {n}; idx = idx + 1) begin",
        f"                acc = acc + {{{{{pop_bits-1}{{1'b0}}}}, v[idx]}};",
        "            end",
        "            calc_popcount = acc;",
        "        end",
        "    endfunction",
        "",
        f"    wire [{n-1}:0] err_diff = reenc_sys ^ codeword_in;",
        f"    wire [{pop_bits-1}:0] err_weight = calc_popcount(err_diff);",
        f"    wire err_det_comb  = (err_diff != {n}'b0);",
        f"    wire err_corr_comb = err_det_comb && (err_weight <= {pop_bits}'d{codec.t});",
        f"    wire [{width-1}:0] dec_data_comb = err_corr_comb ? reenc_sys[{width-1}:0] : codeword_in[{width-1}:0];",
        "",
        "    always @(posedge clk or negedge rst_n) begin",
        "        if (!rst_n) begin",
        f"            codeword_out    <= {n}'b0;",
        f"            data_out        <= {width}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b0;",
        "        end else begin",
        "            valid_out <= 1'b0;",
        "            if (encode_en) begin",
        "                codeword_out    <= {parity_out, data_in};",
        f"                data_out        <= {width}'b0;",
        "                error_detected  <= 1'b0;",
        "                error_corrected <= 1'b0;",
        "                valid_out       <= 1'b1;",
        "            end else if (decode_en) begin",
        f"                codeword_out    <= {n}'b0;",
        "                data_out        <= dec_data_comb;",
        "                error_detected  <= err_det_comb;",
        "                error_corrected <= err_corr_comb;",
        "                valid_out       <= 1'b1;",
        "            end",
        "        end",
        "    end",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def emit_rm_wrapper() -> str:
    """Emit parameterized verilogs/repaired_golden/reed_muller_ecc.v."""
    lines = [
        "// Repaired Systematic Reed-Muller RM(r,m) Wrapper - Instantiates Generated Repaired Modules",
        "// Architecture: Reed Majority-Logic Peeling Decoder + Re-Encode Bounded-Distance Flags",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128",
        "// Regenerate: /usr/bin/python3 src/generate_rm_repaired_verilog.py",
        "module reed_muller_ecc #(",
        "    parameter DATA_WIDTH = 8",
        ") (",
        "    input  wire                    clk,",
        "    input  wire                    rst_n,",
        "    input  wire                    encode_en,",
        "    input  wire                    decode_en,",
        "    input  wire [DATA_WIDTH-1:0]   data_in,",
        "    input  wire [2*DATA_WIDTH-1:0] codeword_in,",
        "    output wire [2*DATA_WIDTH-1:0] codeword_out,",
        "    output wire [DATA_WIDTH-1:0]   data_out,",
        "    output wire                    error_detected,",
        "    output wire                    error_corrected,",
        "    output wire                    valid_out",
        ");",
        "    generate",
    ]
    for idx, w in enumerate(RM_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : g_w{w}",
            f"            reed_muller_ecc_w{w} u_rm (",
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
        if idx == len(RM_SUPPORTED_WIDTHS) - 1:
            lines += [
                "        end else begin : g_unsupported",
                "            assign codeword_out    = {(2*DATA_WIDTH){1'b0}};",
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

    wrap_path = OUT_DIR / "reed_muller_ecc.v"
    wrap_path.write_text(emit_rm_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in RM_SUPPORTED_WIDTHS:
        codec = ReedMullerCodec.for_width(w)
        out_path = GEN_DIR / f"reed_muller_ecc_w{w}.v"
        out_path.write_text(emit_rm_width_module(w), encoding="utf-8")
        print(
            f"Wrote {out_path} (RM({codec.r},{codec.m}), cw={codec.n}b, d_min={codec.d_min}, t={codec.t})"
        )


if __name__ == "__main__":
    main()
