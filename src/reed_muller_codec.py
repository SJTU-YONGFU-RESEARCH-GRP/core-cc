"""
Bit-exact systematic Reed-Muller RM(r, m) codec oracle for widths 4, 8, 16, 32, 64, 128.

Code parameters per DATA_WIDTH = W (block length N = 2*W = 2^m, systematic {parity, data}):
  - w4  (N=8,   m=3, r=1): exact self-dual RM(1,3), dim=4,   d_min=4,  t=1 (SEC-DED)
  - w8  (N=16,  m=4, r=2): RM(1,4) < C_8 < RM(2,4), dim=8,   d_min=4,  t=1 (SEC-DED)
  - w16 (N=32,  m=5, r=2): exact self-dual RM(2,5), dim=16,  d_min=8,  t=3 (TEC-QED)
  - w32 (N=64,  m=6, r=3): RM(2,6) < C_32 < RM(3,6), dim=32, d_min=8,  t=3 (TEC-QED)
  - w64 (N=128, m=7, r=3): exact self-dual RM(3,7), dim=64,  d_min=16, t=7 (7EC-8ED)
  - w128(N=256, m=8, r=4): RM(3,8) < C_128 < RM(4,8),dim=128, d_min=16, t=7 (7EC-8ED)

Systematic mapping permutes columns so the lexicographically first GF(2) information
set occupies codeword[W-1:0], while preserving the exact RM codeword space, Hamming weights,
d_min = 2^(m-r), and exact Reed (1954) Majority-Logic peeling over coset subspaces.
"""

from dataclasses import dataclass
from itertools import combinations
from typing import Dict, List, Tuple

RM_SUPPORTED_WIDTHS = (4, 8, 16, 32, 64, 128)

# width -> (m, r_top)
RM_PARAMS: Dict[int, Tuple[int, int]] = {
    4: (3, 1),
    8: (4, 2),
    16: (5, 2),
    32: (6, 3),
    64: (7, 3),
    128: (8, 4),
}


def _popcount(x: int) -> int:
    return bin(x).count("1")


def _monomial_eval(m: int, subset_mask: int) -> int:
    """Return N-bit integer with bit x = 1 iff (x & subset_mask) == subset_mask."""
    n = 1 << m
    cw = 0
    for x in range(n):
        if (x & subset_mask) == subset_mask:
            cw |= 1 << x
    return cw


def _build_rm_spec(width: int):
    m, r_top = RM_PARAMS[width]
    n = 1 << m

    by_deg: Dict[int, List[int]] = {d: [] for d in range(r_top + 1)}
    for d in range(r_top):
        for comb in combinations(range(m), d):
            by_deg[d].append(sum(1 << b for b in comb))
    top_all = sorted(sum(1 << b for b in comb) for comb in combinations(range(m), r_top))
    need_top = width - sum(len(by_deg[d]) for d in range(r_top))
    by_deg[r_top] = top_all[-need_top:]

    monomials: List[int] = []
    for d in range(r_top + 1):
        monomials.extend(by_deg[d])
    assert len(monomials) == width

    g_mono = [_monomial_eval(m, mask) for mask in monomials]

    # Lexicographically first K linearly independent columns via GF(2) RREF
    rref = [[(g_mono[row] >> col) & 1 for col in range(n)] for row in range(width)]
    info_cols: List[int] = []
    piv_row = 0
    for col in range(n):
        if piv_row >= width:
            break
        hit = next((rr for rr in range(piv_row, width) if rref[rr][col]), -1)
        if hit < 0:
            continue
        if hit != piv_row:
            rref[piv_row], rref[hit] = rref[hit], rref[piv_row]
        for rr in range(width):
            if rr != piv_row and rref[rr][col]:
                for cc in range(col, n):
                    rref[rr][cc] ^= rref[piv_row][cc]
        info_cols.append(col)
        piv_row += 1
    assert len(info_cols) == width

    info_set = set(info_cols)
    parity_cols = [c for c in range(n) if c not in info_set]
    perm_sys_to_std = info_cols + parity_cols
    perm_std_to_sys = [0] * n
    for sys_i, std_x in enumerate(perm_sys_to_std):
        perm_std_to_sys[std_x] = sys_i

    g_sys_parity: List[int] = []
    for i in range(width):
        p_val = 0
        for j, std_p in enumerate(parity_cols):
            if rref[i][std_p]:
                p_val |= 1 << j
        g_sys_parity.append(p_val)

    checksums: Dict[int, List[int]] = {}
    for mask in monomials:
        s_bits = [b for b in range(m) if (mask >> b) & 1]
        c_bits = [b for b in range(m) if not ((mask >> b) & 1)]
        subspaces: List[int] = []
        for y_idx in range(1 << len(c_bits)):
            base_x = 0
            for ci, cb in enumerate(c_bits):
                if (y_idx >> ci) & 1:
                    base_x |= 1 << cb
            chk_mask = 0
            for s_idx in range(1 << len(s_bits)):
                x = base_x
                for si, sb in enumerate(s_bits):
                    if (s_idx >> si) & 1:
                        x |= 1 << sb
                chk_mask |= 1 << x
            subspaces.append(chk_mask)
        checksums[mask] = subspaces

    return (
        m, r_top, n, by_deg, monomials, g_mono,
        info_cols, perm_sys_to_std, perm_std_to_sys, g_sys_parity, checksums,
    )


@dataclass
class ReedMullerCodec:
    """Bit-exact systematic RM(r, m) codec with Reed Majority-Logic peeling decoder."""

    width: int
    m: int
    r: int
    n: int
    k: int
    d_min: int
    t: int
    by_deg: Dict[int, List[int]]
    monomials: List[int]
    g_mono: List[int]
    info_cols: List[int]
    perm_sys_to_std: List[int]
    perm_std_to_sys: List[int]
    g_sys_parity: List[int]
    checksums: Dict[int, List[int]]

    def __post_init__(self) -> None:
        self._data_mask = (1 << self.k) - 1
        self._cw_mask = (1 << self.n) - 1
        self._mono_to_idx = {mask: i for i, mask in enumerate(self.monomials)}

    @classmethod
    def for_width(cls, width: int) -> "ReedMullerCodec":
        if width not in RM_SUPPORTED_WIDTHS:
            raise ValueError(f"Unsupported RM width {width}; expected {RM_SUPPORTED_WIDTHS}")
        (
            m, r_top, n, by_deg, monomials, g_mono,
            info_cols, perm_sys_to_std, perm_std_to_sys, g_sys_parity, checksums,
        ) = _build_rm_spec(width)
        d_min = 1 << (m - r_top)
        t = (d_min - 1) // 2
        return cls(
            width=width,
            m=m,
            r=r_top,
            n=n,
            k=width,
            d_min=d_min,
            t=t,
            by_deg=by_deg,
            monomials=monomials,
            g_mono=g_mono,
            info_cols=info_cols,
            perm_sys_to_std=perm_sys_to_std,
            perm_std_to_sys=perm_std_to_sys,
            g_sys_parity=g_sys_parity,
            checksums=checksums,
        )

    def encode(self, data: int) -> int:
        d = data & self._data_mask
        par = 0
        for i in range(self.k):
            if (d >> i) & 1:
                par ^= self.g_sys_parity[i]
        return d | (par << self.k)

    def decode(self, codeword: int) -> Tuple[int, int, int]:
        rx_sys = codeword & self._cw_mask
        orig_data = rx_sys & self._data_mask

        rx_std = 0
        for sys_i, std_x in enumerate(self.perm_sys_to_std):
            if (rx_sys >> sys_i) & 1:
                rx_std |= 1 << std_x

        work = rx_std
        reenc_std = 0
        for deg in range(self.r, -1, -1):
            level_peel = 0
            thresh = len(self.checksums[self.by_deg[deg][0]]) // 2
            for mask in self.by_deg[deg]:
                ones = 0
                for chk in self.checksums[mask]:
                    if _popcount(work & chk) & 1:
                        ones += 1
                if ones > thresh:
                    level_peel ^= self.g_mono[self._mono_to_idx[mask]]
            work ^= level_peel
            reenc_std ^= level_peel

        reenc_sys = 0
        for std_x, sys_i in enumerate(self.perm_std_to_sys):
            if (reenc_std >> std_x) & 1:
                reenc_sys |= 1 << sys_i

        diff_wt = _popcount(reenc_sys ^ rx_sys)
        if diff_wt == 0:
            return orig_data, 0, 0
        if diff_wt <= self.t:
            return reenc_sys & self._data_mask, 1, 1
        return orig_data, 1, 0
