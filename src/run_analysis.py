#!/usr/bin/env python3
"""
ECC Analysis Framework - Main Orchestrator

Runs either the verified CORE-CC repaired_golden regression / oracle suite or
the legacy Python simulation / hardware / report pipeline:
1. Repaired-golden hardware + oracle verification (--golden)
2. Golden software codec quick verification (--quick-test) & timing (--performance-test)
3. Legacy Python ECC benchmarking (--benchmark-only, requires pandas)
4. Hardware verification (--hardware-only)
5. Analysis & visualization / report generation (requires pandas/seaborn)
"""

import argparse
import csv
import json
import multiprocessing
import os
import random
import shutil
import subprocess
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional
import psutil

# Add src directory to path
SRC_DIR = Path(__file__).resolve().parent
REPO_ROOT = SRC_DIR.parent
sys.path.insert(0, str(SRC_DIR))


def _load_legacy_benchmark_deps():
    """Import optional pandas/seaborn-backed legacy pipeline modules on demand."""
    try:
        from benchmark_suite import ECCBenchmarkSuite, create_default_config, BenchmarkConfig, BenchmarkResult
        from enhanced_analysis import ECCAnalyzer, load_benchmark_results, save_benchmark_results
        from report_generator import ECCReportGenerator
        return {
            "ECCBenchmarkSuite": ECCBenchmarkSuite,
            "create_default_config": create_default_config,
            "BenchmarkConfig": BenchmarkConfig,
            "BenchmarkResult": BenchmarkResult,
            "ECCAnalyzer": ECCAnalyzer,
            "load_benchmark_results": load_benchmark_results,
            "save_benchmark_results": save_benchmark_results,
            "ECCReportGenerator": ECCReportGenerator,
        }
    except ImportError as exc:
        print(f"Error: Legacy benchmark/analysis pipeline requires optional packages ({exc}).")
        print("Install optional dependencies with: pip install -r requirements.txt")
        print("Or run the verified golden track without pandas: ./run_all.sh --golden (or --quick-test / --hardware).")
        raise SystemExit(1) from exc


def _load_legacy_ecc_classes() -> List[type]:
    """Import legacy ECC classes from src/*_ecc.py on demand."""
    from parity_ecc import ParityECC
    from hamming_secded_ecc import HammingSECDEDECC
    from bch_ecc import BCHECC
    from reed_solomon_ecc import ReedSolomonECC
    from crc_ecc import CRCECC
    from golay_ecc import GolayECC
    from repetition_ecc import RepetitionECC
    from ldpc_ecc import LDPCECC
    from turbo_ecc import TurboECC
    from convolutional_ecc import ConvolutionalECC
    from polar_ecc import PolarECC
    from extended_hamming_ecc import ExtendedHammingECC
    from product_code_ecc import ProductCodeECC
    from concatenated_ecc import ConcatenatedECC
    from reed_muller_ecc import ReedMullerECC
    from fire_code_ecc import FireCodeECC
    from spatially_coupled_ldpc_ecc import SpatiallyCoupledLDPCECC
    from non_binary_ldpc_ecc import NonBinaryLDPCECC
    from raptor_code_ecc import RaptorCodeECC
    from composite_ecc import CompositeECC
    from system_ecc import SystemECC
    from adaptive_ecc import AdaptiveECC
    from three_d_memory_ecc import ThreeDMemoryECC
    from primary_secondary_ecc import PrimarySecondaryECC
    from cyclic_ecc import CyclicECC
    from burst_error_ecc import BurstErrorECC

    return [
        ParityECC, HammingSECDEDECC, RepetitionECC,
        BCHECC, ReedSolomonECC, CRCECC, GolayECC,
        LDPCECC, TurboECC, ConvolutionalECC, PolarECC,
        ExtendedHammingECC, ProductCodeECC, ConcatenatedECC, ReedMullerECC,
        FireCodeECC, SpatiallyCoupledLDPCECC, NonBinaryLDPCECC, RaptorCodeECC,
        CompositeECC, SystemECC,
        AdaptiveECC, ThreeDMemoryECC, PrimarySecondaryECC, CyclicECC, BurstErrorECC,
    ]


def _golden_codec_specs():
    """Return (display_name, codec_cls, total_cw_bits_fn) tuples for the 11 golden software codecs."""
    from bch_codec import BCHCodec
    from convolutional_codec import ConvolutionalCodec
    from cyclic_codec import CyclicCodec
    from fire_code_codec import FireCodeCodec
    from golay_codec import GolayCodec
    from ldpc_codec import LdpcCodec
    from polar_codec import PolarCodec
    from product_code_codec import ProductCodeCodec
    from reed_muller_codec import ReedMullerCodec
    from rs_codec import RSCodec
    from turbo_codec import TurboCodec

    return [
        ("BCH", BCHCodec, lambda c: c.n),
        ("Reed-Solomon", RSCodec, lambda c: c.n * 8),
        ("Golay(23,12)", GolayCodec, lambda c: c.n),
        ("Polar(2W,W)", PolarCodec, lambda c: c.n),
        ("Turbo(1+D+D^2)", TurboCodec, lambda c: c.n),
        ("LDPC(Rate-1/2)", LdpcCodec, lambda c: c.n),
        ("Reed-Muller", ReedMullerCodec, lambda c: c.n),
        ("Fire Code", FireCodeCodec, lambda c: c.n),
        ("Cyclic Code", CyclicCodec, lambda c: c.n),
        ("Convolutional", ConvolutionalCodec, lambda c: c.n),
        ("Product Code", ProductCodeCodec, lambda c: c.n),
    ]


def run_quick_test(run_oracles: bool = False) -> int:
    """Verify repaired_golden inventory, golden software codec round-trips, and optional pytest oracles."""
    print("===== CORE-CC Golden Track Quick Verification =====")
    verilator = shutil.which("verilator")
    print(f"Python interpreter : {sys.executable} ({sys.version.split()[0]})")
    print(f"Verilator on PATH  : {verilator or 'NOT FOUND'}")

    expected_classes = {
        "Parity": ["parity_ecc.v"],
        "Hamming SEC": ["hamming_sec_ecc.v"],
        "Extended Hamming SECDED": ["extended_hamming_secded_ecc.v"],
        "CRC-8 (serial + comb)": ["crc_ecc.v"] + [f"generated/crc_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Repetition": ["repetition_ecc.v"],
        "BCH": ["bch_ecc.v"] + [f"generated/bch_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Reed-Solomon": [f"generated/reed_solomon_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Golay(23,12)": ["golay_ecc.v"] + [f"generated/golay_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Polar(2W,W)": ["polar_ecc.v"] + [f"generated/polar_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Turbo(1+D+D^2)": ["turbo_ecc.v"] + [f"generated/turbo_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "LDPC(Rate-1/2)": ["ldpc_ecc.v"] + [f"generated/ldpc_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Reed-Muller": ["reed_muller_ecc.v"] + [f"generated/reed_muller_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Fire Code": ["fire_code_ecc.v"] + [f"generated/fire_code_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Cyclic Code": ["cyclic_ecc.v"] + [f"generated/cyclic_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Convolutional": ["convolutional_ecc.v"] + [f"generated/convolutional_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
        "Product Code": ["product_code_ecc.v"] + [f"generated/product_code_ecc_w{w}.v" for w in (4, 8, 16, 32, 64, 128)],
    }
    golden_dir = REPO_ROOT / "verilogs" / "repaired_golden"
    missing = [
        f"{cls_name}:{rel}"
        for cls_name, rels in expected_classes.items()
        for rel in rels
        if not (golden_dir / rel).exists()
    ]
    present_classes = sum(
        1 for rels in expected_classes.values() if all((golden_dir / rel).exists() for rel in rels)
    )
    print(f"Golden RTL classes : {present_classes}/{len(expected_classes)} complete in verilogs/repaired_golden/")
    if missing:
        print(f"Missing golden RTL : {missing[:5]}{' ...' if len(missing) > 5 else ''}")
        return 1

    print("\nRunning deterministic codec smoke checks (w8 & w16 clean + 1-bit flip)...")
    rng = random.Random(2026)
    failures = 0
    for name, cls, cw_bits_fn in _golden_codec_specs():
        for w in (8, 16):
            codec = cls.for_width(w)
            mask = (1 << w) - 1
            cw_bits = cw_bits_fn(codec)
            for trial in range(8):
                msg = rng.getrandbits(w) & mask
                cw = codec.encode(msg)
                dec_clean, det0, cor0 = codec.decode(cw)
                if dec_clean != msg or det0 != 0 or cor0 != 0:
                    print(f"  FAIL clean {name} w{w} trial={trial}: dec={dec_clean:#x} msg={msg:#x} det={det0} cor={cor0}")
                    failures += 1
                    break
                flipped = cw ^ (1 << (trial % cw_bits))
                dec_err, det1, cor1 = codec.decode(flipped)
                if dec_err != msg or det1 != 1 or cor1 != 1:
                    print(f"  FAIL 1-bit {name} w{w} trial={trial}: dec={dec_err:#x} msg={msg:#x} det={det1} cor={cor1}")
                    failures += 1
                    break
            else:
                print(f"  PASS {name:16s} w{w:<3d} (n_bits={cw_bits})")

    if run_oracles and (REPO_ROOT / "scripts" / "validate_oracles.py").exists():
        print("\nRunning independent oracle suite (scripts/validate_oracles.py)...")
        proc = subprocess.run(
            [sys.executable, "-m", "pytest", "-q", str(REPO_ROOT / "scripts" / "validate_oracles.py")],
            cwd=str(REPO_ROOT),
            check=False,
        )
        if proc.returncode != 0:
            failures += 1
    elif not run_oracles:
        print("\nNote: full JSONL pytest oracle suite skipped in fast quick-test; run --oracles or --quick-test --with-oracles for all 13 tests.")

    print(f"\nQuick verification status: {'PASS' if failures == 0 else f'FAIL ({failures} failures)'}")
    return 0 if failures == 0 else 1


def run_performance_test(output_dir: str = "results", trials: int = 100) -> int:
    """Measure deterministic software encode/decode throughput across the 11 golden codecs."""
    print("===== CORE-CC Golden Software Codec Performance Benchmark =====")
    out_path = Path(output_dir)
    out_path.mkdir(parents=True, exist_ok=True)
    rng = random.Random(42)
    rows: List[Dict[str, Any]] = []

    header = f"{'Codec':16s} {'W':>3s} {'Rate':>6s} {'Enc(us)':>9s} {'Dec(us)':>9s} {'Clean':>7s} {'1-bit':>7s}"
    print(header)
    print("-" * len(header))

    for name, cls, cw_bits_fn in _golden_codec_specs():
        for w in (8, 16, 32):
            codec = cls.for_width(w)
            cw_bits = cw_bits_fn(codec)
            mask = (1 << w) - 1
            msgs = [rng.getrandbits(w) & mask for _ in range(trials)]

            t0 = time.perf_counter()
            codewords = [codec.encode(m) for m in msgs]
            t1 = time.perf_counter()
            enc_us = (t1 - t0) * 1e6 / trials

            clean_ok = sum(1 for m, cw in zip(msgs, codewords) if codec.decode(cw)[0] == m)

            corrupted = [cw ^ (1 << (i % cw_bits)) for i, cw in enumerate(codewords)]
            t2 = time.perf_counter()
            err1_decoded = [codec.decode(cw) for cw in corrupted]
            t3 = time.perf_counter()
            dec_us = (t3 - t2) * 1e6 / trials
            err1_ok = sum(1 for m, (d, _, _) in zip(msgs, err1_decoded) if d == m)

            rate = round(w / cw_bits, 4)
            rows.append({
                "codec": name,
                "width": w,
                "codeword_bits": cw_bits,
                "code_rate": rate,
                "trials": trials,
                "encode_us": round(enc_us, 2),
                "decode_us": round(dec_us, 2),
                "clean_pass": f"{clean_ok}/{trials}",
                "err1_pass": f"{err1_ok}/{trials}",
            })
            print(
                f"{name:16s} {w:3d} {rate:6.3f} {enc_us:9.2f} {dec_us:9.2f} "
                f"{clean_ok:>3d}/{trials:<3d} {err1_ok:>3d}/{trials:<3d}"
            )

    csv_path = out_path / "golden_codec_performance.csv"
    with csv_path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)

    json_path = out_path / "golden_codec_performance.json"
    with json_path.open("w", encoding="utf-8") as fh:
        json.dump(rows, fh, indent=2)

    print(f"\nSaved golden codec performance results to {csv_path} and {json_path}")
    return 0


def run_golden_verification(skip_oracle: bool = False, keep_builds: bool = False) -> int:
    """Run the 110-suite repaired_golden Verilator regression, oracle checks, and signoff export."""
    print("===== CORE-CC Repaired Golden Regression & Oracle Suite =====")
    rc = subprocess.run(
        ["bash", str(REPO_ROOT / "testbenches" / "run_univ_golden_all.sh")],
        cwd=str(REPO_ROOT),
        check=False,
    ).returncode
    if rc != 0:
        return rc

    if not skip_oracle:
        rc = subprocess.run(
            [sys.executable, "-m", "pytest", "-q", str(REPO_ROOT / "scripts" / "validate_oracles.py")],
            cwd=str(REPO_ROOT),
            check=False,
        ).returncode
        if rc != 0:
            return rc

    rc = subprocess.run(
        [sys.executable, str(REPO_ROOT / "scripts" / "export_golden_signoff_matrix.py")],
        cwd=str(REPO_ROOT),
        check=False,
    ).returncode
    if rc != 0:
        return rc

    if not keep_builds:
        subprocess.run(
            ["bash", str(REPO_ROOT / "scripts" / "clean_verilator_builds.sh")],
            cwd=str(REPO_ROOT),
            check=False,
        )
    return 0


def get_optimal_workers() -> int:
    """
    Determine optimal number of workers based on system resources.
    
    Returns:
        Optimal number of workers
    """
    cpu_count = multiprocessing.cpu_count()
    memory_gb = psutil.virtual_memory().total / (1024**3)
    
    # Conservative approach: use 75% of CPU cores, but not more than memory allows
    optimal_workers = min(
        max(1, int(cpu_count * 0.75)),
        max(1, int(memory_gb * 2))  # Assume ~2GB per worker
    )
    
    return optimal_workers

def run_benchmarks(
    output_dir: str = "results",
    use_processes: bool = False,
    max_workers: Optional[int] = None,
    overwrite: bool = False,
    config: Optional[Any] = None
) -> List[Any]:
    """
    Run comprehensive ECC benchmarking with enhanced parallel processing.
    
    Args:
        output_dir: Directory to store results
        use_processes: Use ProcessPoolExecutor instead of ThreadPoolExecutor
        max_workers: Maximum number of worker processes/threads
        overwrite: Whether to overwrite existing benchmark results
        config: Custom benchmark configuration (optional)
        
    Returns:
        List of benchmark results
    """
    deps = _load_legacy_benchmark_deps()
    BenchmarkConfig = deps["BenchmarkConfig"]
    ECCBenchmarkSuite = deps["ECCBenchmarkSuite"]
    save_benchmark_results = deps["save_benchmark_results"]

    # Create output directory
    Path(output_dir).mkdir(exist_ok=True)
    
    # Auto-detect optimal worker count if not specified
    if max_workers is None:
        max_workers = get_optimal_workers()
    
    # Print system information
    cpu_count = multiprocessing.cpu_count()
    memory_gb = psutil.virtual_memory().total / (1024**3)
    print(f"Auto-detected optimal workers: {max_workers}")
    print(f"System: {cpu_count} CPU cores, {memory_gb:.1f} GB RAM")
    print(f"Parallel mode: {'Processes' if use_processes else 'Threads'}")
    
    # Configure benchmark suite
    if config is None:
        # Legacy configuration covering the 26 root ECC classes
        config = BenchmarkConfig(
            ecc_types=_load_legacy_ecc_classes(),
            word_lengths=[4, 8, 16, 32, 64, 128],
            error_patterns=['single', 'double', 'burst', 'random'],
            trials_per_config=1000,
            max_workers=max_workers,
            burst_length=3,
            random_error_prob=0.1
        )
    
    suite = ECCBenchmarkSuite(config)
    suite._run_benchmarks_with_processes = use_processes
    suite._use_chunked_processing = False  # Can be enabled for memory-constrained systems
    suite.set_overwrite_existing(overwrite)
    
    # Run benchmarks
    results = suite.run_benchmarks()
    
    # Save results
    save_benchmark_results(results, output_dir)
    
    return results


def run_hardware_verification(output_dir: str = "results") -> bool:
    """
    Run hardware verification on the root verilogs/ suite.
    
    Args:
        output_dir: Output directory for results
        
    Returns:
        True if verification completed successfully
    """
    from hardware_verification import HardwareVerifier

    print("=" * 60)
    print("HARDWARE VERIFICATION")
    print("=" * 60)
    
    try:
        verifier = HardwareVerifier(results_dir=output_dir)
        results = verifier.verify_all_hardware()
        verifier.save_verification_results(results)
        
        print(f"\nHardware verification completed!")
        print(f"Results saved to: {output_dir}")
        print(f"Overall status: {results.overall_status}")
        
        return True
        
    except Exception as e:
        print(f"Error during hardware verification: {e}")
        return False


def run_analysis(output_dir: str = "results", use_cache: bool = True) -> bool:
    """
    Run ECC analysis on benchmark results.
    
    Args:
        output_dir: Output directory for results
        
    Returns:
        True if analysis completed successfully
    """
    deps = _load_legacy_benchmark_deps()
    ECCAnalyzer = deps["ECCAnalyzer"]
    load_benchmark_results = deps["load_benchmark_results"]

    print("=" * 60)
    print("ECC ANALYSIS")
    print("=" * 60)
    
    try:
        # Load benchmark results
        results = load_benchmark_results(output_dir)
        
        if not results:
            print("No benchmark results found. Please run benchmarks first.")
            return False
        
        # Run analysis
        analyzer = ECCAnalyzer(results)
        analysis_result = analyzer.run_complete_analysis(use_cache=use_cache)
        
        print(f"\nAnalysis completed successfully!")
        print(f"ECC types analyzed: {len(analysis_result.metrics_summary)}")
        print(f"Visualizations saved to: {output_dir}")
        
        return True
        
    except Exception as e:
        print(f"Error during analysis: {e}")
        return False


def generate_report(output_dir: str = "results", use_cache: bool = True) -> bool:
    """
    Generate comprehensive ECC analysis report.
    
    Args:
        output_dir: Output directory for results
        
    Returns:
        True if report generation completed successfully
    """
    deps = _load_legacy_benchmark_deps()
    ECCReportGenerator = deps["ECCReportGenerator"]

    print("=" * 60)
    print("REPORT GENERATION")
    print("=" * 60)
    
    try:
        generator = ECCReportGenerator(results_dir=output_dir, use_cache=use_cache)
        generator.save_report()
        
        print(f"\nReport generation completed successfully!")
        print(f"Report saved to: {output_dir}/ecc_analysis_report.md")
        
        return True
        
    except Exception as e:
        import traceback
        traceback.print_exc()
        print(f"Error during report generation: {e}")
        print("Report generation failed!")
        sys.exit(1)


def load_custom_config(config_file: str) -> Optional[Any]:
    """
    Load custom benchmark configuration from file.
    
    Args:
        config_file: Path to configuration file
        
    Returns:
        Benchmark configuration or None if loading failed
    """
    try:
        import json
        with open(config_file, 'r') as f:
            data = json.load(f)
        
        # Import ECC types dynamically
        from base_ecc import ECCBase
        ecc_types = []
        
        for ecc_name in data.get('ecc_types', []):
            try:
                # Try to import the ECC class
                # Map class names to module names
                module_mapping = {
                    'ParityECC': 'parity_ecc',
                    'HammingSECDEDECC': 'hamming_secded_ecc',
                    'BCHECC': 'bch_ecc',
                    'ReedSolomonECC': 'reed_solomon_ecc',
                    'CRCECC': 'crc_ecc',
                    'GolayECC': 'golay_ecc',
                    'PolarECC': 'polar_ecc',
                    'RepetitionECC': 'repetition_ecc',
                    'LDPCECC': 'ldpc_ecc',
                    'TurboECC': 'turbo_ecc',
                    'ConvolutionalECC': 'convolutional_ecc',
                    'ExtendedHammingECC': 'extended_hamming_ecc',
                    'ProductCodeECC': 'product_code_ecc',
                    'ConcatenatedECC': 'concatenated_ecc',
                    'ReedMullerECC': 'reed_muller_ecc',
                    'FireCodeECC': 'fire_code_ecc',
                    'SpatiallyCoupledLDPCECC': 'spatially_coupled_ldpc_ecc',
                    'NonBinaryLDPCECC': 'non_binary_ldpc_ecc',
                    'RaptorCodeECC': 'raptor_code_ecc',
                    'CompositeECC': 'composite_ecc',
                    'BurstErrorECC': 'burst_error_ecc',
                    'SystemECC': 'system_ecc',
                    'AdaptiveECC': 'adaptive_ecc',
                    'ThreeDMemoryECC': 'three_d_memory_ecc',
                    'PrimarySecondaryECC': 'primary_secondary_ecc',
                    'CyclicECC': 'cyclic_ecc'
                }
                
                module_name = module_mapping.get(ecc_name, f"{ecc_name.lower()}_ecc")
                class_name = ecc_name
                
                module = __import__(module_name, fromlist=[class_name])
                ecc_class = getattr(module, class_name)
                
                ecc_types.append(ecc_class)
            except (ImportError, AttributeError) as e:
                print(f"Warning: Could not import {ecc_name}: {e}")

        deps = _load_legacy_benchmark_deps()
        BenchmarkConfig = deps["BenchmarkConfig"]
        return BenchmarkConfig(
            ecc_types=ecc_types,
            word_lengths=data.get('word_lengths', [4, 8, 16, 32]),
            error_patterns=data.get('error_patterns', ['single', 'double', 'burst', 'random']),
            trials_per_config=data.get('trials_per_config', 10000),
            burst_length=data.get('burst_length', 3),
            random_error_prob=data.get('random_error_prob', 0.01),
            measure_timing=data.get('measure_timing', True),
            max_workers=data.get('max_workers', 4)
        )
        
    except Exception as e:
        print(f"Error loading custom configuration: {e}")
        return None


def main():
    """Main entry point for the ECC analysis framework."""
    parser = argparse.ArgumentParser(
        description="CORE-CC ECC Orchestrator",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  /usr/bin/python3 src/run_analysis.py --golden          # Run verified 110-suite golden RTL + oracle regression
  /usr/bin/python3 src/run_analysis.py --quick-test      # Run golden RTL inventory + 11-codec smoke tests
  /usr/bin/python3 src/run_analysis.py --performance-test # Benchmark golden software codecs (w8, w16, w32)
  /usr/bin/python3 src/run_analysis.py --hardware-only   # Run legacy Verilator/Yosys verification on root verilogs/
  /usr/bin/python3 src/run_analysis.py --benchmark-only  # Run legacy Python ECC benchmarks (requires pandas)
  /usr/bin/python3 src/run_analysis.py --report-only     # Generate legacy report from existing data
        """
    )

    parser.add_argument('--golden', '--golden-only', action='store_true',
                       help='Run verified 16-class repaired_golden Verilator regression, oracle checks, and signoff export')
    parser.add_argument('--skip-oracle', action='store_true',
                       help='Skip pytest scripts/validate_oracles.py during --golden')
    parser.add_argument('--with-oracles', action='store_true',
                       help='Also run full pytest scripts/validate_oracles.py (~3 min) during --quick-test')
    parser.add_argument('--keep-builds', action='store_true',
                       help='Keep testbenches/obj_dir* build folders after --golden')
    parser.add_argument('--full', action='store_true',
                       help='Run legacy complete pipeline: benchmark -> hardware -> analysis -> report')
    parser.add_argument('--quick-test', action='store_true',
                       help='Run golden RTL inventory checks and 11-codec deterministic smoke tests')
    parser.add_argument('--performance-test', action='store_true',
                       help='Benchmark golden Python codecs across w8, w16, and w32')
    parser.add_argument('--benchmark-only', action='store_true',
                       help='Run only benchmarking (skip hardware verification, analysis, and report generation)')
    parser.add_argument('--analysis-only', action='store_true',
                       help='Run only analysis (skip benchmarking and hardware verification)')
    parser.add_argument('--report-only', action='store_true',
                       help='Run only report generation (skip benchmarking, hardware verification, and analysis)')
    parser.add_argument('--hardware-only', action='store_true',
                       help='Run only hardware synthesis and verification')
    parser.add_argument('--skip-benchmark', action='store_true',
                       help='Skip benchmarking step')
    parser.add_argument('--skip-hardware', action='store_true',
                       help='Skip hardware verification step')
    parser.add_argument('--skip-analysis', action='store_true',
                       help='Skip analysis step')
    parser.add_argument('--skip-report', action='store_true',
                       help='Skip report generation step')
    parser.add_argument('--overwrite', action='store_true',
                       help='Overwrite existing benchmark results (default: skip existing)')
    parser.add_argument('--config', type=str,
                       help='Path to custom benchmark configuration file')
    parser.add_argument('--output', type=str, default='results',
                       help='Output directory for results (default: results)')
    parser.add_argument('--use-processes', action='store_true',
                       help='Use ProcessPoolExecutor instead of ThreadPoolExecutor for true parallelism')
    parser.add_argument('--workers', type=int,
                       help='Number of workers (auto-detect if not specified)')
    parser.add_argument('--chunked', action='store_true',
                       help='Use chunked processing to manage memory better')
    parser.add_argument('--memory-limit', type=float, default=0.75,
                       help='Memory usage limit as fraction of total RAM (default: 0.75)')
    parser.add_argument('--no-cache', action='store_true',
                       help='Disable usage of cached verification results')
    parser.add_argument('--verbose', '-v', action='store_true',
                       help='Enable verbose output')
    
    args = parser.parse_args()
    
    # Create output directory
    output_dir = Path(args.output)
    output_dir.mkdir(exist_ok=True)
    
    print("ECC Analysis Framework")
    print("====================================")
    print(f"Output directory: {output_dir.absolute()}")
    print()

    if args.golden:
        return run_golden_verification(skip_oracle=args.skip_oracle, keep_builds=args.keep_builds)

    # Handle quick test and performance benchmark modes
    if args.quick_test:
        return run_quick_test(run_oracles=args.with_oracles and not args.skip_oracle)

    if args.performance_test:
        return run_performance_test(output_dir=str(output_dir))

    # Load custom configuration if specified (requires legacy benchmark deps)
    config = None
    if args.config:
        print(f"Loading custom configuration from: {args.config}")
        config = load_custom_config(args.config)
        if config is None:
            print("Failed to load custom configuration. Using default.")
            config = _load_legacy_benchmark_deps()["create_default_config"]()
        
    # Handle --full flag
    if args.full:
        args.skip_benchmark = False
        args.skip_hardware = False
        args.skip_analysis = False
        args.skip_report = False

    success = True
    
    # Handle different execution modes
    if args.benchmark_only:
        results = run_benchmarks(
            str(output_dir), 
            use_processes=args.use_processes,
            max_workers=args.workers,
            overwrite=args.overwrite,
            config=config
        )
        print(f"\nBenchmarking completed successfully!")
        print(f"Results saved to: {output_dir}")
        print(f"Total configurations tested: {len(results)}")
        return 0
    
    if args.analysis_only:
        print("===== Running Analysis Only =====")
        success = run_analysis(str(output_dir), use_cache=not args.no_cache)
        if not success:
            print("Analysis failed!")
            return 1
        print("Analysis completed successfully!")
        return 0
    
    if args.report_only:
        print("===== Running Report Generation Only =====")
        deps = _load_legacy_benchmark_deps()
        generator = deps["ECCReportGenerator"](results_dir=str(output_dir), use_cache=not args.no_cache)
        generator.generate_report()
        generator.save_report()
        print("Report generation completed successfully!")
        return 0

    if args.hardware_only:
        print("===== Running Hardware Verification Only (Legacy Root verilogs/) =====")
        from hardware_verification import HardwareVerifier
        verifier = HardwareVerifier(results_dir=str(output_dir))
        hardware_results = verifier.verify_all_hardware()
        verifier.save_verification_results(hardware_results)
        verifier.create_hardware_visualizations(hardware_results, output_dir=str(output_dir))
        print("Hardware verification completed successfully!")
        return 0
    
    # Step 1: Run benchmarks
    if not args.skip_benchmark:
        results = run_benchmarks(
            str(output_dir),
            use_processes=args.use_processes,
            max_workers=args.workers,
            overwrite=args.overwrite,
            config=config
        )
        print(f"Benchmarking completed: {len(results)} configurations")
    else:
        print("Skipping benchmarks, loading existing results...")
        deps = _load_legacy_benchmark_deps()
        results = deps["load_benchmark_results"](str(output_dir))
        if not results:
            print("No existing benchmark results found!")
            return 1
        
    # Step 2: Run hardware verification
    if not args.skip_hardware:
        success = run_hardware_verification(str(output_dir))
        if not success:
            print("Hardware verification failed, but continuing with analysis...")
    else:
        print("Skipping hardware verification...")
    
    # Step 3: Run analysis
    if not args.skip_analysis:
        success = run_analysis(str(output_dir), use_cache=not args.no_cache)
        if not success:
            print("Analysis failed, but continuing with report generation...")
    else:
        print("Skipping analysis...")
    
    # Step 4: Generate report
    if not args.skip_report:
        success = generate_report(str(output_dir), use_cache=not args.no_cache)
        if not success:
            print("Report generation failed!")
            return 1
    else:
        print("Skipping report generation...")
    
    print("\n" + "=" * 60)
    print("ECC ANALYSIS PIPELINE COMPLETED")
    print("=" * 60)
    print(f"Results available in: {output_dir}")
    print(f"Main report: {output_dir}/ecc_analysis_report.md")
    print(f"Performance charts: {output_dir}/ecc_performance_charts.png")
    
    return 0


if __name__ == "__main__":
    sys.exit(main())