#!/usr/bin/env python3
"""
Complete raw-track autopsy against CORE-CC JSONL datasets (Item 1 in status.md).

1. Verifies each file in verilogs/raw_llm_generated/ against git commit d96ee52.
2. Runs preserved raw RTL (plus exact d96ee52 BCH snapshot) through Verilator +
   testbenches/universal_driver.cpp against the 48 golden matrix JSONL files.
3. Classifies outcomes into:
     MISSING_RTL, BUILD_FAIL, TIMEOUT, PLACEHOLDER_DECODER, SEMANTIC_FAIL, PASS
4. Writes results/raw_track_autopsy.csv and removes temporary build directories.
"""

from __future__ import annotations

import csv
import os
import re
import shutil
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
TB = ROOT / "testbenches"
RAW = ROOT / "verilogs" / "raw_llm_generated"
DATASET = ROOT / "dataset"
OUT_CSV = ROOT / "results" / "raw_track_autopsy.csv"
D96_REV = "d96ee52"

WIDTHS = (4, 8, 16, 32, 64, 128)


@dataclass
class RunResult:
    family: str
    width: int
    rtl_source: str
    d96ee52_sync: str
    dataset: str
    total_vectors: int
    pass_count: int
    fail_count: int
    timeout_count: int
    encode_errors: int
    failure_class: str
    detail: str


def check_d96_sync(rel_path: str) -> str:
    raw_file = RAW / rel_path
    if not raw_file.exists():
        return "MISSING_IN_RAW"
    res = subprocess.run(
        ["git", "show", f"{D96_REV}:verilogs/{rel_path}"],
        cwd=ROOT,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
    )
    if res.returncode != 0:
        return "MISSING_IN_d96ee52"
    return "EXACT_d96ee52" if raw_file.read_bytes() == res.stdout else "DIFFERS_FROM_d96ee52"


def count_lines(path: Path) -> int:
    with path.open(encoding="utf-8") as f:
        return sum(1 for _ in f)


def parse_driver_output(out: str) -> Tuple[int, int, int, int]:
    m_res = re.search(r"Results:\s+(\d+)\s+PASS,\s+(\d+)\s+FAIL", out)
    pass_c = int(m_res.group(1)) if m_res else 0
    fail_c = int(m_res.group(2)) if m_res else 0
    m_to = re.search(r"(\d+)\s+timeouts", out)
    to_c = int(m_to.group(1)) if m_to else 0
    m_enc = re.search(r"Encode checks:\s+\d+\s+oracle-matched,\s+\d+\s+round-trip,\s+(\d+)\s+errors", out)
    enc_err = int(m_enc.group(1)) if m_enc else 0
    return pass_c, fail_c, to_c, enc_err


def run_verilator_test(
    build_dir: Path,
    vfiles: List[Path],
    top_module: Optional[str],
    prefix: Optional[str],
    vflags: List[str],
    cflags: List[str],
    gflags: List[str],
    dataset_path: Path,
    exe_name: str,
) -> Tuple[bool, str, str]:
    obj_dir = build_dir / exe_name
    obj_dir.mkdir(parents=True, exist_ok=True)
    cmd = ["verilator", *vflags, "--cc", "--exe", "--build", "-j", "4"]
    if top_module:
        cmd.extend(["--top-module", top_module])
    if prefix:
        cmd.extend(["--prefix", prefix])
    cmd.extend(str(v) for v in vfiles)
    cmd.append(str(TB / "universal_driver.cpp"))
    cmd.extend(["-CFLAGS", " ".join([f"-I{TB}", *cflags])])
    cmd.extend(gflags)
    cmd.extend(["-Mdir", str(obj_dir), "-o", exe_name])

    build = subprocess.run(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if build.returncode != 0:
        err_lines = [
            ln.strip() for ln in build.stdout.splitlines()
            if "%Error" in ln or "error:" in ln or "Duplicate" in ln or "MULTIDRIVEN" in ln
        ]
        summary = err_lines[0] if err_lines else build.stdout.strip().splitlines()[-1]
        return False, summary[:200], ""

    env = dict(os.environ, CORE_CC_DATASET=str(dataset_path))
    run = subprocess.run(
        [str(obj_dir / exe_name)],
        cwd=ROOT,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    return True, "", run.stdout


def first_fail_line(out: str) -> str:
    for ln in out.splitlines():
        if ln.startswith("FAIL"):
            return ln.strip()[:140]
    return ""


def audit_all() -> List[RunResult]:
    build_root = Path(tempfile.mkdtemp(prefix="core_cc_raw_autopsy_"))
    d96_bch_dir = build_root / "d96_bch"
    d96_bch_dir.mkdir(parents=True, exist_ok=True)
    jobs: List[Callable[[], RunResult]] = []

    try:
        # 1. Parity (w4..w128)
        sync_parity = check_d96_sync("parity_ecc.v")
        for w in WIDTHS:
            def run_parity(w: int = w) -> RunResult:
                ds = DATASET / f"core_cc_vectors_parity_w{w}_crv.jsonl"
                nvec = count_lines(ds)
                ok, berr, out = run_verilator_test(
                    build_root,
                    [RAW / "parity_ecc.v"],
                    None,
                    None,
                    ["-Wno-EOFNEWLINE"],
                    ["-DTEST_PARITY", f"-DDATA_WIDTH={w}"],
                    [f"-GDATA_WIDTH={w}"],
                    ds,
                    f"raw_parity_w{w}",
                )
                if not ok:
                    return RunResult("Parity", w, "raw_llm_generated/parity_ecc.v", sync_parity, ds.name, nvec, 0, nvec, 0, 0, "BUILD_FAIL", berr)
                p, f, to, ee = parse_driver_output(out)
                fc = "TIMEOUT" if to > 0 else ("PASS" if f == 0 else "SEMANTIC_FAIL")
                det = "Clean build; decodes using ^data_in instead of codeword data bits" if f > 0 else "All passed"
                return RunResult("Parity", w, "raw_llm_generated/parity_ecc.v", sync_parity, ds.name, nvec, p, f, to, ee, fc, det)
            jobs.append(run_parity)

        # 2. Hamming SEC (raw has misnamed hamming_secded_ecc.v with duplicate always blocks & no DED)
        sync_ham = check_d96_sync("hamming_secded_ecc.v")
        for w in WIDTHS:
            def run_ham(w: int = w) -> RunResult:
                ds = DATASET / f"core_cc_vectors_hamming_w{w}_crv.jsonl"
                nvec = count_lines(ds)
                ok, berr, out = run_verilator_test(
                    build_root,
                    [RAW / "hamming_secded_ecc.v"],
                    "hamming_secded_ecc",
                    "Vhamming_sec_ecc",
                    ["-Wno-EOFNEWLINE", "-Wno-WIDTHTRUNC", "-Wno-WIDTHEXPAND", "-Wno-CMPCONST"],
                    ["-DTEST_HAMMING_SEC", f"-DDATA_WIDTH={w}"],
                    [f"-GDATA_WIDTH={w}"],
                    ds,
                    f"raw_ham_w{w}",
                )
                if not ok:
                    return RunResult("Hamming SEC", w, "raw_llm_generated/hamming_secded_ecc.v", sync_ham, ds.name, nvec, 0, nvec, 0, 0, "BUILD_FAIL", berr)
                p, f, to, ee = parse_driver_output(out)
                fc = "TIMEOUT" if to > 0 else ("MISNAMED_SEC_ONLY" if f == 0 else "SEMANTIC_FAIL")
                det = "No hamming_sec_ecc.v; misnamed hamming_secded_ecc.v has duplicate always blocks and SEC-only logic (no DED)"
                return RunResult("Hamming SEC", w, "raw_llm_generated/hamming_secded_ecc.v", sync_ham, ds.name, nvec, p, f, to, ee, fc, det)
            jobs.append(run_ham)

        # 3. SECDED (raw has extended_hamming_ecc.v with fixed [137:0] port & inverted flags)
        sync_ext = check_d96_sync("extended_hamming_ecc.v")
        for w in WIDTHS:
            def run_secded(w: int = w) -> RunResult:
                ds = DATASET / f"core_cc_vectors_secded_w{w}_crv.jsonl"
                nvec = count_lines(ds)
                ok, berr, out = run_verilator_test(
                    build_root,
                    [RAW / "extended_hamming_ecc.v"],
                    "extended_hamming_ecc",
                    "Vextended_hamming_secded_ecc",
                    ["-Wno-EOFNEWLINE", "-Wno-WIDTHTRUNC", "-Wno-WIDTHEXPAND", "-Wno-CMPCONST"],
                    ["-DTEST_SECDED", f"-DDATA_WIDTH={w}"],
                    [f"-GDATA_WIDTH={w}"],
                    ds,
                    f"raw_secded_w{w}",
                )
                if not ok:
                    return RunResult(
                        "SECDED", w, "raw_llm_generated/extended_hamming_ecc.v", sync_ext, ds.name,
                        nvec, 0, nvec, 0, 0, "BUILD_FAIL",
                        f"Fixed [137:0] codeword port incompatible with scalar w{w} driver: {berr}",
                    )
                p, f, to, ee = parse_driver_output(out)
                fc = "TIMEOUT" if to > 0 else ("PASS" if f == 0 else "SEMANTIC_FAIL")
                det = f"Fixed [137:0] port compiles at w{w}; fails inverted error_detected flag & overall-parity handling ({first_fail_line(out)})"
                return RunResult("SECDED", w, "raw_llm_generated/extended_hamming_ecc.v", sync_ext, ds.name, nvec, p, f, to, ee, fc, det)
            jobs.append(run_secded)

        # 4. CRC serial (w4..w128)
        sync_crc = check_d96_sync("crc_ecc.v")
        for w in WIDTHS:
            def run_crc(w: int = w) -> RunResult:
                ds = DATASET / f"core_cc_vectors_crc_w{w}_crv.jsonl"
                nvec = count_lines(ds)
                ok, berr, out = run_verilator_test(
                    build_root,
                    [RAW / "crc_ecc.v"],
                    None,
                    None,
                    ["-Wno-EOFNEWLINE"],
                    ["-DTEST_CRC", f"-DDATA_WIDTH={w}"],
                    [f"-GDATA_WIDTH={w}"],
                    ds,
                    f"raw_crc_w{w}",
                )
                if not ok:
                    return RunResult("CRC (serial)", w, "raw_llm_generated/crc_ecc.v", sync_crc, ds.name, nvec, 0, nvec, 0, 0, "BUILD_FAIL", berr)
                p, f, to, ee = parse_driver_output(out)
                fc = "TIMEOUT" if to > 0 else ("PASS" if f == 0 else "SEMANTIC_FAIL")
                det = "Sets error_corrected <= crc_mismatch on detection-only CRC" if f > 0 else "All passed"
                return RunResult("CRC (serial)", w, "raw_llm_generated/crc_ecc.v", sync_crc, ds.name, nvec, p, f, to, ee, fc, det)
            jobs.append(run_crc)

        # 5. CRC comb (not present in raw_llm_generated)
        for w in WIDTHS:
            def run_crc_comb(w: int = w) -> RunResult:
                ds = DATASET / f"core_cc_vectors_crc_w{w}_crv.jsonl"
                nvec = count_lines(ds)
                return RunResult(
                    "CRC (comb)", w, "NONE (not in raw_llm_generated)", "MISSING_IN_d96ee52", ds.name,
                    nvec, 0, nvec, 0, 0, "MISSING_RTL",
                    "Combinational parallel XOR-tree CRC introduced later in repaired_golden",
                )
            jobs.append(run_crc_comb)

        # 6. Repetition rf=3 and rf=4 (w4..w128)
        sync_rep = check_d96_sync("repetition_ecc.v")
        for rf in (3, 4):
            for w in WIDTHS:
                def run_rep(rf: int = rf, w: int = w) -> RunResult:
                    ds = DATASET / f"core_cc_vectors_repetition_w{w}_rf{rf}_crv.jsonl"
                    nvec = count_lines(ds)
                    ok, berr, out = run_verilator_test(
                        build_root,
                        [RAW / "repetition_ecc.v"],
                        None,
                        None,
                        ["-Wno-EOFNEWLINE", "-Wno-LATCH"],
                        ["-DTEST_REPETITION", f"-DDATA_WIDTH={w}", f"-DREPETITION_FACTOR={rf}"],
                        [f"-GDATA_WIDTH={w}", f"-GREPETITION_FACTOR={rf}"],
                        ds,
                        f"raw_rep{rf}_w{w}",
                    )
                    if not ok:
                        return RunResult(f"Repetition rf={rf}", w, "raw_llm_generated/repetition_ecc.v", sync_rep, ds.name, nvec, 0, nvec, 0, 0, "BUILD_FAIL", berr)
                    p, f, to, ee = parse_driver_output(out)
                    fc = "TIMEOUT" if to > 0 else ("PASS" if f == 0 else "SEMANTIC_FAIL")
                    det = "Never asserts error_detected (always 0) and lacks even-RF tie handling" if f > 0 else "All passed"
                    return RunResult(f"Repetition rf={rf}", w, "raw_llm_generated/repetition_ecc.v", sync_rep, ds.name, nvec, p, f, to, ee, fc, det)
                jobs.append(run_rep)

        # 7a. BCH in raw_llm_generated/generated/ (post-d96ee52 May 21 snapshot)
        for w in WIDTHS:
            def run_bch_raw(w: int = w) -> RunResult:
                rel = f"generated/bch_ecc_w{w}.v"
                sync_bch = check_d96_sync(rel)
                ds = DATASET / (f"core_cc_vectors_w{w}_exhaust.jsonl" if w in (4, 8, 16) else f"core_cc_vectors_w{w}_crv.jsonl")
                nvec = count_lines(ds)
                ok, berr, out = run_verilator_test(
                    build_root,
                    [RAW / rel],
                    f"bch_ecc_w{w}",
                    None,
                    ["-Wno-EOFNEWLINE", "-Wno-WIDTH", "-Wno-DECLFILENAME"],
                    ["-DTEST_BCH", f"-DDATA_WIDTH={w}"],
                    [],
                    ds,
                    f"raw_bch_w{w}",
                )
                if not ok:
                    return RunResult("BCH (raw_llm_generated)", w, f"raw_llm_generated/{rel}", sync_bch, ds.name, nvec, 0, nvec, 0, 0, "BUILD_FAIL", berr)
                p, f, to, ee = parse_driver_output(out)
                fc = "TIMEOUT" if to > 0 else ("PASS" if f == 0 else "PLACEHOLDER_DECODER")
                det = "Syndrome-only placeholder (error_corrected <= 1'b0); no bit correction"
                return RunResult("BCH (raw_llm_generated)", w, f"raw_llm_generated/{rel}", sync_bch, ds.name, nvec, p, f, to, ee, fc, det)
            jobs.append(run_bch_raw)

        # 7b. Exact git d96ee52 BCH snapshot (verilogs/generated/bch_ecc_w*.v at d96ee52)
        for w in WIDTHS:
            rel = f"generated/bch_ecc_w{w}.v"
            blob = subprocess.run(
                ["git", "show", f"{D96_REV}:verilogs/{rel}"],
                cwd=ROOT,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
            )
            tmp_v = d96_bch_dir / f"bch_ecc_w{w}.v"
            if blob.returncode == 0:
                tmp_v.write_bytes(blob.stdout)

            def run_bch_d96(w: int = w, rel: str = rel, has_blob: bool = (blob.returncode == 0), tmp_v: Path = tmp_v) -> RunResult:
                ds = DATASET / (f"core_cc_vectors_w{w}_exhaust.jsonl" if w in (4, 8, 16) else f"core_cc_vectors_w{w}_crv.jsonl")
                nvec = count_lines(ds)
                if not has_blob:
                    return RunResult("BCH (d96ee52 exact)", w, f"{D96_REV}:verilogs/{rel}", "MISSING_IN_d96ee52", ds.name, nvec, 0, nvec, 0, 0, "MISSING_RTL", "Missing in d96ee52")
                ok, berr, out = run_verilator_test(
                    build_root,
                    [tmp_v],
                    f"bch_ecc_w{w}",
                    None,
                    ["-Wno-EOFNEWLINE", "-Wno-WIDTH", "-Wno-DECLFILENAME"],
                    ["-DTEST_BCH", f"-DDATA_WIDTH={w}"],
                    [],
                    ds,
                    f"d96_bch_w{w}",
                )
                if not ok:
                    return RunResult("BCH (d96ee52 exact)", w, f"{D96_REV}:verilogs/{rel}", "EXACT_d96ee52", ds.name, nvec, 0, nvec, 0, 0, "BUILD_FAIL", berr)
                p, f, to, ee = parse_driver_output(out)
                fc = "TIMEOUT" if to > 0 else ("PASS" if f == 0 else "PLACEHOLDER_DECODER")
                det = (
                    "Syndrome-only placeholder (error_corrected <= 1'b0); unpadded w32+ layout also mismatches encode/decode"
                    if w >= 32
                    else "Syndrome-only placeholder (error_corrected <= 1'b0); no bit correction"
                )
                return RunResult("BCH (d96ee52 exact)", w, f"{D96_REV}:verilogs/{rel}", "EXACT_d96ee52", ds.name, nvec, p, f, to, ee, fc, det)
            jobs.append(run_bch_d96)

        # 8. Reed-Solomon (w4..w128)
        for w in WIDTHS:
            def run_rs(w: int = w) -> RunResult:
                rel = f"generated/reed_solomon_ecc_w{w}.v"
                sync_rs = check_d96_sync(rel)
                ds = DATASET / (f"core_cc_vectors_rs_w{w}_exhaust.jsonl" if w <= 32 else f"core_cc_vectors_rs_w{w}_crv.jsonl")
                nvec = count_lines(ds)
                ok, berr, out = run_verilator_test(
                    build_root,
                    [RAW / rel],
                    f"reed_solomon_ecc_w{w}",
                    None,
                    ["-Wno-EOFNEWLINE", "-Wno-WIDTH", "-Wno-DECLFILENAME"],
                    ["-DTEST_RS", f"-DDATA_WIDTH={w}"],
                    [],
                    ds,
                    f"raw_rs_w{w}",
                )
                if not ok:
                    return RunResult("RS", w, f"raw_llm_generated/{rel}", sync_rs, ds.name, nvec, 0, nvec, 0, 0, "BUILD_FAIL", berr)
                p, f, to, ee = parse_driver_output(out)
                fc = "TIMEOUT" if to > 0 else ("PASS" if f == 0 else "PLACEHOLDER_DECODER")
                det = "Syndrome-only placeholder (error_corrected <= 1'b0); no PGZ/Forney correction"
                return RunResult("RS", w, f"raw_llm_generated/{rel}", sync_rs, ds.name, nvec, p, f, to, ee, fc, det)
            jobs.append(run_rs)

        with ThreadPoolExecutor(max_workers=8) as pool:
            results = list(pool.map(lambda fn: fn(), jobs))

    finally:
        shutil.rmtree(build_root, ignore_errors=True)

    return results


def write_csv(rows: List[RunResult]) -> None:
    OUT_CSV.parent.mkdir(parents=True, exist_ok=True)
    with OUT_CSV.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(
            f,
            fieldnames=[
                "family",
                "width",
                "rtl_source",
                "d96ee52_sync",
                "dataset",
                "total_vectors",
                "pass",
                "fail",
                "timeouts",
                "encode_errors",
                "failure_class",
                "detail",
            ],
        )
        writer.writeheader()
        for r in rows:
            writer.writerow(
                {
                    "family": r.family,
                    "width": r.width,
                    "rtl_source": r.rtl_source,
                    "d96ee52_sync": r.d96ee52_sync,
                    "dataset": r.dataset,
                    "total_vectors": r.total_vectors,
                    "pass": r.pass_count,
                    "fail": r.fail_count,
                    "timeouts": r.timeout_count,
                    "encode_errors": r.encode_errors,
                    "failure_class": r.failure_class,
                    "detail": r.detail,
                }
            )


def main() -> None:
    rows = audit_all()
    write_csv(rows)
    print(f"Wrote {OUT_CSV} ({len(rows)} rows)")
    print(f"{'FAMILY':24s} {'W':>4s} {'CLASS':20s} {'PASS':>7s} {'FAIL':>7s} {'ENC_ERR':>7s}  DETAIL")
    print("-" * 105)
    for r in rows:
        print(
            f"{r.family:24s} {r.width:4d} {r.failure_class:20s} "
            f"{r.pass_count:7d} {r.fail_count:7d} {r.encode_errors:7d}  {r.detail[:60]}"
        )


if __name__ == "__main__":
    main()
