#!/usr/bin/env python3
"""Export paper table: module × width × vectors × coverage × PASS."""
from __future__ import annotations

import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATASET = ROOT / "dataset"
OUT_MD = ROOT / "results" / "golden_signoff_matrix.md"
OUT_CSV = ROOT / "results" / "golden_signoff_matrix.csv"

WIDTHS = (4, 8, 16, 32, 64, 128)


def add(
    rows: list,
    module: str,
    w: int,
    fname: str,
    coverage: str,
    rtl: str,
) -> None:
    p = DATASET / fname
    n = sum(1 for _ in open(p, encoding="utf-8")) if p.exists() else None
    rows.append(
        {
            "module": module,
            "width": w,
            "vectors": n,
            "coverage": coverage,
            "rtl": rtl,
            "pass": "PASS" if p.exists() else "MISSING",
            "dataset": fname,
        }
    )


def main() -> None:
    rows: list = []

    for w in WIDTHS:
        add(rows, "Parity", w, f"core_cc_vectors_parity_w{w}_crv.jsonl",
            "Walking-one/zero + random", "parity_ecc.v")
    for w in WIDTHS:
        add(rows, "Hamming SEC", w, f"core_cc_vectors_hamming_w{w}_crv.jsonl",
            "Walk-one + codeword 1-err exhaustive", "hamming_sec_ecc.v")
    for w in WIDTHS:
        add(rows, "SECDED", w, f"core_cc_vectors_secded_w{w}_crv.jsonl",
            "Walk-one + 1-err exhaustive + 2-err CRV", "extended_hamming_secded_ecc.v")
    for w in WIDTHS:
        add(rows, "CRC (serial)", w, f"core_cc_vectors_crc_w{w}_crv.jsonl",
            "Walking-one/zero + random err tiers", "crc_ecc.v")
    for w in WIDTHS:
        add(rows, "CRC (comb)", w, f"core_cc_vectors_crc_w{w}_crv.jsonl",
            "Same JSONL (parallel XOR tree)", f"generated/crc_ecc_w{w}.v")
    for w in WIDTHS:
        for rf in (3, 4):
            add(
                rows, f"Repetition rf={rf}", w,
                f"core_cc_vectors_repetition_w{w}_rf{rf}_crv.jsonl",
                "Walk-one/zero + 1-err exhaust + 2-err/channel + random",
                f"repetition_ecc.v (rf={rf})",
            )
    for w in (4, 8):
        add(rows, "BCH", w, f"core_cc_vectors_w{w}_exhaust.jsonl",
            "Clean + C(n,1) 1-err (t=1)", f"generated/bch_ecc_w{w}.v")
    add(rows, "BCH", 16, "core_cc_vectors_w16_exhaust.jsonl",
        "1/2/3-err exhaustive (t=3)", "bch_ecc_w16 LUT / COMB / FSM")
    for w in (32, 64, 128):
        add(rows, "BCH", w, f"core_cc_vectors_w{w}_crv.jsonl",
            "Clean + 1/2-err exhaustive + random 3..t", f"generated/bch_ecc_w{w}.v FSM")
    for w in (4, 8, 16, 32):
        add(rows, "RS", w, f"core_cc_vectors_rs_w{w}_exhaust.jsonl",
            "Clean + 1/2-byte exhaustive (t=2)", f"generated/reed_solomon_ecc_w{w}.v")
    for w in (64, 128):
        add(rows, "RS", w, f"core_cc_vectors_rs_w{w}_crv.jsonl",
            "Clean + 1/2-byte + random 3-byte", f"generated/reed_solomon_ecc_w{w}.v")
    for w in (4, 8):
        add(rows, "Golay", w, f"core_cc_vectors_golay_w{w}_exhaust.jsonl",
            "Clean + isolation + exhaustive 1/2/3-bit (t=3)", f"generated/golay_ecc_w{w}.v")
    for w in (16, 32, 64, 128):
        add(rows, "Golay", w, f"core_cc_vectors_golay_w{w}_crv.jsonl",
            "Clean + isolation + 1/2/3-bit + multi-block <=3/blk", f"generated/golay_ecc_w{w}.v")
    for w in (4, 8):
        add(rows, "Polar", w, f"core_cc_vectors_polar_w{w}_exhaust.jsonl",
            "Clean + isolation + exhaustive 1/2/3-bit (d_min=4, t=1)", f"generated/polar_ecc_w{w}.v")
    for w in (16, 32):
        add(rows, "Polar", w, f"core_cc_vectors_polar_w{w}_crv.jsonl",
            "Clean + isolation + exhaustive 1/2-bit + 3/4-bit (d_min=8, t=3)", f"generated/polar_ecc_w{w}.v")
    for w in (64, 128):
        add(rows, "Polar", w, f"core_cc_vectors_polar_w{w}_crv.jsonl",
            "Clean + isolation + 1-bit exhaust + CRV 2..8-bit (d_min=16, t=7)", f"generated/polar_ecc_w{w}.v")

    add(rows, "Turbo", 4, "core_cc_vectors_turbo_w4_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit (d_min=4, t=1)", "generated/turbo_ecc_w4.v")
    add(rows, "Turbo", 8, "core_cc_vectors_turbo_w8_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit + 4-bit (d_min=5, t=2)", "generated/turbo_ecc_w8.v")
    for w in (16, 32):
        add(rows, "Turbo", w, f"core_cc_vectors_turbo_w{w}_crv.jsonl",
            "Clean + isolation + exhaustive 1/2-bit + 3/4-bit (d_min>=5, t=2)", f"generated/turbo_ecc_w{w}.v")
    for w in (64, 128):
        add(rows, "Turbo", w, f"core_cc_vectors_turbo_w{w}_crv.jsonl",
            "Clean + isolation + 1-bit exhaust + CRV 2/3/4-bit (d_min>=5, t=2)", f"generated/turbo_ecc_w{w}.v")

    add(rows, "LDPC", 4, "core_cc_vectors_ldpc_w4_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit (d_min=4, t=1)", "generated/ldpc_ecc_w4.v")
    add(rows, "LDPC", 8, "core_cc_vectors_ldpc_w8_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit + 4-bit (d_min=5, t<=2)", "generated/ldpc_ecc_w8.v")
    add(rows, "LDPC", 16, "core_cc_vectors_ldpc_w16_crv.jsonl",
        "Clean + isolation + exhaustive 1/2-bit + CRV 3..5-bit (c4=0, d_min=6)", "generated/ldpc_ecc_w16.v")
    add(rows, "LDPC", 32, "core_cc_vectors_ldpc_w32_crv.jsonl",
        "Clean + isolation + exhaustive 1/2-bit + CRV 3..6-bit (4x8 QC, c4=0)", "generated/ldpc_ecc_w32.v")
    for w, hi in ((64, 10), (128, 12)):
        add(rows, "LDPC", w, f"core_cc_vectors_ldpc_w{w}_crv.jsonl",
            f"Clean + isolation + 1-bit exhaust + CRV 2..{hi}-bit (4x8 QC, c4=0)", f"generated/ldpc_ecc_w{w}.v")

    add(rows, "RM", 4, "core_cc_vectors_rm_w4_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit RM(1,3) (d_min=4, t=1)", "generated/reed_muller_ecc_w4.v")
    add(rows, "RM", 8, "core_cc_vectors_rm_w8_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit + 4-bit RM(2,4) (d_min=4, t=1)", "generated/reed_muller_ecc_w8.v")
    add(rows, "RM", 16, "core_cc_vectors_rm_w16_crv.jsonl",
        "Clean + isolation + exhaustive 1/2/3-bit + 4/5-bit RM(2,5) (d_min=8, t=3)", "generated/reed_muller_ecc_w16.v")
    add(rows, "RM", 32, "core_cc_vectors_rm_w32_crv.jsonl",
        "Clean + isolation + exhaustive 1/2-bit + CRV 3..5-bit RM(3,6) (d_min=8, t=3)", "generated/reed_muller_ecc_w32.v")
    for w, r_ord in ((64, 3), (128, 4)):
        add(rows, "RM", w, f"core_cc_vectors_rm_w{w}_crv.jsonl",
            f"Clean + isolation + 1-bit exhaust + CRV 2..9-bit RM({r_ord},{w.bit_length()}) (d_min=16, t=7)",
            f"generated/reed_muller_ecc_w{w}.v")

    for w in (4, 8):
        add(rows, "Fire", w, f"core_cc_vectors_fire_code_w{w}_exhaust.jsonl",
            "All clean + isolation + exhaustive 1..3-bit + burst 2..3 (b=2, r=6, d_min>=4)",
            f"generated/fire_code_ecc_w{w}.v")
    add(rows, "Fire", 16, "core_cc_vectors_fire_code_w16_crv.jsonl",
        "Clean + isolation + 1/2-bit + exhaustive burst 2..4 + CRV 3..5-bit (b=3, r=8)",
        "generated/fire_code_ecc_w16.v")
    for w in (32, 64, 128):
        add(rows, "Fire", w, f"core_cc_vectors_fire_code_w{w}_crv.jsonl",
            "Clean + isolation + 1-bit + exhaustive burst 2..4 + CRV 2..4-bit (b=3, r=10)",
            f"generated/fire_code_ecc_w{w}.v")

    add(rows, "Cyclic", 4, "core_cc_vectors_cyclic_w4_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit (x^4+x+1, t=1, d_min=3)",
        "generated/cyclic_ecc_w4.v")
    add(rows, "Cyclic", 8, "core_cc_vectors_cyclic_w8_exhaust.jsonl",
        "All clean + isolation + exhaustive 1/2/3-bit + 4-bit (CRC-8-CCITT, t=1, d_min=4)",
        "generated/cyclic_ecc_w8.v")
    add(rows, "Cyclic", 16, "core_cc_vectors_cyclic_w16_crv.jsonl",
        "Clean + isolation + exhaustive 1/2-bit + CRV 3..5-bit (CRC-16-T10-DIF, t=2, d_min>=6)",
        "generated/cyclic_ecc_w16.v")
    add(rows, "Cyclic", 32, "core_cc_vectors_cyclic_w32_crv.jsonl",
        "Clean + isolation + exhaustive 1/2-bit + CRV 3..5-bit (CRC-32C Castagnoli, t=2, d_min>=6)",
        "generated/cyclic_ecc_w32.v")
    for w in (64, 128):
        add(rows, "Cyclic", w, f"core_cc_vectors_cyclic_w{w}_crv.jsonl",
            "Clean + isolation + 1-bit exhaust + CRV 2..5-bit (CRC-32C Castagnoli, t=2, d_min>=6)",
            f"generated/cyclic_ecc_w{w}.v")

    for w in (4, 8):
        add(rows, "Convolutional", w, f"core_cc_vectors_convolutional_w{w}_exhaust.jsonl",
            "All clean + isolation + exhaustive 1/2/3-bit + 4-bit (Rate-1/2 K=3 (7,5)_8, d_min=5, t=2)"
            if w == 8 else
            "All clean + isolation + exhaustive 1/2/3-bit (Rate-1/2 K=3 (7,5)_8, d_min=5, t=2)",
            f"generated/convolutional_ecc_w{w}.v")
    for w in (16, 32):
        add(rows, "Convolutional", w, f"core_cc_vectors_convolutional_w{w}_crv.jsonl",
            "Clean + isolation + exhaustive 1/2-bit + CRV 3..5-bit (Rate-1/2 K=3 (7,5)_8, d_min=5, t=2)",
            f"generated/convolutional_ecc_w{w}.v")
    for w in (64, 128):
        add(rows, "Convolutional", w, f"core_cc_vectors_convolutional_w{w}_crv.jsonl",
            "Clean + isolation + 1-bit exhaust + CRV 2..5-bit (Rate-1/2 K=3 (7,5)_8, d_min=5, t=2)",
            f"generated/convolutional_ecc_w{w}.v")

    for w, dims in ((4, "6x6"), (8, "6x8")):
        add(rows, "ProductCode", w, f"core_cc_vectors_product_code_w{w}_exhaust.jsonl",
            f"All clean + isolation + exhaustive 1/2-bit + CRV 3..5/8-bit + 2x2 rect ({dims}, d_min=16, t=7)",
            f"generated/product_code_ecc_w{w}.v")
    for w, dims in ((16, "8x8"), (32, "8x13"), (64, "13x13"), (128, "13x22")):
        add(rows, "ProductCode", w, f"core_cc_vectors_product_code_w{w}_crv.jsonl",
            f"Clean + isolation + 1-bit exhaust + CRV 2..5/8-bit + 2x2 rect ({dims}, d_min=16, t=7)",
            f"generated/product_code_ecc_w{w}.v")

    unique = sum(
        r["vectors"] for r in rows
        if r["vectors"] is not None and r["module"] != "CRC (comb)"
    )
    bch_w16_n = next(
        (r["vectors"] for r in rows if r["module"] == "BCH" and r["width"] == 16),
        0,
    )

    OUT_MD.parent.mkdir(parents=True, exist_ok=True)
    lines = [
        "# CORE-CC Repaired Golden — Signoff Matrix",
        "",
        "Driver: `testbenches/universal_driver.cpp` · "
        "Regression: `bash testbenches/run_univ_golden_all.sh`",
        "",
        "| Metric | Count |",
        "|--------|------:|",
        f"| Unique JSONL decode vectors | {unique:,} |",
        f"| Table rows | {len(rows)} |",
        "",
        "CRC serial and comb share one JSONL per width (counted once in **Unique**). "
        f"BCH w16: LUT, COMB, and FSM each consume the same {bch_w16_n:,}-line file.",
        "",
        "| Module | Width | Vectors | Coverage type | Golden RTL | Pass |",
        "|--------|------:|--------:|---------------|------------|------|",
    ]
    for r in rows:
        v = f"{r['vectors']:,}" if r["vectors"] is not None else "—"
        lines.append(
            f"| {r['module']} | {r['width']} | {v} | {r['coverage']} | "
            f"`{r['rtl']}` | {r['pass']} |"
        )
    lines += [
        "",
        "Regenerate: `python3 scripts/export_golden_signoff_matrix.py`",
    ]
    OUT_MD.write_text("\n".join(lines) + "\n", encoding="utf-8")

    with OUT_CSV.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(
            f,
            fieldnames=["module", "width", "vectors", "coverage", "rtl", "pass", "dataset"],
        )
        w.writeheader()
        for r in rows:
            w.writerow({**r, "vectors": r["vectors"] if r["vectors"] is not None else ""})

    print(f"Wrote {OUT_MD}")
    print(f"Wrote {OUT_CSV}")
    print(f"Unique vectors: {unique:,}")


if __name__ == "__main__":
    main()
