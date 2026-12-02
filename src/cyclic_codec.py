#!/usr/bin/env python3
"""Golden Shortened Cyclic Code codec aligned with repaired_golden Cyclic RTL.

Implements systematic polynomial encoding:
    c(x) = d(x) * x^r + (d(x) * x^r mod g(x))
across widths W in {4, 8, 16, 32, 64, 128} preserving exact port lengths
N in {8, 16, 32, 64, 96, 160}:

  - W=4   (N=8,   r=4)  : g(x) = 0x13        (x^4 + x + 1, period 15, t=1, d_min=3)
  - W=8   (N=16,  r=8)  : g(x) = 0x107       (CRC-8-CCITT, (x+1)|g, t=1, d_min=4)
  - W=16  (N=32,  r=16) : g(x) = 0x18bb7     (CRC-16-T10-DIF, t=2, d_min=6)
  - W=32  (N=64,  r=32) : g(x) = 0x11edc6f41 (CRC-32C Castagnoli, (x+1)|g, t=2, d_min>=6)
  - W=64  (N=96,  r=32) : g(x) = 0x11edc6f41 (CRC-32C Castagnoli, (x+1)|g, t=2, d_min>=6)
  - W=128 (N=160, r=32) : g(x) = 0x11edc6f41 (CRC-32C Castagnoli, (x+1)|g, t=2, d_min>=6)

Decoder: Bit-exact Meggitt step-by-step cyclic syndrome divider (dividing
S(x) by x mod g(x) across step t = 0..N-1). Traps weight-1 (C_0 = 1) at all
widths and both weight-1 and weight-2 (C_d = 1 ^ (x^d mod g) with t + d < N)
at w16..w128. Unmapped multi-bit errors return (data_rx, 1, 0).
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Dict, List, Tuple

CYCLIC_SUPPORTED_WIDTHS: Tuple[int, ...] = (4, 8, 16, 32, 64, 128)

# width -> (r_parity_bits, g_poly, t_correct, d_min, poly_label)
CYCLIC_SPECS: Dict[int, Tuple[int, int, int, int, str]] = {
    4:   (4,  0x13,        1, 3, "x^4+x+1"),
    8:   (8,  0x107,       1, 4, "CRC-8-CCITT"),
    16:  (16, 0x18BB7,     2, 6, "CRC-16-T10-DIF"),
    32:  (32, 0x11EDC6F41, 2, 6, "CRC-32C Castagnoli"),
    64:  (32, 0x11EDC6F41, 2, 6, "CRC-32C Castagnoli"),
    128: (32, 0x11EDC6F41, 2, 6, "CRC-32C Castagnoli"),
}


def poly_mod_gf2(a: int, divisor: int) -> int:
    """Compute a(x) mod divisor(x) over GF(2)."""
    deg_d = divisor.bit_length() - 1
    while a.bit_length() - 1 >= deg_d:
        shift = (a.bit_length() - 1) - deg_d
        a ^= divisor << shift
    return a


def _popcount(x: int) -> int:
    return bin(x).count("1")


@dataclass
class CyclicCodec:
    """Bit-exact shortened cyclic ECC codec with Meggitt 1-bit / 2-bit trapping decoder."""

    width: int
    k: int
    r: int
    n: int
    g_poly: int
    t: int
    d_min: int
    label: str
    parity_col_masks: List[int]
    parity_row_masks: List[int]
    c_delta_map: Dict[int, int]

    def __post_init__(self) -> None:
        self._data_mask = (1 << self.k) - 1
        self._cw_mask = (1 << self.n) - 1
        self._par_mask = (1 << self.r) - 1
        self._g_shifted = self.g_poly >> 1

    @classmethod
    def for_width(cls, width: int) -> "CyclicCodec":
        """Construct canonical CyclicCodec for a supported width in {4, 8, 16, 32, 64, 128}."""
        if width not in CYCLIC_SPECS:
            raise ValueError(f"Unsupported Cyclic width {width}; expected {CYCLIC_SUPPORTED_WIDTHS}")
        r, g_poly, t, d_min, label = CYCLIC_SPECS[width]
        n = width + r
        assert g_poly.bit_length() - 1 == r

        parity_col_masks = [poly_mod_gf2(1 << (r + i), g_poly) for i in range(width)]
        parity_row_masks: List[int] = []
        for j in range(r):
            rmask = 0
            for i in range(width):
                if (parity_col_masks[i] >> j) & 1:
                    rmask |= 1 << i
            parity_row_masks.append(rmask)

        c_delta_map: Dict[int, int] = {1: 0}
        if t >= 2:
            for d in range(1, n):
                cd = 1 ^ poly_mod_gf2(1 << d, g_poly)
                assert cd not in c_delta_map
                c_delta_map[cd] = d

        return cls(
            width=width,
            k=width,
            r=r,
            n=n,
            g_poly=g_poly,
            t=t,
            d_min=d_min,
            label=label,
            parity_col_masks=parity_col_masks,
            parity_row_masks=parity_row_masks,
            c_delta_map=c_delta_map,
        )

    def encode(self, data: int) -> int:
        """Encode data -> {data[k-1:0], parity[r-1:0]}."""
        d = data & self._data_mask
        par = 0
        for i in range(self.k):
            if (d >> i) & 1:
                par ^= self.parity_col_masks[i]
        return (d << self.r) | par

    def syndrome(self, codeword: int) -> int:
        """Compute syndrome S(x) = codeword(x) mod g(x)."""
        rx = codeword & self._cw_mask
        data_rx = (rx >> self.r) & self._data_mask
        par_rx = rx & self._par_mask
        expected_par = 0
        for j in range(self.r):
            if _popcount(data_rx & self.parity_row_masks[j]) & 1:
                expected_par |= 1 << j
        return expected_par ^ par_rx

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        """Decode codeword via Meggitt step division, returning (data_out, detected, corrected)."""
        rx = codeword & self._cw_mask
        data_rx = (rx >> self.r) & self._data_mask
        syn = self.syndrome(rx)
        if syn == 0:
            return data_rx, 0, 0

        cur = syn
        for step in range(self.n):
            delta = self.c_delta_map.get(cur)
            if delta is not None and (delta == 0 or step + delta < self.n):
                err_mask = (1 << step) | (1 << (step + delta)) if delta > 0 else (1 << step)
                corrected_cw = rx ^ err_mask
                return (corrected_cw >> self.r) & self._data_mask, 1, 1
            if cur & 1:
                cur = (cur >> 1) ^ self._g_shifted
            else:
                cur >>= 1

        return data_rx, 1, 0


def _self_test() -> None:
    import random
    from itertools import combinations

    rng = random.Random(2026)
    for w in CYCLIC_SUPPORTED_WIDTHS:
        codec = CyclicCodec.for_width(w)
        mask = (1 << w) - 1
        d = rng.getrandbits(w) & mask
        cw = codec.encode(d)
        assert codec.syndrome(cw) == 0
        assert codec.decode(cw) == (d, 0, 0)

        for i in range(codec.n):
            assert codec.decode(cw ^ (1 << i)) == (d, 1, 1)

        if codec.t >= 2:
            for i, j in combinations(range(codec.n), 2):
                assert codec.decode(cw ^ (1 << i) ^ (1 << j)) == (d, 1, 1)
        elif codec.d_min >= 4:
            for i, j in combinations(range(codec.n), 2):
                assert codec.decode(cw ^ (1 << i) ^ (1 << j))[1:3] == (1, 0)

        print(
            f"[PASS] Cyclic w{w:<3d}: {codec.label} (g=0x{codec.g_poly:x}, r={codec.r}, N={codec.n}, t={codec.t}, d_min>={codec.d_min})"
        )


if __name__ == "__main__":
    _self_test()
