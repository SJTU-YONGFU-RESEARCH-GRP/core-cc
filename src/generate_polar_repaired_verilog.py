#!/usr/bin/env python3
"""Generate repaired_golden Polar(2W, W) RTL wrapper and width modules.

Writes:
  verilogs/repaired_golden/polar_ecc.v
  verilogs/repaired_golden/generated/polar_ecc_w{4,8,16,32,64,128}.v

Fixes over raw polar_ecc RTL:
  1. Adds combinational Arıkan re-encoder on SC estimate u_est to compute
     diff_vec = reencoded_cw ^ codeword_in and bounded-distance flags:
       error_detected  = (diff_vec != 0)
       error_corrected = (diff_vec != 0) && (popcount(diff_vec) <= T_BOUND)
     instead of hardcoding error_detected <= 0; error_corrected <= 0;.
  2. Clears data_out during encode_en and codeword_out during decode_en.
  3. Zero Verilator -Wall lint warnings across standalone and wrapper modes.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Dict, List, Tuple

SRC_DIR = Path(__file__).resolve().parent
ROOT_DIR = SRC_DIR.parent
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from polar_codec import (  # noqa: E402
    POLAR_SUPPORTED_WIDTHS,
    polar_bounded_t,
    polar_dmin,
    polar_partition,
)

REPAIRED_DIR = ROOT_DIR / "verilogs" / "repaired_golden"
GEN_DIR = REPAIRED_DIR / "generated"


class PolarRepairedVerilogGen:
    """Emit combinational encoder, 6-bit Min-Sum SC decoder, and re-encode flag logic."""

    def __init__(self, width: int) -> None:
        self.K = width
        self.N = 2 * width
        self.n = int(math.log2(self.N))
        self.info_sorted, self.frozen_indices = polar_partition(self.N, self.K)
        self.info_set = set(self.info_sorted)
        self.d_min = polar_dmin(self.info_sorted)
        self.t_bound = polar_bounded_t(self.info_sorted)
        self.lines: List[str] = []
        self.memo_llr: Dict[Tuple[int, int], str] = {}
        self.memo_psum: Dict[Tuple[int, int], str] = {}

    def add(self, line: str) -> None:
        self.lines.append(line)

    def _emit_butterfly(self, prefix: str, vec_name: str, out_name: str) -> None:
        for i in range(self.N):
            self.add(f"    wire {prefix}_s0_{i} = {vec_name}[{i}];")
        for s in range(1, self.n + 1):
            stride = 1 << (s - 1)
            for base in range(0, self.N, 2 * stride):
                for j in range(stride):
                    top = base + j
                    bot = base + j + stride
                    self.add(
                        f"    wire {prefix}_s{s}_{top} = {prefix}_s{s-1}_{top} ^ {prefix}_s{s-1}_{bot};"
                    )
                    self.add(f"    wire {prefix}_s{s}_{bot} = {prefix}_s{s-1}_{bot};")
        self.add(f"    wire [{self.N-1}:0] {out_name};")
        for i in range(self.N):
            self.add(f"    assign {out_name}[{i}] = {prefix}_s{self.n}_{i};")

    def _get_node_llr(self, stage: int, row: int) -> str:
        key = (stage, row)
        if key in self.memo_llr:
            return self.memo_llr[key]
        if stage == self.n:
            return f"llr_ch_{row}"

        parent_s = stage + 1
        stride = 1 << stage
        offset = row % (2 * stride)
        res = f"llr_s{stage}_r{row}"

        if stage == 0:
            self.add("    /* verilator lint_off UNUSEDSIGNAL */")
        if offset < stride:
            pT = self._get_node_llr(parent_s, row)
            pB = self._get_node_llr(parent_s, row + stride)
            self.add(f"    wire [5:0] abs_{res}_T = safe_abs({pT});")
            self.add(f"    wire [5:0] abs_{res}_B = safe_abs({pB});")
            self.add(
                f"    wire [5:0] min_{res} = (abs_{res}_T < abs_{res}_B) ? abs_{res}_T : abs_{res}_B;"
            )
            self.add(f"    wire sign_{res} = {pT}[5] ^ {pB}[5];")
            self.add(
                f"    wire signed [5:0] {res} = sign_{res} ? -$signed(min_{res}) : $signed(min_{res});"
            )
        else:
            pT = self._get_node_llr(parent_s, row - stride)
            pB = self._get_node_llr(parent_s, row)
            psum = self._get_node_psum(stage, row - stride)
            self.add(
                f"    wire signed [5:0] {res} = {psum} ? sat_sub({pB}, {pT}) : sat_add({pB}, {pT});"
            )
        if stage == 0:
            self.add("    /* verilator lint_on UNUSEDSIGNAL */")

        self.memo_llr[key] = res
        return res

    def _get_node_psum(self, stage: int, row: int) -> str:
        if stage == 0:
            return f"u_est_{row}"
        key = (stage, row)
        if key in self.memo_psum:
            return self.memo_psum[key]

        stride = 1 << (stage - 1)
        offset = row % (2 * stride)
        res = f"psum_s{stage}_{row}"
        if offset < stride:
            cT = self._get_node_psum(stage - 1, row)
            cB = self._get_node_psum(stage - 1, row + stride)
            self.add(f"    wire {res} = {cT} ^ {cB};")
        else:
            cB = self._get_node_psum(stage - 1, row)
            self.add(f"    wire {res} = {cB};")
        self.memo_psum[key] = res
        return res

    def generate(self) -> str:
        mod_name = f"polar_ecc_w{self.K}"
        pop_bits = self.N.bit_length()  # holds 0..N
        self.add(f"// Repaired Polar({self.N},{self.K}) codec (d_min={self.d_min}, bounded t={self.t_bound})")
        self.add("// Construction: RM-ordered info set + 6-bit saturated Min-Sum SC + G_N re-encode flags")
        self.add("// Regenerate: python3 src/generate_polar_repaired_verilog.py")
        self.add("")
        self.add(f"module {mod_name} (")
        self.add("    input  wire            clk,")
        self.add("    input  wire            rst_n,")
        self.add("    input  wire            encode_en,")
        self.add("    input  wire            decode_en,")
        self.add(f"    input  wire [{self.K-1}:0]     data_in,")
        self.add(f"    input  wire [{self.N-1}:0]     codeword_in,")
        self.add(f"    output reg  [{self.N-1}:0]     codeword_out,")
        self.add(f"    output reg  [{self.K-1}:0]     data_out,")
        self.add("    output reg             error_detected,")
        self.add("    output reg             error_corrected,")
        self.add("    output reg             valid_out")
        self.add(");")

        # 6-bit saturated arithmetic helpers
        self.add("    function automatic signed [5:0] sat_add;")
        self.add("        input signed [5:0] a;")
        self.add("        input signed [5:0] b;")
        self.add("        reg signed [6:0] sum;")
        self.add("        begin")
        self.add("            sum = {a[5], a} + {b[5], b};")
        self.add("            if (sum > 7'sd31) sat_add = 6'sd31;")
        self.add("            else if (sum < -7'sd32) sat_add = -6'sd32;")
        self.add("            else sat_add = sum[5:0];")
        self.add("        end")
        self.add("    endfunction")
        self.add("")
        self.add("    function automatic signed [5:0] sat_sub;")
        self.add("        input signed [5:0] a;")
        self.add("        input signed [5:0] b;")
        self.add("        reg signed [6:0] diff;")
        self.add("        begin")
        self.add("            diff = {a[5], a} - {b[5], b};")
        self.add("            if (diff > 7'sd31) sat_sub = 6'sd31;")
        self.add("            else if (diff < -7'sd32) sat_sub = -6'sd32;")
        self.add("            else sat_sub = diff[5:0];")
        self.add("        end")
        self.add("    endfunction")
        self.add("")
        self.add("    function automatic [5:0] safe_abs;")
        self.add("        input signed [5:0] a;")
        self.add("        begin")
        self.add("            if (a == -6'sd32) safe_abs = 6'd31;")
        self.add("            else safe_abs = (a < 6'sd0) ? -a : a;")
        self.add("        end")
        self.add("    endfunction")
        self.add("")

        # Encoder
        self.add("    // Encoder")
        self.add(f"    wire [{self.N-1}:0] u_vec;")
        info_pos = 0
        for i in range(self.N):
            if i in self.info_set:
                self.add(f"    assign u_vec[{i}] = data_in[{info_pos}];")
                info_pos += 1
            else:
                self.add(f"    assign u_vec[{i}] = 1'b0;")
        self._emit_butterfly("enc", "u_vec", "encoded_result")
        self.add("")

        # Decoder (6-bit Min-Sum SC)
        self.add("    // Decoder (6-bit Saturated Min-Sum SC)")
        for i in range(self.N):
            self.add(f"    wire signed [5:0] llr_ch_{i} = codeword_in[{i}] ? -6'sd8 : 6'sd8;")
        for i in range(self.N):
            if i in self.frozen_indices:
                self.add(f"    wire u_est_{i} = 1'b0;")
            else:
                llr_w = self._get_node_llr(0, i)
                self.add(f"    wire u_est_{i} = {llr_w}[5];")
        self.add("")

        # Re-encode u_est to evaluate bounded-distance residual against codeword_in
        self.add(f"    wire [{self.N-1}:0] u_est_vec;")
        for i in range(self.N):
            self.add(f"    assign u_est_vec[{i}] = u_est_{i};")
        self._emit_butterfly("reenc", "u_est_vec", "reencoded_cw")
        self.add("")

        self.add(f"    wire [{self.K-1}:0] dec_data_comb;")
        info_pos = 0
        for i in range(self.N):
            if i in self.info_set:
                self.add(f"    assign dec_data_comb[{info_pos}] = u_est_{i};")
                info_pos += 1
        self.add("")

        self.add(f"    wire [{self.N-1}:0] err_diff = reencoded_cw ^ codeword_in;")
        self.add(f"    function automatic [{pop_bits-1}:0] calc_popcount;")
        self.add(f"        input [{self.N-1}:0] v;")
        self.add("        integer idx;")
        self.add(f"        reg [{pop_bits-1}:0] acc;")
        self.add("        begin")
        self.add(f"            acc = {pop_bits}'d0;")
        self.add(f"            for (idx = 0; idx < {self.N}; idx = idx + 1) begin")
        self.add(f"                acc = acc + {{{{{pop_bits-1}{{1'b0}}}}, v[idx]}};")
        self.add("            end")
        self.add("            calc_popcount = acc;")
        self.add("        end")
        self.add("    endfunction")
        self.add(f"    wire [{pop_bits-1}:0] err_weight = calc_popcount(err_diff);")
        self.add("    wire err_det_comb  = (err_diff != 0);")
        self.add(
            f"    wire err_corr_comb = err_det_comb && (err_weight <= {pop_bits}'d{self.t_bound});"
        )
        self.add("")

        self.add("    always @(posedge clk or negedge rst_n) begin")
        self.add("        if (!rst_n) begin")
        self.add(f"            codeword_out    <= {self.N}'b0;")
        self.add(f"            data_out        <= {self.K}'b0;")
        self.add("            error_detected  <= 1'b0;")
        self.add("            error_corrected <= 1'b0;")
        self.add("            valid_out       <= 1'b0;")
        self.add("        end else if (encode_en) begin")
        self.add("            codeword_out    <= encoded_result;")
        self.add(f"            data_out        <= {self.K}'b0;")
        self.add("            error_detected  <= 1'b0;")
        self.add("            error_corrected <= 1'b0;")
        self.add("            valid_out       <= 1'b1;")
        self.add("        end else if (decode_en) begin")
        self.add(f"            codeword_out    <= {self.N}'b0;")
        self.add("            data_out        <= dec_data_comb;")
        self.add("            error_detected  <= err_det_comb;")
        self.add("            error_corrected <= err_corr_comb;")
        self.add("            valid_out       <= 1'b1;")
        self.add("        end else begin")
        self.add("            valid_out       <= 1'b0;")
        self.add("        end")
        self.add("    end")
        self.add("endmodule")
        self.add("")
        return "\n".join(self.lines)


def emit_polar_wrapper() -> str:
    """Generate parameterized verilogs/repaired_golden/polar_ecc.v."""
    lines = [
        "// Repaired Polar(2W,W) Code Wrapper - Instantiates Generated Repaired Modules",
        "// Construction: Recursive Min-Sum SC Decoder + Bounded-Distance Re-Encode Flags",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128",
        "// Regenerate: python3 src/generate_polar_repaired_verilog.py",
        "module polar_ecc #(",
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
    for idx, w in enumerate(POLAR_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "end else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : w{w}",
            f"            polar_ecc_w{w} u_polar (",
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
        "            initial $fatal(1, \"polar_ecc: unsupported DATA_WIDTH=%0d\", DATA_WIDTH);",
        "        end",
        "    endgenerate",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def main() -> None:
    REPAIRED_DIR.mkdir(parents=True, exist_ok=True)
    GEN_DIR.mkdir(parents=True, exist_ok=True)

    wrap_path = REPAIRED_DIR / "polar_ecc.v"
    wrap_path.write_text(emit_polar_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in POLAR_SUPPORTED_WIDTHS:
        gen = PolarRepairedVerilogGen(w)
        out_path = GEN_DIR / f"polar_ecc_w{w}.v"
        out_path.write_text(gen.generate(), encoding="utf-8")
        print(f"Wrote {out_path} (d_min={gen.d_min}, t={gen.t_bound})")


if __name__ == "__main__":
    main()
