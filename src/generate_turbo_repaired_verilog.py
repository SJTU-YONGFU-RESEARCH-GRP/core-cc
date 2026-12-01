#!/usr/bin/env python3
"""Generate repaired_golden Rate-1/3 Turbo RTL wrapper and width modules.

Writes:
  verilogs/repaired_golden/turbo_ecc.v
  verilogs/repaired_golden/generated/turbo_ecc_w{4,8,16,32,64,128}.v

Design upgrades over raw turbo_ecc RTL:
  1. Adds a shared normalized Max-Log-MAP SISO module (turbo_siso_w<W>)
     multiplexed across 4 half-iterations (CC1 -> CC2 -> CC1 -> CC2 in 5 cycles)
     via the seed-42 interleaver/deinterleaver, resolving the unterminated tail-bit
     failures (bits W-1, 2W-1) across every width w4..w128.
  2. Re-encodes decoded data through both constituent encoders + interleaver
     and outputs bounded-distance flags:
       error_detected  = (reencoded != codeword_in)
       error_corrected = (1 <= popcount(diff) <= T_BOUND) [t=1 w4, t=2 w8..w128]
  3. Zero Verilator -Wall lint warnings across standalone and wrapper modes.
"""

from __future__ import annotations

import sys
from pathlib import Path
from typing import List

SRC_DIR = Path(__file__).resolve().parent
ROOT_DIR = SRC_DIR.parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from turbo_codec import TURBO_SUPPORTED_WIDTHS, get_turbo_interleaver, turbo_t_bound  # noqa: E402

REPAIRED_DIR = ROOT_DIR / "verilogs" / "repaired_golden"
GEN_DIR = REPAIRED_DIR / "generated"


def emit_siso_module(width: int) -> List[str]:
    """Emit shared combinational normalized 8-bit Max-Log-MAP SISO module."""
    mod = f"turbo_siso_w{width}"
    la_w = width * 5
    ls_w = width * 4
    lines = [
        "/* verilator lint_off DECLFILENAME */",
        f"module {mod} (",
        f"    input  wire [{la_w-1}:0] la_bus,",
        f"    input  wire [{ls_w-1}:0] ls_bus,",
        f"    input  wire [{ls_w-1}:0] lp_bus,",
        f"    output wire [{la_w-1}:0] ext_bus",
        ");",
        "    function automatic [7:0] bit_cost;",
        "        input hyp;",
        "        input signed [5:0] llr;",
        "        reg signed [5:0] abs_neg;",
        "        begin",
        "            abs_neg = -llr;",
        "            if (hyp == 1'b0) begin",
        "                bit_cost = (llr < 6'sd0) ? {2'b00, abs_neg} : 8'd0;",
        "            end else begin",
        "                bit_cost = (llr > 6'sd0) ? {2'b00, llr} : 8'd0;",
        "            end",
        "        end",
        "    endfunction",
        "",
        "    function automatic [7:0] sat_add2;",
        "        input [7:0] a;",
        "        input [7:0] b;",
        "        reg [8:0] s;",
        "        begin",
        "            s = {1'b0, a} + {1'b0, b};",
        "            sat_add2 = (s > 9'd255) ? 8'd255 : s[7:0];",
        "        end",
        "    endfunction",
        "",
        "    function automatic [7:0] sat_add3;",
        "        input [7:0] a;",
        "        input [7:0] b;",
        "        input [7:0] c;",
        "        reg [9:0] s;",
        "        begin",
        "            s = {2'b00, a} + {2'b00, b} + {2'b00, c};",
        "            sat_add3 = (s > 10'd255) ? 8'd255 : s[7:0];",
        "        end",
        "    endfunction",
        "",
        "    function automatic [7:0] min2;",
        "        input [7:0] a;",
        "        input [7:0] b;",
        "        begin",
        "            min2 = (a < b) ? a : b;",
        "        end",
        "    endfunction",
        "",
        "    function automatic [7:0] min4;",
        "        input [7:0] a;",
        "        input [7:0] b;",
        "        input [7:0] c;",
        "        input [7:0] d;",
        "        begin",
        "            min4 = min2(min2(a, b), min2(c, d));",
        "        end",
        "    endfunction",
        "",
        "    function automatic signed [4:0] clamp_ext;",
        "        input [7:0] m1;",
        "        input [7:0] m0;",
        "        reg signed [8:0] diff;",
        "        begin",
        "            diff = $signed({1'b0, m1}) - $signed({1'b0, m0});",
        "            if (diff > 9'sd12) clamp_ext = 5'sd12;",
        "            else if (diff < -9'sd12) clamp_ext = -5'sd12;",
        "            else clamp_ext = diff[4:0];",
        "        end",
        "    endfunction",
        "",
        "    // Unpacked LLR inputs and branch costs",
        "    wire [7:0] alpha_0_0 = 8'd0;",
        "    wire [7:0] alpha_0_1 = 8'd255;",
        "    wire [7:0] alpha_0_2 = 8'd255;",
        "    wire [7:0] alpha_0_3 = 8'd255;",
    ]

    for k in range(width):
        lines += [
            f"    wire signed [4:0] la_{k} = $signed(la_bus[{k*5+4}:{k*5}]);",
            f"    wire signed [3:0] ls_{k} = $signed(ls_bus[{k*4+3}:{k*4}]);",
            f"    wire signed [3:0] lp_{k} = $signed(lp_bus[{k*4+3}:{k*4}]);",
            f"    wire signed [5:0] lu_{k} = {{ls_{k}[3], ls_{k}[3], ls_{k}}} + {{la_{k}[4], la_{k}}};",
            f"    wire signed [5:0] lp6_{k} = {{lp_{k}[3], lp_{k}[3], lp_{k}}};",
            f"    wire [7:0] cu0_{k} = bit_cost(1'b0, lu_{k});",
            f"    wire [7:0] cu1_{k} = bit_cost(1'b1, lu_{k});",
            f"    wire [7:0] cp0_{k} = bit_cost(1'b0, lp6_{k});",
            f"    wire [7:0] cp1_{k} = bit_cost(1'b1, lp6_{k});",
        ]

    # Forward alpha recursion (normalized per stage; only alpha_0..alpha_{W-1} are needed)
    for k in range(width - 1):
        nxt = k + 1
        raw_vars = []
        for ns in range(4):
            u = ns & 1
            p0 = (ns >> 1) & 1
            pred1, pred2 = p0, p0 + 2
            par1, par2 = u ^ p0 ^ 0, u ^ p0 ^ 1
            cu_w = f"cu{u}_{k}"
            cp1_w = f"cp{par1}_{k}"
            cp2_w = f"cp{par2}_{k}"
            raw_v = f"a_raw_{nxt}_{ns}"
            raw_vars.append(raw_v)
            lines.append(
                f"    wire [7:0] {raw_v} = min2(sat_add3(alpha_{k}_{pred1}, {cu_w}, {cp1_w}), "
                f"sat_add3(alpha_{k}_{pred2}, {cu_w}, {cp2_w}));"
            )
        lines.append(
            f"    wire [7:0] a_min_{nxt} = min4({raw_vars[0]}, {raw_vars[1]}, {raw_vars[2]}, {raw_vars[3]});"
        )
        for ns in range(4):
            lines.append(f"    wire [7:0] alpha_{nxt}_{ns} = a_raw_{nxt}_{ns} - a_min_{nxt};")

    # Backward beta recursion (unterminated packet beta[W] = 0; only beta_1..beta_W are needed)
    for p in range(4):
        lines.append(f"    wire [7:0] beta_{width}_{p} = 8'd0;")
    for k in range(width - 1, 0, -1):
        raw_vars = []
        for p in range(4):
            p0, p1 = p & 1, (p >> 1) & 1
            par0, par1 = 0 ^ p0 ^ p1, 1 ^ p0 ^ p1
            ns0, ns1 = 2 * p0, 1 + 2 * p0
            raw_v = f"b_raw_{k}_{p}"
            raw_vars.append(raw_v)
            lines.append(
                f"    wire [7:0] {raw_v} = min2(sat_add3(beta_{k+1}_{ns0}, cu0_{k}, cp{par0}_{k}), "
                f"sat_add3(beta_{k+1}_{ns1}, cu1_{k}, cp{par1}_{k}));"
            )
        lines.append(
            f"    wire [7:0] b_min_{k} = min4({raw_vars[0]}, {raw_vars[1]}, {raw_vars[2]}, {raw_vars[3]});"
        )
        for p in range(4):
            lines.append(f"    wire [7:0] beta_{k}_{p} = b_raw_{k}_{p} - b_min_{k};")

    # Extrinsic computation per stage
    for k in range(width):
        cands_0 = []
        cands_1 = []
        for p in range(4):
            p0, p1 = p & 1, (p >> 1) & 1
            for u in (0, 1):
                par = u ^ p0 ^ p1
                ns = u + 2 * p0
                expr = f"sat_add3(alpha_{k}_{p}, cp{par}_{k}, beta_{k+1}_{ns})"
                if u == 0:
                    cands_0.append(expr)
                else:
                    cands_1.append(expr)
        lines.append(f"    wire [7:0] m0_{k} = min4({cands_0[0]}, {cands_0[1]}, {cands_0[2]}, {cands_0[3]});")
        lines.append(f"    wire [7:0] m1_{k} = min4({cands_1[0]}, {cands_1[1]}, {cands_1[2]}, {cands_1[3]});")
        lines.append(f"    wire signed [4:0] ext_{k} = clamp_ext(m1_{k}, m0_{k});")
        lines.append(f"    assign ext_bus[{k*5+4}:{k*5}] = ext_{k};")

    lines += [
        "endmodule",
        "/* verilator lint_on DECLFILENAME */",
        "",
    ]
    return lines


def _emit_conv_encode_block(prefix: str, in_sig: str, out_sig: str, width: int) -> List[str]:
    lines = [f"    wire [{width-1}:0] {out_sig};"]
    for i in range(width):
        d0 = f"{in_sig}[{i}]"
        d1 = f"{in_sig}[{i-1}]" if i >= 1 else "1'b0"
        d2 = f"{in_sig}[{i-2}]" if i >= 2 else "1'b0"
        lines.append(f"    assign {out_sig}[{i}] = {d0} ^ {d1} ^ {d2};")
    return lines


def emit_turbo_width_module(width: int) -> str:
    """Emit turbo_ecc_w<width>.v wrapping shared SISO with 4-half-iter FSM and re-encode flags."""
    perm = get_turbo_interleaver(width)
    t_bd = turbo_t_bound(width)
    cw_w = 3 * width
    la_w = width * 5
    ls_w = width * 4
    pop_bits = cw_w.bit_length()

    lines = [
        f"// Repaired Rate-1/3 Turbo(1+D+D^2, seed=42) codec for DATA_WIDTH={width} (t_bound={t_bd})",
        "// Architecture: Shared Max-Log-MAP SISO multiplexed over 4 half-iterations (CC1->CC2->CC1->CC2)",
        "// Regenerate: python3 src/generate_turbo_repaired_verilog.py",
        "",
    ]
    lines += emit_siso_module(width)
    lines += [
        f"module turbo_ecc_w{width} (",
        "    input  wire            clk,",
        "    input  wire            rst_n,",
        "    input  wire            encode_en,",
        "    input  wire            decode_en,",
        f"    input  wire [{width-1}:0]    data_in,",
        f"    input  wire [{cw_w-1}:0]    codeword_in,",
        f"    output reg  [{cw_w-1}:0]    codeword_out,",
        f"    output reg  [{width-1}:0]    data_out,",
        "    output reg             error_detected,",
        "    output reg             error_corrected,",
        "    output reg             valid_out",
        ");",
        "    // Combinational Encoder",
        f"    wire [{width-1}:0] enc_inter;",
    ]
    for src, dst in enumerate(perm):
        lines.append(f"    assign enc_inter[{dst}] = data_in[{src}];")
    lines += _emit_conv_encode_block("enc1", "data_in", "enc_par1", width)
    lines += _emit_conv_encode_block("enc2", "enc_inter", "enc_par2", width)
    lines.append(f"    wire [{cw_w-1}:0] encoded_cw = {{enc_par2, enc_par1, data_in}};")
    lines.append("")

    # FSM storage
    lines += [
        "    localparam [2:0] S_IDLE = 3'd0, S_C1_A = 3'd1, S_C2_A = 3'd2, S_C1_B = 3'd3, S_C2_B = 3'd4;",
        "    reg [2:0] state;",
        f"    reg [{cw_w-1}:0] cw_reg;",
        f"    reg [{la_w-1}:0] la_reg;",
        f"    reg [{la_w-1}:0] ext1b_reg;",
        "",
        "    // Channel LLRs from latched codeword_in (+/-4)",
        f"    wire [{ls_w-1}:0] ls1_bus;",
        f"    wire [{ls_w-1}:0] lp1_bus;",
        f"    wire [{ls_w-1}:0] ls2_bus;",
        f"    wire [{ls_w-1}:0] lp2_bus;",
    ]
    for i in range(width):
        lines.append(f"    assign ls1_bus[{i*4+3}:{i*4}] = cw_reg[{i}] ? -4'sd4 : 4'sd4;")
        lines.append(f"    assign lp1_bus[{i*4+3}:{i*4}] = cw_reg[{width+i}] ? -4'sd4 : 4'sd4;")
        lines.append(f"    assign lp2_bus[{i*4+3}:{i*4}] = cw_reg[{2*width+i}] ? -4'sd4 : 4'sd4;")
    for src, dst in enumerate(perm):
        lines.append(f"    assign ls2_bus[{dst*4+3}:{dst*4}] = ls1_bus[{src*4+3}:{src*4}];")

    lines += [
        "",
        "    wire is_cc2 = (state == S_C2_A) || (state == S_C2_B);",
        f"    wire [{ls_w-1}:0] active_ls = is_cc2 ? ls2_bus : ls1_bus;",
        f"    wire [{ls_w-1}:0] active_lp = is_cc2 ? lp2_bus : lp1_bus;",
        f"    wire [{la_w-1}:0] siso_ext_bus;",
        "",
        f"    turbo_siso_w{width} u_siso (",
        "        .la_bus(la_reg),",
        "        .ls_bus(active_ls),",
        "        .lp_bus(active_lp),",
        "        .ext_bus(siso_ext_bus)",
        "    );",
        "",
        "    // Permute and depermute extrinsic vectors",
        f"    wire [{la_w-1}:0] ext_permuted;",
        f"    wire [{la_w-1}:0] ext_depermuted;",
    ]
    for src, dst in enumerate(perm):
        lines.append(f"    assign ext_permuted[{dst*5+4}:{dst*5}] = siso_ext_bus[{src*5+4}:{src*5}];")
        lines.append(f"    assign ext_depermuted[{src*5+4}:{src*5}] = siso_ext_bus[{dst*5+4}:{dst*5}];")

    lines += [
        "",
        "    // Final LLR hard decision and combinational re-encode flags (computed in S_C2_B)",
        f"    wire [{width-1}:0] dec_data_comb;",
    ]
    for i in range(width):
        lines += [
            f"    wire signed [3:0] final_ls_{i} = $signed(ls1_bus[{i*4+3}:{i*4}]);",
            f"    wire signed [4:0] final_ext1_{i} = $signed(ext1b_reg[{i*5+4}:{i*5}]);",
            f"    wire signed [4:0] final_ext2_{i} = $signed(ext_depermuted[{i*5+4}:{i*5}]);",
            "    /* verilator lint_off UNUSEDSIGNAL */",
            f"    wire signed [5:0] l_tot_{i} = {{final_ls_{i}[3], final_ls_{i}[3], final_ls_{i}}} + {{final_ext1_{i}[4], final_ext1_{i}}} + {{final_ext2_{i}[4], final_ext2_{i}}};",
            "    /* verilator lint_on UNUSEDSIGNAL */",
            f"    assign dec_data_comb[{i}] = l_tot_{i}[5];",
        ]

    lines.append(f"    wire [{width-1}:0] reenc_inter;")
    for src, dst in enumerate(perm):
        lines.append(f"    assign reenc_inter[{dst}] = dec_data_comb[{src}];")
    lines += _emit_conv_encode_block("re1", "dec_data_comb", "reenc_par1", width)
    lines += _emit_conv_encode_block("re2", "reenc_inter", "reenc_par2", width)
    lines += [
        f"    wire [{cw_w-1}:0] reencoded_cw = {{reenc_par2, reenc_par1, dec_data_comb}};",
        f"    wire [{cw_w-1}:0] err_diff = reencoded_cw ^ cw_reg;",
        f"    function automatic [{pop_bits-1}:0] calc_popcount;",
        f"        input [{cw_w-1}:0] v;",
        "        integer idx;",
        f"        reg [{pop_bits-1}:0] acc;",
        "        begin",
        f"            acc = {pop_bits}'d0;",
        f"            for (idx = 0; idx < {cw_w}; idx = idx + 1) begin",
        f"                acc = acc + {{{{{pop_bits-1}{{1'b0}}}}, v[idx]}};",
        "            end",
        "            calc_popcount = acc;",
        "        end",
        "    endfunction",
        f"    wire [{pop_bits-1}:0] err_weight = calc_popcount(err_diff);",
        "    wire err_det_comb  = (err_diff != 0);",
        f"    wire err_corr_comb = err_det_comb && (err_weight <= {pop_bits}'d{t_bd});",
        "",
        "    always @(posedge clk or negedge rst_n) begin",
        "        if (!rst_n) begin",
        "            state           <= S_IDLE;",
        f"            cw_reg          <= {cw_w}'b0;",
        f"            la_reg          <= {la_w}'b0;",
        f"            ext1b_reg       <= {la_w}'b0;",
        f"            codeword_out    <= {cw_w}'b0;",
        f"            data_out        <= {width}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b0;",
        "        end else begin",
        "            valid_out <= 1'b0;",
        "            case (state)",
        "                S_IDLE: begin",
        "                    if (encode_en) begin",
        "                        codeword_out    <= encoded_cw;",
        f"                        data_out        <= {width}'b0;",
        "                        error_detected  <= 1'b0;",
        "                        error_corrected <= 1'b0;",
        "                        valid_out       <= 1'b1;",
        "                    end else if (decode_en) begin",
        "                        cw_reg <= codeword_in;",
        f"                        la_reg <= {la_w}'b0;",
        "                        state  <= S_C1_A;",
        "                    end",
        "                end",
        "                S_C1_A: begin",
        "                    la_reg <= ext_permuted;",
        "                    state  <= S_C2_A;",
        "                end",
        "                S_C2_A: begin",
        "                    la_reg <= ext_depermuted;",
        "                    state  <= S_C1_B;",
        "                end",
        "                S_C1_B: begin",
        "                    ext1b_reg <= siso_ext_bus;",
        "                    la_reg    <= ext_permuted;",
        "                    state     <= S_C2_B;",
        "                end",
        "                S_C2_B: begin",
        f"                    codeword_out    <= {cw_w}'b0;",
        "                    data_out        <= dec_data_comb;",
        "                    error_detected  <= err_det_comb;",
        "                    error_corrected <= err_corr_comb;",
        "                    valid_out       <= 1'b1;",
        "                    state           <= S_IDLE;",
        "                end",
        "                default: state <= S_IDLE;",
        "            endcase",
        "        end",
        "    end",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def emit_turbo_wrapper() -> str:
    """Emit parameterized verilogs/repaired_golden/turbo_ecc.v."""
    lines = [
        "// Repaired Rate-1/3 Turbo Wrapper - Instantiates Generated Repaired Modules",
        "// Architecture: 4-half-iteration Max-Log-MAP SISO + Re-Encode Bounded-Distance Flags",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128",
        "// Regenerate: python3 src/generate_turbo_repaired_verilog.py",
        "module turbo_ecc #(",
        "    parameter DATA_WIDTH = 8",
        ") (",
        "    input  wire                    clk,",
        "    input  wire                    rst_n,",
        "    input  wire                    encode_en,",
        "    input  wire                    decode_en,",
        "    input  wire [DATA_WIDTH-1:0]   data_in,",
        "    input  wire [3*DATA_WIDTH-1:0] codeword_in,",
        "    output wire [3*DATA_WIDTH-1:0] codeword_out,",
        "    output wire [DATA_WIDTH-1:0]   data_out,",
        "    output wire                    error_detected,",
        "    output wire                    error_corrected,",
        "    output wire                    valid_out",
        ");",
        "    generate",
    ]
    for idx, w in enumerate(TURBO_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "end else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : w{w}",
            f"            turbo_ecc_w{w} u_turbo (",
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
    lines += [
        "        end else begin : fallback",
        "            initial $fatal(1, \"turbo_ecc: unsupported DATA_WIDTH=%0d\", DATA_WIDTH);",
        "        end",
        "    endgenerate",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def main() -> None:
    REPAIRED_DIR.mkdir(parents=True, exist_ok=True)
    GEN_DIR.mkdir(parents=True, exist_ok=True)

    wrap_path = REPAIRED_DIR / "turbo_ecc.v"
    wrap_path.write_text(emit_turbo_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in TURBO_SUPPORTED_WIDTHS:
        out_path = GEN_DIR / f"turbo_ecc_w{w}.v"
        out_path.write_text(emit_turbo_width_module(w), encoding="utf-8")
        print(f"Wrote {out_path} (t_bound={turbo_t_bound(w)})")


if __name__ == "__main__":
    main()
