# CORE-CC Repair & Regression Status

Last reconciled: 2026-12-01

This document tracks the reconstructed reference RTL track for CORE-CC-Bench: available artifacts, retained regression evidence, and reproduction commands. “PASS” means that a retained or reproduced regression completed with no observed driver failures. It is not a formal proof, production sign-off, or independent validation of the software oracle.

---

## Snapshot

| Metric | Value |
|--------|------:|
| Functional ECC classes | **7** |
| RTL implementation groups | **8** (CRC serial and CRC comb are separate groups) |
| Distinct JSONL vector files | **48** |
| Exact JSONL records | **174,349** |
| Documented matrix rows | **54** |
| Regression invocations in `run_univ_golden_all.sh` | **56** |
| Vector executions in those 56 invocations | **206,801** |
| Retained regression evidence | **PASS logs (56 suites; re-verified 2026-12-01)** |
| Driver | `testbenches/universal_driver.cpp` |
| Full regression | `bash testbenches/run_univ_golden_all.sh` |

> **Counting convention:** The seven functional classes are parity, Hamming SEC, SECDED, CRC, repetition, BCH, and Reed–Solomon. The CSV has 54 documented RTL/configuration rows; its **196,719** row-level vector count includes CRC serial and combinational implementations separately. The full shell regression makes 56 invocations because BCH w16 runs LUT, COMB, and FSM separately; counting both additional w16 runs gives **206,801** vector executions. CRC serial and comb share one JSONL file per width; BCH-w16 variants share the 5,041-line w16 file. “Exact JSONL records” is a canonical record deduplication across the 48 matrix-selected files.

Detailed table: [`results/golden_signoff_matrix.csv`](results/golden_signoff_matrix.csv). Regenerate the CSV with `python3 scripts/export_golden_signoff_matrix.py`.

---

## Fix Workflow

```
RAW RTL snapshot  →  Software oracle  →  Metaprogram / Hand Repair  →  CRV Vectors  →  C++ Regression
(raw_llm_generated)   (src/*.py)      (repaired_golden)         (dataset/*.jsonl)   (universal_driver)
```

1. **Autopsy** — Run preserved raw RTL through Verilator + JSONL vectors; classify build, timeout, placeholder-decoder, and semantic failures. A complete raw-track audit is not yet retained.
2. **Software oracle** — GF(2^m) algebra, LFSR/CRC model, and BCH/RS codec implementations in `src/`. These implementations generate expected values but still require independent validation against external known-answer or separately implemented references.
3. **RTL repair** — Hand-fix simple parametric modules; meta-generate complex decoders (CRC comb, RS PGZ, BCH LUT/FSM).
4. **CRV vectors** — Walking-one/zero, exhaustive single-error, multi-error bombing in `dataset/`.
5. **Regression** — Unified C++ driver across configured widths. Verifies decode outputs/flags against JSONL expectations, checks RTL `encode_en` `codeword_out` against clean-vector oracle codewords (with `codeword_in = 0` isolation), and runs unique-payload `encode → decode` round-trips.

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

### BCH (metaprogrammed, width-dependent)

| Width | BCH params | Repaired implementation | Generator | Vectors |
|-------|------------|-------------------------|-----------|---------|
| w4 | t=1 | Syndrome → LUT | `src/generate_bch_repaired_verilog.py` | `core_cc_vectors_w4_exhaust.jsonl` |
| w8 | t=1 | Syndrome → LUT | same | `core_cc_vectors_w8_exhaust.jsonl` |
| w16 | t=3 | LUT / COMB / FSM (3 variants) | `generate_bch_repaired_verilog.py`, `generate_bch_w16_pgz.py`, `generate_bch_w16_pgz_comb.py` | `core_cc_vectors_w16_exhaust.jsonl` (5,041) |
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
| `testbenches/run_univ_golden_all.sh` | One-shot full regression (56 invocations; 54 logical CSV rows) |

### Per-family scripts

| Family | Script(s) |
|--------|-----------|
| Classic ECC | `run_univ_golden_all.sh` (inline) |
| Repetition | `run_univ_golden_all.sh` (inline) |
| CRC comb | `run_univ_crc_comb_all.sh` |
| RS | `run_univ_rs_all.sh` |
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
python3 dataset/gen_w4_exhaust.py
python3 dataset/gen_w8_exhaust.py
python3 dataset/gen_w16_exhaust.py
python3 dataset/gen_w64_crv.py
python3 dataset/gen_w128_crv.py

# 2. Regenerate metaprogrammed RTL (optional)
python3 src/generate_crc_comb.py
python3 src/generate_rs_repaired_verilog.py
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
| Parity | 4,8,16,32,64,128 | 9,354 | Walking-one/zero + random |
| Hamming SEC | 4–128 | 23,880 | Walk-one + 1-err exhaustive |
| SECDED | 4–128 | 33,469 | Walk-one + 1-err + 2-err CRV |
| CRC (serial) | 4–128 | 22,370 | Walking-one/zero + random err tiers |
| CRC (comb) | 4–128 | *(shared with serial)* | Same JSONL, parallel XOR tree |
| Repetition rf=3 | 4–128 | 9,392 | Walk-one/zero + 1-err + 2-err/channel |
| Repetition rf=4 | 4–128 | 11,892 | Walk-one/zero + 1-err + 2-err/channel |
| BCH | 4,8,16,32,64,128 | 58,437 | Exhaustive / CRV by width |
| RS | 4–128 | 5,555 | Position-exhaustive 1/2-symbol masks + CRV |

The counts above are sums of the distinct JSONL files selected by `results/golden_signoff_matrix.csv`; CRC-comb shares the CRC-serial files and is not added to the unique total. “Exhaustive” is limited to the stated error-position space and base payload(s), not all possible messages and error values.

Full per-width breakdown: [`results/golden_signoff_matrix.csv`](results/golden_signoff_matrix.csv)

---

## Software Oracle & Generator Index

| Script | Purpose |
|--------|---------|
| `src/rs_codec.py` | RS GF(2^8) software oracle used by vector generation |
| `src/bch_codec.py` | BCH software oracle used by vector generation |
| `src/generate_crc_comb.py` | Parallel CRC XOR-tree RTL |
| `src/generate_rs_repaired_verilog.py` | RS repaired RTL (PGZ comb splice) |
| `src/generate_bch_repaired_verilog.py` | BCH w4/w8/w16 LUT RTL |
| `src/generate_bch_decoder_fsm.py` | BCH w32/w64/w128 FSM RTL |
| `src/generate_bch_w16_pgz.py` | BCH w16 BM+Chien FSM |
| `src/generate_bch_w16_pgz_comb.py` | BCH w16 combinational decoder |
| `dataset/generate_vectors.py` | Core vector oracle / JSONL emitter |
| `scripts/export_golden_signoff_matrix.py` | Export sign-off table (MD + CSV) |

---

## Evidence Limits

- The raw snapshot, legacy testbenches, and reconstructed reference track are useful audit artifacts, but original prompt/model provenance and historical passing logs are not retained in this repository.
- The retained pass logs are regression evidence for the current driver and vector expectations. They do not establish formal equivalence, exhaustive semantic coverage, or oracle correctness.
- `scripts/compare_dual_track.sh` is a limited demonstrator, not a complete raw-versus-reference audit matrix. Build failures, timeouts, and untested configurations must be reported explicitly in any study.
- The checked Yosys artifacts establish synthesizability and generic cell counts only; they do not validate functional correctness, mapped area, timing, or power.

---

## Related Docs

- Repaired RTL details: [`verilogs/repaired_golden/README.md`](verilogs/repaired_golden/README.md)
- Raw LLM baseline: [`verilogs/raw_llm_generated/README.md`](verilogs/raw_llm_generated/README.md)
- Testbench guide: [`testbenches/README.md`](testbenches/README.md)
