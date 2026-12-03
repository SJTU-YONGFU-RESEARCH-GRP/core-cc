# Testbenches

## Full repaired_golden matrix

```bash
python3 dataset/gen_classic_ecc_crv.py   # parity/hamming/secded CRV w4..w128
python3 dataset/gen_crc_crv_all.py
bash testbenches/run_univ_golden_all.sh
/usr/bin/python3 -m pytest -p no:cacheprovider -v scripts/validate_oracles.py
```

Runs classic CRV when JSONL exists (else 50-vector smoke), plus Repetition, CRC-comb, RS, Golay, Polar, Turbo, LDPC, RM, Fire Code, Cyclic, Convolutional, Product Code, and BCH signoff (**110** Verilator suites; `382,838` total vector executions). Logs under `testbenches/.golden_all_logs/`.

### Classic ECC signoff (parity / Hamming SEC / SECDED)

| Module | Coverage |
|--------|----------|
| `parity_ecc` | Walking-one/zero + random |
| `hamming_sec_ecc` | Walking-one bases + exhaustive 1-bit flip per SEC codeword |
| `extended_hamming_secded_ecc` | Exhaustive 1-err + 2-err CRV (`det=1`, `cor=0`) |

Datasets: `core_cc_vectors_{parity,hamming,secded}_w{4..128}_crv.jsonl`

### Repetition (TMR) signoff

```bash
python3 dataset/gen_repetition_crv.py
```

| Coverage | rf=3 | rf=4 |
|----------|------|------|
| Walking-one/zero | ✓ | ✓ |
| 1-bit codeword exhaustive | ✓ (full walk bases if w×cw≤4096, else 0+all-ones) | ✓ |
| 2-bit same-channel | miscorrect oracle (det=1) | tie: det=1 cor=0 |

Datasets: `core_cc_vectors_repetition_w{4..128}_rf{3,4}_crv.jsonl`

## What to keep vs delete

| Path | Keep? | Notes |
|------|-------|--------|
| `universal_driver.cpp`, `ecc_test_utils.h` | **Yes** | Shared JSONL regression driver |
| `tb_*.cpp`, `legacy_d96ee52/` | **Yes** | Focused / historical testbenches |
| `run_univ_*.sh`, `run_univ_bch_*.sh` | **Yes** | Build + run scripts |
| `obj_dir*` (anywhere) | **No** | Verilator `-Mdir` output; regenerated on each run |
| `*.vcd`, `*.fst` | **No** | Waveforms (optional debug) |

`.gitignore` already excludes `obj_dir/` and `obj_dir_*/`.

Clean all Verilator build dirs:

```bash
./scripts/clean_verilator_builds.sh
```

## RS w4–w128 (LLM syndrome + t=2 PGZ comb golden)

| Width | Script | Dataset | Vectors |
|-------|--------|---------|---------|
| w4–w32 | `run_univ_rs_all.sh` (exhaust) | `core_cc_vectors_rs_w{N}_exhaust.jsonl` | 36/44/59/90 |
| w64, w128 | same (crv) | `core_cc_vectors_rs_w{N}_crv.jsonl` | 2,444 / 3,140 |

```bash
python3 src/generate_rs_repaired_verilog.py   # all widths
python3 dataset/gen_rs_all_vectors.py
bash testbenches/run_univ_rs_all.sh
```

## BCH w4 / w8 (repaired golden, t=1 LUT)

| Script | Top | Dataset |
|--------|-----|---------|
| `run_univ_bch_w4.sh` | `bch_ecc_w4` | `core_cc_vectors_w4_exhaust.jsonl` (28) |
| `run_univ_bch_w8.sh` | `bch_ecc_w8` | `core_cc_vectors_w8_exhaust.jsonl` (44) |

Vectors: 21/29 clean (including 0, all-1s, walking-ones) + C(n,1) only (t=1; 100% correctable ball).

```bash
python3 dataset/gen_w4_exhaust.py
python3 dataset/gen_w8_exhaust.py
bash run_univ_bch_w4.sh
bash run_univ_bch_w8.sh
```

## BCH w16 (repaired golden)

| Script | Top module | RTL | Dataset (default) |
|--------|------------|-----|-------------------|
| `run_univ_bch_w16_lut.sh` | `bch_ecc_w16` | wrapper + `bch_ecc_w16_lut.v` | `core_cc_vectors_w16_exhaust.jsonl` (5059) |
| `run_univ_bch_w16_pgz.sh` | `bch_ecc_w16` | wrapper + `bch_ecc_w16_fsm.v` | same |
| `run_univ_bch_w16_comb.sh` | `bch_ecc_w16` | wrapper + `bch_ecc_w16_pgz_comb.v` | same |
| `run_univ_bch_wrapper_w16.sh` | `bch_ecc` | `bch_ecc.v` + w16 child | same; `TRACK=repaired_golden` or `raw_llm_generated` |

Generate exhaustive w16 vectors:

```bash
python3 dataset/gen_w16_exhaust.py
```

## BCH w32 / w64 / w128 (FSM decoder golden)

| Script | BCH | Dataset (default) |
|--------|-----|-------------------|
| `run_univ_bch_w32.sh` | (63,32,t=5) | `core_cc_vectors_w32_crv.jsonl` |
| `run_univ_bch_w64.sh` | (127,64,t=9) pad=7 | `core_cc_vectors_w64_crv.jsonl` |
| `run_univ_bch_w128.sh` | (255,128,t=15) pad=11 | `core_cc_vectors_w128_crv.jsonl` |

Regenerate RTL: `python3 src/generate_bch_decoder_fsm.py`  
Regenerate vectors: `python3 dataset/gen_w{32,64,128}_crv.py`  
Driver decode timeout: **256** (w16 FSM), 256 / 512 / **2500** (w32/w64/w128).

```bash
bash run_univ_bch_w32.sh
bash run_univ_bch_w64.sh
bash run_univ_bch_w128.sh
```

## CRC parallel golden (w4–w128)

| Script | RTL | Notes |
|--------|-----|--------|
| `run_univ_crc_comb_all.sh` | `repaired_golden/generated/crc_ecc_w*.v` | Impulse-response XOR trees; `-DCRC_USE_COMB` |

Regenerate RTL: `python3 src/generate_crc_comb.py`  
Smoke: `core_cc_vectors.jsonl` (50/width, 5-case contract).  
Signoff CRV: `python3 dataset/gen_crc_crv_all.py` → `core_cc_vectors_crc_w{4,8,16,32,64,128}_crv.jsonl` (walking-one/zero + 3× random error tiers).  
Serial reference: `crc_ecc.v`.

## Golay (23,12) golden (w4–w128, t=3)

| Width | Script | Dataset | Vectors |
|-------|--------|---------|---------|
| w4, w8 | `run_univ_golay_all.sh` (exhaust) | `core_cc_vectors_golay_w{4,8}_exhaust.jsonl` | 2,071 / 2,342 |
| w16–w128 | same (crv) + wrapper w8/w128 | `core_cc_vectors_golay_w{16..128}_crv.jsonl` | 2,201–8,666 |

```bash
python3 src/generate_golay_repaired_verilog.py   # golay_ecc.v + w4..w128
python3 dataset/gen_golay_all_vectors.py
bash testbenches/run_univ_golay_all.sh
```

## Polar (2W, W) golden (w4–w128, RM-ordered Min-Sum SC)

| Width | Bound (`d_min`, `t`) | Dataset | Vectors |
|-------|----------------------|---------|---------|
| w4, w8 | `(4, 1)` | `core_cc_vectors_polar_w{4,8}_exhaust.jsonl` | 376 / 1,336 |
| w16, w32 | `(8, 3)` | `core_cc_vectors_polar_w{16,32}_crv.jsonl` | 6,108 / 3,810 |
| w64, w128 | `(16, 7)` | `core_cc_vectors_polar_w{64,128}_crv.jsonl` | 3,968 / 4,206 |

```bash
python3 src/generate_polar_repaired_verilog.py   # polar_ecc.v + w4..w128
python3 dataset/gen_polar_all_vectors.py
bash testbenches/run_univ_polar_all.sh
```

## Turbo ($1+D+D^2$, seed=42) golden (w4–w128, shared Max-Log-MAP SISO)

| Width | Bound (`d_min`, `t`) | Dataset | Vectors |
|-------|----------------------|---------|---------|
| w4 | `(4, 1)` | `core_cc_vectors_turbo_w4_exhaust.jsonl` | 1,184 |
| w8 | `(>=5, 2)` | `core_cc_vectors_turbo_w8_exhaust.jsonl` | 3,892 |
| w16, w32 | `(>=5, 2)` | `core_cc_vectors_turbo_w{16,32}_crv.jsonl` | 3,368 / 5,782 |
| w64, w128 | `(>=5, 2)` | `core_cc_vectors_turbo_w{64,128}_crv.jsonl` | 3,024 / 3,134 |

```bash
python3 src/generate_turbo_repaired_verilog.py   # turbo_ecc.v + w4..w128
python3 dataset/gen_turbo_all_vectors.py
bash testbenches/run_univ_turbo_all.sh
```

## LDPC (Rate-1/2 Structured/QC-LDPC) golden (w4–w128, Layered NMS)

| Width | Structure & Bound | Dataset | Vectors |
|-------|-------------------|---------|---------|
| w4 | `(8,4)` Ext-Hamming (`d_min=4, t=1`) | `core_cc_vectors_ldpc_w4_exhaust.jsonl` | 488 |
| w8 | QC + dual wt-5 orbit (`d_min=5, t<=2`) | `core_cc_vectors_ldpc_w8_exhaust.jsonl` | 2,348 |
| w16 | Sidon `(0,1,4)` + PEG (`c4=0, d_min=6`) | `core_cc_vectors_ldpc_w16_crv.jsonl` | 2,340 |
| w32..w128 | `4x8` QC-LDPC (`c4=0`, 4 layers/sweep) | `core_cc_vectors_ldpc_w{32,64,128}_crv.jsonl` | 3,802 / 4,196 / 4,406 |

```bash
/usr/bin/python3 src/generate_ldpc_repaired_verilog.py   # ldpc_ecc.v + w4..w128
/usr/bin/python3 dataset/gen_ldpc_all_vectors.py
bash testbenches/run_univ_ldpc_all.sh
```

## Reed–Muller (`RM(r,m)`) golden (w4–w128, Systematic Majority-Logic)

| Width | Code (`RM(r,m)`, `d_min`, `t`) | Dataset | Vectors |
|-------|-------------------------------|---------|---------|
| w4 | `RM(1,3)`, `d_min=4, t=1` | `core_cc_vectors_rm_w4_exhaust.jsonl` | 488 |
| w8 | `RM(2,4)` subcode, `d_min=4, t=1` | `core_cc_vectors_rm_w8_exhaust.jsonl` | 2,348 |
| w16, w32 | `RM(2,5)` / `RM(3,6)` subcode, `d_min=8, t=3` | `core_cc_vectors_rm_w{16,32}_crv.jsonl` | 7,000 / 4,302 |
| w64, w128 | `RM(3,7)` / `RM(4,8)` subcode, `d_min=16, t=7` | `core_cc_vectors_rm_w{64,128}_crv.jsonl` | 3,396 / 3,506 |

```bash
/usr/bin/python3 src/generate_rm_repaired_verilog.py   # reed_muller_ecc.v + w4..w128
/usr/bin/python3 dataset/gen_rm_all_vectors.py
bash testbenches/run_univ_rm_all.sh
```

## Fire Code (`(x^c+1)p(x)`) golden (w4–w128, Meggitt burst error-trapping FSM)

| Width | Code (`b`, `r`, `g(x)`, `N`) | Dataset | Vectors |
|-------|------------------------------|---------|---------|
| w4 | `b=2, r=6, 0x53, N=10` | `core_cc_vectors_fire_code_w4_exhaust.jsonl` | 884 |
| w8 | `b=2, r=6, 0x53, N=14` | `core_cc_vectors_fire_code_w8_exhaust.jsonl` | 2,036 |
| w16 | `b=3, r=8, 0x16b, N=24` | `core_cc_vectors_fire_code_w16_crv.jsonl` | 2,170 |
| w32, w64, w128 | `b=3, r=10, 0x485, N=42/74/138` | `core_cc_vectors_fire_code_w{32,64,128}_crv.jsonl` | 2,813 / 2,689 / 3,537 |

```bash
/usr/bin/python3 src/generate_fire_code_repaired_verilog.py   # fire_code_ecc.v + w4..w128
/usr/bin/python3 dataset/gen_fire_code_all_vectors.py
bash testbenches/run_univ_fire_code_all.sh
```

## Shortened Cyclic Code golden (w4–w128, Meggitt error-trapping FSM)

| Width | Code (`g(x)`, `t`, `d_min`, `N`) | Dataset | Vectors |
|-------|----------------------------------|---------|---------|
| w4 | `0x13 (x^4+x+1), t=1, d_min=3, N=8` | `core_cc_vectors_cyclic_w4_exhaust.jsonl` | 488 |
| w8 | `0x107 (CRC-8-CCITT), t=1, d_min=4, N=16` | `core_cc_vectors_cyclic_w8_exhaust.jsonl` | 2,348 |
| w16 | `0x18bb7 (CRC-16-T10-DIF), t=2, d_min=6, N=32` | `core_cc_vectors_cyclic_w16_crv.jsonl` | 2,940 |
| w32, w64, w128 | `0x11edc6f41 (CRC-32C Castagnoli), t=2, d_min>=6, N=64/96/160` | `core_cc_vectors_cyclic_w{32,64,128}_crv.jsonl` | 4,202 / 3,532 / 4,310 |

```bash
/usr/bin/python3 src/generate_cyclic_repaired_verilog.py      # cyclic_ecc.v + w4..w128
/usr/bin/python3 dataset/gen_cyclic_all_vectors.py
bash testbenches/run_univ_cyclic_all.sh
```

## Convolutional Code golden (w4–w128, Rate-1/2 K=3 (7,5)_8 Viterbi FSM)

| Width | Code (`K`, `(g1,g2)`, `d_min`, `t`, `N`) | Dataset | Vectors |
|-------|------------------------------------------|---------|---------|
| w4 | `K=3 (7,5)_8, d_min=5, t=2, N=12` | `core_cc_vectors_convolutional_w4_exhaust.jsonl` | 920 |
| w8 | `K=3 (7,5)_8, d_min=5, t=2, N=20` | `core_cc_vectors_convolutional_w8_exhaust.jsonl` | 2,632 |
| w16, w32, w64, w128 | `K=3 (7,5)_8, d_min=5, t=2, N=36/68/132/260` | `core_cc_vectors_convolutional_w{16,32,64,128}_crv.jsonl` | 2,522 / 4,344 / 3,472 / 4,410 |

```bash
/usr/bin/python3 src/generate_convolutional_repaired_verilog.py  # convolutional_ecc.v + w4..w128
/usr/bin/python3 dataset/gen_convolutional_all_vectors.py
bash testbenches/run_univ_convolutional_all.sh
```

## 2D Product Code golden (w4–w128, SECDED x SECDED Iterative + 2x2 Erasure FSM)

| Width | Geometry (`krxkc -> nrxnc`, `d_min`, `t`) | Dataset | Vectors |
|-------|-------------------------------------------|---------|---------|
| w4 | `2x2 -> 6x6=36b, d_min=16, t=7` | `core_cc_vectors_product_code_w4_exhaust.jsonl` | 3,384 |
| w8 | `2x4 -> 6x8=48b, d_min=16, t=7` | `core_cc_vectors_product_code_w8_exhaust.jsonl` | 3,508 |
| w16, w32, w64, w128 | `8x8=64 / 8x13=104 / 13x13=169 / 13x22=286b` | `core_cc_vectors_product_code_w{16,32,64,128}_crv.jsonl` | 2,872 / 3,158 / 3,633 / 3,860 |

```bash
/usr/bin/python3 src/generate_product_code_repaired_verilog.py   # product_code_ecc.v + w4..w128
/usr/bin/python3 dataset/gen_product_code_all_vectors.py
bash testbenches/run_univ_product_code_all.sh
```

## Other ECC modules

Older universal runs use `obj_dir_univ_*` under this directory (parity, hamming, crc, etc.). Same rule: safe to delete; scripts in `scripts/compare_dual_track.sh` recreate them.
