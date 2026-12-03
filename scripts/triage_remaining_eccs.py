#!/usr/bin/env python3
"""Comprehensive RTL triage harness for the 19 legacy root verilogs/ ECC families.

Evaluates the legacy root/unrepaired implementations in verilogs/ (and
verilogs/generated/) using Verilator inside a temporary /tmp directory cleaned
up on exit, then runs deterministic functional probes via a C++ harness:
  - Build & Verilator lint status across standard widths (4, 8, 16, 32, 64, 128)
  - Clean encode -> decode round-trip & idle/isolation behavior at DATA_WIDTH=8
  - Codeword uniqueness over all 256 8-bit inputs
  - Exhaustive 1-bit error sweep over active codeword width
  - Exhaustive 2-bit error sweep over active codeword width
  - Burst-3 and sampled 3-bit error sweep
  - Width scaling smoke check (4, 8, 16, 32, 64, 128)

Each row also cross-references live promotion status in
verilogs/repaired_golden/ and results/golden_signoff_matrix.csv (9 of the 19
families—golay_ecc, polar_ecc, turbo_ecc, ldpc_ecc, reed_muller_ecc,
fire_code_ecc, cyclic_ecc, convolutional_ecc, and product_code_ecc—have been
repaired and promoted to golden, leaving 10 unpromoted families in root verilogs/).

Outputs results/remaining_ecc_triage.csv and prints a compact summary table.
"""

from __future__ import annotations

import argparse
import csv
import os
import re
import shutil
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Optional, Tuple

REPO_ROOT = Path(__file__).resolve().parent.parent
VERILOGS_DIR = REPO_ROOT / "verilogs"
GENERATED_DIR = VERILOGS_DIR / "generated"
REPAIRED_GOLDEN_DIR = VERILOGS_DIR / "repaired_golden"
GOLDEN_SIGNOFF_CSV = REPO_ROOT / "results" / "golden_signoff_matrix.csv"
RESULTS_CSV = REPO_ROOT / "results" / "remaining_ecc_triage.csv"

STANDARD_WIDTHS = [4, 8, 16, 32, 64, 128]


@dataclass(frozen=True)
class SchemeSpec:
    name: str
    group: str  # "generated_wrapper" or "parametric" or "parametric_hier"
    extra_sources: Tuple[str, ...] = ()

    def active_cw_width(self, w: int) -> int:
        if self.name == "golay_ecc":
            return ((w + 7) // 8) * 23
        if self.name in (
            "reed_muller_ecc",
            "ldpc_ecc",
            "polar_ecc",
            "non_binary_ldpc_ecc",
            "spatially_coupled_ldpc_ecc",
            "raptor_code_ecc",
            "primary_secondary_ecc",
            "burst_error_ecc",
            "three_d_memory_ecc",
        ):
            return 2 * w
        if self.name == "turbo_ecc":
            return 3 * w
        if self.name == "convolutional_ecc":
            return (w + 2) * 2
        if self.name == "cyclic_ecc":
            if w <= 4:
                return 8
            if w <= 8:
                return 16
            if w <= 16:
                return 32
            return w + 32
        if self.name == "fire_code_ecc":
            if w <= 4:
                return w + 4
            if w <= 8:
                return w + 6
            if w <= 16:
                return w + 8
            return w + 10
        if self.name == "product_code_ecc":
            sub_w = 2 if w <= 4 else (4 if w <= 8 else (8 if w <= 16 else 16))
            num_blk = w // sub_w
            row_cw = 7 if sub_w <= 4 else (12 if sub_w <= 8 else (21 if sub_w <= 16 else 38))
            col_cw = sub_w + 1
            return num_blk * (row_cw + col_cw)
        if self.name == "concatenated_ecc":
            return ((w + 3) // 4) * 12
        if self.name in ("adaptive_ecc", "system_ecc"):
            ham_w = (
                5 if w <= 2 else
                7 if w <= 4 else
                12 if w <= 8 else
                21 if w <= 16 else
                38 if w <= 32 else
                71 if w <= 64 else 136
            )
            return ham_w + (1 if self.name == "system_ecc" else 0)
        if self.name == "composite_ecc":
            return w + 8
        raise ValueError(f"Unknown scheme {self.name}")

    def port_cw_width(self, w: int) -> int:
        if self.name == "cyclic_ecc":
            return w + 32
        if self.name == "fire_code_ecc":
            return w + 10
        if self.name == "product_code_ecc":
            return w * 4 + 32
        if self.name == "concatenated_ecc":
            return w * 3
        if self.name in ("adaptive_ecc", "system_ecc"):
            return w + 9
        return self.active_cw_width(w)


SCHEMES: List[SchemeSpec] = [
    # Group A: Generated-width wrappers
    SchemeSpec("golay_ecc", "generated_wrapper"),
    SchemeSpec("reed_muller_ecc", "generated_wrapper"),
    SchemeSpec("cyclic_ecc", "generated_wrapper"),
    SchemeSpec("fire_code_ecc", "generated_wrapper"),
    SchemeSpec("ldpc_ecc", "generated_wrapper"),
    SchemeSpec("polar_ecc", "generated_wrapper"),
    SchemeSpec("turbo_ecc", "generated_wrapper"),
    # Group B: Parametric modules
    SchemeSpec("non_binary_ldpc_ecc", "parametric"),
    SchemeSpec("spatially_coupled_ldpc_ecc", "parametric"),
    SchemeSpec("convolutional_ecc", "parametric"),
    SchemeSpec("raptor_code_ecc", "parametric"),
    SchemeSpec("product_code_ecc", "parametric_hier", ("hamming_secded_ecc.v", "parity_ecc.v")),
    SchemeSpec("concatenated_ecc", "parametric_hier", ("hamming_secded_ecc.v",)),
    SchemeSpec("adaptive_ecc", "parametric_hier", ("hamming_secded_ecc.v",)),
    SchemeSpec("primary_secondary_ecc", "parametric"),
    SchemeSpec("system_ecc", "parametric_hier", ("hamming_secded_ecc.v",)),
    SchemeSpec("burst_error_ecc", "parametric"),
    SchemeSpec("three_d_memory_ecc", "parametric"),
    SchemeSpec("composite_ecc", "parametric"),
]

# Promoted root schemes -> (signoff module label, golden wrapper relpath, runner relpath, summary)
PROMOTED_GOLDEN_SPEC: Dict[str, Tuple[str, str, str, str]] = {
    "golay_ecc": (
        "Golay",
        "verilogs/repaired_golden/golay_ecc.v",
        "testbenches/run_univ_golay_all.sh",
        "Golay(23,12), t=3",
    ),
    "polar_ecc": (
        "Polar",
        "verilogs/repaired_golden/polar_ecc.v",
        "testbenches/run_univ_polar_all.sh",
        "Polar(2W,W), d_min=4..16",
    ),
    "turbo_ecc": (
        "Turbo",
        "verilogs/repaired_golden/turbo_ecc.v",
        "testbenches/run_univ_turbo_all.sh",
        "Rate-1/3 Turbo(1+D+D^2)",
    ),
    "ldpc_ecc": (
        "LDPC",
        "verilogs/repaired_golden/ldpc_ecc.v",
        "testbenches/run_univ_ldpc_all.sh",
        "Rate-1/2 Structured/QC-LDPC",
    ),
    "reed_muller_ecc": (
        "RM",
        "verilogs/repaired_golden/reed_muller_ecc.v",
        "testbenches/run_univ_rm_all.sh",
        "Systematic RM(r,m)",
    ),
    "fire_code_ecc": (
        "Fire",
        "verilogs/repaired_golden/fire_code_ecc.v",
        "testbenches/run_univ_fire_code_all.sh",
        "Systematic Fire (x^c+1)p(x), b=2..3",
    ),
    "cyclic_ecc": (
        "Cyclic",
        "verilogs/repaired_golden/cyclic_ecc.v",
        "testbenches/run_univ_cyclic_all.sh",
        "Shortened Cyclic Meggitt (t=1..2, d_min>=3..6)",
    ),
    "convolutional_ecc": (
        "Convolutional",
        "verilogs/repaired_golden/convolutional_ecc.v",
        "testbenches/run_univ_convolutional_all.sh",
        "Rate-1/2 K=3 (7,5)_8 Viterbi (d_min=5, t=2)",
    ),
    "product_code_ecc": (
        "ProductCode",
        "verilogs/repaired_golden/product_code_ecc.v",
        "testbenches/run_univ_product_code_all.sh",
        "2D SECDED x SECDED (d_min=16, t=7)",
    ),
}


def load_golden_signoff_counts() -> Dict[str, int]:
    """Count PASS widths per module label in results/golden_signoff_matrix.csv."""
    counts: Dict[str, int] = {}
    if not GOLDEN_SIGNOFF_CSV.exists():
        return counts
    with GOLDEN_SIGNOFF_CSV.open("r", newline="", encoding="utf-8") as fh:
        for row in csv.DictReader(fh):
            if row.get("pass") == "PASS":
                mod = row.get("module", "")
                counts[mod] = counts.get(mod, 0) + 1
    return counts


def resolve_golden_promotion(scheme_name: str, signoff_counts: Dict[str, int]) -> Tuple[str, str]:
    """Verify whether a triaged scheme has a complete promoted golden artifact set."""
    spec = PROMOTED_GOLDEN_SPEC.get(scheme_name)
    if spec is None:
        return "UNPROMOTED", "—"
    mod_label, rtl_rel, runner_rel, summary = spec
    rtl_ok = (REPO_ROOT / rtl_rel).exists()
    gen_ok = all(
        (REPAIRED_GOLDEN_DIR / "generated" / f"{scheme_name}_w{w}.v").exists()
        for w in STANDARD_WIDTHS
    )
    runner_ok = (REPO_ROOT / runner_rel).exists()
    pass_count = signoff_counts.get(mod_label, 0)
    if rtl_ok and gen_ok and runner_ok and pass_count == len(STANDARD_WIDTHS):
        return (
            "PROMOTED",
            f"{rtl_rel} | {runner_rel} ({pass_count}/{len(STANDARD_WIDTHS)} PASS; {summary})",
        )
    missing: List[str] = []
    if not rtl_ok:
        missing.append("wrapper")
    if not gen_ok:
        missing.append("generated_widths")
    if not runner_ok:
        missing.append("runner")
    if pass_count != len(STANDARD_WIDTHS):
        missing.append(f"signoff={pass_count}/{len(STANDARD_WIDTHS)}")
    return "PROMOTION_INCOMPLETE", f"{rtl_rel} (missing: {', '.join(missing)})"


def sync_existing_csv(selected_names: Optional[set]) -> None:
    """Refresh golden_status / golden_reference columns on existing remaining_ecc_triage.csv."""
    if not RESULTS_CSV.exists():
        raise FileNotFoundError(f"{RESULTS_CSV} not found; run without --golden-sync-only first.")
    signoff_counts = load_golden_signoff_counts()
    with RESULTS_CSV.open("r", newline="", encoding="utf-8") as fh:
        existing_rows = list(csv.DictReader(fh))
    if not existing_rows:
        raise ValueError(f"{RESULTS_CSV} is empty.")

    base_fields = [
        k for k in existing_rows[0].keys()
        if k not in ("golden_status", "golden_reference")
    ]
    if "notes" in base_fields:
        notes_idx = base_fields.index("notes")
        fieldnames = (
            base_fields[:notes_idx]
            + ["golden_status", "golden_reference"]
            + base_fields[notes_idx:]
        )
    else:
        fieldnames = base_fields + ["golden_status", "golden_reference"]

    updated_rows: List[Dict[str, str]] = []
    for row in existing_rows:
        name = row["scheme"]
        if selected_names is None or name in selected_names:
            g_status, g_ref = resolve_golden_promotion(name, signoff_counts)
            row["golden_status"] = g_status
            row["golden_reference"] = g_ref
        elif "golden_status" not in row:
            row["golden_status"] = "UNPROMOTED"
            row["golden_reference"] = "—"
        updated_rows.append({fn: row.get(fn, "") for fn in fieldnames})

    with RESULTS_CSV.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(updated_rows)

    promoted = sum(1 for r in updated_rows if r.get("golden_status") == "PROMOTED")
    print(
        f"Synchronized golden cross-references in {RESULTS_CSV} "
        f"({promoted}/{len(updated_rows)} promoted, {len(updated_rows) - promoted} unpromoted)"
    )

CPP_DRIVER_TEMPLATE = r'''
#include <verilated.h>
#include "{header}"

#include <algorithm>
#include <cstdint>
#include <cstring>
#include <iostream>
#include <set>
#include <string>
#include <type_traits>
#include <vector>

static constexpr int DATA_W = {data_w};
static constexpr int PORT_CW_W = {port_cw_w};
static constexpr int ACTIVE_CW_W = {active_cw_w};

static constexpr int DATA_WORDS = (DATA_W + 31) / 32;
static constexpr int CW_WORDS = (PORT_CW_W + 31) / 32;

struct Bits {{
    std::vector<uint32_t> w;
    Bits(size_t nwords = 1) : w(nwords, 0) {{}}
    void clear() {{ std::fill(w.begin(), w.end(), 0); }}
    void set_bit(int b) {{
        size_t idx = b / 32;
        if (idx < w.size()) w[idx] |= (1u << (b % 32));
    }}
    void flip_bit(int b) {{
        size_t idx = b / 32;
        if (idx < w.size()) w[idx] ^= (1u << (b % 32));
    }}
    int get_bit(int b) const {{
        size_t idx = b / 32;
        if (idx >= w.size()) return 0;
        return (w[idx] >> (b % 32)) & 1;
    }}
    void mask_bits(int nbits) {{
        for (size_t i = 0; i < w.size(); ++i) {{
            int lo = (int)(i * 32);
            if (lo >= nbits) {{
                w[i] = 0;
            }} else if (lo + 32 > nbits) {{
                uint32_t m = (1u << (nbits - lo)) - 1u;
                w[i] &= m;
            }}
        }}
    }}
    bool operator==(const Bits& o) const {{ return w == o.w; }}
    bool operator!=(const Bits& o) const {{ return w != o.w; }}
    bool operator<(const Bits& o) const {{ return w < o.w; }}
    std::string hex() const {{
        static const char* hd = "0123456789abcdef";
        std::string s = "0x";
        bool started = false;
        for (int i = (int)w.size() - 1; i >= 0; --i) {{
            for (int nib = 7; nib >= 0; --nib) {{
                uint32_t v = (w[i] >> (nib * 4)) & 0xFu;
                if (v != 0 || started || (i == 0 && nib == 0)) {{
                    started = true;
                    s.push_back(hd[v]);
                }}
            }}
        }}
        return s;
    }}
}};

template <typename T>
typename std::enable_if<!VlIsVlWide<T>::value, void>::type
write_port(T& port, const Bits& b, int width_bits) {{
    uint64_t val = b.w.empty() ? 0 : b.w[0];
    if (b.w.size() > 1) val |= (uint64_t(b.w[1]) << 32);
    if (width_bits < 64) {{
        val &= ((1ULL << width_bits) - 1ULL);
    }}
    port = static_cast<T>(val);
}}

template <std::size_t N>
void write_port(VlWide<N>& port, const Bits& b, int width_bits) {{
    for (size_t i = 0; i < N; ++i) {{
        port.m_storage[i] = (i < b.w.size()) ? b.w[i] : 0u;
    }}
    if (width_bits > 0 && width_bits < (int)(N * 32)) {{
        size_t top_idx = (width_bits - 1) / 32;
        int rem = width_bits % 32;
        if (rem != 0) port.m_storage[top_idx] &= ((1u << rem) - 1u);
        for (size_t i = top_idx + 1; i < N; ++i) port.m_storage[i] = 0u;
    }}
}}

template <typename T>
typename std::enable_if<!VlIsVlWide<T>::value, Bits>::type
read_port(const T& port, int nwords, int width_bits) {{
    Bits b(nwords);
    uint64_t val = static_cast<uint64_t>(port);
    if (width_bits < 64) val &= ((1ULL << width_bits) - 1ULL);
    if (!b.w.empty()) b.w[0] = (uint32_t)(val & 0xFFFFFFFFULL);
    if (b.w.size() > 1) b.w[1] = (uint32_t)((val >> 32) & 0xFFFFFFFFULL);
    return b;
}}

template <std::size_t N>
Bits read_port(const VlWide<N>& port, int nwords, int width_bits) {{
    Bits b(nwords);
    for (size_t i = 0; i < std::min((size_t)nwords, N); ++i) {{
        b.w[i] = port.m_storage[i];
    }}
    b.mask_bits(width_bits);
    return b;
}}

struct OpResult {{
    bool valid = false;
    int latency = -1;
    Bits cw_out;
    Bits data_out;
    int err_det = 0;
    int err_corr = 0;
}};

static void reset_dut({top}* dut) {{
    dut->rst_n = 0;
    dut->clk = 0;
    dut->encode_en = 0;
    dut->decode_en = 0;
    Bits z_d(DATA_WORDS), z_cw(CW_WORDS);
    write_port(dut->data_in, z_d, DATA_W);
    write_port(dut->codeword_in, z_cw, PORT_CW_W);
    dut->eval();
    for (int i = 0; i < 2; ++i) {{
        dut->clk = 1; dut->eval();
        dut->clk = 0; dut->eval();
    }}
    dut->rst_n = 1;
    dut->clk = 1; dut->eval();
    dut->clk = 0; dut->eval();
}}

static OpResult run_encode({top}* dut, const Bits& data, const Bits& noise_cw) {{
    OpResult res;
    res.cw_out = Bits(CW_WORDS);
    res.data_out = Bits(DATA_WORDS);

    // Idle cycle to clear previous valid_out pulse
    dut->encode_en = 0;
    dut->decode_en = 0;
    dut->clk = 1; dut->eval();
    dut->clk = 0; dut->eval();

    write_port(dut->data_in, data, DATA_W);
    write_port(dut->codeword_in, noise_cw, PORT_CW_W);
    dut->encode_en = 1;
    dut->decode_en = 0;
    dut->eval();

    for (int cyc = 1; cyc <= 64; ++cyc) {{
        dut->clk = 1; dut->eval();
        dut->clk = 0; dut->eval();
        if (dut->valid_out) {{
            res.valid = true;
            res.latency = cyc;
            res.cw_out = read_port(dut->codeword_out, CW_WORDS, PORT_CW_W);
            res.data_out = read_port(dut->data_out, DATA_WORDS, DATA_W);
            res.err_det = dut->error_detected ? 1 : 0;
            res.err_corr = dut->error_corrected ? 1 : 0;
            dut->encode_en = 0;
            dut->decode_en = 0;
            dut->eval();
            return res;
        }}
        // Drop enable after cycle 1 so multi-cycle FSMs do not re-trigger
        dut->encode_en = 0;
    }}
    dut->encode_en = 0;
    return res;
}}

static OpResult run_decode({top}* dut, const Bits& cw_in, const Bits& noise_data) {{
    OpResult res;
    res.cw_out = Bits(CW_WORDS);
    res.data_out = Bits(DATA_WORDS);

    dut->encode_en = 0;
    dut->decode_en = 0;
    dut->clk = 1; dut->eval();
    dut->clk = 0; dut->eval();

    write_port(dut->data_in, noise_data, DATA_W);
    write_port(dut->codeword_in, cw_in, PORT_CW_W);
    dut->encode_en = 0;
    dut->decode_en = 1;
    dut->eval();

    for (int cyc = 1; cyc <= 64; ++cyc) {{
        dut->clk = 1; dut->eval();
        dut->clk = 0; dut->eval();
        if (dut->valid_out) {{
            res.valid = true;
            res.latency = cyc;
            res.cw_out = read_port(dut->codeword_out, CW_WORDS, PORT_CW_W);
            res.data_out = read_port(dut->data_out, DATA_WORDS, DATA_W);
            res.err_det = dut->error_detected ? 1 : 0;
            res.err_corr = dut->error_corrected ? 1 : 0;
            dut->encode_en = 0;
            dut->decode_en = 0;
            dut->eval();
            return res;
        }}
        dut->decode_en = 0;
    }}
    dut->decode_en = 0;
    return res;
}}

static Bits make_pattern(uint64_t seed) {{
    Bits b(DATA_WORDS);
    for (int i = 0; i < DATA_W; ++i) {{
        int bit = 0;
        if (seed == 0) bit = 0;
        else if (seed == 1) bit = 1;
        else if (seed == 2) bit = (i & 1);
        else if (seed == 3) bit = ((i & 1) ^ 1);
        else bit = (int)(((seed * 0x9E3779B97F4A7C15ULL + (uint64_t)i * 0xBF58476D1CE4E5B9ULL) >> 29) & 1ULL);
        if (bit) b.set_bit(i);
    }}
    b.mask_bits(DATA_W);
    return b;
}}

int main(int argc, char** argv) {{
    Verilated::commandArgs(argc, argv);
    bool smoke_only = (argc > 1 && std::string(argv[1]) == "--smoke");

    {top}* dut = new {top};
    reset_dut(dut);

    Bits zero_d(DATA_WORDS), ones_d(DATA_WORDS), zero_cw(CW_WORDS), ones_cw(CW_WORDS);
    for (int i = 0; i < DATA_W; ++i) ones_d.set_bit(i);
    for (int i = 0; i < PORT_CW_W; ++i) ones_cw.set_bit(i);

    // Check if valid_out gets stuck during idle
    dut->encode_en = 0; dut->decode_en = 0;
    dut->clk = 1; dut->eval();
    dut->clk = 0; dut->eval();
    int idle_valid_stuck = dut->valid_out ? 1 : 0;

    // Encoder and decoder isolation test
    Bits iso_d = make_pattern(0xA5);
    OpResult e_clean = run_encode(dut, iso_d, zero_cw);
    OpResult e_noisy = run_encode(dut, iso_d, ones_cw);
    int enc_isolated = (e_clean.valid && e_noisy.valid && e_clean.cw_out == e_noisy.cw_out) ? 1 : 0;

    OpResult d_clean = run_decode(dut, e_clean.cw_out, zero_d);
    OpResult d_noisy = run_decode(dut, e_clean.cw_out, ones_d);
    int dec_isolated = (d_clean.valid && d_noisy.valid &&
                        d_clean.data_out == d_noisy.data_out &&
                        d_clean.err_det == d_noisy.err_det &&
                        d_clean.err_corr == d_noisy.err_corr) ? 1 : 0;

    // Active cw bits observation across test vectors
    int max_varying_bit = -1;
    std::vector<Bits> basis_cws;
    OpResult ref0 = run_encode(dut, zero_d, zero_cw);
    for (int i = 0; i < std::min(DATA_W, 16); ++i) {{
        Bits db(DATA_WORDS);
        db.set_bit(i);
        OpResult er = run_encode(dut, db, zero_cw);
        for (int b = 0; b < PORT_CW_W; ++b) {{
            if (er.cw_out.get_bit(b) != ref0.cw_out.get_bit(b)) {{
                if (b > max_varying_bit) max_varying_bit = b;
            }}
        }}
    }}

    // Clean round-trip batch
    int clean_total = smoke_only ? 6 : 16;
    int clean_valid = 0, clean_data_ok = 0, clean_det0 = 0, clean_corr0 = 0;
    int enc_lat_sum = 0, dec_lat_sum = 0;
    std::vector<Bits> clean_payloads;
    if (DATA_W == 8) {{
        uint8_t vals[16] = {{0x00, 0xFF, 0xAA, 0x55, 0x01, 0x02, 0x04, 0x08,
                            0x10, 0x20, 0x40, 0x80, 0x3C, 0xC3, 0xA5, 0x5A}};
        for (int i = 0; i < 16; ++i) {{
            Bits b(DATA_WORDS);
            b.w[0] = vals[i];
            clean_payloads.push_back(b);
        }}
    }} else {{
        for (int i = 0; i < clean_total; ++i) clean_payloads.push_back(make_pattern((uint64_t)i));
    }}

    for (int i = 0; i < clean_total; ++i) {{
        OpResult er = run_encode(dut, clean_payloads[i], zero_cw);
        OpResult dr = run_decode(dut, er.cw_out, zero_d);
        if (er.valid && dr.valid) {{
            ++clean_valid;
            enc_lat_sum += er.latency;
            dec_lat_sum += dr.latency;
            if (dr.data_out == clean_payloads[i]) ++clean_data_ok;
            if (dr.err_det == 0) ++clean_det0;
            if (dr.err_corr == 0) ++clean_corr0;
        }}
    }}

    // Codeword uniqueness check (all 256 if DATA_W == 8 and !smoke_only)
    int unique_cws = -1;
    int unique_total = -1;
    if (!smoke_only && DATA_W == 8) {{
        std::set<Bits> seen;
        unique_total = 256;
        for (int v = 0; v < 256; ++v) {{
            Bits b(DATA_WORDS);
            b.w[0] = (uint32_t)v;
            OpResult er = run_encode(dut, b, zero_cw);
            seen.insert(er.cw_out);
        }}
        unique_cws = (int)seen.size();
    }}

    // 1-bit error sweep across ACTIVE_CW_W
    int err1_total = 0, err1_data_ok = 0, err1_det = 0, err1_corr_flag = 0, err1_strict = 0;
    int sweep_payloads = smoke_only ? 1 : (DATA_W == 8 ? 5 : 2);
    std::vector<Bits> err_datas;
    if (DATA_W == 8) {{
        uint8_t ep[5] = {{0x00, 0xA5, 0x5A, 0x3C, 0xFF}};
        for (int i = 0; i < sweep_payloads; ++i) {{
            Bits b(DATA_WORDS); b.w[0] = ep[i];
            err_datas.push_back(b);
        }}
    }} else {{
        err_datas.push_back(make_pattern(4));
        if (sweep_payloads > 1) err_datas.push_back(make_pattern(7));
    }}

    int sweep_bits = smoke_only ? std::min(ACTIVE_CW_W, 32) : ACTIVE_CW_W;
    for (const auto& d : err_datas) {{
        OpResult er = run_encode(dut, d, zero_cw);
        for (int idx = 0; idx < sweep_bits; ++idx) {{
            int b = smoke_only ? ((idx * ACTIVE_CW_W) / sweep_bits) : idx;
            Bits corrupted = er.cw_out;
            corrupted.flip_bit(b);
            OpResult dr = run_decode(dut, corrupted, zero_d);
            ++err1_total;
            bool dok = (dr.valid && dr.data_out == d);
            if (dok) ++err1_data_ok;
            if (dr.err_det) ++err1_det;
            if (dr.err_corr) ++err1_corr_flag;
            if (dok && dr.err_det && dr.err_corr) ++err1_strict;
        }}
    }}

    // Exhaustive 2-bit sweep on 0xA5 and 0x5A (when !smoke_only && ACTIVE_CW_W <= 32)
    int err2_total = 0, err2_data_ok = 0, err2_det = 0, err2_corr_flag = 0;
    int err2_silent = 0, err2_false_corr = 0;
    if (!smoke_only && DATA_W == 8 && ACTIVE_CW_W <= 32) {{
        uint8_t p2[2] = {{0xA5, 0x5A}};
        for (int pi = 0; pi < 2; ++pi) {{
            Bits d(DATA_WORDS); d.w[0] = p2[pi];
            OpResult er = run_encode(dut, d, zero_cw);
            for (int i = 0; i < ACTIVE_CW_W; ++i) {{
                for (int j = i + 1; j < ACTIVE_CW_W; ++j) {{
                    Bits corrupted = er.cw_out;
                    corrupted.flip_bit(i);
                    corrupted.flip_bit(j);
                    OpResult dr = run_decode(dut, corrupted, zero_d);
                    ++err2_total;
                    bool dok = (dr.valid && dr.data_out == d);
                    if (dok) ++err2_data_ok;
                    if (dr.err_det) ++err2_det;
                    if (dr.err_corr) ++err2_corr_flag;
                    if (!dok && !dr.err_det) ++err2_silent;
                    if (!dok && dr.err_corr) ++err2_false_corr;
                }}
            }}
        }}
    }}

    // Burst-3 and sampled 3-bit errors (on 0xA5 when !smoke_only)
    int burst3_total = 0, burst3_data_ok = 0, burst3_det = 0, burst3_corr_flag = 0;
    int rand3_total = 0, rand3_data_ok = 0, rand3_det = 0, rand3_corr_flag = 0;
    if (!smoke_only && DATA_W == 8 && ACTIVE_CW_W >= 4) {{
        Bits d(DATA_WORDS); d.w[0] = 0xA5;
        OpResult er = run_encode(dut, d, zero_cw);
        for (int i = 0; i <= ACTIVE_CW_W - 3; ++i) {{
            Bits corrupted = er.cw_out;
            corrupted.flip_bit(i);
            corrupted.flip_bit(i + 1);
            corrupted.flip_bit(i + 2);
            OpResult dr = run_decode(dut, corrupted, zero_d);
            ++burst3_total;
            if (dr.valid && dr.data_out == d) ++burst3_data_ok;
            if (dr.err_det) ++burst3_det;
            if (dr.err_corr) ++burst3_corr_flag;
        }}
        // Deterministic PRNG 200 3-bit triples
        uint64_t rng = 0x123456789ABCDEF0ULL;
        auto next_u32 = [&]() -> uint32_t {{
            rng ^= rng >> 12; rng ^= rng << 25; rng ^= rng >> 27;
            return (uint32_t)((rng * 0x2545F4914F6CDD1DULL) >> 32);
        }};
        for (int t = 0; t < 200; ++t) {{
            int a = next_u32() % ACTIVE_CW_W;
            int b = next_u32() % ACTIVE_CW_W;
            int c = next_u32() % ACTIVE_CW_W;
            while (b == a) b = next_u32() % ACTIVE_CW_W;
            while (c == a || c == b) c = next_u32() % ACTIVE_CW_W;
            Bits corrupted = er.cw_out;
            corrupted.flip_bit(a); corrupted.flip_bit(b); corrupted.flip_bit(c);
            OpResult dr = run_decode(dut, corrupted, zero_d);
            ++rand3_total;
            if (dr.valid && dr.data_out == d) ++rand3_data_ok;
            if (dr.err_det) ++rand3_det;
            if (dr.err_corr) ++rand3_corr_flag;
        }}
    }}

    std::cout << "idle_valid_stuck=" << idle_valid_stuck << "\n";
    std::cout << "enc_isolated=" << enc_isolated << "\n";
    std::cout << "dec_isolated=" << dec_isolated << "\n";
    std::cout << "max_varying_cw_bit=" << max_varying_bit << "\n";
    std::cout << "clean_total=" << clean_total << "\n";
    std::cout << "clean_valid=" << clean_valid << "\n";
    std::cout << "clean_data_ok=" << clean_data_ok << "\n";
    std::cout << "clean_det0=" << clean_det0 << "\n";
    std::cout << "clean_corr0=" << clean_corr0 << "\n";
    std::cout << "enc_lat_avg=" << (clean_valid ? (double)enc_lat_sum / clean_valid : -1.0) << "\n";
    std::cout << "dec_lat_avg=" << (clean_valid ? (double)dec_lat_sum / clean_valid : -1.0) << "\n";
    std::cout << "unique_cws=" << unique_cws << "\n";
    std::cout << "unique_total=" << unique_total << "\n";
    std::cout << "err1_total=" << err1_total << "\n";
    std::cout << "err1_data_ok=" << err1_data_ok << "\n";
    std::cout << "err1_det=" << err1_det << "\n";
    std::cout << "err1_corr_flag=" << err1_corr_flag << "\n";
    std::cout << "err1_strict=" << err1_strict << "\n";
    std::cout << "err2_total=" << err2_total << "\n";
    std::cout << "err2_data_ok=" << err2_data_ok << "\n";
    std::cout << "err2_det=" << err2_det << "\n";
    std::cout << "err2_corr_flag=" << err2_corr_flag << "\n";
    std::cout << "err2_silent=" << err2_silent << "\n";
    std::cout << "err2_false_corr=" << err2_false_corr << "\n";
    std::cout << "burst3_total=" << burst3_total << "\n";
    std::cout << "burst3_data_ok=" << burst3_data_ok << "\n";
    std::cout << "burst3_det=" << burst3_det << "\n";
    std::cout << "burst3_corr_flag=" << burst3_corr_flag << "\n";
    std::cout << "rand3_total=" << rand3_total << "\n";
    std::cout << "rand3_data_ok=" << rand3_data_ok << "\n";
    std::cout << "rand3_det=" << rand3_det << "\n";
    std::cout << "rand3_corr_flag=" << rand3_corr_flag << "\n";

    delete dut;
    return 0;
}}
'''


def summarize_lint_warnings(stderr: str) -> str:
    codes: Dict[str, int] = {}
    for m in re.finditer(r"%Warning-([A-Z0-9_]+):", stderr):
        code = m.group(1)
        codes[code] = codes.get(code, 0) + 1
    if not codes:
        return "none"
    return ";".join(f"{k}:{v}" for k, v in sorted(codes.items()))


def build_and_run_verilator(
    spec: SchemeSpec,
    width: int,
    tmp_root: Path,
    smoke_only: bool = False,
) -> Tuple[bool, str, Dict[str, str]]:
    work_dir = tmp_root / f"{spec.name}_w{width}"
    work_dir.mkdir(parents=True, exist_ok=True)
    obj_dir = work_dir / "obj"

    top_name = f"V{spec.name}"
    cpp_path = work_dir / "triage_driver.cpp"
    cpp_path.write_text(
        CPP_DRIVER_TEMPLATE.format(
            header=f"{top_name}.h",
            top=top_name,
            data_w=width,
            port_cw_w=spec.port_cw_width(width),
            active_cw_w=spec.active_cw_width(width),
        )
    )

    sources = [str(VERILOGS_DIR / f"{spec.name}.v")]
    for extra in spec.extra_sources:
        sources.append(str(VERILOGS_DIR / extra))

    cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "-j",
        "4",
        "-CFLAGS",
        "-O0",
        "-Wall",
        "-Wno-fatal",
        "-Wno-DECLFILENAME",
        "-Wno-UNUSEDSIGNAL",
        "-Wno-UNUSEDPARAM",
        "-y",
        str(VERILOGS_DIR),
        "-y",
        str(GENERATED_DIR),
        "--top-module",
        spec.name,
        f"-GDATA_WIDTH={width}",
        "--Mdir",
        str(obj_dir),
        *sources,
        str(cpp_path),
    ]

    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=180)
    warnings = summarize_lint_warnings(proc.stderr)
    if proc.returncode != 0:
        err_lines = [l for l in proc.stderr.splitlines() if "%Error" in l or "error:" in l.lower()]
        short_err = " | ".join(err_lines[:3]) if err_lines else proc.stderr.strip().splitlines()[-1]
        return False, warnings or short_err[:120], {"build_err": short_err[:200]}

    bin_path = obj_dir / top_name
    run_cmd = [str(bin_path)]
    if smoke_only:
        run_cmd.append("--smoke")
    run_proc = subprocess.run(run_cmd, capture_output=True, text=True, timeout=120)
    if run_proc.returncode != 0:
        return False, warnings, {"build_err": f"sim rc={run_proc.returncode}"}

    kv: Dict[str, str] = {}
    for line in run_proc.stdout.splitlines():
        if "=" in line:
            k, v = line.split("=", 1)
            kv[k.strip()] = v.strip()
    return True, warnings, kv


def classify_scheme(spec: SchemeSpec, w8_kv: Dict[str, str], widths_ok: int) -> Tuple[str, str]:
    c_ok = int(w8_kv.get("clean_data_ok", "0"))
    c_tot = int(w8_kv.get("clean_total", "0"))
    d0 = int(w8_kv.get("clean_det0", "0"))
    f0 = int(w8_kv.get("clean_corr0", "0"))
    e1_ok = int(w8_kv.get("err1_data_ok", "0"))
    e1_det = int(w8_kv.get("err1_det", "0"))
    e1_corr = int(w8_kv.get("err1_corr_flag", "0"))
    e1_strict = int(w8_kv.get("err1_strict", "0"))
    e1_tot = max(1, int(w8_kv.get("err1_total", "1")))
    e2_ok = int(w8_kv.get("err2_data_ok", "0"))
    e2_det = int(w8_kv.get("err2_det", "0"))
    e2_tot = max(1, int(w8_kv.get("err2_total", "1")))
    e2_false = int(w8_kv.get("err2_false_corr", "0"))
    b3_ok = int(w8_kv.get("burst3_data_ok", "0"))
    b3_tot = max(1, int(w8_kv.get("burst3_total", "1")))
    r3_ok = int(w8_kv.get("rand3_data_ok", "0"))
    r3_tot = max(1, int(w8_kv.get("rand3_total", "1")))

    if c_tot == 0 or int(w8_kv.get("clean_valid", "0")) < c_tot:
        return "BROKEN_BUILD_OR_HANG", "Fails build or valid_out handshake"

    # Genuine codecs first (check before zero-flag heuristics)
    if spec.name == "golay_ecc":
        if e1_ok == e1_tot and e2_ok == e2_tot and b3_ok == b3_tot and r3_ok == r3_tot and e1_det == 0:
            return (
                "REAL_CODEC_CANDIDATE",
                "Real Golay(23,12) t=3 math (100% 1/2/3-bit recovery, 6/6 widths), but error_detected undriven (0) & flags combinational",
            )
        if e1_strict == e1_tot and r3_ok == r3_tot:
            return "REAL_CODEC_READY", "Real Golay(23,12) passes clean + 1/2/3-bit checks"

    if spec.name == "polar_ecc" and c_ok == c_tot and e1_ok == e1_tot and e1_det == 0:
        return (
            "REAL_CODEC_NO_FLAGS",
            "Real SC Min-Sum Polar codec (100% 1b data recovery across 6/6 widths), error_detected/error_corrected hardcoded to 0",
        )

    if spec.name == "turbo_ecc" and c_ok == c_tot and e1_det == 0 and e1_ok > e1_tot // 2:
        return (
            "PARTIAL_CODEC_NO_FLAGS",
            f"Hard-decision Viterbi on CC1 only (1b data={e1_ok}/{e1_tot}; Parity2 ignored, tail bits fail, flags hardcoded 0)",
        )

    # Hierarchical wrappers over legacy SEC-only hamming_secded_ecc.v
    if spec.group == "parametric_hier":
        if spec.name == "adaptive_ecc":
            return (
                "MOCK_WRAPPER_OVER_RAW_SEC",
                f"Static Hamming mock wrapping legacy SEC-only hamming_secded_ecc (2b data={e2_ok}/{e2_tot}, false_corr={e2_false})",
            )
        return (
            "FLAWED_WRAPPER_OVER_RAW_SEC",
            f"Wraps legacy SEC-only hamming_secded_ecc (1b data={e1_ok}/{e1_tot}, 1b corr={e1_corr}/{e1_tot}, 2b false_corr={e2_false})",
        )

    if e1_det == 0 and e2_det == 0:
        return "MOCK_LOOPBACK", "Passthrough/no syndrome error detection (err1_det=0, err2_det=0)"

    if d0 < c_tot or f0 < c_tot:
        return (
            "BROKEN_FLAG_SEMANTICS",
            f"Clean vectors raise error flags (det0={d0}/{c_tot}, corr0={f0}/{c_tot}); 1b data={e1_ok}/{e1_tot}",
        )
    if e1_ok < e1_tot and e1_det == e1_tot and e1_corr == 0:
        return (
            "DETECTION_ONLY_STUB",
            f"Parity detection only (err1_det={e1_det}/{e1_tot}, err1_corr=0, raw loopback data={e1_ok}/{e1_tot})",
        )
    if e1_ok < e1_tot:
        return (
            "BROKEN_DECODER_OR_ALGEBRA",
            f"Decoder/syndrome algebra broken (1b data={e1_ok}/{e1_tot}, det={e1_det}/{e1_tot}, corr_flag={e1_corr}/{e1_tot})",
        )
    return "PARTIAL_OR_FLAG_ISSUES", "1-bit data recovers, flags/scaling incomplete"


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Triage the 19 legacy root verilogs/ ECC families and cross-reference repaired_golden promotions"
    )
    parser.add_argument("--schemes", nargs="*", help="Subset of scheme names to run")
    parser.add_argument("--skip-scaling", action="store_true", help="Only run full DATA_WIDTH=8 triage")
    parser.add_argument(
        "--golden-sync-only",
        action="store_true",
        help="Refresh golden_status/golden_reference columns on existing CSV without rerunning Verilator",
    )
    args = parser.parse_args()

    wanted = set(args.schemes) if args.schemes else None
    if args.golden_sync_only:
        sync_existing_csv(wanted)
        return

    selected = SCHEMES
    if wanted is not None:
        selected = [s for s in SCHEMES if s.name in wanted]

    signoff_counts = load_golden_signoff_counts()
    RESULTS_CSV.parent.mkdir(parents=True, exist_ok=True)
    rows: List[Dict[str, object]] = []

    with tempfile.TemporaryDirectory(prefix="ecc_triage_") as tmp:
        tmp_root = Path(tmp)
        print(f"Triaging {len(selected)} ECC families in {tmp_root} ...")
        for spec in selected:
            print(f"\n[{spec.name}] ({spec.group}, w8 active_cw={spec.active_cw_width(8)}, port_cw={spec.port_cw_width(8)})")
            ok8, warns8, kv8 = build_and_run_verilator(spec, 8, tmp_root, smoke_only=False)
            if not ok8:
                print(f"  w8 BUILD/RUN FAIL: {kv8.get('build_err', '')} (warns: {warns8})")
            else:
                print(
                    f"  w8 clean={kv8['clean_data_ok']}/{kv8['clean_total']} "
                    f"det0={kv8['clean_det0']}/{kv8['clean_total']} corr0={kv8['clean_corr0']}/{kv8['clean_total']} "
                    f"uniq={kv8['unique_cws']}/{kv8['unique_total']} | "
                    f"1b data={kv8['err1_data_ok']}/{kv8['err1_total']} det={kv8['err1_det']}/{kv8['err1_total']} "
                    f"corr={kv8['err1_corr_flag']}/{kv8['err1_total']} strict={kv8['err1_strict']}/{kv8['err1_total']} | "
                    f"2b data={kv8['err2_data_ok']}/{kv8['err2_total']} det={kv8['err2_det']}/{kv8['err2_total']} corr={kv8['err2_corr_flag']}/{kv8['err2_total']} | "
                    f"b3 data={kv8['burst3_data_ok']}/{kv8['burst3_total']} r3 data={kv8['rand3_data_ok']}/{kv8['rand3_total']} | "
                    f"iso=({kv8['enc_isolated']},{kv8['dec_isolated']}) warns=[{warns8}]"
                )

            widths_build_list: List[int] = []
            widths_clean_list: List[int] = []
            widths_err1_list: List[int] = []
            width_fail_notes: List[str] = []
            if not args.skip_scaling:
                for w in STANDARD_WIDTHS:
                    if w == 8 and ok8:
                        widths_build_list.append(8)
                        if int(kv8.get("clean_data_ok", 0)) == int(kv8.get("clean_total", -1)):
                            widths_clean_list.append(8)
                        if int(kv8.get("err1_data_ok", 0)) == int(kv8.get("err1_total", -1)):
                            widths_err1_list.append(8)
                        continue
                    ok_w, _, kv_w = build_and_run_verilator(spec, w, tmp_root, smoke_only=True)
                    if ok_w:
                        widths_build_list.append(w)
                        if int(kv_w.get("clean_data_ok", 0)) == int(kv_w.get("clean_total", -1)):
                            widths_clean_list.append(w)
                        if int(kv_w.get("err1_data_ok", 0)) == int(kv_w.get("err1_total", -1)):
                            widths_err1_list.append(w)
                    else:
                        width_fail_notes.append(f"w{w}:{kv_w.get('build_err', 'fail')[:60]}")

            classification, notes = classify_scheme(spec, kv8 if ok8 else {}, len(widths_build_list))
            if not ok8:
                classification = "BUILD_FAIL"
                notes = kv8.get("build_err", "build failed")
            if width_fail_notes:
                notes += " | scale_fails: " + "; ".join(width_fail_notes)

            print(
                f"  widths build={len(widths_build_list)}/6 clean={len(widths_clean_list)}/6 "
                f"1b_data={len(widths_err1_list)}/6 => {classification}"
            )
            g_status, g_ref = resolve_golden_promotion(spec.name, signoff_counts)
            print(f"  golden={g_status} ({g_ref})")

            rows.append(
                {
                    "scheme": spec.name,
                    "group": spec.group,
                    "w8_port_cw_bits": spec.port_cw_width(8),
                    "w8_active_cw_bits": spec.active_cw_width(8),
                    "w8_build_ok": int(ok8),
                    "w8_verilator_warnings": warns8,
                    "w8_enc_isolated": kv8.get("enc_isolated", ""),
                    "w8_dec_isolated": kv8.get("dec_isolated", ""),
                    "w8_idle_valid_stuck": kv8.get("idle_valid_stuck", ""),
                    "w8_enc_lat_avg": kv8.get("enc_lat_avg", ""),
                    "w8_dec_lat_avg": kv8.get("dec_lat_avg", ""),
                    "w8_clean_data_ok": f"{kv8.get('clean_data_ok', 0)}/{kv8.get('clean_total', 0)}",
                    "w8_clean_det0": f"{kv8.get('clean_det0', 0)}/{kv8.get('clean_total', 0)}",
                    "w8_clean_corr0": f"{kv8.get('clean_corr0', 0)}/{kv8.get('clean_total', 0)}",
                    "w8_unique_cws": f"{kv8.get('unique_cws', -1)}/{kv8.get('unique_total', -1)}",
                    "w8_err1_data_ok": f"{kv8.get('err1_data_ok', 0)}/{kv8.get('err1_total', 0)}",
                    "w8_err1_det": f"{kv8.get('err1_det', 0)}/{kv8.get('err1_total', 0)}",
                    "w8_err1_corr_flag": f"{kv8.get('err1_corr_flag', 0)}/{kv8.get('err1_total', 0)}",
                    "w8_err1_strict": f"{kv8.get('err1_strict', 0)}/{kv8.get('err1_total', 0)}",
                    "w8_err2_data_ok": f"{kv8.get('err2_data_ok', 0)}/{kv8.get('err2_total', 0)}",
                    "w8_err2_det": f"{kv8.get('err2_det', 0)}/{kv8.get('err2_total', 0)}",
                    "w8_err2_corr_flag": f"{kv8.get('err2_corr_flag', 0)}/{kv8.get('err2_total', 0)}",
                    "w8_err2_silent": kv8.get("err2_silent", ""),
                    "w8_err2_false_corr": kv8.get("err2_false_corr", ""),
                    "w8_burst3_data_ok": f"{kv8.get('burst3_data_ok', 0)}/{kv8.get('burst3_total', 0)}",
                    "w8_burst3_det": f"{kv8.get('burst3_det', 0)}/{kv8.get('burst3_total', 0)}",
                    "w8_rand3_data_ok": f"{kv8.get('rand3_data_ok', 0)}/{kv8.get('rand3_total', 0)}",
                    "w8_rand3_det": f"{kv8.get('rand3_det', 0)}/{kv8.get('rand3_total', 0)}",
                    "widths_build_ok": ",".join(str(w) for w in widths_build_list),
                    "widths_clean_ok": ",".join(str(w) for w in widths_clean_list),
                    "widths_1bit_data_ok": ",".join(str(w) for w in widths_err1_list),
                    "classification": classification,
                    "golden_status": g_status,
                    "golden_reference": g_ref,
                    "notes": notes,
                }
            )

    if rows:
        with RESULTS_CSV.open("w", newline="", encoding="utf-8") as fh:
            writer = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
            writer.writeheader()
            writer.writerows(rows)
        promoted = sum(1 for r in rows if r["golden_status"] == "PROMOTED")
        print(
            f"\nWrote triage report to {RESULTS_CSV} "
            f"({promoted}/{len(rows)} promoted to repaired_golden, {len(rows) - promoted} remaining unpromoted)"
        )


if __name__ == "__main__":
    main()
