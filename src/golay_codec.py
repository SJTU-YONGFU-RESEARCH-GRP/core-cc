#!/usr/bin/env python3
"""Golden Golay(23,12) codec aligned with repaired_golden Golay RTL.

Each 8-bit chunk of data_in is padded in its upper 4 bits inside a 12-bit
Golay message frame: {4'b0, byte[7:0], parity[10:0]} using g(x) = 0xC75
(x^11 + x^10 + x^6 + x^5 + x^4 + x^2 + 1). Codeword width is
23 * ceil(DATA_WIDTH / 8) bits across w4..w128.
"""

from __future__ import annotations

from typing import Dict, Tuple

GOLAY_N = 23
GOLAY_K = 12
GOLAY_PARITY_BITS = 11
GOLAY_POLY = 0xC75
GOLAY_SUPPORTED_WIDTHS = (4, 8, 16, 32, 64, 128)


def calc_golay_remainder(vec23: int) -> int:
    """Compute remainder of 23-bit GF(2)[x] polynomial divided by 0xC75."""
    d = vec23 & 0x7FFFFF
    for i in range(GOLAY_N - 1, GOLAY_PARITY_BITS - 1, -1):
        if (d >> i) & 1:
            d ^= GOLAY_POLY << (i - GOLAY_PARITY_BITS)
    return d & 0x7FF


def build_golay_syndrome_table() -> Dict[int, int]:
    """Build complete 2048-entry syndrome -> weight <= 3 coset-leader LUT."""
    table: Dict[int, int] = {0: 0}

    for i in range(GOLAY_N):
        err = 1 << i
        syn = calc_golay_remainder(err)
        if syn not in table:
            table[syn] = err

    for i in range(GOLAY_N):
        for j in range(i + 1, GOLAY_N):
            err = (1 << i) | (1 << j)
            syn = calc_golay_remainder(err)
            if syn not in table:
                table[syn] = err

    for i in range(GOLAY_N):
        for j in range(i + 1, GOLAY_N):
            for k in range(j + 1, GOLAY_N):
                err = (1 << i) | (1 << j) | (1 << k)
                syn = calc_golay_remainder(err)
                if syn not in table:
                    table[syn] = err

    return table


_SYNDROME_TABLE = build_golay_syndrome_table()


class GolayCodec:
    """Block-packed binary Golay(23,12) codec for widths 4, 8, 16, 32, 64, 128."""

    def __init__(self, width: int) -> None:
        if width <= 0:
            raise ValueError(f"Unsupported Golay width: {width}")
        self.width = width
        self.num_blocks = (width + 7) // 8
        self.n = self.num_blocks * GOLAY_N
        self.k = width
        self.t = 3

    @classmethod
    def for_width(cls, width: int) -> "GolayCodec":
        if width not in GOLAY_SUPPORTED_WIDTHS:
            raise ValueError(f"Unsupported Golay width {width}; expected one of {GOLAY_SUPPORTED_WIDTHS}")
        return cls(width)

    @staticmethod
    def encode_block(byte_val: int) -> int:
        padded_msg = (byte_val & 0xFF) << GOLAY_PARITY_BITS
        return padded_msg | calc_golay_remainder(padded_msg)

    @staticmethod
    def decode_block(cw23: int) -> Tuple[int, int, int]:
        cw23 &= 0x7FFFFF
        syn = calc_golay_remainder(cw23)
        if syn == 0:
            return (cw23 >> GOLAY_PARITY_BITS) & 0xFF, 0, 0
        err_pat = _SYNDROME_TABLE[syn]
        corrected = cw23 ^ err_pat
        return (corrected >> GOLAY_PARITY_BITS) & 0xFF, 1, int(err_pat != 0)

    def encode(self, data: int) -> int:
        data_mask = (1 << self.width) - 1
        val = data & data_mask
        codeword = 0
        for blk in range(self.num_blocks):
            shift = blk * 8
            remaining = min(8, self.width - shift)
            chunk_mask = (1 << remaining) - 1
            chunk = (val >> shift) & chunk_mask
            codeword |= self.encode_block(chunk) << (blk * GOLAY_N)
        return codeword

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        data_out = 0
        any_det = 0
        any_corr = 0
        for blk in range(self.num_blocks):
            shift = blk * 8
            remaining = min(8, self.width - shift)
            chunk_mask = (1 << remaining) - 1
            cw23 = (codeword >> (blk * GOLAY_N)) & 0x7FFFFF
            byte_out, det, corr = self.decode_block(cw23)
            data_out |= (byte_out & chunk_mask) << shift
            any_det |= det
            any_corr |= corr
        return data_out, any_det, any_corr
