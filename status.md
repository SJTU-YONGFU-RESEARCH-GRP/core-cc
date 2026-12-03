# CORE-CC Repair & Regression Status

Last reconciled: 2026-12-03

This document tracks the reconstructed reference RTL track for CORE-CC-Bench: available artifacts, retained regression evidence, independent oracle validation, raw-track autopsy results, and reproduction commands. “PASS” means that a retained or reproduced regression completed with no observed driver failures. It is not a formal proof or production sign-off.

---

## Snapshot

| Metric | Value |
|--------|------:|
| Functional ECC classes | **16** |
| RTL implementation groups | **17** (CRC serial and CRC comb are separate groups) |
| Distinct JSONL vector files | **102** |
| Exact JSONL records | **350,340** |
| Documented matrix rows | **108** |
| Regression invocations in `run_univ_golden_all.sh` | **110** |
| Vector executions in those 110 invocations | **382,838** |
| Retained regression evidence | **PASS logs (110 suites; re-verified 2026-12-03)** |
| Driver | `testbenches/universal_driver.cpp` |
| Full regression | `bash testbenches/run_univ_golden_all.sh` |

> **Counting convention:** The sixteen functional classes are parity, Hamming SEC, SECDED, CRC, repetition, BCH, Reed–Solomon, Golay(23,12), Polar(2W,W), Rate-1/3 Turbo(`1+D+D^2`), Rate-1/2 Structured/QC-LDPC, Systematic Reed–Muller(`RM(r,m)`), Systematic Cyclic Fire Code (`(x^c+1)p(x)`), Shortened Cyclic Code (`cyclic_ecc`), Rate-1/2 `K=3` Convolutional (`convolutional_ecc`), and 2D `SECDED x SECDED` Product Code (`product_code_ecc`). The CSV has 108 documented RTL/configuration rows; its **372,720** row-level vector count includes CRC serial and combinational implementations separately. The full shell regression makes 110 invocations because BCH w16 runs LUT, COMB, and FSM separately; counting both additional w16 runs gives **382,838** vector executions. CRC serial and comb share one JSONL file per width; BCH-w16 variants share the 5,059-line w16 file. “Exact JSONL records” is a canonical record deduplication across the 102 matrix-selected files.

Detailed table: [`results/golden_signoff_matrix.csv`](results/golden_signoff_matrix.csv). Regenerate the CSV with `python3 scripts/export_golden_signoff_matrix.py`.

---

## Fix Workflow

```
RAW RTL snapshot  →  Software oracle  →  Metaprogram / Hand Repair  →  CRV Vectors  →  C++ Regression
(raw_llm_generated)   (src/*.py)      (repaired_golden)         (dataset/*.jsonl)   (universal_driver)
```

1. **Autopsy** — Preserved raw RTL evaluated through Verilator + JSONL vectors across all 60 raw/d96ee52 rows (`scripts/audit_raw_track.py` → [`results/raw_track_autopsy.csv`](results/raw_track_autopsy.csv)), classifying `MISSING_RTL`, `BUILD_FAIL`, `MISNAMED_SEC_ONLY`, `PLACEHOLDER_DECODER`, and `SEMANTIC_FAIL` outcomes.
2. **Software oracle** — GF(2^m) algebra, bit-as-byte LFSR/CRC model, classic linear codes, and BCH/RS/Golay/Polar/Turbo/LDPC/RM/Fire/Cyclic/Convolutional/ProductCode codec implementations in `src/` and `dataset/generate_vectors.py`, independently validated by `scripts/validate_oracles.py` (`99,216` JSONL cross-checks across all 102 datasets + `reedsolo`, GF(2)[x], Kronecker $G_N$, `(1+D+D^2)`, GF(2) nullspace/girth, Mobius ANF/$RM(m-r-1,m)$, Fire $(x^c+1)p(x)$, Shortened Cyclic GF(2)[x], Convolutional `(7,5)_8` GF(2)[D] + Viterbi, and 2D SECDED tensor `d_min=16` algebra).
3. **RTL repair** — Hand-fix simple parametric modules; meta-generate complex decoders (CRC comb, RS PGZ, BCH LUT/FSM).
4. **CRV vectors** — Walking-one/zero, exhaustive single-error, multi-error bombing in `dataset/`.
5. **Regression** — Unified C++ driver across configured widths. Verifies decode outputs/flags against JSONL expectations (including `error_corrected` on CRC), checks RTL `encode_en` `codeword_out` against clean-vector oracle codewords (with `codeword_in = 0` isolation), and runs unique-payload `encode → decode` round-trips.

---

## Reconstructed RTL Coverage

| # | ECC Type / implementation group | Widths | Retained regression status | Reconstructed RTL | Method |
|---|----------|--------|--------|--------------|------------|
| 1 | **Parity** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/parity_ecc.v` | Hand repair |
| 2 | **Hamming SEC** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/hamming_sec_ecc.v` | Hand repair |
| 3 | **SECDED** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/extended_hamming_secded_ecc.v` | Hand repair |
| 4 | **CRC (serial)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/crc_ecc.v` | Hand repair (parametric `for`-loop) |
| 5 | **CRC (combinational)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/generated/crc_ecc_w*.v` | Metaprogrammed XOR trees |
| 6 | **Repetition / TMR** | w4–w128, rf=3 & rf=4 | PASS logs retained | `verilogs/repaired_golden/repetition_ecc.v` | Hand repair |
| 7 | **BCH** | w4, w8, w16, w32, w64, w128 | PASS logs retained | `verilogs/repaired_golden/generated/bch_ecc_w*.v` | Metaprogrammed (LUT / COMB / FSM) |
| 8 | **Reed–Solomon** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/generated/reed_solomon_ecc_w*.v` | Metaprogrammed (raw-derived encoder/syndrome + PGZ comb) |
| 9 | **Golay (23,12)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/golay_ecc.v`, `generated/golay_ecc_w*.v` | Metaprogrammed (2048-entry LUT + driven flags) |
| 10 | **Polar (2W,W)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/polar_ecc.v`, `generated/polar_ecc_w*.v` | Metaprogrammed (Min-Sum SC + $G_N$ re-encode flags) |
| 11 | **Turbo (`1+D+D^2`)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/turbo_ecc.v`, `generated/turbo_ecc_w*.v` | Metaprogrammed (shared 8-bit SISO 4-half-iter FSM + re-encode flags) |
| 12 | **LDPC (Rate-1/2)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/ldpc_ecc.v`, `generated/ldpc_ecc_w*.v` | Metaprogrammed (Layered NMS 3/4 + QC `4x8` / PEG + syndrome flags) |
| 13 | **Reed–Muller (`RM(r,m)`)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/reed_muller_ecc.v`, `generated/reed_muller_ecc_w*.v` | Metaprogrammed (Systematic + Reed Majority-Logic peeling + re-encode flags) |
| 14 | **Fire Code (cyclic burst)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/fire_code_ecc.v`, `generated/fire_code_ecc_w*.v` | Metaprogrammed (GF(2)[x] `(x^c+1)p(x)` encoder + Meggitt burst-trapping FSM) |
| 15 | **Cyclic Code (shortened)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/cyclic_ecc.v`, `generated/cyclic_ecc_w*.v` | Metaprogrammed (GF(2)[x] systematic encoder + Meggitt `1/2`-bit trapping FSM) |
| 16 | **Convolutional (`K=3`, `(7,5)_8`)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/convolutional_ecc.v`, `generated/convolutional_ecc_w*.v` | Metaprogrammed (Rate-1/2 GF(2) trellis encoder + register-exchange Viterbi FSM) |
| 17 | **Product Code (`SECDED x SECDED`)** | w4–w128 | PASS logs retained | `verilogs/repaired_golden/product_code_ecc.v`, `generated/product_code_ecc_w*.v` | Metaprogrammed (2D SECDED encoder + 3-iter Row/Col + `2x2` erasure FSM) |

---

## Per-Class Details

### Classic ECC (hand-repaired, parametric)

| Module | What was wrong (raw LLM) | What was fixed |
|--------|--------------------------|----------------|
| Parity | Decode used `^data_in` instead of codeword data bits | Parity check on codeword data only |
| Hamming SEC | Misnamed / broken SEC logic | Clean SEC decode truth table |
| SECDED | Inverted flags, no real DED | Correct on single errors; `det=1, cor=0` on double errors |
| CRC serial | `error_corrected <= crc_mismatch` | Detection-only serial CRC-8; correct flag semantics |
| Repetition | Broken majority / tie handling | Majority vote + explicit tie behavior |

**Vector generators:** `dataset/gen_classic_ecc_crv.py`, `dataset/gen_repetition_crv.py`

### CRC combinational (metaprogrammed)

- **Generator:** `src/generate_crc_comb.py`
- **Method:** Impulse-response probing → parallel XOR trees (O(1) cycle encode/decode)
- **Vectors:** `dataset/gen_crc_crv_all.py` → `core_cc_vectors_crc_w{4,8,16,32,64,128}_crv.jsonl`

### Reed–Solomon (metaprogrammed)

- **Oracle:** `src/rs_codec.py` (GF(2^8), syndrome, PGZ, Chien, Forney)
- **Generator:** `src/generate_rs_repaired_verilog.py` — splices LLM encoder/syndrome with t=2 PGZ comb decoder
- **Vectors:** `dataset/gen_rs_all_vectors.py`
  - w4–w32: `core_cc_vectors_rs_w{N}_exhaust.jsonl`
  - w64, w128: `core_cc_vectors_rs_w{N}_crv.jsonl`

### Golay (23,12) (metaprogrammed, t=3)

- **Oracle:** `src/golay_codec.py` (systematic block-packed `Golay(23,12)` using `0xC75`, `n = 23 * ceil(W/8)`)
- **Generator:** `src/generate_golay_repaired_verilog.py` — emits `golay_ecc.v` + `generated/golay_ecc_w{4..128}.v`; drives `golay_23_12_block.error_detected = (syndrome != 11'h000)` (undriven in raw RTL) and registers outputs/flags synchronously inside `encode_en`/`decode_en`
- **Vectors:** `dataset/gen_golay_all_vectors.py`
  - w4, w8: `core_cc_vectors_golay_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `2,047` weight `1..3` errors)
  - w16–w128: `core_cc_vectors_golay_w{N}_crv.jsonl` (clean + isolation + exhaustive 1-bit + 2/3-bit + simultaneous `<=3/block` multi-block errors)

### Polar (2W,W) (metaprogrammed, RM-ordered Min-Sum SC)

- **Oracle:** `src/polar_codec.py` (6-bit signed saturated Min-Sum SC matching RTL, `G_N = F^{\otimes n}` butterfly re-encode flags; `w4/w8`: `d_min=4, t=1`; `w16/w32`: `d_min=8, t=3`; `w64/w128`: `d_min=16, t=7`)
- **Generator:** `src/generate_polar_repaired_verilog.py` — emits `polar_ecc.v` + `generated/polar_ecc_w{4..128}.v`; removes hardcoded `0` error flags via combinational $G_N$ re-encoding (`error_detected = (reencoded != codeword_in)`, `error_corrected = (1 <= popcount(diff) <= t)`), eliminates dead frozen leaf LLR warnings, and clears unused output buses per operation
- **Vectors:** `dataset/gen_polar_all_vectors.py`
  - w4, w8: `core_cc_vectors_polar_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1..3`-bit tiers)
  - w16–w128: `core_cc_vectors_polar_w{N}_crv.jsonl` (clean + isolation + exhaustive 1/2/3-bit `w16`, CRV up to `8`-bit uncorrectable checks)

### Turbo (`1+D+D^2`, seed=42) (metaprogrammed, shared Max-Log-MAP SISO)

- **Oracle:** `src/turbo_codec.py` (fixed-point 4-half-iteration Max-Log-MAP SISO `CC1->CC2->CC1->CC2` matching RTL, normalized 8-bit path metrics, extrinsic clamped `[-12, 12]`, re-encode residual flags; `w4`: `d_min=4, t=1`; `w8..w128`: `d_min>=5, t=2`)
- **Generator:** `src/generate_turbo_repaired_verilog.py` — emits `turbo_ecc.v` + `generated/turbo_ecc_w{4..128}.v`; replaces CC1-only hard Viterbi & hardcoded zero flags with time-multiplexed 5-state SISO FSM + combinational `(1+D+D^2)` re-encode bounded-distance checker
- **Vectors:** `dataset/gen_turbo_all_vectors.py`
  - w4, w8: `core_cc_vectors_turbo_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1/2/3`-bit tiers + w8 4-bit)
  - w16–w128: `core_cc_vectors_turbo_w{N}_crv.jsonl` (clean + isolation + exhaustive 1/2-bit w16/w32 + CRV `2/3/4`-bit checks)

### LDPC (Rate-1/2 Structured / QC-LDPC) (metaprogrammed, Layered Normalized Min-Sum)

- **Oracle:** `src/ldpc_codec.py` (fixed-point Layered Normalized Min-Sum `3/4` matching RTL, signed 6-bit `v2c` clipped `[-31, 31]`, signed 7-bit LLR, zero-syndrome fast path & bounded-distance difference guard; `w4`: `(8,4)` Extended Hamming `d_min=4, t_accept=1`; `w8`: QC + wt-5 dual orbit `d_min=5, t_accept=2`; `w16`: Sidon `(0,1,4)` + PEG `c4=0, d_min=6, t_accept=3`; `w32/w64/w128`: `4x8` QC-LDPC `c4=0`, 4 disjoint layers/sweep, `t_accept=4/8/10`)
- **Generator:** `src/generate_ldpc_repaired_verilog.py` — emits `ldpc_ecc.v` + `generated/ldpc_ecc_w{4..128}.v`; replaces unseeded/singular Gaussian-eliminated raw $H$ and clean-error flag bug (`error_corrected <= (has_error == 0)`) with verified sparse/QC Layered NMS + zero-syndrome flags
- **Vectors:** `dataset/gen_ldpc_all_vectors.py`
  - w4, w8: `core_cc_vectors_ldpc_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1/2/3`-bit tiers + w8 4-bit)
  - w16–w128: `core_cc_vectors_ldpc_w{N}_crv.jsonl` (clean + isolation + exhaustive 1/2-bit w16/w32 + CRV up to 12-bit)

### Reed–Muller (`RM(r,m)`) (metaprogrammed, Systematic Reed Majority-Logic)

- **Oracle:** `src/reed_muller_codec.py` (systematic column-permuted $\text{RM}(r,m)$ using lexicographically first GF(2) information set + exact 1954 Reed Majority-Logic peeling + re-encode bounded-distance checker; `w4`: $\text{RM}(1,3)$ `d_min=4, t=1`; `w8`: $\text{RM}(2,4)$ subcode `d_min=4, t=1`; `w16`: $\text{RM}(2,5)$ `d_min=8, t=3`; `w32`: $\text{RM}(3,6)$ subcode `d_min=8, t=3`; `w64`: $\text{RM}(3,7)$ `d_min=16, t=7`; `w128`: $\text{RM}(4,8)$ subcode `d_min=16, t=7`)
- **Generator:** `src/generate_rm_repaired_verilog.py` — emits `reed_muller_ecc.v` + `generated/reed_muller_ecc_w{4..128}.v`; replaces raw broken even/odd parity duplication (colliding single-bit syndromes & missing parity error correction) with 1-cycle Majority-Logic peeling + exact `SEC-DED`/`TEC-QED`/`7EC-8ED` semantics
- **Vectors:** `dataset/gen_rm_all_vectors.py`
  - w4, w8: `core_cc_vectors_rm_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1/2/3`-bit tiers + w8 4-bit)
  - w16–w128: `core_cc_vectors_rm_w{N}_crv.jsonl` (clean + isolation + exhaustive 1/2/3-bit `w16` + exhaustive 1/2-bit `w32` + CRV up to 9-bit)

### Fire Code (`g(x) = (x^c + 1) p(x)`) (metaprogrammed, Meggitt burst error-trapping)

- **Oracle:** `src/fire_code_codec.py` (systematic cyclic Fire Code matching RTL, `(d << r) | rem(d << r, g)`, right-shifting Meggitt error-trapping loop dividing $S(x)$ by $x \bmod g(x)$ across `0..N-1`; `w4,w8`: `b=2, c=3, p=0xb, r=6, d_min=4`; `w16`: `b=3, c=5, p=0xb, r=8, d_min=4`; `w32..w128`: `b=3, c=5, p=0x25, r=10, d_min=4`)
- **Generator:** `src/generate_fire_code_repaired_verilog.py` — emits `fire_code_ecc.v` + `generated/fire_code_ecc_w{4..128}.v`; replaces raw aliased interleaved parity stub with exact GF(2)[x] parity XOR encoder and 1-cycle clean / Meggitt burst-trapping FSM (`S_IDLE`/`S_SEARCH`)
- **Vectors:** `dataset/gen_fire_code_all_vectors.py`
  - w4, w8: `core_cc_vectors_fire_code_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1/2/3`-bit + exhaustive burst spans `2..3`)
  - w16–w128: `core_cc_vectors_fire_code_w{N}_crv.jsonl` (clean + isolation + exhaustive 1-bit + exhaustive burst spans `2..4` + CRV random patterns)

### Shortened Cyclic Code (`cyclic_ecc`) (metaprogrammed, Meggitt `1/2`-bit error-trapping)

- **Oracle:** `src/cyclic_codec.py` (systematic shortened cyclic code matching legacy port lengths, `(d << r) | rem(d << r, g)`, right-shifting Meggitt error-trapping loop dividing $S(x)$ by $x \bmod g(x)$ across `0..N-1`; `w4`: `x^4+x+1 (0x13), N=8, t=1, d_min=3`; `w8`: `CRC-8-CCITT (0x107), N=16, t=1, d_min=4`; `w16`: `CRC-16-T10-DIF (0x18bb7), N=32, t=2, d_min=6`; `w32..w128`: `CRC-32C Castagnoli (0x11edc6f41), N=64/96/160, t=2, d_min>=6`)
- **Generator:** `src/generate_cyclic_repaired_verilog.py` — emits `cyclic_ecc.v` + `generated/cyclic_ecc_w{4..128}.v`; replaces buggy raw generator (`CRC-8` bit-1 typo, 1-bit LUT only, broken `w128` build) with exact GF(2)[x] parity XOR encoder and 1-cycle clean / Meggitt `1`-bit & `2`-bit error-trapping FSM (`S_IDLE`/`S_SEARCH`)
- **Vectors:** `dataset/gen_cyclic_all_vectors.py`
  - w4, w8: `core_cc_vectors_cyclic_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1/2/3`-bit + w8 4-bit)
  - w16–w128: `core_cc_vectors_cyclic_w{N}_crv.jsonl` (clean + isolation + exhaustive `1`-bit + exhaustive `2`-bit on `w16`/`w32` + CRV `2..5`-bit)

### Rate-1/2 `K=3` `(7,5)_8` Convolutional Code (`convolutional_ecc`) (metaprogrammed, Viterbi FSM)

- **Oracle:** `src/convolutional_codec.py` (terminated Rate-1/2 `K=3` `(7,5)_8` code with $m=2$ zero tail bits preserving legacy `CODEWORD_WIDTH = (DATA_WIDTH+2)*2`, $d_{\min}=5, t=2$; bit-exact canonical register-exchange Viterbi ML decoder with `(0,0)` / `(1,1)` / `(1,0)` bounded-distance flags)
- **Generator:** `src/generate_convolutional_repaired_verilog.py` — emits `convolutional_ecc.v` + `generated/convolutional_ecc_w{4..128}.v`; replaces broken root `reverse_lookup` + clean-flag stub with combinational GF(2) trellis encoder and 4-state `T = W + 2` cycle Viterbi FSM (`S_IDLE`/`S_RUN`)
- **Vectors:** `dataset/gen_convolutional_all_vectors.py`
  - w4, w8: `core_cc_vectors_convolutional_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1/2/3`-bit + w8 4-bit)
  - w16–w128: `core_cc_vectors_convolutional_w{N}_crv.jsonl` (clean + isolation + exhaustive `1/2`-bit on `w16`/`w32` + CRV `2..5`-bit)

### 2D Product Code (`SECDED x SECDED`) (`product_code_ecc`) (metaprogrammed, 3-iter + `2x2` erasure FSM)

- **Oracle:** `src/product_code_codec.py` (systematic Elias 2D `SECDED x SECDED` product code over $k_r \times k_c$ grid: `w4` `6x6=36b`, `w8` `6x8=48b`, `w16` `8x8=64b`, `w32` `8x13=104b`, `w64` `13x13=169b`, `w128` `13x22=286b`, $d_{\min}=16, t=7$; 3-iteration Row-SECDED → Col-SECDED → `2x2` rectangle erasure resolver)
- **Generator:** `src/generate_product_code_repaired_verilog.py` — emits `product_code_ecc.v` + `generated/product_code_ecc_w{4..128}.v`; replaces flawed root wrapper over legacy SEC-only `hamming_secded_ecc.v` with true 2D GF(2) SECDED encoder + fast 1-cycle clean / `S_ROW`/`S_COL`/`S_CHECK`/`S_RECT` FSM
- **Vectors:** `dataset/gen_product_code_all_vectors.py`
  - w4, w8: `core_cc_vectors_product_code_w{N}_exhaust.jsonl` (all clean + isolation + exhaustive `1/2`-bit + CRV `3..5`/`8`-bit + `2x2` rect erasures)
  - w16–w128: `core_cc_vectors_product_code_w{N}_crv.jsonl` (clean + isolation + exhaustive `1`-bit + CRV `2..5`/`8`-bit + `2x2` rect erasures)

### BCH (metaprogrammed, width-dependent)

| Width | BCH params | Repaired implementation | Generator | Vectors |
|-------|------------|-------------------------|-----------|---------|
| w4 | t=1 | Syndrome → LUT | `src/generate_bch_repaired_verilog.py` | `core_cc_vectors_w4_exhaust.jsonl` |
| w8 | t=1 | Syndrome → LUT | same | `core_cc_vectors_w8_exhaust.jsonl` |
| w16 | t=3 | LUT / COMB / FSM (3 variants) | `generate_bch_repaired_verilog.py`, `generate_bch_w16_pgz.py`, `generate_bch_w16_pgz_comb.py` | `core_cc_vectors_w16_exhaust.jsonl` (5,059) |
| w32 | (63,32,t=5) | BM + Chien FSM | `src/generate_bch_decoder_fsm.py` | `core_cc_vectors_w32_crv.jsonl` |
| w64 | (127,64,t=9) | BM + Chien FSM | same | `core_cc_vectors_w64_crv.jsonl` |
| w128 | (255,128,t=15) | BM + Chien FSM | same | `core_cc_vectors_w128_crv.jsonl` |

- **Oracle:** `src/bch_codec.py`
- **Wrapper:** `verilogs/repaired_golden/bch_ecc.v` (dispatches to width-specific child)

---

## RTL Tracks

| Track | Path | Purpose |
|-------|------|---------|
| **Raw snapshot** | `verilogs/raw_llm_generated/` | Preserved baseline associated with commit `d96ee52`; verify each file against that commit before using it as historical evidence |
| **Reconstructed reference** | `verilogs/repaired_golden/` | RTL evaluated by the retained JSONL regressions; not a formal or production-sign-off reference |
| **Generated (working)** | `verilogs/generated/` | Intermediate / dev copies (may mirror repaired) |

Compare raw vs repaired:

```bash
./scripts/compare_dual_track.sh
```

---

## Testbench & Regression

### Primary regression driver

| Artifact | Role |
|----------|------|
| `testbenches/universal_driver.cpp` | Shared JSONL regression driver (all ECC types) |
| `testbenches/ecc_test_utils.h` | JSONL parsing / assertion helpers |
| `testbenches/run_univ_golden_all.sh` | One-shot full regression (110 invocations; 108 logical CSV rows) |

### Per-family scripts

| Family | Script(s) |
|--------|-----------|
| Classic ECC | `run_univ_golden_all.sh` (inline) |
| Repetition | `run_univ_golden_all.sh` (inline) |
| CRC comb | `run_univ_crc_comb_all.sh` |
| RS | `run_univ_rs_all.sh` |
| Golay | `run_univ_golay_all.sh` (w4..w128 + `golay_ecc.v` wrapper w8/w128) |
| Polar | `run_univ_polar_all.sh` (w4..w128 + `polar_ecc.v` wrapper w8/w128) |
| Turbo | `run_univ_turbo_all.sh` (w4..w128 + `turbo_ecc.v` wrapper w8/w128) |
| LDPC | `run_univ_ldpc_all.sh` (w4..w128 + `ldpc_ecc.v` wrapper w8/w128) |
| RM | `run_univ_rm_all.sh` (w4..w128 + `reed_muller_ecc.v` wrapper w8/w128) |
| Fire Code | `run_univ_fire_code_all.sh` (w4..w128 + `fire_code_ecc.v` wrapper w8/w128) |
| Cyclic | `run_univ_cyclic_all.sh` (w4..w128 + `cyclic_ecc.v` wrapper w8/w128) |
| Convolutional | `run_univ_convolutional_all.sh` (w4..w128 + `convolutional_ecc.v` wrapper w8/w128) |
| ProductCode | `run_univ_product_code_all.sh` (w4..w128 + `product_code_ecc.v` wrapper w8/w128) |
| BCH w4/w8 | `run_univ_bch_w4.sh`, `run_univ_bch_w8.sh` |
| BCH w16 | `run_univ_bch_w16_lut.sh`, `run_univ_bch_w16_pgz.sh`, `run_univ_bch_w16_comb.sh` |
| BCH w32/w64/w128 | `run_univ_bch_w32.sh`, `run_univ_bch_w64.sh`, `run_univ_bch_w128.sh` |

Logs: `testbenches/.golden_all_logs/`

---

## Quick Reproduce

```bash
# 1. Generate regression vectors (if missing)
python3 dataset/gen_classic_ecc_crv.py
python3 dataset/gen_crc_crv_all.py
python3 dataset/gen_repetition_crv.py
python3 dataset/gen_rs_all_vectors.py
python3 dataset/gen_golay_all_vectors.py
python3 dataset/gen_polar_all_vectors.py
python3 dataset/gen_turbo_all_vectors.py
python3 dataset/gen_ldpc_all_vectors.py
python3 dataset/gen_rm_all_vectors.py
python3 dataset/gen_fire_code_all_vectors.py
python3 dataset/gen_cyclic_all_vectors.py
python3 dataset/gen_convolutional_all_vectors.py
python3 dataset/gen_product_code_all_vectors.py
python3 dataset/gen_w4_exhaust.py
python3 dataset/gen_w8_exhaust.py
python3 dataset/gen_w16_exhaust.py
python3 dataset/gen_w64_crv.py
python3 dataset/gen_w128_crv.py

# 2. Regenerate metaprogrammed RTL (optional)
python3 src/generate_crc_comb.py
python3 src/generate_rs_repaired_verilog.py
python3 src/generate_golay_repaired_verilog.py
python3 src/generate_polar_repaired_verilog.py
python3 src/generate_turbo_repaired_verilog.py
python3 src/generate_ldpc_repaired_verilog.py
python3 src/generate_rm_repaired_verilog.py
python3 src/generate_fire_code_repaired_verilog.py
python3 src/generate_cyclic_repaired_verilog.py
python3 src/generate_convolutional_repaired_verilog.py
python3 src/generate_product_code_repaired_verilog.py
python3 src/generate_bch_repaired_verilog.py
python3 src/generate_bch_decoder_fsm.py

# 3. Full regression
bash testbenches/run_univ_golden_all.sh

# 4. Refresh this status table
python3 scripts/export_golden_signoff_matrix.py
```

---

## Regression Matrix (summary)

| Module | Widths | Vectors (unique) | Coverage |
|--------|--------|------------------:|----------|
| Parity | 4,8,16,32,64,128 | 9,363 | Walking-one/zero + random |
| Hamming SEC | 4–128 | 23,892 | Walk-one + 1-err exhaustive |
| SECDED | 4–128 | 33,481 | Walk-one + 1-err + 2-err CRV |
| CRC (serial) | 4–128 | 22,380 | Walking-one/zero + random err tiers |
| CRC (comb) | 4–128 | *(shared with serial)* | Same JSONL, parallel XOR tree |
| Repetition rf=3 | 4–128 | 9,404 | Walk-one/zero + 1-err + 2-err/channel |
| Repetition rf=4 | 4–128 | 11,904 | Walk-one/zero + 1-err + 2-err/channel |
| BCH | 4,8,16,32,64,128 | 58,695 | Exhaustive / CRV by width |
| RS | 4–128 | 5,813 | Position-exhaustive 1/2-symbol masks + CRV |
| Golay | 4–128 | 25,936 | Clean + isolation + exhaustive 1/2/3-bit (w4/w8) + CRV multi-block |
| Polar | 4–128 | 19,804 | Clean + isolation + exhaustive 1/2/3-bit + bounded `t+1` checks |
| Turbo | 4–128 | 20,384 | Clean + isolation + exhaustive 1/2-bit (w4..w32) + CRV multi-bit checks |
| LDPC | 4–128 | 17,580 | Clean + isolation + exhaustive 1/2-bit (w4..w32) + CRV up to 12-bit checks |
| RM | 4–128 | 21,040 | Clean + isolation + exhaustive 1..3-bit (`w4..w16`) + CRV `t+1` exact detection checks |
| Fire | 4–128 | 14,129 | Clean + isolation + exhaustive `1..b` burst spans + `b+1`/random CRV checks |
| Cyclic | 4–128 | 17,820 | Clean + isolation + exhaustive `1/2`-bit (`w4..w32`) + CRV `2..5`-bit checks |
| Convolutional | 4–128 | 18,300 | Clean + isolation + exhaustive `1/2`-bit (`w4..w32`) + `3..5`-bit Viterbi checks |
| ProductCode | 4–128 | 20,415 | Clean + isolation + exhaustive `1/2`-bit + CRV `2..5`/`8`-bit + `2x2` rect erasures |

The counts above are sums of the distinct JSONL files selected by `results/golden_signoff_matrix.csv`; CRC-comb shares the CRC-serial files and is not added to the unique total. “Exhaustive” is limited to the stated error-position space and base payload(s), not all possible messages and error values.

Full per-width breakdown: [`results/golden_signoff_matrix.csv`](results/golden_signoff_matrix.csv)

---

## Software Oracle & Generator Index

| Script | Purpose |
|--------|---------|
| `src/rs_codec.py` | RS GF(2^8) software oracle used by vector generation |
| `src/bch_codec.py` | BCH software oracle used by vector generation |
| `src/golay_codec.py` | Golay(23,12) software oracle used by vector generation |
| `src/polar_codec.py` | Polar(2W,W) Min-Sum SC software oracle used by vector generation |
| `src/turbo_codec.py` | Rate-1/3 Turbo(`1+D+D^2`) Max-Log-MAP SISO software oracle |
| `src/ldpc_codec.py` | Rate-1/2 Structured/QC-LDPC Layered NMS software oracle |
| `src/reed_muller_codec.py` | Systematic `RM(r,m)` Reed Majority-Logic software oracle |
| `src/fire_code_codec.py` | Systematic cyclic Fire Code Meggitt burst-trapping software oracle |
| `src/cyclic_codec.py` | Shortened Cyclic Code Meggitt `1/2`-bit error-trapping software oracle |
| `src/convolutional_codec.py` | Rate-1/2 `K=3` `(7,5)_8` terminated Viterbi software oracle |
| `src/product_code_codec.py` | 2D `SECDED x SECDED` Product Code iterative + `2x2` erasure oracle |
| `src/generate_crc_comb.py` | Parallel CRC XOR-tree RTL |
| `src/generate_rs_repaired_verilog.py` | RS repaired RTL (PGZ comb splice) |
| `src/generate_golay_repaired_verilog.py` | Golay(23,12) repaired RTL + wrapper |
| `src/generate_polar_repaired_verilog.py` | Polar(2W,W) repaired RTL + wrapper |
| `src/generate_turbo_repaired_verilog.py` | Rate-1/3 Turbo repaired RTL + wrapper |
| `src/generate_ldpc_repaired_verilog.py` | Rate-1/2 Structured/QC-LDPC repaired RTL + wrapper |
| `src/generate_rm_repaired_verilog.py` | Systematic Reed–Muller `RM(r,m)` repaired RTL + wrapper |
| `src/generate_fire_code_repaired_verilog.py` | Systematic cyclic Fire Code repaired RTL + wrapper |
| `src/generate_cyclic_repaired_verilog.py` | Shortened Cyclic Code repaired RTL + wrapper |
| `src/generate_convolutional_repaired_verilog.py` | Rate-1/2 `K=3` `(7,5)_8` Convolutional repaired RTL + wrapper |
| `src/generate_product_code_repaired_verilog.py` | 2D `SECDED x SECDED` Product Code repaired RTL + wrapper |
| `src/generate_bch_repaired_verilog.py` | BCH w4/w8/w16 LUT RTL |
| `src/generate_bch_decoder_fsm.py` | BCH w32/w64/w128 FSM RTL |
| `src/generate_bch_w16_pgz.py` | BCH w16 BM+Chien FSM |
| `src/generate_bch_w16_pgz_comb.py` | BCH w16 combinational decoder |
| `dataset/generate_vectors.py` | Core vector oracle / JSONL emitter |
| `scripts/validate_oracles.py` | Independent oracle validation (`reedsolo`, GF(2)[x], H-matrix, JSONL cross-check) |
| `scripts/audit_raw_track.py` | Full raw-track + `d96ee52` BCH Verilator autopsy runner |
| `scripts/triage_remaining_eccs.py` | Static + Verilator RTL triage of the 19 legacy root families with live `repaired_golden` cross-references (`9` promoted, `10` unpromoted) |
| `scripts/export_golden_signoff_matrix.py` | Export sign-off table (MD + CSV) |
| `run_all.sh` / `src/run_analysis.py` | Unified runner defaulting to `--golden` (110 Verilator suites + 13 oracle tests) with `--quick-test`, `--performance-test`, `--triage`, and legacy analysis modes |

---

## Independent Oracle Validation

Suite: `pytest -p no:cacheprovider -v scripts/validate_oracles.py` (`13 passed`).

| Oracle Scope | Independent Reference | Key Findings |
|---|---|---|
| **Reed–Solomon** (`src/rs_codec.py`) | Third-party `reedsolo.RSCodec(nsym=4, fcr=0, prim=0x11D)` + GF(256) root checks (`w4`–`w128`) | Exact encode/decode agreement across clean, 1/2-byte, and uncorrectable 3/4-byte errors; 100% of RS JSONL records verified |
| **BCH** (`src/bch_codec.py`, `src/generate_bch_verilog.py`) | Pure $\mathbb{F}_2[x]$ minimal polynomials + polynomial division + brute-force `w4` nearest-codeword (`128` words) + `w8`–`w128` error-ball checks | Generator polynomials and encodings match across `w4`–`w128`; $c(\alpha^j)=0$ for $j=1..2t$; weight `1..t` recovery verified |
| **Golay (23,12)** (`src/golay_codec.py`) | Pure $\mathbb{F}_2[x]$ divisibility $(x^{23}+1) \bmod \text{0xC75} = 0$, $d_{\min}=7$ over all 256 `w8` codewords, exhaustive `2,047` weight `1..3` ball + `w4`–`w128` multi-block checks | Exact encode/decode and JSONL agreement across clean, isolation, exhaustive 1/2/3-bit, and `<=3/block` multi-block tiers |
| **Polar (2W,W)** (`src/polar_codec.py`) | Independent Kronecker matrix $G_N = F^{\otimes n}$ (`col & row == col`), exact $d_{\min}$ (`w4,w8`: `4`, `w16,w32`: `8`, `w64,w128`: `16`), 1-bit exhaustive & `t+1` checks | Exact encode/decode and JSONL agreement across `w4`–`w128` |
| **Turbo (`1+D+D^2`, seed=42)** (`src/turbo_codec.py`) | Independent seed-42 interleaver & `(1+D+D^2)` linearity/encoder, weight-1/2 exhaustive `d_min` proof (`w4`: `4`, `w8..w128`: `>=5`), 1/2-bit recovery & `t+1` detection checks | Exact encode/decode and JSONL agreement across `w4`–`w128` |
| **LDPC (Rate-1/2)** (`src/ldpc_codec.py`) | Independent GF(2) `H_p^{-1} H_d` systematic generator check, `H_dec` nullspace verification, exact `c4=0` (`w16`–`w128`), exact/bounded `d_min` (`4,5,6` on `w4,w8,w16`), 1/2-bit & bounded checks | Exact encode/decode and JSONL agreement across `w4`–`w128` |
| **Reed–Muller (`RM(r,m)`)** (`src/reed_muller_codec.py`) | Independent Mobius ANF ($\deg \le r$), $\text{RM}(r,m)^\perp = \text{RM}(m-r-1,m)$ orthogonality, exact $d_{\min}$ (`4,4,8` on `w4,w8,w16`), 1..t recovery & `t+1` detection checks | Exact encode/decode and JSONL agreement across `w4`–`w128` |
| **Fire Code (`(x^c+1)p(x)`)** (`src/fire_code_codec.py`) | Independent GF(2)[x] irreducibility of $p(x)$, order $e$ & $\gcd(c,e)=1$, `n <= c*e`, $(x+1) \mid g(x)$ ($d_{\min} \ge 4$), exhaustive span `1..b` burst recovery & `b+1` non-zero syndrome checks | Exact encode/decode and JSONL agreement across `w4`–`w128` |
| **Shortened Cyclic (`cyclic_ecc`)** (`src/cyclic_codec.py`) | Independent GF(2)[x] division, $(x+1) \mid g(x)$ parity (`w8`, `w32..w128`), exhaustive distinct single/double syndrome cosets ($d_{\min}=3,4,6$ on `w4,w8,w16`; $\ge 6$ on `w32..w128`), `1..2`-bit recovery & `t+1` detection checks | Exact encode/decode and JSONL agreement across `w4`–`w128` |
| **Convolutional (`convolutional_ecc`)** (`src/convolutional_codec.py`) | Independent GF(2)[D] polynomial convolution `(7,5)_8` ($\gcd=1$), global exact $d_{\min}=5$ (`w4,w8`) + impulse checks, & independent backward-traceback Viterbi oracle | Exact encode/decode, ML tie-breaking, and JSONL agreement across `w4`–`w128` |
| **Product Code (`product_code_ecc`)** (`src/product_code_codec.py`) | Independent 2D GF(2) SECDED $H$ tensor nullspace checks, global $d_{\min}=16$ (`w4,w8`) + basis checks, `1..3`-bit recovery & `2x2` rectangle erasure checks | Exact encode/decode and JSONL agreement across `w4`–`w128` (`99,216` total corpus cross-checks across all `102` datasets) |
| **Parity, Hamming SEC, SECDED, Repetition** (`dataset/generate_vectors.py`) | Independent matrix $H \cdot c^T = 0 \pmod 2$, `d_min` (`w4`: SEC `3`, SECDED `4`), replica majority + tie check | `SECDED` leaves overall-parity-only flips (`pos == sec_width`) as `(det=0, cor=0)` in both Python and RTL |
| **CRC-8** (`dataset/generate_vectors.py`, `src/crc_ecc.py`) | Pure $\mathbb{F}_2[x]$ residue $\sum d_i x^{7+8(w-i)} \bmod (x^8+x^2+x+1)$ + 100% of CRC JSONL records | Models an 8-shift-per-bit ("bit-as-byte") LFSR rather than 1-shift-per-bit CRC; period `127` of `0x107` causes a 2-bit collision `(bit 0, bit 127)` at `w=128` (`0x89`) |

---

## Raw-Track Autopsy Summary

Runner: `/usr/bin/python3 scripts/audit_raw_track.py` → [`results/raw_track_autopsy.csv`](results/raw_track_autopsy.csv) (**60** rows, **0** clean `PASS`, **0** `TIMEOUT`).

- **Commit `d96ee52` provenance check**: `parity_ecc.v`, `hamming_secded_ecc.v`, `extended_hamming_ecc.v`, `crc_ecc.v`, `repetition_ecc.v`, `bch_ecc.v`, and `generated/reed_solomon_ecc_w{4..128}.v` match `d96ee52` byte-for-byte; `generated/bch_ecc_w{4..128}.v` in `verilogs/raw_llm_generated/` were modified in commit `2028c37`, so `audit_raw_track.py` evaluates both snapshots.

| Failure Class | Rows | Affected Configs | Observed Root Cause |
|---|---:|---|---|
| `MISSING_RTL` | 6 | CRC comb (`w4`–`w128`) | Parallel XOR-tree CRC added only in `repaired_golden` |
| `BUILD_FAIL` | 4 | SECDED (`w4`–`w32`) | `extended_hamming_ecc.v` fixed `[137:0]` port fails C++ driver compilation at narrow widths |
| `MISNAMED_SEC_ONLY` | 6 | Hamming SEC (`w4`–`w128`) | Canonical `hamming_sec_ecc.v` missing; `hamming_secded_ecc.v` has duplicate `always` blocks and SEC-only logic (`32..17,536` SEC vectors pass only when aliased via `--prefix Vhamming_sec_ecc`, zero DED) |
| `SEMANTIC_FAIL` | 26 | Parity (`w4`–`w128`), SECDED (`w64`–`w128`), CRC serial (`w4`–`w128`), Repetition (`rf=3,4`, `w4`–`w128`) | Parity uses `^data_in` (fails decode + `50..1,252` round-trip isolation checks); SECDED inverts `error_detected`; CRC drives `error_corrected <= crc_mismatch`; Repetition leaves `error_detected = 0` and lacks `rf=4` tie logic |
| `PLACEHOLDER_DECODER` | 18 | BCH raw (`w4`–`w128`), BCH `d96ee52` (`w4`–`w128`), RS (`w4`–`w128`) | `error_corrected <= 1'b0`; `d96ee52` BCH `w32`–`w128` also fail 100% including `3,052..3,952` encode checks due to unpadded layout |

---

## Evidence Limits

- Original LLM prompt/model provenance and historical pre-repair passing logs are not retained in this repository.
- The retained pass logs and `scripts/validate_oracles.py` establish driver and independent reference agreement for the 16 repaired classes (within the documented SECDED overall-parity and bit-as-byte CRC-8 definitions); they do not constitute a formal equivalence proof.
- The checked Yosys artifacts in `results/` predate the May 31 `repaired_golden` RTL updates and establish generic cell counts only, not functional correctness, mapped area, timing, or power.
- Non-golden root `verilogs/` triage (`/usr/bin/python3 scripts/triage_remaining_eccs.py` → [`results/remaining_ecc_triage.csv`](results/remaining_ecc_triage.csv)): out of the 19 previously unverified schemes, `golay_ecc`, `polar_ecc`, `turbo_ecc`, `ldpc_ecc`, `reed_muller_ecc`, `fire_code_ecc`, `cyclic_ecc`, `convolutional_ecc`, and `product_code_ecc` have been repaired and promoted into `repaired_golden` above; the remaining 10 schemes in root `verilogs/` remain mocks, broken decoders/flags, or flawed wrappers over legacy SEC-only `hamming_secded_ecc.v`.

---

## Related Docs

- Repaired RTL details: [`verilogs/repaired_golden/README.md`](verilogs/repaired_golden/README.md)
- Raw LLM baseline: [`verilogs/raw_llm_generated/README.md`](verilogs/raw_llm_generated/README.md)
- Testbench guide: [`testbenches/README.md`](testbenches/README.md)
