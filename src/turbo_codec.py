#!/usr/bin/env python3
r"""Golden Rate-1/3 Turbo(1+D+D^2, seed=42) codec aligned with repaired_golden RTL.

Encoder layout: {parity2[W-1:0], parity1[W-1:0], sys[W-1:0]} (3*W bits total)
  - Constituent encoders: feedforward (1 + D + D^2) from zero start state
  - Interleaver: random.Random(42) permutation of range(W) (identical to legacy RTL/Python)
  - Proven minimum distances across all data words u != 0:
      w4:       d_min = 4  -> bounded radius t = 1
      w8..w128: d_min >= 5 -> bounded radius t = 2

Decoder: 4 half-iteration normalized Max-Log-MAP SISO (CC1 -> CC2 -> CC1 -> CC2)
with +/-4 hard channel LLRs, +/-12 clamped extrinsic LLRs, and combinational
re-encoding to compute bounded-distance detection/correction flags:
  error_detected  = (reencoded != codeword)
  error_corrected = (1 <= popcount(reencoded ^ codeword) <= t)
"""

from __future__ import annotations

import random
from typing import List, Tuple

TURBO_SUPPORTED_WIDTHS = (4, 8, 16, 32, 64, 128)


def get_turbo_interleaver(width: int) -> List[int]:
    """Deterministic permutation matching legacy src/turbo_ecc.py (seed 42)."""
    rng = random.Random(42)
    indices = list(range(width))
    rng.shuffle(indices)
    return indices


def turbo_t_bound(width: int) -> int:
    """Bounded-distance radius floor((d_min - 1) / 2): t=1 for w4, t=2 for w8..w128."""
    return 1 if width == 4 else 2


def conv_1d2_parity(bits: List[int]) -> List[int]:
    """Non-recursive constituent encoder y[k] = x[k] ^ x[k-1] ^ x[k-2]."""
    out: List[int] = []
    s0, s1 = 0, 0
    for b in bits:
        out.append(b ^ s0 ^ s1)
        s1 = s0
        s0 = b
    return out


def _bit_cost(hyp: int, llr: int) -> int:
    if hyp == 0:
        return -llr if llr < 0 else 0
    return llr if llr > 0 else 0


def _clamp12(val: int) -> int:
    if val > 12:
        return 12
    if val < -12:
        return -12
    return val


def max_log_map_siso(la: List[int], ls: List[int], lp: List[int], pm_max: int = 255) -> List[int]:
    """Normalized 8-bit fixed-point Max-Log-MAP SISO matching RTL bit-for-bit."""
    w = len(ls)
    alpha = [[pm_max] * 4 for _ in range(w + 1)]
    alpha[0][0] = 0

    for k in range(w):
        lu = ls[k] + la[k]
        cu0, cu1 = _bit_cost(0, lu), _bit_cost(1, lu)
        cp0, cp1 = _bit_cost(0, lp[k]), _bit_cost(1, lp[k])
        nxt = [pm_max] * 4
        for ns in range(4):
            u = ns & 1
            p0 = (ns >> 1) & 1
            pred1 = p0
            pred2 = p0 + 2
            par1 = u ^ p0 ^ 0
            par2 = u ^ p0 ^ 1
            gm1 = (cu1 if u else cu0) + (cp1 if par1 else cp0)
            gm2 = (cu1 if u else cu0) + (cp1 if par2 else cp0)
            c1 = min(pm_max, alpha[k][pred1] + gm1)
            c2 = min(pm_max, alpha[k][pred2] + gm2)
            nxt[ns] = min(c1, c2)
        m_min = min(nxt)
        alpha[k + 1] = [v - m_min for v in nxt]

    beta = [[0] * 4 for _ in range(w + 1)]
    for k in range(w - 1, -1, -1):
        lu = ls[k] + la[k]
        cu0, cu1 = _bit_cost(0, lu), _bit_cost(1, lu)
        cp0, cp1 = _bit_cost(0, lp[k]), _bit_cost(1, lp[k])
        prv = [pm_max] * 4
        for p in range(4):
            p0, p1 = p & 1, (p >> 1) & 1
            par0 = 0 ^ p0 ^ p1
            par1 = 1 ^ p0 ^ p1
            ns0 = 0 + 2 * p0
            ns1 = 1 + 2 * p0
            v0 = min(pm_max, beta[k + 1][ns0] + cu0 + (cp1 if par0 else cp0))
            v1 = min(pm_max, beta[k + 1][ns1] + cu1 + (cp1 if par1 else cp0))
            prv[p] = min(v0, v1)
        m_min = min(prv)
        beta[k] = [v - m_min for v in prv]

    ext_out = [0] * w
    for k in range(w):
        cp0, cp1 = _bit_cost(0, lp[k]), _bit_cost(1, lp[k])
        m0, m1 = pm_max, pm_max
        for p in range(4):
            p0, p1 = p & 1, (p >> 1) & 1
            for u in (0, 1):
                par = u ^ p0 ^ p1
                ns = u + 2 * p0
                sc = min(pm_max, alpha[k][p] + (cp1 if par else cp0) + beta[k + 1][ns])
                if u == 0:
                    if sc < m0:
                        m0 = sc
                else:
                    if sc < m1:
                        m1 = sc
        ext_out[k] = _clamp12(m1 - m0)
    return ext_out


class TurboCodec:
    """Bit-exact fixed-point iterative Turbo codec across DATA_WIDTH in {4,8,16,32,64,128}."""

    def __init__(self, width: int) -> None:
        if width not in TURBO_SUPPORTED_WIDTHS:
            raise ValueError(f"Unsupported Turbo width {width}; expected one of {TURBO_SUPPORTED_WIDTHS}")
        self.width = width
        self.k = width
        self.n = 3 * width
        self.perm = get_turbo_interleaver(width)
        self.t = turbo_t_bound(width)

    @classmethod
    def for_width(cls, width: int) -> "TurboCodec":
        return cls(width)

    def encode(self, data: int) -> int:
        val = data & ((1 << self.k) - 1)
        d_bits = [(val >> i) & 1 for i in range(self.k)]
        p1 = conv_1d2_parity(d_bits)
        inter = [0] * self.k
        for src, dst in enumerate(self.perm):
            inter[dst] = d_bits[src]
        p2 = conv_1d2_parity(inter)

        cw = val
        for i, b in enumerate(p1):
            if b:
                cw |= 1 << (self.k + i)
        for i, b in enumerate(p2):
            if b:
                cw |= 1 << (2 * self.k + i)
        return cw

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        cw_mask = (1 << self.n) - 1
        rx = codeword & cw_mask
        ls1 = [-4 if ((rx >> i) & 1) else 4 for i in range(self.k)]
        lp1 = [-4 if ((rx >> (self.k + i)) & 1) else 4 for i in range(self.k)]
        lp2 = [-4 if ((rx >> (2 * self.k + i)) & 1) else 4 for i in range(self.k)]

        ls2 = [0] * self.k
        for src, dst in enumerate(self.perm):
            ls2[dst] = ls1[src]

        la0 = [0] * self.k
        ext1 = max_log_map_siso(la0, ls1, lp1)
        la2 = [0] * self.k
        for src, dst in enumerate(self.perm):
            la2[dst] = ext1[src]

        ext2 = max_log_map_siso(la2, ls2, lp2)
        la1 = [0] * self.k
        for src, dst in enumerate(self.perm):
            la1[src] = ext2[dst]

        ext1b = max_log_map_siso(la1, ls1, lp1)
        la2b = [0] * self.k
        for src, dst in enumerate(self.perm):
            la2b[dst] = ext1b[src]

        ext2b = max_log_map_siso(la2b, ls2, lp2)
        data_out = 0
        for i in range(self.k):
            l_tot = ls1[i] + ext1b[i] + ext2b[self.perm[i]]
            if l_tot < 0:
                data_out |= 1 << i

        reenc = self.encode(data_out)
        diff = reenc ^ rx
        err_det = int(diff != 0)
        err_wt = bin(diff).count("1")
        err_cor = int(1 <= err_wt <= self.t)
        return data_out, err_det, err_cor
