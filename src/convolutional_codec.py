#!/usr/bin/env python3
"""Golden Rate-1/2 K=3 (7, 5)_8 Terminated Convolutional Code codec for CORE-CC.

Implements a systematic-port-compatible Rate-1/2 constraint-length K=3 (m=2
memory elements, 4 states) NASA optimal convolutional code with generator
polynomials:
    g1(D) = 1 + D + D^2  (7_8 = 0b111) -> cw[2*t]     = u[t] ^ u[t-1] ^ u[t-2]
    g2(D) = 1 + D^2      (5_8 = 0b101) -> cw[2*t + 1] = u[t] ^ u[t-2]

Terminated with m=2 tail zeros (u[W] = u[W+1] = 0), preserving the exact legacy
port width N = (DATA_WIDTH + 2) * 2 across DATA_WIDTH in {4, 8, 16, 32, 64, 128}:
  - W=4   -> N=12   (d_min=5, t=2)
  - W=8   -> N=20   (d_min=5, t=2)
  - W=16  -> N=36   (d_min=5, t=2)
  - W=32  -> N=68   (d_min=5, t=2)
  - W=64  -> N=132  (d_min=5, t=2)
  - W=128 -> N=260  (d_min=5, t=2)

Decoder: Bit-exact hard-decision register-exchange Viterbi ML decoder with
deterministic canonical tie-breaking (prefer smaller previous state index on equal
path metrics) and bounded-distance acceptance flags (d_min=5, t=2):
  - dist == 0       -> (ml_data, 0, 0)
  - 1 <= dist <= 2  -> (ml_data, 1, 1)
  - dist >= 3       -> (ml_data, 1, 0)
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Dict, List, Tuple

CONV_SUPPORTED_WIDTHS: Tuple[int, ...] = (4, 8, 16, 32, 64, 128)
CONV_K: int = 3
CONV_M: int = 2
CONV_G1: int = 0b111
CONV_G2: int = 0b101
CONV_D_MIN: int = 5
CONV_T: int = 2


def _parity3(x: int) -> int:
    return (x ^ (x >> 1) ^ (x >> 2)) & 1


def _build_branch_outputs() -> List[List[Tuple[int, int]]]:
    """Return branch[(prev_state, input_bit)] = (next_state, packed_pair_o2_o1)."""
    table: List[List[Tuple[int, int]]] = []
    for prev in range(1 << CONV_M):
        row: List[Tuple[int, int]] = []
        for b in (0, 1):
            reg3 = (prev << 1) | b
            o1 = _parity3(reg3 & CONV_G1)
            o2 = _parity3(reg3 & CONV_G2)
            row.append((reg3 & 3, (o2 << 1) | o1))
        table.append(row)
    return table


_BRANCH_TABLE = _build_branch_outputs()


@dataclass
class ConvolutionalCodec:
    """Bit-exact Rate-1/2 K=3 (7, 5)_8 terminated convolutional codec with Viterbi decoder."""

    width: int
    k: int
    n: int
    steps: int
    d_min: int
    t: int
    g1: int
    g2: int

    def __post_init__(self) -> None:
        self._data_mask = (1 << self.k) - 1
        self._cw_mask = (1 << self.n) - 1

    @classmethod
    def for_width(cls, width: int) -> "ConvolutionalCodec":
        """Construct canonical ConvolutionalCodec for width in {4, 8, 16, 32, 64, 128}."""
        if width not in CONV_SUPPORTED_WIDTHS:
            raise ValueError(f"Unsupported Convolutional width {width}; expected {CONV_SUPPORTED_WIDTHS}")
        steps = width + CONV_M
        return cls(
            width=width,
            k=width,
            n=2 * steps,
            steps=steps,
            d_min=CONV_D_MIN,
            t=CONV_T,
            g1=CONV_G1,
            g2=CONV_G2,
        )

    def encode(self, data: int) -> int:
        """Encode width-bit payload -> 2*(width+2)-bit terminated convolutional codeword."""
        d = data & self._data_mask
        state = 0
        cw = 0
        for step in range(self.steps):
            bit = (d >> step) & 1 if step < self.k else 0
            nxt, pair = _BRANCH_TABLE[state][bit]
            cw |= pair << (2 * step)
            state = nxt
        return cw

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        """Run canonical register-exchange Viterbi decoding; return (data_out, det, cor)."""
        rx = codeword & self._cw_mask
        inf = 2 * self.steps + 10
        pm = [0, inf, inf, inf]
        paths = [0, 0, 0, 0]

        for step in range(self.steps):
            rx_pair = (rx >> (2 * step)) & 0b11
            next_pm = [inf, inf, inf, inf]
            next_paths = [0, 0, 0, 0]
            tail = step >= self.k

            for s_next in range(4):
                b = s_next & 1
                if tail and b == 1:
                    continue
                p0 = s_next >> 1
                p1 = p0 | 2

                exp0 = _BRANCH_TABLE[p0][b][1]
                bm0 = ((rx_pair ^ exp0) & 1) + (((rx_pair ^ exp0) >> 1) & 1)
                c0 = pm[p0] + bm0

                exp1 = _BRANCH_TABLE[p1][b][1]
                bm1 = ((rx_pair ^ exp1) & 1) + (((rx_pair ^ exp1) >> 1) & 1)
                c1 = pm[p1] + bm1

                # Canonical deterministic tie-break: prefer smaller prev state p0 on equality
                if c0 <= c1:
                    next_pm[s_next] = c0
                    base_path = paths[p0]
                else:
                    next_pm[s_next] = c1
                    base_path = paths[p1]

                if not tail and b:
                    base_path |= 1 << step
                next_paths[s_next] = base_path

            pm = next_pm
            paths = next_paths

        best_dist = pm[0]
        ml_data = paths[0] & self._data_mask
        err_det = int(best_dist != 0)
        err_cor = int(1 <= best_dist <= self.t)
        return ml_data, err_det, err_cor


def _self_test() -> None:
    import random
    from itertools import combinations

    rng = random.Random(2026)
    for w in CONV_SUPPORTED_WIDTHS:
        codec = ConvolutionalCodec.for_width(w)
        mask = (1 << w) - 1
        samples = [0, mask] + [rng.getrandbits(w) & mask for _ in range(3 if w <= 16 else 2)]
        for idx, d in enumerate(samples):
            cw = codec.encode(d)
            assert codec.decode(cw) == (d, 0, 0), f"clean fail w{w}"
            if idx == 0:
                # Exhaustive 1-bit checks on all N positions
                for i in range(codec.n):
                    assert codec.decode(cw ^ (1 << i)) == (d, 1, 1), f"1b fail w{w} bit {i}"
                # Exhaustive 2-bit checks on w4..w32; wide sampled on w64..w128
                pairs = list(combinations(range(codec.n), 2))
                check_pairs = pairs if w <= 32 else rng.sample(pairs, 1500)
                for i, j in check_pairs:
                    assert codec.decode(cw ^ (1 << i) ^ (1 << j)) == (d, 1, 1), f"2b fail w{w}"

        print(
            f"[PASS] Convolutional w{w:<3d}: K=3 (7,5)_8, N={codec.n}, d_min={codec.d_min}, t={codec.t}"
        )


if __name__ == "__main__":
    _self_test()
