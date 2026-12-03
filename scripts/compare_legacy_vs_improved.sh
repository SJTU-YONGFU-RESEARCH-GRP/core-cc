#!/usr/bin/env bash
# Demonstrate false positives: legacy TB + raw RTL pass, improved TB + raw RTL fail.
set -uo pipefail  # note: pipelines use '|| true' so failing DUT (expected) does not abort

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TB="$ROOT/testbenches"
RAW="$ROOT/verilogs/raw_llm_generated"
GOLD="$ROOT/verilogs/repaired_golden"
LEGACY="$TB/legacy_d96ee52"
WIDTH="${1:-8}"

run_legacy() {
  local mod="$1"       # verilog module file basename
  local tb="$2"        # legacy testbench basename
  local extra_v="${3:-}" # optional extra verilog (e.g. bch_ecc_w8.v)
  local vflags="${4:--Wno-EOFNEWLINE}"

  local obj="obj_dir_legacy_${mod}_w${WIDTH}"
  local bin="legacy_${mod}_w${WIDTH}"
  local vlist=("$RAW/${mod}.v")
  [[ -n "$extra_v" ]] && vlist+=("$extra_v")

  verilator $vflags --cc --exe --build -j 0 \
    "${vlist[@]}" "$LEGACY/${tb}_tb.cpp" \
    -CFLAGS "-I${TB} -DDATA_WIDTH=${WIDTH}" -GDATA_WIDTH="${WIDTH}" -I"${TB}" \
    --Mdir "${TB}/${obj}" -o "$bin" >/dev/null 2>&1 || { echo "  BUILD FAIL"; return; }

  local out
  out="$("${TB}/${obj}/${bin}" 2>&1)" || true
  echo "$out" | grep -E 'RESULT:|Passed:' | head -2 | sed 's/^/  /'
}

run_improved_tb() {
  local vfile="$1"
  local tb="$2"
  local vflags="${3:--Wno-EOFNEWLINE}"

  local base
  base=$(basename "$vfile" .v)
  local obj="obj_dir_improved_${base}_w${WIDTH}"
  local bin="improved_${base}_w${WIDTH}"

  verilator $vflags --cc --exe --build -j 0 \
    "$vfile" "$TB/${tb}_tb.cpp" \
    -CFLAGS "-I${TB} -DDATA_WIDTH=${WIDTH}" -GDATA_WIDTH="${WIDTH}" -I"${TB}" \
    --Mdir "${TB}/${obj}" -o "$bin" >/dev/null 2>&1 || { echo "  BUILD FAIL"; return; }

  local out
  out="$("${TB}/${obj}/${bin}" 2>&1)" || true
  echo "$out" | grep -E 'RESULT:|Check outcomes:|Passed:' | head -2 | sed 's/^/  /'
}

run_univ() {
  local track="$1"
  local dut="$2"
  local mod="$3"
  shift 3
  local -a vfiles=("$@")
  if [[ ${#vfiles[@]} -eq 0 ]]; then
    vfiles=("$ROOT/verilogs/${track}/${mod}.v")
  fi

  local vflags="-Wno-EOFNEWLINE"
  [[ "$dut" == "TEST_SECDED" ]] && vflags="$vflags -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-CMPCONST"

  local obj="obj_dir_univ_${track}_${mod}_w${WIDTH}"
  local bin="univ_${track}_${mod}_w${WIDTH}"

  verilator $vflags --cc --exe --build -j 0 \
    "${vfiles[@]}" "$TB/universal_driver.cpp" \
    -CFLAGS "-I${TB} -D${dut} -DDATA_WIDTH=${WIDTH}" -GDATA_WIDTH="${WIDTH}" -I"${TB}" \
    --Mdir "${TB}/${obj}" -o "$bin" >/dev/null 2>&1 || { echo "  BUILD FAIL"; return; }

  CORE_CC_DATASET="$ROOT/dataset/core_cc_vectors.jsonl" \
    "${TB}/${obj}/${bin}" 2>&1 | grep -E 'Results:|RESULT:' | sed 's/^/  /' || true
}

run_univ_ds() {
  local track="$1"
  local dut="$2"
  local mod="$3"
  local dataset="$4"
  local vflags="$5"
  shift 5
  local -a vfiles=("$@")

  local obj="obj_dir_univ_${track}_${mod}_w${WIDTH}"
  local bin="univ_${track}_${mod}_w${WIDTH}"

  verilator $vflags --cc --exe --build -j 0 \
    --top-module "${mod}" \
    "${vfiles[@]}" "$TB/universal_driver.cpp" \
    -CFLAGS "-I${TB} -D${dut} -DDATA_WIDTH=${WIDTH}" -I"${TB}" \
    --Mdir "${TB}/${obj}" -o "$bin" >/dev/null 2>&1 || { echo "  BUILD FAIL"; return; }

  CORE_CC_DATASET="$dataset" \
    "${TB}/${obj}/${bin}" 2>&1 | grep -E 'Results:|RESULT:' | sed 's/^/  /' || true
}

echo "============================================================"
echo " CORE-CC: Legacy (d96ee52) vs Improved Verification"
echo " DATA_WIDTH=${WIDTH}  |  raw RTL: ${RAW}"
echo "============================================================"
echo

echo "## Parity"
echo "[1] Legacy TB + raw RTL (expected PASS — false confidence):"
run_legacy parity_ecc parity_ecc
echo "[2] Improved 5-case TB + raw RTL (expected FAIL):"
run_improved_tb "$RAW/parity_ecc.v" parity_ecc
echo "[3] Improved 5-case TB + golden RTL (expected PASS):"
run_improved_tb "$GOLD/parity_ecc.v" parity_ecc
echo "[4] Universal driver JSONL + raw (expected FAIL):"
run_univ raw_llm_generated TEST_PARITY parity_ecc
echo "[5] Universal driver JSONL + golden (expected PASS):"
run_univ repaired_golden TEST_PARITY parity_ecc
echo

echo "## Hamming (d96ee52: hamming_secded_ecc only)"
echo "[1] Legacy TB + raw hamming_secded (loopback, expected PASS):"
run_legacy hamming_secded_ecc hamming_secded_ecc
echo "[2] Improved hamming_sec TB + golden (expected PASS):"
run_improved_tb "$GOLD/hamming_sec_ecc.v" hamming_sec_ecc
echo "[3] Universal driver (hamming_sec_ecc JSONL) + golden:"
run_univ repaired_golden TEST_HAMMING_SEC hamming_sec_ecc
echo

echo "## Extended Hamming (d96ee52: extended_hamming_ecc only)"
echo "[1] Legacy TB + raw (loopback, expected PASS):"
run_legacy extended_hamming_ecc extended_hamming_ecc \
  "" "-Wno-EOFNEWLINE -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-CMPCONST"
echo "[2] Improved SECDED TB + golden (expected PASS):"
run_improved_tb "$GOLD/extended_hamming_secded_ecc.v" extended_hamming_secded_ecc \
  "-Wno-EOFNEWLINE -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-CMPCONST"
echo

echo "## BCH"
echo "[1] Legacy loopback TB + raw placeholder RTL (expected PASS):"
run_legacy bch_ecc bch_ecc "$RAW/generated/bch_ecc_w${WIDTH}.v"
echo "[2] Universal driver JSONL + raw (expected FAIL on correction cases):"
run_univ_ds raw_llm_generated TEST_BCH "bch_ecc_w${WIDTH}" "$ROOT/dataset/core_cc_vectors.jsonl" "-Wno-EOFNEWLINE -Wno-DECLFILENAME" \
  "$RAW/generated/bch_ecc_w${WIDTH}.v"
echo "[3] Universal driver + golden repaired w${WIDTH}:"
run_univ_ds repaired_golden TEST_BCH "bch_ecc_w${WIDTH}" "$ROOT/dataset/core_cc_vectors.jsonl" "-Wno-EOFNEWLINE -Wno-DECLFILENAME" \
  "$GOLD/generated/bch_ecc_w${WIDTH}.v"
echo

echo "## CRC"
echo "[1] Legacy TB + raw (expected PASS):"
run_legacy crc_ecc crc_ecc
echo "[2] Universal driver + raw (expected FAIL on error_corrected):"
run_univ raw_llm_generated TEST_CRC crc_ecc
echo

GOLAY_DS="$ROOT/dataset/core_cc_vectors_golay_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$GOLAY_DS" ]]; then
  echo "## Golay(23,12)"
  echo "[1] Universal driver + raw generated (expected FAIL: undriven error_detected):"
  run_univ_ds raw_llm_generated TEST_GOLAY "golay_ecc_w${WIDTH}" "$GOLAY_DS" "-Wno-EOFNEWLINE -Wno-UNDRIVEN -Wno-DECLFILENAME" \
    "$RAW/generated/golay_ecc_w${WIDTH}.v"
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_GOLAY "golay_ecc_w${WIDTH}" "$GOLAY_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/golay_ecc_w${WIDTH}.v"
  echo
fi

POLAR_DS="$ROOT/dataset/core_cc_vectors_polar_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$POLAR_DS" ]]; then
  echo "## Polar(2W,W)"
  echo "[1] Universal driver + raw generated (expected FAIL: hardcoded flags=0):"
  run_univ_ds raw_llm_generated TEST_POLAR "polar_ecc_w${WIDTH}" "$POLAR_DS" "-Wno-EOFNEWLINE" \
    "$RAW/generated/polar_ecc_w${WIDTH}.v"
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_POLAR "polar_ecc_w${WIDTH}" "$POLAR_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/polar_ecc_w${WIDTH}.v"
  echo
fi

TURBO_DS="$ROOT/dataset/core_cc_vectors_turbo_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$TURBO_DS" ]]; then
  echo "## Turbo(1+D+D^2)"
  echo "[1] Universal driver + raw generated (expected FAIL: CC1-only + flags=0):"
  run_univ_ds raw_llm_generated TEST_TURBO "turbo_ecc_w${WIDTH}" "$TURBO_DS" "-Wno-EOFNEWLINE" \
    "$RAW/generated/turbo_ecc_w${WIDTH}.v"
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_TURBO "turbo_ecc_w${WIDTH}" "$TURBO_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/turbo_ecc_w${WIDTH}.v"
  echo
fi

LDPC_DS="$ROOT/dataset/core_cc_vectors_ldpc_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$LDPC_DS" ]]; then
  echo "## LDPC(2W,W)"
  echo "[1] Universal driver + raw generated (expected FAIL: clean flags=1 & broken bit-flip):"
  run_univ_ds raw_llm_generated TEST_LDPC "ldpc_ecc_w${WIDTH}" "$LDPC_DS" "-Wno-EOFNEWLINE -Wno-WIDTH -Wno-DECLFILENAME" \
    "$RAW/generated/ldpc_ecc_w${WIDTH}.v"
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_LDPC "ldpc_ecc_w${WIDTH}" "$LDPC_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/ldpc_ecc_w${WIDTH}.v"
  echo
fi

RM_DS="$ROOT/dataset/core_cc_vectors_rm_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$RM_DS" ]]; then
  echo "## Reed-Muller RM(r,m)"
  echo "[1] Universal driver + raw generated (expected FAIL: broken parity stub):"
  run_univ_ds raw_llm_generated TEST_RM "reed_muller_ecc_w${WIDTH}" "$RM_DS" "-Wno-EOFNEWLINE -Wno-WIDTH -Wno-DECLFILENAME" \
    "$RAW/generated/reed_muller_ecc_w${WIDTH}.v"
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_RM "reed_muller_ecc_w${WIDTH}" "$RM_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/reed_muller_ecc_w${WIDTH}.v"
  echo
fi

FIRE_DS="$ROOT/dataset/core_cc_vectors_fire_code_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$FIRE_DS" ]]; then
  echo "## Fire Code (burst-correcting cyclic)"
  if [[ "$WIDTH" -ge 8 ]]; then
    echo "[1] Universal driver + raw generated (expected FAIL: aliased parity stub):"
    run_univ_ds raw_llm_generated TEST_FIRE_CODE "fire_code_ecc_w${WIDTH}" "$FIRE_DS" "-Wno-EOFNEWLINE" \
      "$RAW/generated/fire_code_ecc_w${WIDTH}.v"
  else
    echo "[1] Raw w4 omitted (incompatible N=8 stub vs Fire w4 N=10):"
  fi
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_FIRE_CODE "fire_code_ecc_w${WIDTH}" "$FIRE_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/fire_code_ecc_w${WIDTH}.v"
  echo
fi

CYCLIC_DS="$ROOT/dataset/core_cc_vectors_cyclic_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$CYCLIC_DS" ]]; then
  echo "## Cyclic Code (shortened cyclic / CRC-32C)"
  echo "[1] Universal driver + raw generated (expected FAIL: broken LFSR / single-bit stub):"
  run_univ_ds raw_llm_generated TEST_CYCLIC "cyclic_ecc_w${WIDTH}" "$CYCLIC_DS" "-Wno-EOFNEWLINE" \
    "$RAW/generated/cyclic_ecc_w${WIDTH}.v"
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_CYCLIC "cyclic_ecc_w${WIDTH}" "$CYCLIC_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/cyclic_ecc_w${WIDTH}.v"
  echo
fi

CONV_DS="$ROOT/dataset/core_cc_vectors_convolutional_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$CONV_DS" ]]; then
  echo "## Convolutional Code (Rate-1/2 K=3 (7,5)_8 Viterbi)"
  if [[ -f "$ROOT/verilogs/convolutional_ecc.v" ]]; then
    echo "[1] Universal driver + root parametric (expected FAIL: broken flag semantics / reverse lookup):"
    local_obj="obj_dir_univ_root_convolutional_w${WIDTH}"
    local_bin="univ_root_convolutional_w${WIDTH}"
    verilator -Wno-EOFNEWLINE -Wno-WIDTH -Wno-CMPCONST -Wno-SELRANGE --cc --exe --build -j 0 \
      "$ROOT/verilogs/convolutional_ecc.v" "$TB/universal_driver.cpp" \
      -CFLAGS "-I${TB} -DTEST_CONVOLUTIONAL -DCONVOLUTIONAL_USE_WRAPPER -DDATA_WIDTH=${WIDTH}" \
      -GDATA_WIDTH="${WIDTH}" -I"${TB}" --Mdir "${TB}/${local_obj}" -o "$local_bin" >/dev/null 2>&1 || true
    CORE_CC_DATASET="$CONV_DS" "${TB}/${local_obj}/${local_bin}" 2>&1 | grep -E 'Results:|RESULT:' | sed 's/^/  /' || true
  fi
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_CONVOLUTIONAL "convolutional_ecc_w${WIDTH}" "$CONV_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/convolutional_ecc_w${WIDTH}.v"
  echo
fi

PROD_DS="$ROOT/dataset/core_cc_vectors_product_code_w${WIDTH}_$([[ ${WIDTH} -le 8 ]] && echo exhaust || echo crv).jsonl"
if [[ -f "$PROD_DS" ]]; then
  echo "## 2D Product Code (SECDED x SECDED)"
  echo "[1] Root product_code_ecc omitted (flawed wrapper over SEC hamming_secded_ecc; see triage CSV):"
  echo "[2] Universal driver + golden repaired w${WIDTH}:"
  run_univ_ds repaired_golden TEST_PRODUCT_CODE "product_code_ecc_w${WIDTH}" "$PROD_DS" "-Wno-EOFNEWLINE" \
    "$GOLD/generated/product_code_ecc_w${WIDTH}.v"
  echo
fi

echo "Done."
