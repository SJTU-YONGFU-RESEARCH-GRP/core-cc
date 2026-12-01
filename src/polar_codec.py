#!/usr/bin/env python3
r"""Golden Polar(2W, W) codec aligned with repaired_golden Polar RTL.

Uses Arıkan kernel G_N = F^{\otimes n} with decreasing-Hamming-weight info
set (exact d_min = 2^min_{i in info} wt(i) -> t = floor((d_min - 1)/2)):
  w4:  Polar(8,   4),   d_min=4,  t=1
  w8:  Polar(16,  8),   d_min=4,  t=1
  w16: Polar(32,  16),  d_min=8,  t=3
  w32: Polar(64,  32),  d_min=8,  t=3
  w64: Polar(128, 64),  d_min=16, t=7
  w128:Polar(256, 128), d_min=16, t=7

Decoder: 6-bit signed saturated Min-Sum SC (+/-8 channel LLRs) followed by
re-encoding u_est through G_N to yield bounded-distance detection/correction flags:
  error_detected  = (reencoded != codeword)
  error_corrected = (1 <= popcount(reencoded ^ codeword) <= t)
"""

from __future__ import annotations

from typing import List, Set, Tuple

POLAR_SUPPORTED_WIDTHS = (4, 8, 16, 32, 64, 128)


def polar_partition(n: int, k: int) -> Tuple[List[int], Set[int]]:
    """Return sorted info indices and frozen index set for Polar(n, k)."""
    ranked = sorted(((i, bin(i).count("1"), i) for i in range(n)), key=lambda x: (x[1], x[2]))
    info_sorted = sorted(x[0] for x in ranked[-k:])
    frozen_set = set(range(n)) - set(info_sorted)
    return info_sorted, frozen_set


def polar_dmin(info_indices: List[int]) -> int:
    """Exact minimum distance 2^{min_i wt(i)} for RM-ordered polar info set."""
    min_hw = min(bin(i).count("1") for i in info_indices)
    return 1 << min_hw


def polar_bounded_t(info_indices: List[int]) -> int:
    """Unique bounded-distance correction radius t = floor((d_min - 1) / 2)."""
    return (polar_dmin(info_indices) - 1) // 2


def polar_transform_bits(u: List[int]) -> List[int]:
    """Iterative in-place Arıkan butterfly transform x = u * G_N."""
    n = len(u)
    x = list(u)
    stride = 1
    while stride < n:
        for base in range(0, n, 2 * stride):
            for j in range(stride):
                x[base + j] ^= x[base + j + stride]
        stride <<= 1
    return x


def _sat6(v: int) -> int:
    if v > 31:
        return 31
    if v < -32:
        return -32
    return v


def _safe_abs6(a: int) -> int:
    return 31 if a == -32 else abs(a)


class PolarCodec:
    """Bit-exact 6-bit Min-Sum SC Polar codec for DATA_WIDTH in {4,8,16,32,64,128}."""

    def __init__(self, width: int) -> None:
        if width not in POLAR_SUPPORTED_WIDTHS:
            raise ValueError(f"Unsupported Polar width {width}; expected one of {POLAR_SUPPORTED_WIDTHS}")
        self.width = width
        self.k = width
        self.n = 2 * width
        self.info_indices, self.frozen_indices = polar_partition(self.n, self.k)
        self.d_min = polar_dmin(self.info_indices)
        self.t = polar_bounded_t(self.info_indices)

    @classmethod
    def for_width(cls, width: int) -> "PolarCodec":
        return cls(width)

    def encode(self, data: int) -> int:
        val = data & ((1 << self.k) - 1)
        u = [0] * self.n
        for bit_i, pos in enumerate(self.info_indices):
            u[pos] = (val >> bit_i) & 1
        x = polar_transform_bits(u)
        cw = 0
        for i, bit in enumerate(x):
            if bit:
                cw |= 1 << i
        return cw

    def _sc_decode_llrs(self, llrs: List[int], base: int) -> Tuple[List[int], List[int]]:
        m = len(llrs)
        if m == 1:
            if base in self.frozen_indices:
                return [0], [0]
            u_hat = 1 if llrs[0] < 0 else 0
            return [u_hat], [u_hat]
        half = m // 2
        top_llrs = []
        for i in range(half):
            a, b = llrs[i], llrs[i + half]
            mag = min(_safe_abs6(a), _safe_abs6(b))
            neg = (1 if a < 0 else 0) ^ (1 if b < 0 else 0)
            top_llrs.append(-mag if neg else mag)
        u_top, x_top = self._sc_decode_llrs(top_llrs, base)
        bot_llrs = []
        for i in range(half):
            a, b = llrs[i], llrs[i + half]
            bot_llrs.append(_sat6(b - a) if x_top[i] else _sat6(b + a))
        u_bot, x_bot = self._sc_decode_llrs(bot_llrs, base + half)
        x_comb = [x_top[i] ^ x_bot[i] for i in range(half)] + x_bot
        return u_top + u_bot, x_comb

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        cw_mask = (1 << self.n) - 1
        rx_val = codeword & cw_mask
        ch_llrs = [-8 if ((rx_val >> i) & 1) else 8 for i in range(self.n)]
        u_est, x_reenc = self._sc_decode_llrs(ch_llrs, 0)

        data_out = 0
        for bit_i, pos in enumerate(self.info_indices):
            if u_est[pos]:
                data_out |= 1 << bit_i

        reenc_val = 0
        for i, bit in enumerate(x_reenc):
            if bit:
                reenc_val |= 1 << i

        diff = reenc_val ^ rx_val
        err_det = int(diff != 0)
        err_wt = bin(diff).count("1")
        err_cor = int(1 <= err_wt <= self.t)
        return data_out, err_det, err_cor
