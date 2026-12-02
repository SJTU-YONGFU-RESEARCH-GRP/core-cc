#!/usr/bin/env bash
# Run Systematic Cyclic Fire Code universal-driver regression for w4..w128 + parameterized wrapper.
set -euo pipefail
cd "$(dirname "$0")"

run_one() {
  local w=$1
  local kind=$2
  local dataset="../dataset/core_cc_vectors_fire_code_w${w}_${kind}.jsonl"
  local rtl="../verilogs/repaired_golden/generated/fire_code_ecc_w${w}.v"
  local mdir="obj_dir_univ_fire_code_w${w}"
  local exe="univ_fire_code_w${w}"

  if [[ ! -f "$rtl" ]]; then
    echo "SKIP w${w}: missing $rtl (run: /usr/bin/python3 src/generate_fire_code_repaired_verilog.py)"
    return 0
  fi
  if [[ ! -f "$dataset" ]]; then
    echo "SKIP w${w}: missing $dataset"
    return 0
  fi

  echo "=== Fire Code w${w} (${kind}) ==="
  verilator --cc --exe --build -j 0 \
    --top-module "fire_code_ecc_w${w}" \
    "$rtl" universal_driver.cpp \
    -CFLAGS "-I. -DTEST_FIRE_CODE -DDATA_WIDTH=${w}" \
    -Mdir "$mdir" -o "$exe" >/dev/null
  local out
  out=$(CORE_CC_DATASET="$dataset" ./"$mdir"/"$exe" 2>&1)
  local pass fail
  pass=$(echo "$out" | grep -oE '[0-9]+ PASS' | awk '{print $1}')
  fail=$(echo "$out" | grep -oE '[0-9]+ FAIL' | awk '{print $1}')
  echo "$out" | tail -4
  if [[ -z "$pass" ]] || [[ "${fail:-0}" != "0" ]] || ! echo "$out" | grep -q "RESULT: PASS"; then
    return 1
  fi
  echo "Fire Code w${w}: ${pass} PASS"
  FIRE_TOTAL_PASS=$((FIRE_TOTAL_PASS + pass))
}

run_wrapper() {
  local w=$1
  local kind=$2
  local dataset="../dataset/core_cc_vectors_fire_code_w${w}_${kind}.jsonl"
  local wrap="../verilogs/repaired_golden/fire_code_ecc.v"
  local mdir="obj_dir_univ_fire_code_wrap_w${w}"
  local exe="univ_fire_code_wrap_w${w}"

  echo "=== Fire Code wrapper DATA_WIDTH=${w} (${kind}) ==="
  verilator -y ../verilogs/repaired_golden/generated \
    --cc --exe --build -j 0 \
    --top-module fire_code_ecc \
    -GDATA_WIDTH="${w}" \
    "$wrap" universal_driver.cpp \
    -CFLAGS "-I. -DTEST_FIRE_CODE -DFIRE_USE_WRAPPER -DDATA_WIDTH=${w}" \
    -Mdir "$mdir" -o "$exe" >/dev/null
  local out
  out=$(CORE_CC_DATASET="$dataset" ./"$mdir"/"$exe" 2>&1)
  echo "$out" | tail -4
  local fail
  fail=$(echo "$out" | grep -oE '[0-9]+ FAIL' | awk '{print $1}')
  if [[ "${fail:-0}" != "0" ]] || ! echo "$out" | grep -q "RESULT: PASS"; then
    return 1
  fi
}

FAIL=0
FIRE_TOTAL_PASS=0
for w in 4 8; do
  run_one "$w" exhaust || FAIL=1
done
for w in 16 32 64 128; do
  run_one "$w" crv || FAIL=1
done
run_wrapper 8 exhaust || FAIL=1
run_wrapper 128 crv || FAIL=1

if [[ "$FAIL" -ne 0 ]]; then
  echo "FIRE CODE ALL: FAIL"
  exit 1
fi
echo "FIRE CODE ALL: PASS — ${FIRE_TOTAL_PASS} unit vectors + wrapper w8/w128 passed"
