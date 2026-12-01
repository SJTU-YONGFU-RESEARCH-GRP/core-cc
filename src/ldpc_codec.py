"""
Bit-exact Rate-1/2 Structured/QC-LDPC codec oracle for widths 4, 8, 16, 32, 64, 128.

Code design per DATA_WIDTH = W (codeword length N = 2W, systematic {parity, data}):
  - w4  (N=8,   K=4):  (8,4) Extended Hamming H=[P|I_4], exact d_min=4, t_accept=1
  - w8  (N=16,  K=8):  QC ([1,2,3,7]|[0,3,5]) + wt-5 dual orbit (16 checks), exact d_min=5, t_accept=2
  - w16 (N=32,  K=16): Sidon circulant H_p=(0,1,4) + girth-6 PEG H_d (c4=0), exact d_min=6, t_accept=3
  - w32 (N=64,  K=32): 4x8 QC protograph (Z=8, c4=0, d_min>=8), 4 disjoint layers/sweep, t_accept=4
  - w64 (N=128, K=64): 4x8 QC protograph (Z=16, c4=0, d_min>=14), 4 disjoint layers/sweep, t_accept=8
  - w128(N=256, K=128):4x8 QC protograph (Z=32, c4=0, d_min>=16), 4 disjoint layers/sweep, t_accept=10

Decoder: Layered Normalized Min-Sum Belief Propagation (alpha = 3/4), signed 6-bit
v2c clipped to [-31, 31], signed 7-bit total LLR, early termination on zero syndrome,
and bounded-distance safety check (1 <= hamming_diff <= t_accept).
"""

import random
from dataclasses import dataclass
from itertools import combinations
from typing import Dict, List, Optional, Sequence, Tuple

LDPC_SUPPORTED_WIDTHS = (4, 8, 16, 32, 64, 128)

_QC_4X8_SHIFTS: Dict[int, List[List[Optional[int]]]] = {
    32: [
        [0, None, 4, 6, 0, 0, None, None],
        [1, 5, 0, 0, None, 0, 0, None],
        [None, 6, None, 4, 3, None, 0, 0],
        [3, 4, 6, 3, 0, None, None, 0],
    ],
    64: [
        [8, None, 6, 9, 0, 0, None, None],
        [0, 9, 3, 2, None, 0, 0, None],
        [None, 13, None, 12, 5, None, 0, 0],
        [7, 11, 4, 14, 0, None, None, 0],
    ],
    128: [
        [9, 6, 26, 0, 0, 0, None, None],
        [12, 8, None, 5, None, 0, 0, None],
        [None, None, 9, 28, 7, None, 0, 0],
        [1, 24, 31, 1, 0, None, None, 0],
    ],
}

# (t_accept, max_sweeps, l_ch, d_min_note)
_LDPC_PARAMS: Dict[int, Tuple[int, int, int, int]] = {
    4: (1, 6, 6, 4),
    8: (2, 12, 6, 5),
    16: (3, 8, 5, 6),
    32: (4, 10, 6, 8),
    64: (8, 10, 6, 14),
    128: (10, 10, 6, 16),
}


def _popcount(x: int) -> int:
    return bin(x).count("1")


def _invert_mod2(M: List[List[int]]) -> List[List[int]]:
    m = len(M)
    aug = [row[:] + [1 if i == j else 0 for j in range(m)] for i, row in enumerate(M)]
    for col in range(m):
        piv = next((r for r in range(col, m) if aug[r][col]), -1)
        if piv < 0:
            raise ValueError("Parity submatrix H_p is singular over GF(2)")
        if piv != col:
            aug[col], aug[piv] = aug[piv], aug[col]
        for r in range(m):
            if r != col and aug[r][col]:
                for j in range(col, 2 * m):
                    aug[r][j] ^= aug[col][j]
    return [row[m:] for row in aug]


def _g_from_h(H: List[List[int]]) -> List[List[int]]:
    w = len(H)
    H_d = [row[:w] for row in H]
    H_p_inv = _invert_mod2([row[w:] for row in H])
    Hd_ints = [sum(bit << j for j, bit in enumerate(row)) for row in H_d]
    P_cols = []
    for r in range(w):
        acc = 0
        for t in range(w):
            if H_p_inv[r][t]:
                acc ^= Hd_ints[t]
        P_cols.append(acc)
    G = []
    for i in range(w):
        p_col = [(P_cols[r] >> i) & 1 for r in range(w)]
        G.append([1 if j == i else 0 for j in range(w)] + p_col)
    return G


def _build_matrices(width: int) -> Tuple[List[List[int]], List[List[int]], List[List[int]]]:
    """Return (H_base, H_dec, layers) deterministically for given width."""
    if width == 4:
        H4 = [
            [0, 1, 1, 1, 1, 0, 0, 0],
            [1, 0, 1, 1, 0, 1, 0, 0],
            [1, 1, 0, 1, 0, 0, 1, 0],
            [1, 1, 1, 0, 0, 0, 0, 1],
        ]
        return H4, H4, [[r] for r in range(4)]

    if width == 8:
        H8 = [[0] * 16 for _ in range(8)]
        for r in range(8):
            for s in (1, 2, 3, 7):
                H8[r][(r + s) % 8] = 1
            for s in (0, 3, 5):
                H8[r][8 + ((r + s) % 8)] = 1
        rows_int = [sum(b << c for c, b in enumerate(row)) for row in H8]

        def rot8(word: int, s: int) -> int:
            lo, hi = word & 0xFF, (word >> 8) & 0xFF
            return (((lo << s) | (lo >> (8 - s))) & 0xFF) | ((((hi << s) | (hi >> (8 - s))) & 0xFF) << 8)

        orb0 = None
        for k_comb in range(1, 5):
            for comb in combinations(range(8), k_comb):
                v = 0
                for idx in comb:
                    v ^= rows_int[idx]
                if _popcount(v) == 5:
                    orb0 = [[(rot8(v, s) >> c) & 1 for c in range(16)] for s in range(8)]
                    break
            if orb0 is not None:
                break
        assert orb0 is not None
        H8_dec = H8 + orb0
        return H8, H8_dec, [[r] for r in range(len(H8_dec))]

    if width == 16:
        rng = random.Random(70)
        H16 = [[0] * 32 for _ in range(16)]
        for r in range(16):
            for s in (0, 1, 4):
                H16[r][16 + ((r + s) % 16)] = 1
        row_wts = [3] * 16
        adj_rows = [set(c for c, v in enumerate(H16[r]) if v) for r in range(16)]
        for col in range(16):
            chosen = []
            for _ in range(3):
                union_prev = set()
                for pr in chosen:
                    union_prev |= adj_rows[pr]
                cands = []
                for r in range(16):
                    if r not in chosen:
                        cands.append((len(adj_rows[r] & union_prev), row_wts[r], rng.random(), r))
                cands.sort()
                best_r = cands[0][3]
                chosen.append(best_r)
                H16[best_r][col] = 1
                row_wts[best_r] += 1
                adj_rows[best_r].add(col)
        return H16, H16, [[r] for r in range(16)]

    if width in _QC_4X8_SHIFTS:
        shifts = _QC_4X8_SHIFTS[width]
        z = width // 4
        H = [[0] * (2 * width) for _ in range(width)]
        for br in range(4):
            for bc in range(8):
                s = shifts[br][bc]
                if s is not None:
                    for r in range(z):
                        H[br * z + r][bc * z + ((r + s) % z)] = 1
        layers = [list(range(br * z, (br + 1) * z)) for br in range(4)]
        return H, H, layers

    raise ValueError(f"Unsupported LDPC DATA_WIDTH={width}")


@dataclass
class LdpcCodec:
    """Bit-exact fixed-point Layered Normalized Min-Sum Rate-1/2 LDPC codec."""

    width: int
    n: int
    k: int
    H_base: List[List[int]]
    H_dec: List[List[int]]
    G: List[List[int]]
    layers: List[List[int]]
    t_accept: int
    max_sweeps: int
    l_ch: int
    d_min_lb: int

    def __post_init__(self) -> None:
        self._g_ints = [sum(b << c for c, b in enumerate(row)) for row in self.G]
        self._h_base_masks = [sum(b << c for c, b in enumerate(row)) for row in self.H_base]
        self._cn_neighbors = [[c for c, v in enumerate(row) if v] for row in self.H_dec]
        self._data_mask = (1 << self.k) - 1

    @classmethod
    def for_width(cls, width: int) -> "LdpcCodec":
        if width not in LDPC_SUPPORTED_WIDTHS:
            raise ValueError(f"Unsupported LDPC width {width}; expected {LDPC_SUPPORTED_WIDTHS}")
        H_base, H_dec, layers = _build_matrices(width)
        G = _g_from_h(H_base)
        t_accept, max_sweeps, l_ch, d_min_lb = _LDPC_PARAMS[width]
        return cls(
            width=width,
            n=2 * width,
            k=width,
            H_base=H_base,
            H_dec=H_dec,
            G=G,
            layers=layers,
            t_accept=t_accept,
            max_sweeps=max_sweeps,
            l_ch=l_ch,
            d_min_lb=d_min_lb,
        )

    def encode(self, data: int) -> int:
        d = data & self._data_mask
        cw = 0
        for i in range(self.k):
            if (d >> i) & 1:
                cw ^= self._g_ints[i]
        return cw

    def is_valid_codeword(self, codeword: int) -> bool:
        for mask in self._h_base_masks:
            if _popcount(codeword & mask) & 1:
                return False
        return True

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        cw = codeword & ((1 << self.n) - 1)
        orig_data = cw & self._data_mask
        if self.is_valid_codeword(cw):
            return orig_data, 0, 0

        total_llr = [-self.l_ch if (cw >> c) & 1 else self.l_ch for c in range(self.n)]
        c2v = [[0] * len(nbrs) for nbrs in self._cn_neighbors]

        for _sw in range(self.max_sweeps):
            for layer in self.layers:
                updates: List[Tuple[int, int, int, int, int]] = []
                for r in layer:
                    nbrs = self._cn_neighbors[r]
                    deg = len(nbrs)
                    v2c = [0] * deg
                    signs = [0] * deg
                    mags = [0] * deg
                    tot_sign = 0
                    for j, c in enumerate(nbrs):
                        val = total_llr[c] - c2v[r][j]
                        if val > 31:
                            val = 31
                        elif val < -31:
                            val = -31
                        v2c[j] = val
                        s = 1 if val < 0 else 0
                        signs[j] = s
                        tot_sign ^= s
                        mags[j] = -val if s else val

                    min1, min2, min_idx = 31, 31, -1
                    for j in range(deg):
                        mv = mags[j]
                        if mv < min1:
                            min2 = min1
                            min1 = mv
                            min_idx = j
                        elif mv < min2:
                            min2 = mv

                    for j, c in enumerate(nbrs):
                        s_out = tot_sign ^ signs[j]
                        raw_m = min2 if j == min_idx else min1
                        mag = (raw_m * 3) >> 2
                        new_msg = -mag if s_out else mag
                        upd = v2c[j] + new_msg
                        if upd > 63:
                            upd = 63
                        elif upd < -63:
                            upd = -63
                        updates.append((r, j, c, new_msg, upd))

                for r, j, c, new_msg, upd in updates:
                    c2v[r][j] = new_msg
                    total_llr[c] = upd

                hard_cw = 0
                for c in range(self.n):
                    if total_llr[c] < 0:
                        hard_cw |= 1 << c
                if self.is_valid_codeword(hard_cw):
                    diff_wt = _popcount(hard_cw ^ cw)
                    if 1 <= diff_wt <= self.t_accept:
                        return hard_cw & self._data_mask, 1, 1
                    return orig_data, 1, 0

        return orig_data, 1, 0
