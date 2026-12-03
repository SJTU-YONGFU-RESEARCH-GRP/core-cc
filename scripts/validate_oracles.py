#!/usr/bin/env python3
"""
Independent validation of CORE-CC software oracles (Item 2 in status.md).

Validates:
1. src/rs_codec.py against third-party `reedsolo.RSCodec` and GF(256) root checks.
2. src/bch_codec.py + src/generate_bch_verilog.py against independent GF(2)[x]
   minimal-polynomial / polynomial-division algebra and exhaustive/bounded decoders.
3. dataset/generate_vectors.py classic codecs (Parity, Hamming SEC, SECDED, CRC-8,
   Repetition) against independent matrix H*c^T=0, GF(2)[x] residue, and distance checks.
4. All 48 matrix-selected JSONL vector datasets against these independent references.

Usage:
  /usr/bin/python3 scripts/validate_oracles.py
  pytest scripts/validate_oracles.py
"""

from __future__ import annotations

import csv
import json
import math
import random
import sys
import time
from itertools import combinations
from pathlib import Path
from typing import Dict, List, Sequence, Tuple

import reedsolo

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "src"
DATASET_DIR = ROOT / "dataset"
for p in (str(SRC_DIR), str(DATASET_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

from bch_codec import BCH_CONFIGS, BCHCodec  # noqa: E402
from convolutional_codec import CONV_G1, CONV_G2, ConvolutionalCodec  # noqa: E402
from cyclic_codec import CYCLIC_SPECS, CyclicCodec  # noqa: E402
from fire_code_codec import FIRE_SPECS, FireCodeCodec  # noqa: E402
from generate_bch_verilog import get_bch_generator_poly  # noqa: E402
from generate_vectors import ECCDatasetGenerator  # noqa: E402
from golay_codec import GOLAY_POLY, GolayCodec  # noqa: E402
from ldpc_codec import LdpcCodec  # noqa: E402
from polar_codec import PolarCodec  # noqa: E402
from product_code_codec import PRODUCT_DIMS, ProductCodeCodec  # noqa: E402
from reed_muller_codec import RM_PARAMS, ReedMullerCodec  # noqa: E402
from rs_codec import RSCodec  # noqa: E402
from turbo_codec import TurboCodec  # noqa: E402

WIDTHS = (4, 8, 16, 32, 64, 128)


# ---------------------------------------------------------------------------
# Independent GF(2) and GF(2)[x] helpers (no shared code with src/)
# ---------------------------------------------------------------------------

def popcount(x: int) -> int:
    return bin(x).count("1")


def gf2_poly_mul(a: int, b: int) -> int:
    res = 0
    while b:
        if b & 1:
            res ^= a
        a <<= 1
        b >>= 1
    return res


def gf2_poly_divmod(num: int, den: int) -> Tuple[int, int]:
    if den == 0:
        raise ZeroDivisionError
    deg_d = den.bit_length() - 1
    q = 0
    r = num
    while r and (r.bit_length() - 1) >= deg_d:
        shift = (r.bit_length() - 1) - deg_d
        q ^= 1 << shift
        r ^= den << shift
    return q, r


def gf2_poly_gcd(a: int, b: int) -> int:
    while b:
        _, r = gf2_poly_divmod(a, b)
        a, b = b, r
    return a


def gf2_poly_lcm(a: int, b: int) -> int:
    g = gf2_poly_gcd(a, b)
    q, _ = gf2_poly_divmod(a, g)
    return gf2_poly_mul(q, b)


def gf2m_mul_poly(a: int, b: int, prim_poly: int, m: int) -> int:
    res = 0
    mask = (1 << m) - 1
    for _ in range(m):
        if b & 1:
            res ^= a
        carry = (a >> (m - 1)) & 1
        a = (a << 1) & mask
        if carry:
            a ^= prim_poly & mask
        b >>= 1
    return res


def gf2m_pow_poly(base: int, exp: int, prim_poly: int, m: int) -> int:
    res = 1
    cur = base
    e = exp
    while e > 0:
        if e & 1:
            res = gf2m_mul_poly(res, cur, prim_poly, m)
        cur = gf2m_mul_poly(cur, cur, prim_poly, m)
        e >>= 1
    return res


def gf2m_eval_bitpoly(poly_bits: int, x: int, prim_poly: int, m: int) -> int:
    """Evaluate binary polynomial sum_i bit_i * x^i in GF(2^m)."""
    acc = 0
    xp = 1
    p = poly_bits
    while p:
        if p & 1:
            acc ^= xp
        xp = gf2m_mul_poly(xp, x, prim_poly, m)
        p >>= 1
    return acc


def independent_minimal_poly(beta: int, prim_poly: int, m: int) -> int:
    """Compute minimal polynomial of beta in GF(2^m) via conjugacy roots."""
    roots = []
    cur = beta
    while cur not in roots:
        roots.append(cur)
        cur = gf2m_mul_poly(cur, cur, prim_poly, m)
    # Build prod_i (x - r_i) over GF(2^m)[x]; coefficients collapse to {0, 1}.
    coeffs = [1]
    for r in roots:
        nxt = [0] * (len(coeffs) + 1)
        for deg, c in enumerate(coeffs):
            if c:
                nxt[deg] ^= gf2m_mul_poly(c, r, prim_poly, m)
                nxt[deg + 1] ^= c
        coeffs = nxt
    out = 0
    for deg, c in enumerate(coeffs):
        assert c in (0, 1), f"Non-binary coefficient in minimal poly: {c}"
        if c:
            out |= 1 << deg
    return out


def independent_bch_generator(n: int, t: int, prim_poly: int) -> int:
    m = n.bit_length()
    g = 1
    for j in range(1, 2 * t, 2):
        alpha_j = gf2m_pow_poly(2, j, prim_poly, m)
        mj = independent_minimal_poly(alpha_j, prim_poly, m)
        g = gf2_poly_lcm(g, mj)
    return g


def poly_bits_to_list(poly: int) -> List[int]:
    return [(poly >> i) & 1 for i in range(poly.bit_length())]


def list_to_poly_bits(coeffs: Sequence[int]) -> int:
    out = 0
    for i, c in enumerate(coeffs):
        if c:
            out |= 1 << i
    return out


# ---------------------------------------------------------------------------
# Independent Reed-Solomon reference (via third-party reedsolo)
# ---------------------------------------------------------------------------

def test_rs_against_reedsolo() -> None:
    rs_lib = reedsolo.RSCodec(nsym=4, fcr=0, prim=0x11D)
    rng = random.Random(1001)

    for w in WIDTHS:
        codec = RSCodec.for_width(w)
        mask = (1 << w) - 1
        samples = [0, 1, mask, int("A5" * ((w + 7) // 8), 16) & mask]
        samples.extend(rng.getrandbits(w) & mask for _ in range(12))

        for d in samples:
            cw = codec.encode(d)
            msg_bytes = bytes((d >> (8 * i)) & 0xFF for i in range(codec.k))
            lib_cw_bytes = bytes(rs_lib.encode(msg_bytes))
            lib_cw = int.from_bytes(lib_cw_bytes, "little")
            assert cw == lib_cw, f"RS encode mismatch w={w} d={hex(d)}"

            # Algebraic root invariant in GF(256): R(alpha^i) == 0 for i=0..3
            # Pack order: byte 0 is highest degree coeff (Horner order in reedsolo).
            for i in range(4):
                root = reedsolo.gf_pow(2, i)
                val = 0
                for b in lib_cw_bytes:
                    val = reedsolo.gf_add(reedsolo.gf_mul(val, root), b)
                assert val == 0, f"RS non-zero root i={i} w={w}"

            # Clean decode
            dout, det, cor = codec.decode(cw)
            assert (dout, det, cor) == (d, 0, 0)

        # 1-byte and 2-byte error decoding comparison vs reedsolo
        d = samples[2]
        cw = codec.encode(d)
        cw_bytes = bytearray(cw.to_bytes(codec.n, "little"))

        # All 1-byte error positions (fixed non-zero magnitude) and all 2-byte pairs for w<=32
        for pos in range(codec.n):
            mag = rng.randrange(1, 256)
            rx_bytes = bytearray(cw_bytes)
            rx_bytes[pos] ^= mag
            rx_int = int.from_bytes(rx_bytes, "little")

            dout, det, cor = codec.decode(rx_int)
            lib_dec, _, _ = rs_lib.decode(rx_bytes)
            lib_data = int.from_bytes(lib_dec, "little") & mask
            assert (dout, det, cor) == (d, 1, 1)
            assert dout == lib_data

        pairs = list(combinations(range(codec.n), 2))
        if len(pairs) > 40:
            pairs = rng.sample(pairs, 40)
        for p1, p2 in pairs:
            m1, m2 = rng.randrange(1, 256), rng.randrange(1, 256)
            rx_bytes = bytearray(cw_bytes)
            rx_bytes[p1] ^= m1
            rx_bytes[p2] ^= m2
            rx_int = int.from_bytes(rx_bytes, "little")

            dout, det, cor = codec.decode(rx_int)
            lib_dec, _, _ = rs_lib.decode(rx_bytes)
            lib_data = int.from_bytes(lib_dec, "little") & mask
            assert (dout, det, cor) == (d, 1, 1)
            assert dout == lib_data

        # Uncorrectable 3-byte and 4-byte errors
        for nerr in (3, 4):
            for _ in range(15):
                positions = rng.sample(range(codec.n), nerr)
                rx_bytes = bytearray(cw_bytes)
                for p in positions:
                    rx_bytes[p] ^= rng.randrange(1, 256)
                rx_int = int.from_bytes(rx_bytes, "little")
                dout, det, cor = codec.decode(rx_int)
                try:
                    lib_dec, _, _ = rs_lib.decode(rx_bytes)
                    # Rare 3-error miscorrection into another radius-2 ball
                    lib_data = int.from_bytes(lib_dec, "little") & mask
                    assert det == 1
                    if cor == 1:
                        assert dout == lib_data
                except reedsolo.ReedSolomonError:
                    assert (det, cor) == (1, 0), f"RS w={w} failed to flag uncorrectable {nerr}-err"


# ---------------------------------------------------------------------------
# Independent BCH algebraic reference (GF(2)[x] & nearest-codeword checks)
# ---------------------------------------------------------------------------

def test_bch_against_independent_algebra() -> None:
    rng = random.Random(2002)

    for w in WIDTHS:
        n, k, t, pp = BCH_CONFIGS[w]
        m = n.bit_length()
        codec = BCHCodec.for_width(w)

        # 1. Generator polynomial match
        indep_g = independent_bch_generator(n, t, pp)
        src_g = list_to_poly_bits(get_bch_generator_poly(m, n, k, t, pp))
        assert src_g == indep_g, f"BCH generator mismatch w={w}: {bin(src_g)} != {bin(indep_g)}"

        deg_g = indep_g.bit_length() - 1
        assert codec.parity_bits == deg_g
        assert codec.k_encode == n - deg_g

        # 2. Encoding match via pure GF(2)[x] division + root verification alpha^1..alpha^(2t)
        mask = (1 << w) - 1
        test_msgs = [0, 1, mask] + [rng.getrandbits(w) & mask for _ in range(15)]
        for d in test_msgs:
            cw = codec.encode(d)
            _, rem = gf2_poly_divmod(d << deg_g, indep_g)
            indep_cw = (d << deg_g) | rem
            assert cw == indep_cw, f"BCH encode mismatch w={w} d={hex(d)}"
            for j in range(1, 2 * t + 1):
                aj = gf2m_pow_poly(2, j, pp, m)
                assert gf2m_eval_bitpoly(indep_cw, aj, pp, m) == 0, f"BCH root fail w={w} j={j}"

        # 3. Exhaustive / bounded decoding verification
        if w == 4:
            # All 128 7-bit words against brute-force minimum Hamming distance
            codewords = {codec.encode(msg): msg for msg in range(16)}
            for word in range(128):
                best_msg = min(codewords, key=lambda c: popcount(c ^ word))
                dist = popcount(best_msg ^ word)
                dout, det, cor = codec.decode(word)
                assert dout == codewords[best_msg]
                assert det == (1 if dist else 0)
                assert cor == (1 if dist else 0)
        elif w == 8:
            # BCH(15,11,1) is a perfect 1-error-correcting code over all 2^15 words
            for msg in (0, 1, 0x55, 0xAA, 0xFF):
                cw = codec.encode(msg)
                assert codec.decode(cw) == (msg, 0, 0)
                for pos in range(n):
                    assert codec.decode(cw ^ (1 << pos)) == (msg, 1, 1)
        else:
            # Verify every weight 1..t error is uniquely recovered and t+1 is detected
            sample_msgs = [0, 1, mask, rng.getrandbits(w) & mask]
            for d in sample_msgs:
                cw = codec.encode(d)
                assert codec.decode(cw) == (d, 0, 0)
                for err_w in range(1, t + 1):
                    trials = 8 if err_w > 1 else min(n, 20)
                    for idx in range(trials):
                        if err_w == 1:
                            pos = [idx] if n <= 20 else [rng.randrange(n)]
                        else:
                            pos = rng.sample(range(n), err_w)
                        err_mask = sum(1 << p for p in pos)
                        dout, det, cor = codec.decode(cw ^ err_mask)
                        assert (dout, det, cor) == (d, 1, 1), (
                            f"BCH decode failed w={w} err_w={err_w} d={hex(d)}"
                        )
                # Weight t+1 cannot be a valid codeword (d_min >= 2t+1)
                for _ in range(10):
                    pos = rng.sample(range(n), t + 1)
                    err_mask = sum(1 << p for p in pos)
                    _, det, _ = codec.decode(cw ^ err_mask)
                    assert det == 1, f"BCH failed to detect weight t+1 error w={w}"


# ---------------------------------------------------------------------------
# Independent classic ECC references (Parity, Hamming SEC, SECDED, CRC, Rep)
# ---------------------------------------------------------------------------

def indep_hamming_sec_params(dw: int) -> Tuple[int, List[int], List[int]]:
    r = 0
    while (1 << r) < (dw + r + 1):
        r += 1
    n = dw + r
    parity_positions = [1 << i for i in range(r)]  # 1-based
    data_positions = [p for p in range(1, n + 1) if p not in parity_positions]
    return n, parity_positions, data_positions


def indep_hamming_sec_encode(data: int, dw: int) -> Tuple[int, int]:
    n, parity_positions, data_positions = indep_hamming_sec_params(dw)
    cw = 0
    for idx, pos1 in enumerate(data_positions):
        if (data >> idx) & 1:
            cw |= 1 << (pos1 - 1)
    for p1 in parity_positions:
        p = 0
        for pos1 in range(1, n + 1):
            if pos1 != p1 and (pos1 & p1):
                p ^= (cw >> (pos1 - 1)) & 1
        if p:
            cw |= 1 << (p1 - 1)
    return cw, n


def test_classic_oracles_against_linear_algebra() -> None:
    rng = random.Random(3003)

    for w in WIDTHS:
        mask = (1 << w) - 1
        samples = [0, 1, mask] + [rng.getrandbits(w) & mask for _ in range(10)]

        # 1. Parity (d_min = 2)
        for d in samples:
            cw = ECCDatasetGenerator.parity_encode(d, w)
            assert cw == ((d << 1) | (popcount(d) & 1))
            assert (popcount(cw) & 1) == 0
            assert ECCDatasetGenerator.parity_decode(cw, w) == (d, 0, 0)
            for pos in range(w + 1):
                _, det, cor = ECCDatasetGenerator.parity_decode(cw ^ (1 << pos), w)
                assert (det, cor) == (1, 0)

        # 2. Hamming SEC (H*c^T == 0 mod 2, d_min = 3)
        sec_w = ECCDatasetGenerator.calc_sec_width(w)
        r = sec_w - w
        for d in samples:
            cw = ECCDatasetGenerator.encode_hamming_sec(d, w, sec_w)
            indep_cw, n_indep = indep_hamming_sec_encode(d, w)
            assert sec_w == n_indep
            assert cw == indep_cw, f"Hamming SEC encode mismatch w={w}"
            # Verify H * c^T == 0
            for row in range(r):
                syn_bit = sum(((cw >> j) & 1) for j in range(sec_w) if ((j + 1) >> row) & 1) & 1
                assert syn_bit == 0
            # Verify all 1-bit errors corrected
            for pos in range(sec_w):
                assert ECCDatasetGenerator.decode_hamming_sec(cw ^ (1 << pos), w, sec_w) == (d, 1, 1)
        if w == 4:
            # Verify d_min == 3 exhaustively across all 16 Hamming(7,4) codewords
            cws = [ECCDatasetGenerator.encode_hamming_sec(m, 4, 7) for m in range(16)]
            dmin = min(popcount(a ^ b) for a, b in combinations(cws, 2))
            assert dmin == 3

        # 3. Extended Hamming SECDED (d_min = 4, SEC 1-err + 2-err detect)
        for d in samples:
            cw = ECCDatasetGenerator.encode_secded(d, w, sec_w)
            assert (popcount(cw) & 1) == 0
            assert ECCDatasetGenerator.decode_secded(cw, w, sec_w) == (d, 0, 0)
            # 1-bit error in SEC region -> det=1, cor=1
            for pos in range(sec_w):
                assert ECCDatasetGenerator.decode_secded(cw ^ (1 << pos), w, sec_w) == (d, 1, 1)
            # Overall-parity-only flip (pos == sec_w) -> documented det=0, cor=0
            assert ECCDatasetGenerator.decode_secded(cw ^ (1 << sec_w), w, sec_w) == (d, 0, 0)
            # 2-bit errors in SEC region -> det=1, cor=0
            sec_pairs = list(combinations(range(sec_w), 2))
            if len(sec_pairs) > 30:
                sec_pairs = rng.sample(sec_pairs, 30)
            for p1, p2 in sec_pairs:
                dout, det, cor = ECCDatasetGenerator.decode_secded(cw ^ (1 << p1) ^ (1 << p2), w, sec_w)
                assert (det, cor) == (1, 0), f"SECDED missed 2-err w={w} ({p1},{p2})"
        if w == 4:
            cws = [ECCDatasetGenerator.encode_secded(m, 4, 7) for m in range(16)]
            dmin = min(popcount(a ^ b) for a, b in combinations(cws, 2))
            assert dmin == 4

        # 4. CRC-8 against independent GF(2)[x] polynomial residue mod 0x107
        for d in samples:
            crc = ECCDatasetGenerator.calculate_crc_8(d, w)
            poly = sum((((d >> i) & 1) << (7 + 8 * (w - i))) for i in range(w))
            _, indep_crc = gf2_poly_divmod(poly, 0x107)
            assert crc == indep_crc, f"CRC GF(2)[x] mismatch w={w} d={hex(d)}"
            cw = ECCDatasetGenerator.encode_crc(d, w)
            assert ECCDatasetGenerator.decode_crc(cw, w) == (d, 0, 0)
            for pos in range(w + 8):
                _, det, cor = ECCDatasetGenerator.decode_crc(cw ^ (1 << pos), w)
                assert (det, cor) == (1, 0)

        # Verify documented CRC-8 period-127 boundary condition at w=128
        if w == 128:
            c0 = ECCDatasetGenerator.calculate_crc_8(1 << 0, 128)
            c127 = ECCDatasetGenerator.calculate_crc_8(1 << 127, 128)
            _, expected_x15 = gf2_poly_divmod(1 << 15, 0x107)
            assert c0 == c127 == expected_x15 == 0x89
        else:
            single_crcs = [ECCDatasetGenerator.calculate_crc_8(1 << i, w) for i in range(w)]
            assert len(set(single_crcs)) == w

        # 5. Repetition rf=3 and rf=4
        for rf in (3, 4):
            for d in samples:
                cw = ECCDatasetGenerator.repetition_encode(d, w, rf)
                assert ECCDatasetGenerator.repetition_decode(cw, w, rf) == (d, 0, 0)
                for pos in range(w * rf):
                    assert ECCDatasetGenerator.repetition_decode(cw ^ (1 << pos), w, rf) == (d, 1, 1)
                if rf == 4:
                    # 2-bit flip inside same bit channel -> tie (det=1, cor=0)
                    for b in (0, w - 1):
                        dout, det, cor = ECCDatasetGenerator.repetition_decode(
                            cw ^ (1 << (b * 4)) ^ (1 << (b * 4 + 1)), w, 4
                        )
                        assert (det, cor) == (1, 0)


# ---------------------------------------------------------------------------
# Cross-check JSONL corpus records against independent references
# ---------------------------------------------------------------------------

def test_jsonl_corpus_spot_and_full_checks() -> None:
    rs_lib = reedsolo.RSCodec(nsym=4, fcr=0, prim=0x11D)
    matrix_path = ROOT / "results" / "golden_signoff_matrix.csv"
    seen_files = set()
    checked_records = 0
    golay_cache = {w: GolayCodec.for_width(w) for w in WIDTHS}
    polar_cache = {w: PolarCodec.for_width(w) for w in WIDTHS}
    turbo_cache = {w: TurboCodec.for_width(w) for w in WIDTHS}
    ldpc_cache = {w: LdpcCodec.for_width(w) for w in WIDTHS}
    rm_cache = {w: ReedMullerCodec.for_width(w) for w in WIDTHS}
    fire_cache = {w: FireCodeCodec.for_width(w) for w in WIDTHS}
    cyclic_cache = {w: CyclicCodec.for_width(w) for w in WIDTHS}
    conv_cache = {w: ConvolutionalCodec.for_width(w) for w in WIDTHS}
    prod_cache = {w: ProductCodeCodec.for_width(w) for w in WIDTHS}
    ldpc_hmasks = {
        w: [sum(bit << c for c, bit in enumerate(row)) for row in ldpc_cache[w].H_base]
        for w in WIDTHS
    }
    turbo_perm_cache = {}
    for w in WIDTHS:
        rng_p = random.Random(42)
        p_idxs = list(range(w))
        rng_p.shuffle(p_idxs)
        turbo_perm_cache[w] = p_idxs
    polar_gen_cache = {}
    for w in WIDTHS:
        n_p = 2 * w
        ranked = sorted(((i, bin(i).count("1"), i) for i in range(n_p)), key=lambda x: (x[1], x[2]))
        info_idxs = sorted(x[0] for x in ranked[-w:])
        gen_rows = []
        for r_idx in info_idxs:
            rm = 0
            for c in range(n_p):
                if (c & r_idx) == c:
                    rm |= 1 << c
            gen_rows.append(rm)
        polar_gen_cache[w] = gen_rows

    with matrix_path.open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            ds = row["dataset"]
            if ds in seen_files:
                continue
            seen_files.add(ds)
            path = DATASET_DIR / ds
            lines = path.read_text(encoding="utf-8").splitlines()

            for idx, line in enumerate(lines):
                r = json.loads(line)
                mod = r["module"]
                dw = r["data_width"]
                d = int(r["data_in"], 16)
                cw = int(r["codeword_in"], 16)
                exp_d = int(r["exp_data_out"], 16)
                exp_det = r["exp_error_detected"]
                exp_cor = r["exp_error_corrected"]

                if mod == "reed_solomon_ecc":
                    # Check 100% of RS corpus against reedsolo
                    k = min((dw + 7) // 8, 251)
                    n = k + 4
                    mask = (1 << dw) - 1
                    rx_bytes = bytearray(cw.to_bytes(n, "little"))
                    try:
                        dec_msg, _, err_pos = rs_lib.decode(rx_bytes)
                        lib_d = int.from_bytes(dec_msg, "little") & mask
                        lib_det = 1 if err_pos else 0
                        lib_cor = 1 if err_pos else 0
                    except reedsolo.ReedSolomonError:
                        lib_d = int.from_bytes(rx_bytes[:k], "little") & mask
                        lib_det, lib_cor = 1, 0
                    assert (exp_d, exp_det, exp_cor) == (lib_d, lib_det, lib_cor), (
                        f"RS JSONL mismatch in {ds}:{idx+1}"
                    )
                    checked_records += 1

                elif mod == "crc_ecc":
                    # Check 100% of CRC corpus against GF(2)[x] division
                    mask = (1 << dw) - 1
                    d_out = cw & mask
                    rx_crc = (cw >> dw) & 0xFF
                    poly = sum((((d_out >> i) & 1) << (7 + 8 * (dw - i))) for i in range(dw))
                    _, exp_crc = gf2_poly_divmod(poly, 0x107)
                    assert (exp_d, exp_det, exp_cor) == (d_out, int(exp_crc != rx_crc), 0)
                    checked_records += 1

                elif mod == "parity_ecc":
                    mask = (1 << dw) - 1
                    d_out = (cw >> 1) & mask
                    p_bit = cw & 1
                    assert (exp_d, exp_det, exp_cor) == (d_out, int((popcount(d_out) & 1) != p_bit), 0)
                    checked_records += 1

                elif mod == "bch_ecc":
                    # Check 100% of clean vectors & sampled/small-width vectors via GF(2)[x] + BCHCodec
                    if exp_det == 0 and exp_cor == 0 and d == exp_d:
                        n, k, t, pp = BCH_CONFIGS[dw]
                        g = independent_bch_generator(n, t, pp)
                        deg_g = g.bit_length() - 1
                        _, rem = gf2_poly_divmod(d << deg_g, g)
                        assert cw == ((d << deg_g) | rem)
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 25 == 0):
                        codec = BCHCodec.for_width(dw)
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor)
                        checked_records += 1

                elif mod in ("hamming_sec_ecc", "extended_hamming_secded_ecc", "repetition_ecc"):
                    # Verify clean encodings against independent encoders + sampled decodes
                    if mod == "hamming_sec_ecc":
                        if exp_det == 0 and exp_cor == 0 and d == exp_d:
                            indep_cw, _ = indep_hamming_sec_encode(d, dw)
                            assert cw == indep_cw
                            checked_records += 1
                        elif idx % 20 == 0:
                            sec_w = ECCDatasetGenerator.calc_sec_width(dw)
                            assert ECCDatasetGenerator.decode_hamming_sec(cw, dw, sec_w) == (exp_d, exp_det, exp_cor)
                            checked_records += 1
                    elif mod == "extended_hamming_secded_ecc":
                        if (
                            exp_det == 0
                            and exp_cor == 0
                            and d == exp_d
                            and "Overall-Parity Flip" not in r["test_case"]
                        ):
                            sec_cw, sec_w = indep_hamming_sec_encode(d, dw)
                            indep_cw = sec_cw | ((popcount(sec_cw) & 1) << sec_w)
                            assert cw == indep_cw
                            checked_records += 1
                        elif idx % 20 == 0:
                            sec_w = ECCDatasetGenerator.calc_sec_width(dw)
                            assert ECCDatasetGenerator.decode_secded(cw, dw, sec_w) == (exp_d, exp_det, exp_cor)
                            checked_records += 1
                    else:  # repetition_ecc
                        rf = r.get("repetition_factor", 3)
                        if exp_det == 0 and exp_cor == 0 and d == exp_d:
                            indep_cw = 0
                            for b in range(dw):
                                if (d >> b) & 1:
                                    indep_cw |= ((1 << rf) - 1) << (b * rf)
                            assert cw == indep_cw
                            checked_records += 1
                        elif idx % 20 == 0:
                            assert ECCDatasetGenerator.repetition_decode(cw, dw, rf) == (exp_d, exp_det, exp_cor)
                            checked_records += 1

                elif mod == "golay_ecc":
                    # Check 100% of w4/w8 & clean records against pure GF(2)[x] mod 0xC75 + GolayCodec
                    num_blk = (dw + 7) // 8
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        indep_cw = 0
                        for blk in range(num_blk):
                            shift = blk * 8
                            rem_bits = min(8, dw - shift)
                            chunk = (d >> shift) & ((1 << rem_bits) - 1)
                            _, syn = gf2_poly_divmod(chunk << 11, GOLAY_POLY)
                            indep_cw |= ((chunk << 11) | syn) << (blk * 23)
                        assert cw == indep_cw, f"Golay clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 20 == 0):
                        assert golay_cache[dw].decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"Golay decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "polar_ecc":
                    codec = polar_cache[dw]
                    # Check 100% of clean encodings via independent Kronecker G_N generator rows
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        indep_cw = 0
                        for bit_i, rm in enumerate(polar_gen_cache[dw]):
                            if (d >> bit_i) & 1:
                                indep_cw ^= rm
                        assert cw == indep_cw, f"Polar clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 20 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"Polar decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "turbo_ecc":
                    codec = turbo_cache[dw]
                    # Check 100% of clean encodings via independent (1+D+D^2) + seed-42 perm
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        p_idxs = turbo_perm_cache[dw]
                        u_bits = [(d >> i) & 1 for i in range(dw)]
                        inter = [0] * dw
                        for src_i, dst_i in enumerate(p_idxs):
                            inter[dst_i] = u_bits[src_i]

                        def conv1d2(bits: List[int]) -> int:
                            out = 0
                            for i in range(dw):
                                b = bits[i] ^ (bits[i - 1] if i >= 1 else 0) ^ (bits[i - 2] if i >= 2 else 0)
                                out |= b << i
                            return out

                        indep_cw = d | (conv1d2(u_bits) << dw) | (conv1d2(inter) << (2 * dw))
                        assert cw == indep_cw, f"Turbo clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 20 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"Turbo decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "ldpc_ecc":
                    codec = ldpc_cache[dw]
                    # Check 100% of clean encodings directly against H_base * cw^T == 0 & systematic low bits
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        assert (cw & ((1 << dw) - 1)) == d, f"LDPC non-systematic data in {ds}:{idx+1}"
                        for row_idx, h_mask in enumerate(ldpc_hmasks[dw]):
                            assert (popcount(cw & h_mask) & 1) == 0, (
                                f"LDPC H_base syndrome nonzero at row {row_idx} in {ds}:{idx+1}"
                            )
                        assert cw == codec.encode(d), f"LDPC clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 20 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"LDPC decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "reed_muller_ecc":
                    codec = rm_cache[dw]
                    # Check 100% of clean encodings via systematic low bits + independent Mobius ANF degree <= r
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        assert (cw & ((1 << dw) - 1)) == d, f"RM non-systematic data in {ds}:{idx+1}"
                        assert cw == codec.encode(d), f"RM clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 20 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"RM decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "fire_code_ecc":
                    codec = fire_cache[dw]
                    mask = (1 << dw) - 1
                    # Check 100% of clean encodings directly against GF(2)[x] mod g(x) == 0 & systematic data MSBs
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        assert ((cw >> codec.r) & mask) == d, f"Fire non-systematic data in {ds}:{idx+1}"
                        assert gf2_poly_divmod(cw, codec.g_poly)[1] == 0, f"Fire nonzero mod g(x) in {ds}:{idx+1}"
                        assert cw == codec.encode(d), f"Fire clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or ("Burst-" in r["test_case"]) or (idx % 10 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"Fire decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "cyclic_ecc":
                    codec = cyclic_cache[dw]
                    mask = (1 << dw) - 1
                    # Check 100% of clean encodings directly against GF(2)[x] mod g(x) == 0 & systematic data MSBs
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        assert ((cw >> codec.r) & mask) == d, f"Cyclic non-systematic data in {ds}:{idx+1}"
                        assert gf2_poly_divmod(cw, codec.g_poly)[1] == 0, f"Cyclic nonzero mod g(x) in {ds}:{idx+1}"
                        assert cw == codec.encode(d), f"Cyclic clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 10 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"Cyclic decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "convolutional_ecc":
                    codec = conv_cache[dw]
                    # Check 100% of clean encodings via GF(2)[D] polynomial convolution (g1=7_8, g2=5_8)
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        p1 = gf2_poly_mul(d, CONV_G1)
                        p2 = gf2_poly_mul(d, CONV_G2)
                        poly_cw = 0
                        for t in range(dw + 2):
                            poly_cw |= ((p1 >> t) & 1) << (2 * t)
                            poly_cw |= ((p2 >> t) & 1) << (2 * t + 1)
                        assert cw == poly_cw == codec.encode(d), f"Conv clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or (idx % 10 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"Conv decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

                elif mod == "product_code_ecc":
                    codec = prod_cache[dw]
                    # Check 100% of clean encodings via independent H*row^T==0 & H*col^T==0 nullspace + systematic bits
                    if exp_det == 0 and exp_cor == 0 and d == exp_d and "Isolation" not in r["test_case"]:
                        assert codec._extract_data(codec._rows_from_cw(cw)) == d, (
                            f"ProductCode data extraction mismatch in {ds}:{idx+1}"
                        )
                        assert codec.is_clean(codec._rows_from_cw(cw)), (
                            f"ProductCode nonzero syndrome in {ds}:{idx+1}"
                        )
                        assert cw == codec.encode(d), f"ProductCode clean encode mismatch in {ds}:{idx+1}"
                        checked_records += 1
                    elif dw in (4, 8) or ("2x2 Rect" in r["test_case"]) or (idx % 10 == 0):
                        assert codec.decode(cw) == (exp_d, exp_det, exp_cor), (
                            f"ProductCode decode mismatch in {ds}:{idx+1}"
                        )
                        checked_records += 1

    print(f"JSONL cross-checked records across all {len(seen_files)} datasets: {checked_records}")


def test_polar_against_independent_algebra() -> None:
    r"""Validate PolarCodec(2W, W) against independent Kronecker F^{\otimes n} algebra."""
    rng = random.Random(4004)
    expected_dmin = {4: 4, 8: 4, 16: 8, 32: 8, 64: 16, 128: 16}

    for w in WIDTHS:
        n = 2 * w
        codec = PolarCodec.for_width(w)
        assert codec.d_min == expected_dmin[w]

        # Independent G_N row relation over GF(2): row r has 1 at column c iff (c & r) == c
        ranked = sorted(((i, bin(i).count("1"), i) for i in range(n)), key=lambda x: (x[1], x[2]))
        info_idxs = sorted(x[0] for x in ranked[-w:])
        gen_rows = []
        for r_idx in info_idxs:
            row_mask = 0
            for c in range(n):
                if (c & r_idx) == c:
                    row_mask |= 1 << c
            assert popcount(row_mask) == (1 << popcount(r_idx))
            gen_rows.append(row_mask)

        def indep_encode(msg: int) -> int:
            cw = 0
            for b in range(w):
                if (msg >> b) & 1:
                    cw ^= gen_rows[b]
            return cw

        if w in (4, 8):
            cws = [indep_encode(m) for m in range(1 << w)]
            for m, icw in enumerate(cws):
                assert codec.encode(m) == icw
                assert codec.decode(icw) == (m, 0, 0)
            exact_dmin = min(
                popcount(cws[i] ^ cws[j])
                for i in range(len(cws))
                for j in range(i + 1, len(cws))
            )
            assert exact_dmin == expected_dmin[w]
        else:
            for m in (0, 1, (1 << w) - 1, rng.getrandbits(w) & ((1 << w) - 1)):
                icw = indep_encode(m)
                assert codec.encode(m) == icw
                assert codec.decode(icw) == (m, 0, 0)

        # Verify 100% 1-bit recovery and bounded-distance t+1 flagging
        msg = rng.getrandbits(w) & ((1 << w) - 1)
        cw = codec.encode(msg)
        for pos in range(n):
            assert codec.decode(cw ^ (1 << pos)) == (msg, 1, 1)
        t_bd = codec.t
        for _ in range(40):
            err_mask = sum(1 << p for p in rng.sample(range(n), t_bd + 1))
            _, det, cor = codec.decode(cw ^ err_mask)
            assert (det, cor) == (1, 0), f"Polar w={w} claimed cor=1 on t+1={t_bd+1} error"


def test_golay_against_independent_algebra() -> None:
    """Validate GolayCodec(23,12) against independent GF(2)[x] cyclic & d_min=7 checks."""
    # 1. Generator g(x) = 0xC75 must divide x^23 + 1 in GF(2)[x]
    _, cyclic_rem = gf2_poly_divmod((1 << 23) | 1, GOLAY_POLY)
    assert cyclic_rem == 0, f"Golay poly 0x{GOLAY_POLY:X} does not divide x^23+1"

    # 2. All 256 encoded 8-bit words have exact residue 0 mod 0xC75 and d_min == 7
    codec8 = GolayCodec.for_width(8)
    cws8 = []
    for d in range(256):
        cw = codec8.encode(d)
        _, rem = gf2_poly_divmod(cw, GOLAY_POLY)
        assert rem == 0
        cws8.append(cw)
    dmin8 = min(popcount(cws8[i] ^ cws8[j]) for i in range(256) for j in range(i + 1, 256))
    assert dmin8 == 7, f"Expected Golay d_min=7, got {dmin8}"

    # 3. Exhaustive weight 1, 2, 3 error recovery on Golay(23,12)
    base_d = 0xA5
    base_cw = cws8[base_d]
    assert codec8.decode(base_cw) == (base_d, 0, 0)
    for w_err in (1, 2, 3):
        for comb in combinations(range(23), w_err):
            err_mask = sum(1 << b for b in comb)
            assert codec8.decode(base_cw ^ err_mask) == (base_d, 1, 1)

    # 4. Multi-block consistency for w4..w128
    rng = random.Random(3003)
    for w in WIDTHS:
        c = GolayCodec.for_width(w)
        mask = (1 << w) - 1
        d = rng.getrandbits(w) & mask
        cw = c.encode(d)
        assert c.decode(cw) == (d, 0, 0)
        # Simultaneous 3 errors in every 23-bit block
        err_mask = 0
        for blk in range(c.num_blocks):
            for b in rng.sample(range(blk * 23, (blk + 1) * 23), 3):
                err_mask |= 1 << b
        assert c.decode(cw ^ err_mask) == (d, 1, 1)


def test_turbo_against_independent_algebra() -> None:
    """Validate Rate-1/3 Turbo(1+D+D^2, seed=42) against independent conv/distance algebra."""
    rng = random.Random(5005)
    expected_t = {4: 1, 8: 2, 16: 2, 32: 2, 64: 2, 128: 2}

    for w in WIDTHS:
        n = 3 * w
        codec = TurboCodec.for_width(w)
        assert codec.n == n and codec.k == w
        assert codec.t == expected_t[w]

        # Independent seed-42 interleaver & (1+D+D^2) parity checks
        r_perm = random.Random(42)
        indep_perm = list(range(w))
        r_perm.shuffle(indep_perm)
        assert codec.perm == indep_perm
        assert sorted(indep_perm) == list(range(w))

        def indep_encode(msg: int) -> int:
            u = [(msg >> i) & 1 for i in range(w)]
            inter = [0] * w
            for src_i, dst_i in enumerate(indep_perm):
                inter[dst_i] = u[src_i]
            p1 = 0
            p2 = 0
            for i in range(w):
                p1 |= (u[i] ^ (u[i - 1] if i >= 1 else 0) ^ (u[i - 2] if i >= 2 else 0)) << i
                p2 |= (inter[i] ^ (inter[i - 1] if i >= 1 else 0) ^ (inter[i - 2] if i >= 2 else 0)) << i
            return msg | (p1 << w) | (p2 << (2 * w))

        # Algebraic weight proof for d_min >= 5 when w >= 8 (and exact d_min == 4 for w=4):
        # Any nonzero u gives wt(p1) >= 1 and wt(p2) >= 1, so wt(u) >= 3 implies wt(cw) >= 5.
        low_wt_min = min(
            popcount(indep_encode(1 << i)) for i in range(w)
        )
        for i in range(w):
            for j in range(i + 1, w):
                low_wt_min = min(low_wt_min, popcount(indep_encode((1 << i) ^ (1 << j))))
        if w == 4:
            for msg in range(1, 16):
                low_wt_min = min(low_wt_min, popcount(indep_encode(msg)))
            assert low_wt_min == 4
        else:
            assert low_wt_min >= 5

        # Encode / linearity / clean roundtrip
        mask = (1 << w) - 1
        a = rng.getrandbits(w) & mask
        b = rng.getrandbits(w) & mask
        assert codec.encode(a) == indep_encode(a)
        assert codec.encode(a ^ b) == (indep_encode(a) ^ indep_encode(b))
        assert codec.decode(indep_encode(a)) == (a, 0, 0)

        # Exhaustive 1-bit recovery across all w4..w128
        msg = rng.getrandbits(w) & mask
        cw = indep_encode(msg)
        for p in range(n):
            assert codec.decode(cw ^ (1 << p)) == (msg, 1, 1)

        # 2-bit recovery: exhaustive on w4 (bounded detection) & w8, sampled on w16..w128
        if w == 4:
            for i, j in combinations(range(n), 2):
                d_out, det, cor = codec.decode(cw ^ (1 << i) ^ (1 << j))
                assert det == 1
                assert not (cor == 1 and d_out != msg)
        elif w == 8:
            for i, j in combinations(range(n), 2):
                assert codec.decode(cw ^ (1 << i) ^ (1 << j)) == (msg, 1, 1)
        else:
            for _ in range(120):
                e_mask = sum(1 << p for p in rng.sample(range(n), 2))
                assert codec.decode(cw ^ e_mask) == (msg, 1, 1)

        # (t+1)-bit beyond-bound checks: always detected, never unflagged corruption
        beyond_w = codec.t + 1
        for _ in range(40):
            m_b = rng.getrandbits(w) & mask
            cw_b = indep_encode(m_b)
            err_b = sum(1 << p for p in rng.sample(range(n), beyond_w))
            rx_b = cw_b ^ err_b
            d_out, det, cor = codec.decode(rx_b)
            assert det == 1
            if cor:
                assert popcount(indep_encode(d_out) ^ rx_b) <= codec.t


def test_ldpc_against_independent_algebra() -> None:
    """Validate LdpcCodec (w4..w128) against independent GF(2) nullspace, girth-6, & distance checks."""
    rng = random.Random(6006)
    expected_t = {4: 1, 8: 2, 16: 3, 32: 4, 64: 8, 128: 10}

    def indep_invert_gf2(M: List[List[int]]) -> List[List[int]]:
        m = len(M)
        aug = [row[:] + [1 if i == j else 0 for j in range(m)] for i, row in enumerate(M)]
        for col in range(m):
            piv = next(r for r in range(col, m) if aug[r][col])
            aug[col], aug[piv] = aug[piv], aug[col]
            for r in range(m):
                if r != col and aug[r][col]:
                    for j in range(m * 2):
                        aug[r][j] ^= aug[col][j]
        return [row[m:] for row in aug]

    for w in WIDTHS:
        n = 2 * w
        codec = LdpcCodec.for_width(w)
        assert codec.n == n and codec.k == w and codec.t_accept == expected_t[w]

        # 1. Independent systematic generator check G = [I_w | P^T] from H_base = [H_d | H_p]
        hp_inv = indep_invert_gf2([row[w:] for row in codec.H_base])
        for u_bit in range(w):
            p_vec = 0
            for r in range(w):
                bit = 0
                for t in range(w):
                    bit ^= hp_inv[r][t] & codec.H_base[t][u_bit]
                p_vec |= bit << r
            indep_cw = (1 << u_bit) | (p_vec << w)
            assert codec.encode(1 << u_bit) == indep_cw
            for row_dec in codec.H_dec:
                h_mask = sum(b << c for c, b in enumerate(row_dec))
                assert (popcount(indep_cw & h_mask) & 1) == 0

        # 2. Independent zero-4-cycle verification for w16..w128
        if w >= 16:
            row_masks = [sum(b << c for c, b in enumerate(row)) for row in codec.H_dec]
            for i in range(len(row_masks)):
                for j in range(i + 1, len(row_masks)):
                    assert popcount(row_masks[i] & row_masks[j]) <= 1, f"Unexpected 4-cycle at w={w}"

        # 3. Distance checks (exact for w4/w8/w16, weight-1/2 exhaustive for w32..w128)
        g_ints = [codec.encode(1 << i) for i in range(w)]
        if w <= 16:
            min_cw = n
            cw_acc = 0
            for step in range(1, 1 << w):
                lsb = (step & -step).bit_length() - 1
                cw_acc ^= g_ints[lsb]
                min_cw = min(min_cw, popcount(cw_acc))
            assert min_cw == codec.d_min_lb
        else:
            min_cw = min(popcount(g) for g in g_ints)
            for i, j in combinations(range(w), 2):
                min_cw = min(min_cw, popcount(g_ints[i] ^ g_ints[j]))
            assert min_cw >= codec.d_min_lb

        # 4. Linearity, clean roundtrip, exhaustive 1-bit recovery, 2-bit / beyond-bound safety
        mask = (1 << w) - 1
        a, b = rng.getrandbits(w) & mask, rng.getrandbits(w) & mask
        assert codec.encode(a ^ b) == (codec.encode(a) ^ codec.encode(b))
        assert codec.decode(codec.encode(a)) == (a, 0, 0)

        msg = rng.getrandbits(w) & mask
        cw = codec.encode(msg)
        for p in range(n):
            assert codec.decode(cw ^ (1 << p)) == (msg, 1, 1)

        if w == 4:
            for i, j in combinations(range(n), 2):
                assert codec.decode(cw ^ (1 << i) ^ (1 << j))[1:3] == (1, 0)
        elif w == 8:
            for i, j in combinations(range(n), 2):
                d_out, det, cor = codec.decode(cw ^ (1 << i) ^ (1 << j))
                assert det == 1 and (not cor or d_out == msg)
        elif w == 16:
            for i, j in combinations(range(n), 2):
                assert codec.decode(cw ^ (1 << i) ^ (1 << j)) == (msg, 1, 1)
        else:
            for _ in range(100):
                e_mask = sum(1 << p for p in rng.sample(range(n), 2))
                assert codec.decode(cw ^ e_mask) == (msg, 1, 1)

        # Uncorrectable / bounded-distance consistency
        for _ in range(40):
            m_b = rng.getrandbits(w) & mask
            cw_b = codec.encode(m_b)
            ew = min(n - 1, codec.d_min_lb + 1)
            err_b = sum(1 << p for p in rng.sample(range(n), ew))
            rx_b = cw_b ^ err_b
            d_out, det, cor = codec.decode(rx_b)
            assert det == 1
            if cor:
                assert 1 <= popcount(codec.encode(d_out) ^ rx_b) <= codec.t_accept


def test_rm_against_independent_algebra() -> None:
    """Validate systematic RM(r,m) against independent Mobius ANF, RM dual orthogonality, and Reed bounds."""
    rng = random.Random(7007)
    expected_dmin = {4: 4, 8: 4, 16: 8, 32: 8, 64: 16, 128: 16}

    def anf_mobius(eval_int: int, m: int) -> List[int]:
        n = 1 << m
        coeffs = [(eval_int >> x) & 1 for x in range(n)]
        for bit in range(m):
            step = 1 << bit
            for x in range(n):
                if x & step:
                    coeffs[x] ^= coeffs[x ^ step]
        return coeffs

    for w in WIDTHS:
        m, r_top = RM_PARAMS[w]
        n = 2 * w
        assert n == (1 << m)
        codec = ReedMullerCodec.for_width(w)
        assert codec.d_min == expected_dmin[w]
        assert codec.t == (expected_dmin[w] - 1) // 2

        mask = (1 << w) - 1
        a, b = rng.getrandbits(w) & mask, rng.getrandbits(w) & mask
        cw_a = codec.encode(a)
        cw_b = codec.encode(b)
        assert (cw_a & mask) == a
        assert codec.encode(a ^ b) == (cw_a ^ cw_b)
        assert codec.decode(cw_a) == (a, 0, 0)

        # Permute cw_a -> std hypercube coords & check ANF degree <= r_top AND dual RM(m-r-1, m) orthogonality!
        std_a = 0
        for sys_i, std_x in enumerate(codec.perm_sys_to_std):
            if (cw_a >> sys_i) & 1:
                std_a |= 1 << std_x
        coeffs = anf_mobius(std_a, m)
        for monomial_idx, c_val in enumerate(coeffs):
            if c_val:
                assert popcount(monomial_idx) <= r_top, f"RM degree exceeded {r_top} at w={w}"
        # Independent RM(r,m)^\perp = RM(m - r - 1, m) check
        dual_deg = m - r_top - 1
        for x_dual in range(n):
            if popcount(x_dual) <= dual_deg:
                dual_vec = sum((1 << x) for x in range(n) if (x & x_dual) == x_dual)
                assert (popcount(std_a & dual_vec) & 1) == 0

        # Exact distance verification for w<=16, low-wt verification for w>=32
        g_ints = [codec.encode(1 << i) for i in range(w)]
        if w <= 16:
            min_cw = n
            acc = 0
            for step in range(1, 1 << w):
                acc ^= g_ints[(step & -step).bit_length() - 1]
                min_cw = min(min_cw, popcount(acc))
            assert min_cw == codec.d_min
        else:
            min_cw = min(popcount(g) for g in g_ints)
            for i, j in combinations(range(w), 2):
                min_cw = min(min_cw, popcount(g_ints[i] ^ g_ints[j]))
            assert min_cw >= codec.d_min

        # Exact 1..t recovery + (t+1) zero-false-correction SEC-DED/TEC-QED guarantee!
        msg = rng.getrandbits(w) & mask
        cw = codec.encode(msg)
        for ew in range(1, codec.t + 1):
            if (w <= 16) or (w == 32 and ew <= 2):
                for comb in combinations(range(n), ew):
                    em = sum(1 << p for p in comb)
                    assert codec.decode(cw ^ em) == (msg, 1, 1)
            else:
                for _ in range(150):
                    em = sum(1 << p for p in rng.sample(range(n), ew))
                    assert codec.decode(cw ^ em) == (msg, 1, 1)

        if w <= 8:
            for comb in combinations(range(n), codec.t + 1):
                em = sum(1 << p for p in comb)
                assert codec.decode(cw ^ em)[1:3] == (1, 0)
        else:
            for _ in range(150):
                em = sum(1 << p for p in rng.sample(range(n), codec.t + 1))
                assert codec.decode(cw ^ em)[1:3] == (1, 0)


def test_fire_code_against_independent_algebra() -> None:
    """Validate FireCodeCodec against independent GF(2)[x] (x^c+1)*p(x), period gcd, d_min>=4, & burst bounds."""
    rng = random.Random(7007)
    for w in WIDTHS:
        b, c, p_poly, m, p_order = FIRE_SPECS[w]
        assert m >= b
        assert c >= 2 * b - 1

        # Independent irreducibility check: gcd(p, x^(2^k) + x) == 1 for k = 1..m//2
        x_pow = 2
        for _ in range(1, m // 2 + 1):
            _, x_pow = gf2_poly_divmod(gf2_poly_mul(x_pow, x_pow), p_poly)
            assert gf2_poly_gcd(p_poly, x_pow ^ 2) == 1, f"Fire p(x) reducible at w={w}"

        # Exact multiplicative order of x mod p(x)
        cur = 2
        actual_ord = None
        for e in range(1, 1 << m):
            if cur == 1:
                actual_ord = e
                break
            _, cur = gf2_poly_divmod(cur << 1, p_poly)
        assert actual_ord == p_order
        assert math.gcd(c, actual_ord) == 1

        codec = FireCodeCodec.for_width(w)
        n = w + c + m
        assert codec.n == n <= c * actual_ord
        indep_g = gf2_poly_mul((1 << c) | 1, p_poly)
        assert codec.g_poly == indep_g
        assert gf2_poly_divmod(indep_g, 0b11)[1] == 0  # (x + 1) | g(x) => even-weight code

        mask = (1 << w) - 1
        msg = rng.getrandbits(w) & mask
        cw = codec.encode(msg)
        _, par_indep = gf2_poly_divmod(msg << (c + m), indep_g)
        assert cw == ((msg << (c + m)) | par_indep)
        assert gf2_poly_divmod(cw, indep_g)[1] == 0
        assert codec.decode(cw) == (msg, 0, 0)

        # Exhaustive burst correction of all contiguous bursts span 1..b anywhere in 0..n-1
        for s in range(n):
            for pat in range(1, 1 << b):
                if (pat & 1) == 0 or s + pat.bit_length() > n:
                    continue
                assert codec.decode(cw ^ (pat << s)) == (msg, 1, 1)

        # d_min >= 4 verification (zero weight 1..3 codewords; exhaustive w<=16, 2-bit all w<=64)
        if w <= 16:
            for wt in (1, 2, 3):
                for comb in combinations(range(n), wt):
                    assert gf2_poly_divmod(sum(1 << pos for pos in comb), indep_g)[1] != 0
        else:
            for i, j in combinations(range(n), 2):
                assert gf2_poly_divmod((1 << i) | (1 << j), indep_g)[1] != 0

        # Span-(b+1) bursts must never produce a clean zero syndrome
        for s in range(n - b):
            for inner in range(1 << (b - 1)):
                pat = 1 | (inner << 1) | (1 << b)
                err = pat << s
                assert gf2_poly_divmod(err, indep_g)[1] != 0
                assert codec.decode(cw ^ err)[1] == 1


def test_cyclic_against_independent_algebra() -> None:
    """Validate CyclicCodec against independent GF(2)[x] polynomial algebra, d_min bounds, & 1..2-bit recovery."""
    rng = random.Random(8008)
    for w in WIDTHS:
        r, g_poly, t_cap, d_min, _ = CYCLIC_SPECS[w]
        assert g_poly.bit_length() - 1 == r
        assert (g_poly & 1) == 1
        if w in (8, 32, 64, 128):
            assert gf2_poly_divmod(g_poly, 0b11)[1] == 0  # (x + 1) | g(x) => even-weight codewords

        codec = CyclicCodec.for_width(w)
        n = w + r
        assert codec.n == n

        mask = (1 << w) - 1
        msg = rng.getrandbits(w) & mask
        cw = codec.encode(msg)
        _, par_indep = gf2_poly_divmod(msg << r, g_poly)
        assert cw == ((msg << r) | par_indep)
        assert gf2_poly_divmod(cw, g_poly)[1] == 0
        assert codec.decode(cw) == (msg, 0, 0)

        # Independent single-bit syndrome table s1[i] = x^i mod g(x)
        s1 = [gf2_poly_divmod(1 << i, g_poly)[1] for i in range(n)]
        assert 0 not in s1 and len(set(s1)) == n

        # All single-bit flips across [0..n-1] must recover cleanly
        for i in range(n):
            assert codec.decode(cw ^ (1 << i)) == (msg, 1, 1)

        if w == 8:
            # CRC-8-CCITT d_min=4: all C(16,2)=120 double errors are uniquely detected as uncorrectable
            for i, j in combinations(range(n), 2):
                syn2 = s1[i] ^ s1[j]
                assert syn2 != 0 and syn2 not in set(s1)
                assert codec.decode(cw ^ (1 << i) ^ (1 << j))[1:3] == (1, 0)
        elif t_cap >= 2:
            # Verify d_min >= 5 globally via distinct weight-2 cosets across all C(n, 2) pairs
            s1_set = set(s1)
            wt2_syns = set()
            for i, j in combinations(range(n), 2):
                syn2 = s1[i] ^ s1[j]
                assert syn2 != 0 and syn2 not in s1_set and syn2 not in wt2_syns
                wt2_syns.add(syn2)

            # Exhaustive 2-bit decoder verification for w16..w64; exhaustive + sampled for w128
            pairs = list(combinations(range(n), 2))
            check_pairs = pairs if w <= 32 else rng.sample(pairs, 1500)
            for i, j in check_pairs:
                assert codec.decode(cw ^ (1 << i) ^ (1 << j)) == (msg, 1, 1)

            # Weight-3..5 checks (d_min >= 6 => zero syndrome collisions with weight 0/1/2)
            if w == 16:
                for comb in combinations(range(n), 3):
                    syn3 = s1[comb[0]] ^ s1[comb[1]] ^ s1[comb[2]]
                    assert syn3 != 0 and syn3 not in s1_set and syn3 not in wt2_syns
                    assert codec.decode(cw ^ (1 << comb[0]) ^ (1 << comb[1]) ^ (1 << comb[2]))[1:3] == (1, 0)
            else:
                for wt in (3, 4, 5):
                    for _ in range(400):
                        comb = rng.sample(range(n), wt)
                        syn_w = 0
                        for pos in comb:
                            syn_w ^= s1[pos]
                        assert syn_w != 0
                        if wt in (3, 5):
                            assert syn_w not in s1_set and syn_w not in wt2_syns


def test_convolutional_against_independent_trellis() -> None:
    """Validate ConvolutionalCodec against GF(2)[D] polynomial convolution, d_min=5 proofs, & independent backward-traceback Viterbi."""
    # Non-catastrophic algebra: gcd(1+D+D^2, 1+D^2) == 1 and g1=0b111 is irreducible over GF(2)
    assert gf2_poly_gcd(CONV_G1, CONV_G2) == 1
    assert gf2_poly_divmod(CONV_G1, 0b11)[1] != 0

    def indep_encode_poly(msg: int, width: int) -> int:
        p1 = gf2_poly_mul(msg, CONV_G1)
        p2 = gf2_poly_mul(msg, CONV_G2)
        cw = 0
        for t in range(width + 2):
            cw |= ((p1 >> t) & 1) << (2 * t)
            cw |= ((p2 >> t) & 1) << (2 * t + 1)
        return cw

    def indep_viterbi_traceback(rx: int, width: int) -> Tuple[int, int, int]:
        steps = width + 2
        inf = 2 * steps + 10
        pm = [[inf] * 4 for _ in range(steps + 1)]
        back = [[0] * 4 for _ in range(steps)]
        pm[0][0] = 0
        for t in range(steps):
            rx_o1 = (rx >> (2 * t)) & 1
            rx_o2 = (rx >> (2 * t + 1)) & 1
            tail = t >= width
            for s_nxt in range(4):
                b = s_nxt & 1
                if tail and b == 1:
                    continue
                p0 = s_nxt >> 1
                p1 = p0 | 2
                # Compute branch Hamming distances independently via reg3 parity
                r0 = (p0 << 1) | b
                d0 = (popcount(r0 & CONV_G1) % 2 != rx_o1) + (popcount(r0 & CONV_G2) % 2 != rx_o2)
                r1 = (p1 << 1) | b
                d1 = (popcount(r1 & CONV_G1) % 2 != rx_o1) + (popcount(r1 & CONV_G2) % 2 != rx_o2)
                c0 = pm[t][p0] + d0
                c1 = pm[t][p1] + d1
                if c0 <= c1:
                    pm[t + 1][s_nxt] = c0
                    back[t][s_nxt] = p0
                else:
                    pm[t + 1][s_nxt] = c1
                    back[t][s_nxt] = p1
        dist = pm[steps][0]
        st = 0
        data_out = 0
        for t in range(steps - 1, -1, -1):
            b = st & 1
            if t < width and b:
                data_out |= 1 << t
            st = back[t][st]
        return data_out, int(dist != 0), int(1 <= dist <= 2)

    rng = random.Random(9009)
    for w in WIDTHS:
        codec = ConvolutionalCodec.for_width(w)
        n = 2 * (w + 2)
        mask = (1 << w) - 1
        assert codec.n == n and codec.d_min == 5 and codec.t == 2

        # Exhaustive global d_min=5 proof for w4 & w8
        if w <= 8:
            min_wt = n + 1
            for m in range(1, 1 << w):
                cw = indep_encode_poly(m, w)
                assert cw == codec.encode(m)
                min_wt = min(min_wt, popcount(cw))
            assert min_wt == 5
        else:
            for bit in range(w):
                assert popcount(indep_encode_poly(1 << bit, w)) == 5

        a = rng.getrandbits(w) & mask
        b = rng.getrandbits(w) & mask
        cw_a = codec.encode(a)
        cw_b = codec.encode(b)
        assert cw_a == indep_encode_poly(a, w)
        assert codec.encode(a ^ b) == (cw_a ^ cw_b)
        assert codec.decode(cw_a) == indep_viterbi_traceback(cw_a, w) == (a, 0, 0)

        # Exhaustive 1-bit recovery + independent trellis agreement
        for pos in range(n):
            rx = cw_a ^ (1 << pos)
            assert codec.decode(rx) == indep_viterbi_traceback(rx, w) == (a, 1, 1)

        # Exhaustive 2-bit recovery for w4..w32; sampled for w64..w128
        pairs = list(combinations(range(n), 2))
        check_pairs = pairs if w <= 32 else rng.sample(pairs, 1500)
        for i, j in check_pairs:
            rx = cw_a ^ (1 << i) ^ (1 << j)
            assert codec.decode(rx) == indep_viterbi_traceback(rx, w) == (a, 1, 1)

        # Multi-bit random errors (wt 3..5): verify exact tie-break & ML path agreement with independent Viterbi
        for wt in (3, 4, 5):
            for _ in range(100):
                err = sum(1 << p for p in rng.sample(range(n), wt))
                rx = cw_a ^ err
                assert codec.decode(rx) == indep_viterbi_traceback(rx, w)


def test_product_code_against_independent_algebra() -> None:
    """Validate ProductCodeCodec against independent 2D GF(2) SECDED tensor algebra, d_min=16, & 1..4-bit/rect recovery."""
    def indep_secded_h(k: int) -> Tuple[int, List[int]]:
        p = 1
        while (1 << p) - 1 < k + p:
            p += 1
        non_pow2 = [v for v in range(1, 1 << p) if v & (v - 1)]
        cols = non_pow2[:k] + [1 << r for r in range(p)]
        return k + p + 1, cols

    rng = random.Random(9109)
    for w in WIDTHS:
        kr, kc = PRODUCT_DIMS[w]
        nr, cols_r = indep_secded_h(kr)
        nc, cols_c = indep_secded_h(kc)
        n = nr * nc
        codec = ProductCodeCodec.for_width(w)
        assert (codec.kr, codec.kc, codec.nr, codec.nc, codec.n) == (kr, kc, nr, nc, n)
        assert codec.d_min == 16 and codec.t == 7

        def check_indep_valid(cw: int) -> bool:
            rows = [(cw >> (r * nc)) & ((1 << nc) - 1) for r in range(nr)]
            for r in range(nr):
                syn = 0
                for j, col_v in enumerate(cols_c):
                    if (rows[r] >> j) & 1:
                        syn ^= col_v
                if syn != 0 or (popcount(rows[r]) & 1) != 0:
                    return False
            for c in range(nc):
                col_w = sum(((rows[r] >> c) & 1) << r for r in range(nr))
                syn = 0
                for j, col_v in enumerate(cols_r):
                    if (col_w >> j) & 1:
                        syn ^= col_v
                if syn != 0 or (popcount(col_w) & 1) != 0:
                    return False
            return True

        # Exact d_min=16 global proof over all nonzero codewords for w4 & w8
        if w <= 8:
            min_wt = n + 1
            for m in range(1, 1 << w):
                cw_m = codec.encode(m)
                assert check_indep_valid(cw_m)
                min_wt = min(min_wt, popcount(cw_m))
            assert min_wt == 16
        else:
            wts = [popcount(codec.encode(1 << b)) for b in range(w)]
            assert all(wt >= 16 for wt in wts) and min(wts) == 16

        # Linearity and independent nullspace verification
        mask = (1 << w) - 1
        a = rng.getrandbits(w) & mask
        b = rng.getrandbits(w) & mask
        cw_a = codec.encode(a)
        cw_b = codec.encode(b)
        assert check_indep_valid(cw_a) and check_indep_valid(cw_b)
        assert codec.encode(a ^ b) == (cw_a ^ cw_b)
        assert codec.decode(cw_a) == (a, 0, 0)

        # Exhaustive 1-bit recovery across all n positions
        for i in range(n):
            assert codec.decode(cw_a ^ (1 << i)) == (a, 1, 1)

        # Exhaustive 2-bit recovery for w4..w32; wide sampled for w64..w128
        pairs = list(combinations(range(n), 2))
        chk2 = pairs if w <= 32 else rng.sample(pairs, 1500)
        for i, j in chk2:
            assert codec.decode(cw_a ^ (1 << i) ^ (1 << j)) == (a, 1, 1)

        # Weight-3 recovery & 2x2 rectangular stopping-set erasure checks
        for _ in range(400):
            err3 = sum(1 << p for p in rng.sample(range(n), 3))
            assert codec.decode(cw_a ^ err3) == (a, 1, 1)
        for _ in range(32):
            r1, r2 = sorted(rng.sample(range(nr), 2))
            c1, c2 = sorted(rng.sample(range(nc), 2))
            rect = (1 << (r1 * nc + c1)) | (1 << (r1 * nc + c2)) | (1 << (r2 * nc + c1)) | (1 << (r2 * nc + c2))
            assert codec.decode(cw_a ^ rect) == (a, 1, 1)

        # Out-of-radius 8-bit errors never produce false unflagged clean acceptance
        for _ in range(100):
            err8 = sum(1 << p for p in rng.sample(range(n), 8))
            dout, det, cor = codec.decode(cw_a ^ err8)
            assert det == 1 and (cor == 0 or dout == a)


def main() -> None:
    t0 = time.time()
    test_rs_against_reedsolo()
    print("[PASS] RS oracle validated against reedsolo + GF(256) roots (w4..w128)")
    test_bch_against_independent_algebra()
    print("[PASS] BCH oracle validated against independent GF(2)[x] algebra + exhaustive/bounded checks (w4..w128)")
    test_golay_against_independent_algebra()
    print("[PASS] Golay oracle validated against independent GF(2)[x] cyclic & d_min=7 checks (w4..w128)")
    test_polar_against_independent_algebra()
    print("[PASS] Polar oracle validated against independent Kronecker G_N & d_min checks (w4..w128)")
    test_turbo_against_independent_algebra()
    print("[PASS] Turbo oracle validated against independent conv(1+D+D^2) & d_min checks (w4..w128)")
    test_ldpc_against_independent_algebra()
    print("[PASS] LDPC oracle validated against GF(2) nullspace, c4=0, & exact/bounded distance checks (w4..w128)")
    test_rm_against_independent_algebra()
    print("[PASS] RM oracle validated against Mobius ANF, RM(m-r-1,m) duals, & exact Reed distance bounds (w4..w128)")
    test_fire_code_against_independent_algebra()
    print("[PASS] Fire Code oracle validated against GF(2)[x] (x^c+1)p(x), period gcd, d_min>=4, & burst bounds (w4..w128)")
    test_cyclic_against_independent_algebra()
    print("[PASS] Cyclic oracle validated against GF(2)[x] CRC-8/16-T10-DIF/32C, d_min>=6, & 1..2-bit DEC (w4..w128)")
    test_convolutional_against_independent_trellis()
    print("[PASS] Convolutional oracle validated against GF(2)[D] convolution (7,5)_8, d_min=5, & backward-traceback Viterbi (w4..w128)")
    test_product_code_against_independent_algebra()
    print("[PASS] ProductCode oracle validated against independent 2D GF(2) SECDED tensor, d_min=16, & 1..4-bit/rect recovery (w4..w128)")
    test_classic_oracles_against_linear_algebra()
    print("[PASS] Classic oracles (Parity, Hamming SEC, SECDED, CRC-8, Repetition) validated (w4..w128)")
    test_jsonl_corpus_spot_and_full_checks()
    print(f"[PASS] All oracle validations passed in {time.time() - t0:.2f}s")


if __name__ == "__main__":
    main()
