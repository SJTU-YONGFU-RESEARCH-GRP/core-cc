# Repaired Golden RTL (Reference Track)

Reconstructed reference RTL for the **16 verified ECC classes** (**17 implementation groups** across widths `4..128`) evaluated by `testbenches/universal_driver.cpp` against `dataset/*.jsonl`. See [`../../status.md`](../../status.md) for the reconciled matrix and evidence limits.

| File | Fix summary |
|------|-------------|
| `parity_ecc.v` | Decode parity check uses codeword data bits only |
| `hamming_sec_ecc.v` | Clean SEC decode; Case 5 documents intentional double-bit miscorrection |
| `extended_hamming_secded_ecc.v` | SECDED truth table: correct only on single errors; overall parity at MSB |
| `crc_ecc.v` | Bit-loop CRC-8 (parametric); detection only |
| `generated/crc_ecc_w{4,8,16,32,64,128}.v` | **Parallel XOR trees** (impulse response) — `src/generate_crc_comb.py` |
| `repetition_ecc.v` | Majority vote + tie handling (`rf=3` and `rf=4`) |
| `bch_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/bch_ecc_w*.v` |
| `generated/bch_ecc_w4.v`, `w8` | Syndrome → error-mask lookup (`t=1`) — `src/generate_bch_repaired_verilog.py` |
| `generated/bch_ecc_w16.v` | **Triplet wrapper** (`USE_PGZ_COMB` / `USE_PGZ_FSM` / LUT) |
| `generated/bch_ecc_w16_lut.v` | **4991-entry ROM** — 0-cycle — `src/generate_bch_repaired_verilog.py` |
| `generated/bch_ecc_w16_fsm.v` | **BM + Chien FSM** — area-optimal — `src/generate_bch_w16_pgz.py` |
| `generated/bch_ecc_w16_pgz_comb.v` | **Combinational BM + 31× Chien** — 0-cycle algebraic — `src/generate_bch_w16_pgz_comb.py` |
| `generated/bch_ecc_w32.v`, `w64.v`, `w128.v` | **BM + Chien FSM** for `BCH(63,32,t=5)`, `BCH(127,64,t=9)`, `BCH(255,128,t=15)` — `src/generate_bch_decoder_fsm.py` |
| `generated/reed_solomon_ecc_w{4,8,16,32,64,128}.v` | Raw-derived encoder/syndrome + `t=2` PGZ combinational decoder — `src/generate_rs_repaired_verilog.py` |
| `golay_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/golay_ecc_w*.v` |
| `generated/golay_ecc_w{4,8,16,32,64,128}.v` | Repaired Golay(23,12) `t=3` 2048-entry syndrome LUT + driven `error_detected` & synchronous flags — `src/generate_golay_repaired_verilog.py` |
| `polar_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/polar_ecc_w*.v` |
| `generated/polar_ecc_w{4,8,16,32,64,128}.v` | Repaired Polar(2W,W) SC Min-Sum decoder + $G_N$ re-encode bounded-distance flags (`d_min=4..16, t=1..7`) — `src/generate_polar_repaired_verilog.py` |
| `turbo_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/turbo_ecc_w*.v` |
| `generated/turbo_ecc_w{4,8,16,32,64,128}.v` | Repaired Rate-1/3 Turbo(`1+D+D^2`, seed=42) shared 8-bit normalized Max-Log-MAP SISO (4 half-iter FSM) + re-encode bounded-distance flags (`t=1` for `w4`, `t=2` for `w8..w128`) — `src/generate_turbo_repaired_verilog.py` |
| `ldpc_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/ldpc_ecc_w*.v` |
| `generated/ldpc_ecc_w{4,8,16,32,64,128}.v` | Repaired Rate-1/2 Structured/QC-LDPC Layered Normalized Min-Sum (3/4) decoder + zero-syndrome & bounded-distance flags (`c4=0` for `w16..w128`, `4x8` QC layers for `w32..w128`) — `src/generate_ldpc_repaired_verilog.py` |
| `reed_muller_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/reed_muller_ecc_w*.v` |
| `generated/reed_muller_ecc_w{4,8,16,32,64,128}.v` | Repaired Systematic Reed–Muller `RM(r,m)` Reed Majority-Logic peeling decoder + re-encode bounded-distance flags (`d_min=4..16, t=1..7`) — `src/generate_rm_repaired_verilog.py` |
| `fire_code_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/fire_code_ecc_w*.v` |
| `generated/fire_code_ecc_w{4,8,16,32,64,128}.v` | Repaired Systematic Cyclic Fire Code `(x^c+1)p(x)` XOR encoder + Meggitt right-shift burst-trapping FSM (`b=2..3, d_min>=4`) — `src/generate_fire_code_repaired_verilog.py` |
| `cyclic_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/cyclic_ecc_w*.v` |
| `generated/cyclic_ecc_w{4,8,16,32,64,128}.v` | Repaired Shortened Cyclic Code (`x^4+x+1`, `CRC-8-CCITT`, `CRC-16-T10-DIF`, `CRC-32C Castagnoli`) XOR encoder + Meggitt right-shift `1/2`-bit error-trapping FSM (`t=1..2, d_min=3..6`) — `src/generate_cyclic_repaired_verilog.py` |
| `convolutional_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/convolutional_ecc_w*.v` |
| `generated/convolutional_ecc_w{4,8,16,32,64,128}.v` | Repaired Rate-1/2 `K=3` `(7,5)_8` terminated convolutional encoder + register-exchange Viterbi ML FSM (`d_min=5, t=2`) — `src/generate_convolutional_repaired_verilog.py` |
| `product_code_ecc.v` | Top-level `DATA_WIDTH` (`4..128`) wrapper over `generated/product_code_ecc_w*.v` |
| `generated/product_code_ecc_w{4,8,16,32,64,128}.v` | Repaired 2D Systematic `SECDED x SECDED` Product Code encoder + 3-iter Row/Col + `2x2` erasure FSM (`d_min=16, t=7`) — `src/generate_product_code_repaired_verilog.py` |

## Regenerate Generated RTL

```bash
python3 src/generate_bch_repaired_verilog.py   # bch w4/w8/w16_lut
python3 src/generate_bch_w16_pgz.py            # bch w16_fsm + wrapper
python3 src/generate_bch_w16_pgz_comb.py       # bch w16_pgz_comb + wrapper
python3 src/generate_bch_decoder_fsm.py        # bch w32/w64/w128 FSM
python3 src/generate_crc_comb.py               # crc_ecc_w4..w128 comb
python3 src/generate_rs_repaired_verilog.py    # reed_solomon_ecc_w4..w128
python3 src/generate_golay_repaired_verilog.py # golay_ecc.v + golay_ecc_w4..w128
python3 src/generate_polar_repaired_verilog.py # polar_ecc.v + polar_ecc_w4..w128
python3 src/generate_turbo_repaired_verilog.py # turbo_ecc.v + turbo_ecc_w4..w128
python3 src/generate_ldpc_repaired_verilog.py  # ldpc_ecc.v + ldpc_ecc_w4..w128
python3 src/generate_rm_repaired_verilog.py    # reed_muller_ecc.v + reed_muller_ecc_w4..w128
python3 src/generate_fire_code_repaired_verilog.py # fire_code_ecc.v + fire_code_ecc_w4..w128
python3 src/generate_cyclic_repaired_verilog.py    # cyclic_ecc.v + cyclic_ecc_w4..w128
python3 src/generate_convolutional_repaired_verilog.py # convolutional_ecc.v + convolutional_ecc_w4..w128
python3 src/generate_product_code_repaired_verilog.py  # product_code_ecc.v + product_code_ecc_w4..w128
```

## Regression

Full golden matrix (110 invocations across all 16 classes / 102 JSONL files):

```bash
bash testbenches/run_univ_golden_all.sh
```

Per-family scripts:

```bash
bash testbenches/run_univ_crc_comb_all.sh        # CRC comb w4..w128 CRV
bash testbenches/run_univ_rs_all.sh              # RS w4..w32 exhaust, w64/w128 CRV
bash testbenches/run_univ_golay_all.sh           # Golay w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_polar_all.sh           # Polar w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_turbo_all.sh           # Turbo w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_ldpc_all.sh            # LDPC w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_rm_all.sh              # RM w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_fire_code_all.sh       # Fire Code w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_cyclic_all.sh          # Cyclic w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_convolutional_all.sh   # Convolutional w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_product_code_all.sh    # ProductCode w4/w8 exhaust, w16..w128 CRV + wrapper w8/w128
bash testbenches/run_univ_bch_w4.sh              # BCH w4 exhaust (27)
bash testbenches/run_univ_bch_w8.sh              # BCH w8 exhaust (35)
bash testbenches/run_univ_bch_w16_lut.sh         # BCH w16 LUT exhaust (5041)
bash testbenches/run_univ_bch_w16_pgz.sh         # BCH w16 FSM (+define+USE_PGZ_FSM)
bash testbenches/run_univ_bch_w16_comb.sh        # BCH w16 COMB (+define+USE_PGZ_COMB)
bash testbenches/run_univ_bch_w32.sh             # BCH w32 CRV (5066)
bash testbenches/run_univ_bch_w64.sh             # BCH w64 CRV (11678)
bash testbenches/run_univ_bch_w128.sh            # BCH w128 CRV (36590)
```

Python oracles live in `src/bch_codec.py`, `src/rs_codec.py`, `src/golay_codec.py`, `src/polar_codec.py`, `src/turbo_codec.py`, `src/ldpc_codec.py`, `src/reed_muller_codec.py`, `src/fire_code_codec.py`, `src/cyclic_codec.py`, `src/convolutional_codec.py`, `src/product_code_codec.py`, and `dataset/generate_vectors.py`.

`verilogs/repaired_golden/` is the self-contained active source of truth for the `run_univ_*.sh` regression track (legacy `run_all.sh` / 26-ECC scripts read root `verilogs/`, which also retains unverified/raw modules outside this track).

```bash
./scripts/compare_dual_track.sh
```
