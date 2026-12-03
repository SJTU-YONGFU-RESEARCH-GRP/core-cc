#!/usr/bin/env python3
"""Golden 2D Systematic SECDED x SECDED Product Code codec for CORE-CC.

Implements a genuine Elias 2D Product Code C_row (x) C_col across DATA_WIDTH
in {4, 8, 16, 32, 64, 128} arranged as a (k_r x k_c) data rectangle encoded along
both rows and columns with systematic Extended Hamming SECDED component codes:

  - W=4   : 2x2   ->  [6, 2, 4]  x [6, 2, 4]  = 36b   (d_min=16, t=7)
  - W=8   : 2x4   ->  [6, 2, 4]  x [8, 4, 4]  = 48b   (d_min=16, t=7)
  - W=16  : 4x4   ->  [8, 4, 4]  x [8, 4, 4]  = 64b   (d_min=16, t=7)
  - W=32  : 4x8   ->  [8, 4, 4]  x [13, 8, 4] = 104b  (d_min=16, t=7)
  - W=64  : 8x8   -> [13, 8, 4]  x [13, 8, 4] = 169b  (d_min=16, t=7)
  - W=128 : 8x16  -> [13, 8, 4]  x [22, 16, 4]= 286b  (d_min=16, t=7)

Component SECDED [n, k, 4] uses distinct non-power-of-two GF(2)^p data columns,
power-of-two SEC parity positions, and a full-worddown-to-MSB overall even parity
bit catching single overall-parity flips as well as all SEC and DED patterns.

Decoder: Canonical 3-iteration Row-SECDED -> Col-SECDED -> (2x2 DED rectangle
erasure resolver) iterative hard-decision product decoder matching RTL FSM
bit-for-bit, with bounded-distance validity flags (d_min=16, t=7):
  - clean (`0` errors)      -> (data, 0, 0)
  - valid cw, 1 <= wt <= 7  -> (data, 1, 1)
  - otherwise               -> (orig_data, 1, 0)
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Dict, List, Tuple

PRODUCT_SUPPORTED_WIDTHS: Tuple[int, ...] = (4, 8, 16, 32, 64, 128)
PRODUCT_DIMS: Dict[int, Tuple[int, int]] = {
    4: (2, 2),
    8: (2, 4),
    16: (4, 4),
    32: (4, 8),
    64: (8, 8),
    128: (8, 16),
}
PRODUCT_D_MIN: int = 16
PRODUCT_T: int = 7
PRODUCT_MAX_ITERS: int = 3


def _popcount(x: int) -> int:
    return bin(x).count("1")


@dataclass(frozen=True)
class SecdedSpec:
    """Systematic [n, k, 4] Extended Hamming SECDED specification."""

    k: int
    p: int
    n: int
    cols: Tuple[int, ...]  # length n-1; bit n-1 is overall even-parity
    syn_to_pos: Dict[int, int]
    p_row_data_masks: Tuple[int, ...]

    @classmethod
    def for_k(cls, k: int) -> "SecdedSpec":
        p = 1
        while (1 << p) - 1 < k + p:
            p += 1
        non_pow2 = [v for v in range(1, 1 << p) if v & (v - 1)]
        if len(non_pow2) < k:
            raise ValueError(f"Insufficient SEC syndromes for k={k}")
        data_cols = non_pow2[:k]
        par_cols = [1 << r for r in range(p)]
        cols = tuple(data_cols + par_cols)
        n = k + p + 1
        syn_to_pos = {col: idx for idx, col in enumerate(cols)}
        p_row_data_masks = tuple(
            sum(1 << c for c in range(k) if (data_cols[c] >> r) & 1)
            for r in range(p)
        )
        return cls(
            k=k,
            p=p,
            n=n,
            cols=cols,
            syn_to_pos=syn_to_pos,
            p_row_data_masks=p_row_data_masks,
        )

    def encode(self, data: int) -> int:
        d = data & ((1 << self.k) - 1)
        cw = d
        for r, rmask in enumerate(self.p_row_data_masks):
            if _popcount(d & rmask) & 1:
                cw |= 1 << (self.k + r)
        if _popcount(cw) & 1:
            cw |= 1 << (self.n - 1)
        return cw

    def syndrome(self, word: int) -> Tuple[int, int]:
        """Return (sec_syndrome, overall_parity_error) for n-bit word."""
        w = word & ((1 << self.n) - 1)
        syn = 0
        for j, col in enumerate(self.cols):
            if (w >> j) & 1:
                syn ^= col
        ov = _popcount(w) & 1
        return syn, ov

    def decode(self, word: int) -> Tuple[int, bool, bool]:
        """Decode n-bit word -> (corrected_word, corrected_flag, ded_uncorr_flag)."""
        w = word & ((1 << self.n) - 1)
        syn, ov = self.syndrome(w)
        if syn == 0 and ov == 0:
            return w, False, False
        if syn == 0 and ov == 1:
            return w ^ (1 << (self.n - 1)), True, False
        if ov == 1 and syn in self.syn_to_pos:
            return w ^ (1 << self.syn_to_pos[syn]), True, False
        return w, False, True


@dataclass
class ProductCodeCodec:
    """Bit-exact 2D SECDED x SECDED Product Code codec with iterative + 2x2 erasure decoder."""

    width: int
    k: int
    kr: int
    kc: int
    nr: int
    nc: int
    n: int
    d_min: int
    t: int
    row_spec: SecdedSpec
    col_spec: SecdedSpec

    def __post_init__(self) -> None:
        self._data_mask = (1 << self.k) - 1
        self._cw_mask = (1 << self.n) - 1
        self._row_data_mask = (1 << self.kc) - 1
        self._row_mask = (1 << self.nc) - 1

    @classmethod
    def for_width(cls, width: int) -> "ProductCodeCodec":
        """Construct canonical ProductCodeCodec for width in {4, 8, 16, 32, 64, 128}."""
        if width not in PRODUCT_DIMS:
            raise ValueError(
                f"Unsupported ProductCode width {width}; expected {PRODUCT_SUPPORTED_WIDTHS}"
            )
        kr, kc = PRODUCT_DIMS[width]
        col_spec = SecdedSpec.for_k(kr)
        row_spec = SecdedSpec.for_k(kc)
        return cls(
            width=width,
            k=width,
            kr=kr,
            kc=kc,
            nr=col_spec.n,
            nc=row_spec.n,
            n=col_spec.n * row_spec.n,
            d_min=PRODUCT_D_MIN,
            t=PRODUCT_T,
            row_spec=row_spec,
            col_spec=col_spec,
        )

    def _rows_from_cw(self, cw: int) -> List[int]:
        w = cw & self._cw_mask
        return [(w >> (r * self.nc)) & self._row_mask for r in range(self.nr)]

    def _cw_from_rows(self, rows: List[int]) -> int:
        cw = 0
        for r, rval in enumerate(rows):
            cw |= (rval & self._row_mask) << (r * self.nc)
        return cw

    def _extract_data(self, rows: List[int]) -> int:
        d = 0
        for r in range(self.kr):
            d |= (rows[r] & self._row_data_mask) << (r * self.kc)
        return d

    def is_clean(self, rows: List[int]) -> bool:
        """Return True iff every row and every column has zero SECDED syndrome."""
        for r in range(self.nr):
            syn, ov = self.row_spec.syndrome(rows[r])
            if syn != 0 or ov != 0:
                return False
        for c in range(self.nc):
            col_w = 0
            for r in range(self.nr):
                if (rows[r] >> c) & 1:
                    col_w |= 1 << r
            syn, ov = self.col_spec.syndrome(col_w)
            if syn != 0 or ov != 0:
                return False
        return True

    def encode(self, data: int) -> int:
        """Encode k-bit data into row-major (nr x nc) 2D SECDED x SECDED codeword."""
        d = data & self._data_mask
        rows = [0] * self.nr
        for r in range(self.kr):
            rows[r] = self.row_spec.encode((d >> (r * self.kc)) & self._row_data_mask)
        for c in range(self.nc):
            col_d = 0
            for r in range(self.kr):
                if (rows[r] >> c) & 1:
                    col_d |= 1 << r
            col_cw = self.col_spec.encode(col_d)
            for r in range(self.kr, self.nr):
                if (col_cw >> r) & 1:
                    rows[r] |= 1 << c
        return self._cw_from_rows(rows)

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        """Run canonical 3-iter Row->Col->Check-Rect SECDED product decoder."""
        rx = codeword & self._cw_mask
        init_rows = self._rows_from_cw(rx)
        orig_data = self._extract_data(init_rows)

        if self.is_clean(init_rows):
            return orig_data, 0, 0

        work = list(init_rows)
        for _ in range(PRODUCT_MAX_ITERS):
            row_bad: List[int] = []
            for r in range(self.nr):
                work[r], _, d1 = self.row_spec.decode(work[r])
                if d1:
                    row_bad.append(r)

            col_bad: List[int] = []
            for c in range(self.nc):
                col_rx = 0
                for r in range(self.nr):
                    if (work[r] >> c) & 1:
                        col_rx |= 1 << r
                col_fixed, _, d2 = self.col_spec.decode(col_rx)
                for r in range(self.nr):
                    if (col_fixed >> r) & 1:
                        work[r] |= 1 << c
                    else:
                        work[r] &= ~(1 << c)
                if d2:
                    col_bad.append(c)

            if self.is_clean(work):
                break

            if len(row_bad) == 2 and len(col_bad) == 2:
                cand = list(work)
                for rr in row_bad:
                    for cc in col_bad:
                        cand[rr] ^= 1 << cc
                if self.is_clean(cand):
                    work = cand
                    break

        cw_rec = self._cw_from_rows(work)
        diff = _popcount(cw_rec ^ rx)
        if self.is_clean(work) and 1 <= diff <= self.t:
            return self._extract_data(work), 1, 1
        return orig_data, 1, 0


def _self_test() -> None:
    import random
    from itertools import combinations

    rng = random.Random(2026)
    for w in PRODUCT_SUPPORTED_WIDTHS:
        codec = ProductCodeCodec.for_width(w)
        mask = (1 << w) - 1
        samples = [0, mask] + [rng.getrandbits(w) & mask for _ in range(3 if w <= 16 else 2)]
        for idx, d in enumerate(samples):
            cw = codec.encode(d)
            assert codec.decode(cw) == (d, 0, 0), f"clean fail w{w}"
            if idx == 0:
                for i in range(codec.n):
                    assert codec.decode(cw ^ (1 << i)) == (d, 1, 1), f"1b fail w{w}"
                pairs = list(combinations(range(codec.n), 2))
                chk2 = pairs if w <= 32 else rng.sample(pairs, 1500)
                for i, j in chk2:
                    assert codec.decode(cw ^ (1 << i) ^ (1 << j)) == (d, 1, 1), f"2b fail w{w}"
                if w == 4:
                    for c3 in combinations(range(codec.n), 3):
                        err = (1 << c3[0]) | (1 << c3[1]) | (1 << c3[2])
                        assert codec.decode(cw ^ err) == (d, 1, 1), f"3b fail w{w}"
                else:
                    for _ in range(1000):
                        c3 = rng.sample(range(codec.n), 3)
                        err = (1 << c3[0]) | (1 << c3[1]) | (1 << c3[2])
                        assert codec.decode(cw ^ err) == (d, 1, 1), f"3b fail w{w}"
                # Also verify a 2x2 rectangle erasure resolution
                rect = (
                    (1 << (0 * codec.nc + 0))
                    | (1 << (0 * codec.nc + (codec.nc - 1)))
                    | (1 << ((codec.nr - 1) * codec.nc + 0))
                    | (1 << ((codec.nr - 1) * codec.nc + (codec.nc - 1)))
                )
                assert codec.decode(cw ^ rect) == (d, 1, 1), f"2x2 rect fail w{w}"

        print(
            f"[PASS] ProductCode w{w:<3d}: {codec.nr}x{codec.nc}={codec.n}b "
            f"(d_min={codec.d_min}, t={codec.t})"
        )


if __name__ == "__main__":
    _self_test()
