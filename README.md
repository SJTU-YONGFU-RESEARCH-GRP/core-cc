# ECC Analysis Framework

A comprehensive framework for benchmarking, analyzing, and comparing different Error Correction Code (ECC) implementations with support for hardware verification, detailed performance analysis, and parallel processing capabilities.

> **Current Verification Status (Reconciled 2026-12-03):**
> - **Verified Golden RTL (`verilogs/repaired_golden/`):** **16 ECC classes** (**17** RTL implementation groups across widths `4`–`128`: Parity, Hamming SEC, Extended Hamming SECDED, CRC-8 serial & combinational, Repetition `rf=3,4`, BCH, Reed–Solomon, Golay(23,12), Polar(2W,W), Rate-1/3 Turbo(`1+D+D^2`), Rate-1/2 Structured/QC-LDPC, Systematic Reed–Muller `RM(r,m)`, Systematic Cyclic Fire Code `(x^c+1)p(x)`, Shortened Cyclic Code, Rate-1/2 `K=3` `(7,5)_8` Convolutional Viterbi, and 2D `SECDED x SECDED` Product Code) pass all **110** Verilator suites (`bash testbenches/run_univ_golden_all.sh`, `382,209` vector executions across `349,757` unique JSONL records) and **13** independent oracle checks (`pytest scripts/validate_oracles.py`, `98,633` JSONL cross-checks across all `102` datasets). See [`status.md`](status.md) and [`verilogs/repaired_golden/README.md`](verilogs/repaired_golden/README.md).
> - **Unverified / Root `verilogs/` Caution:** The legacy "25+ ECC schemes" tables below reflect the original project inventory before hardware verification. Independent Verilator autopsies ([`results/raw_track_autopsy.csv`](results/raw_track_autopsy.csv) and [`results/remaining_ecc_triage.csv`](results/remaining_ecc_triage.csv)) show `0/60` clean passes in the raw `d96ee52` baseline and mock/loopback/broken implementations across the remaining `10` unpromoted schemes in root `verilogs/`.

## Table of Contents

1. [Quick Start](#quick-start)
   - [1.1 Golden Verification & Basic Usage](#1-golden-verification--basic-usage-recommended)
   - [1.2 Python Framework Usage](#2-python-framework-usage)
   - [1.3 Shell Script Integration](#7-shell-script-integration)
   - [1.4 Concurrent Demo & Quick BCH Check](#6-concurrent-demo--quick-bch-check)

2. [Features](#features)
   - [2.1 Comprehensive Benchmarking & Dual-Track Verification](#-comprehensive-benchmarking--dual-track-verification)
   - [2.2 Supported ECC Types](#-supported-ecc-types)
   - [2.3 Advanced Analysis](#-advanced-analysis)
   - [2.4 Hardware Verification](#-hardware-verification)
   - [2.5 Enhanced Reporting](#-enhanced-reporting)
   - [2.6 Parallel Processing](#-parallel-processing)

3. [Setup & Installation](#setup)
   - [3.1 Linux/macOS](#linuxmacos)
   - [3.2 Windows (with WSL)](#windows-with-wsl)
   - [3.3 Hardware Requirements](#hardware-requirements)

4. [Usage Guide](#usage-guide)
   - [4.1 Execution Modes](#execution-modes)
   - [4.2 Command Line Options](#command-line-options)
   - [4.3 Configuration Options](#configuration-options)
   - [4.4 Custom Configuration](#3-custom-configuration-legacy-benchmark-pipeline)
   - [4.5 Selective Execution](#4-selective-execution)

5. [Advanced Usage](#advanced-usage)
   - [5.1 Comprehensive Shell Script Examples](#comprehensive-shell-script-examples)
   - [5.2 Custom ECC Implementation](#custom-ecc-implementation)
   - [5.3 Custom Analysis](#custom-analysis)
   - [5.4 Batch Processing](#batch-processing)

6. [Output & Results](#output-files)
   - [6.1 Repaired Golden Verification & Triage Outputs](#repaired-golden-verification--triage-outputs-live--current)
   - [6.2 Legacy Framework Outputs](#legacy-framework-outputs-results-may-16-pre-repair-snapshot-unless-regenerated)
   - [6.3 Individual Testbench Execution](#individual-testbench-execution)
   - [6.4 Clarifications](#clarifications-c-testbenches-verilog-sources-and-top-level-modules)

7. [Performance & Metrics](#performance-metrics)
   - [7.1 Primary Metrics](#primary-metrics)
   - [7.2 Timing Metrics](#timing-metrics)
   - [7.3 Hardware Metrics](#hardware-metrics)
   - [7.4 Performance Considerations](#performance-considerations)

8. [Framework Architecture](#framework-architecture)
   - [8.1 Core Modules](#core-modules)
   - [8.2 Data Flow](#data-flow)

9. [Use Cases](#use-cases-by-mode)

10. [Troubleshooting](#troubleshooting)
    - [10.1 Common Issues](#common-issues)
    - [10.2 Verilator Not Found](#verilator-not-found)
    - [10.3 Yosys Not Found](#yosys-not-found)
    - [10.4 Debug Mode](#debug-mode)

11. [Contributing](#contributing)

12. [Results Interpretation](#results-interpretation)

13. [License](#license)

14. [Support](#support)

## Features

### 🚀 **Comprehensive Benchmarking & Dual-Track Verification**
- **16 Verified Golden ECC Classes (`verilogs/repaired_golden/`, 17 RTL groups across widths `4`–`128`)**: Parity, Hamming SEC, Extended Hamming SECDED, CRC-8 (serial & parallel comb), Repetition (`rf=3,4`), BCH, Reed-Solomon, Golay(23,12), Polar(2W,W), Rate-1/3 Turbo(`1+D+D^2`), Rate-1/2 Structured/QC-LDPC, Systematic Reed-Muller `RM(r,m)`, Systematic Cyclic Fire Code `(x^c+1)p(x)`, Shortened Cyclic Code, Rate-1/2 `K=3` `(7,5)_8` Convolutional Viterbi, and 2D `SECDED x SECDED` Product Code
- **10 Unpromoted Legacy Schemes (Root `verilogs/`)**: Audited via Verilator in [`results/remaining_ecc_triage.csv`](results/remaining_ecc_triage.csv) alongside the 9 promoted families
- **Flexible Verification & Benchmarking**: Deterministic C++ `universal_driver.cpp` across 110 Verilator suites (`382,209` executions / `349,757` unique JSONL records), independent Python/mathematical oracle cross-checks (`scripts/validate_oracles.py`), and legacy Python multi-pattern sweeps (`4`–`128` bits)
- **Performance Metrics**: Golden codec encode/decode latency & code rates plus legacy success/correction/detection metrics

### 📋 **Supported ECC Types**

The tables below classify each ECC family by whether it has been promoted to hardware-verified golden RTL (`verilogs/repaired_golden/`) or remains in the unpromoted root `verilogs/` legacy inventory:

#### **Basic ECC Codes**
| ECC Type | Class / RTL | Error Detection | Error Correction | Code Rate | Track Status |
|----------|-------------|----------------|------------------|-----------|--------------|
| **Parity** | `ParityECC` / `parity_ecc.v` | Single-bit errors | None | High | ✅ Verified Golden (`w4`–`w128`) |
| **Hamming SEC** | `hamming_sec_ecc.v` | Single-bit errors | Single-bit errors | Medium | ✅ Verified Golden (`w4`–`w128`) |
| **Extended Hamming SECDED** | `HammingSECDEDECC` / `extended_hamming_secded_ecc.v` | Double-bit errors | Single-bit errors | Medium | ✅ Verified Golden (`w4`–`w128`) |
| **Repetition (`rf=3,4`)** | `RepetitionECC` / `repetition_ecc.v` | Multiple-bit errors | Single-bit (majority) | Low | ✅ Verified Golden (`w4`–`w128`) |

#### **Advanced ECC Codes**
| ECC Type | Class / RTL | Error Detection | Error Correction | Code Rate | Track Status |
|----------|-------------|----------------|------------------|-----------|--------------|
| **BCH** | `BCHECC` / `bch_ecc.v` | Multiple-bit errors | Multiple-bit (`t=1..3+`) | Medium-High | ✅ Verified Golden (`w4`–`w128`, LUT/COMB/FSM) |
| **Reed-Solomon** | `ReedSolomonECC` / `generated/reed_solomon_ecc_w*.v` | Burst / byte errors | Up to `2` bytes (`t=2`) | High | ✅ Verified Golden (`w4`–`w128`) |
| **CRC-8** | `CRCECC` / `crc_ecc.v` & `crc_ecc_w*.v` | Multi-bit (bit-as-byte LFSR) | None (detection only) | Very High | ✅ Verified Golden (`w4`–`w128`, serial & comb) |
| **Golay** | `GolayECC` / `golay_ecc.v` | Multi-bit errors | Up to `3` bits/block (`t=3`) | Medium | ✅ Verified Golden (`w4`–`w128`, Golay(23,12)) |

#### **Modern ECC Codes**
| ECC Type | Class / RTL | Error Detection | Error Correction | Code Rate | Track Status |
|----------|-------------|----------------|------------------|-----------|--------------|
| **LDPC** | `LDPCECC` / `ldpc_ecc.v` | Syndrome parity check | Multi-bit (Layered NMS) | 1/2 | ✅ Verified Golden (`w4`–`w128`) |
| **Turbo** | `TurboECC` / `turbo_ecc.v` | Re-encode mismatch | Multi-bit (Max-Log-MAP) | 1/3 | ✅ Verified Golden (`w4`–`w128`) |
| **Polar** | `PolarECC` / `polar_ecc.v` | Re-encode mismatch | Multi-bit (Min-Sum SC) | 1/2 | ✅ Verified Golden (`w4`–`w128`) |
| **Convolutional** | `ConvolutionalECC` / `convolutional_ecc.v` | `d_min=5` (`(7,5)_8`) | `t=2` / Viterbi ML (`K=3`) | 1/2 | ✅ Verified Golden (`w4`–`w128`) |

#### **Extended & Research ECC Codes**
| ECC Type | Class Name | Target Detection | Target Correction | Track Status |
|----------|------------|------------------|-------------------|--------------|
| **Extended Hamming (root)** | `ExtendedHammingECC` | Triple-bit target | Double-bit target | ⚠️ Legacy root broken (`BUILD_FAIL`); use `extended_hamming_secded_ecc.v` |
| **Product Code** | `ProductCodeECC` / `product_code_ecc.v` | `d_min=16` (`SECDED x SECDED`) | `t=7` (`1..3`-bit + `2x2` rect) | ✅ Verified Golden (`w4`–`w128`) |
| **Concatenated** | `ConcatenatedECC` | Multiple-bit | Multiple-bit | ⚠️ Legacy / Unpromoted (root `verilogs/`) |
| **Reed-Muller** | `ReedMullerECC` / `reed_muller_ecc.v` | Re-encode mismatch | Up to `t=1..7` (`RM(r,m)`) | ✅ Verified Golden (`w4`–`w128`) |
| **Fire Code** | `FireCodeECC` / `fire_code_ecc.v` | Multi-bit (`d_min>=4`) | Contiguous bursts (`b=2..3`) | ✅ Verified Golden (`w4`–`w128`) |
| **Shortened Cyclic** | `CyclicECC` / `cyclic_ecc.v` | `d_min=3..6` (`CRC-8/16/32C`) | `1` bit (`w4,w8`) / `2` bits (`w16`–`w128`) | ✅ Verified Golden (`w4`–`w128`) |
| **Spatially-Coupled LDPC** | `SpatiallyCoupledLDPCECC` | Multiple-bit | Multiple-bit | ⚠️ Legacy / Unpromoted (root `verilogs/`) |
| **Non-Binary LDPC** | `NonBinaryLDPCECC` | Multiple-bit | Multiple-bit | ⚠️ Legacy / Unpromoted (root `verilogs/`) |
| **Raptor Code** | `RaptorCodeECC` | Multiple-bit | Multiple-bit | ⚠️ Legacy / Unpromoted (root `verilogs/`) |

#### **Specialized Legacy Root Schemes**
| ECC Type | Class Name | Root Triage Outcome | Track Status |
|----------|------------|---------------------|--------------|
| **Adaptive ECC** | `AdaptiveECC` | Wraps SEC-only `hamming_secded_ecc.v` | ⚠️ Legacy / Unpromoted |
| **Burst Error ECC** | `BurstErrorECC` | Broken decoder/algebra at w8 | ⚠️ Legacy / Unpromoted |
| **Three-D Memory ECC** | `ThreeDMemoryECC` | Broken decoder/algebra at w8 | ⚠️ Legacy / Unpromoted |
| **Primary-Secondary ECC** | `PrimarySecondaryECC` | Detection-only stub at w8 | ⚠️ Legacy / Unpromoted |
| **Cyclic ECC** | `CyclicECC` (`cyclic_ecc.v`) | `d_min=3..6` Meggitt `1/2`-bit trap | ✅ Verified Golden (`w4`–`w128`) |
| **System ECC** | `SystemECC` | Wraps SEC-only `hamming_secded_ecc.v` | ⚠️ Legacy / Unpromoted |
| **Composite ECC** | `CompositeECC` | Broken flag semantics at w8 | ⚠️ Legacy / Unpromoted |

#### **ECC Characteristics Comparison**

| Characteristic | Parity | Hamming | BCH | Reed-Solomon | LDPC | Turbo | Polar |
|----------------|--------|---------|-----|--------------|------|-------|-------|
| **Complexity** | Very Low | Low | Medium | Medium | High | High | Very High |
| **Latency** | Very Low | Low | Medium | Medium | High | High | Very High |
| **Power Efficiency** | Very High | High | Medium | Medium | Low | Low | Very Low |
| **Hardware Cost** | Very Low | Low | Medium | Medium | High | High | Very High |
| **Error Correction** | None | Single-bit | Multi-bit | Burst | Multi-bit | Multi-bit | Multi-bit |
| **Best Error Pattern** | Single | Single | Random | Burst | Random | Random | Random |

#### **Theoretical / Legacy Error Pattern Targets**

> Note: This table lists intended algorithmic capabilities from the original Python simulation inventory. For hardware-verified RTL behavior (including width-dependent limits such as `SECDED` overall-parity behavior and `CRC-8` detection-only semantics), see [`results/golden_signoff_matrix.md`](results/golden_signoff_matrix.md), [`status.md`](status.md), and [`results/remaining_ecc_triage.csv`](results/remaining_ecc_triage.csv).

| ECC Type | Single-Bit | Double-Bit | Burst Errors | Random Errors |
|----------|------------|------------|--------------|---------------|
| **Parity** | ✅ Detect | ❌ | ❌ | ❌ |
| **Repetition** | ✅ Correct | ✅ Detect | ❌ | ❌ |
| **Hamming SECDED** | ✅ Correct | ✅ Detect | ❌ | ❌ |
| **BCH** | ✅ Correct | ✅ Correct | ✅ Detect | ✅ Correct |
| **Reed-Solomon** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **CRC** | ✅ Detect | ✅ Detect | ✅ Detect | ✅ Detect |
| **Golay** | ✅ Correct | ✅ Correct | ✅ Detect | ✅ Correct |
| **LDPC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Turbo** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Convolutional** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Polar** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Extended Hamming** | ✅ Correct | ✅ Correct | ✅ Detect | ✅ Correct |
| **Product Code** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Concatenated** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Reed-Muller** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Fire Code** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Spatially-Coupled LDPC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Non-Binary LDPC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Raptor Code** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Adaptive ECC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Burst Error ECC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Three-D Memory ECC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Primary-Secondary ECC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Cyclic ECC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **System ECC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |
| **Composite ECC** | ✅ Correct | ✅ Correct | ✅ Correct | ✅ Correct |

#### **Performance Trade-offs**

| ECC Type | Speed | Reliability | Efficiency | Implementation |
|----------|-------|-------------|------------|----------------|
| **Parity** | ⭐⭐⭐⭐⭐ | ⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Repetition** | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Hamming** | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| **BCH** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Reed-Solomon** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| **CRC** | ⭐⭐⭐⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Golay** | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **LDPC** | ⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐ |
| **Turbo** | ⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐ |
| **Convolutional** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Polar** | ⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐ |
| **Adaptive** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Burst Error** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Three-D Memory** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Primary-Secondary** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Cyclic** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **System** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Composite** | ⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |

#### **Application Recommendations**

| Application Domain | Recommended ECC | Reasoning |
|-------------------|-----------------|-----------|
| **Memory Systems** | Hamming SECDED | Good balance of reliability and complexity |
| **Storage Systems** | BCH, Reed-Solomon | Excellent burst error handling |
| **Communication** | LDPC, Turbo, Polar | Near-optimal performance for noisy channels |
| **Embedded Systems** | Parity, CRC | Low complexity, high efficiency |
| **High-Reliability** | Golay, LDPC | Maximum error correction capability |
| **High-Speed** | Parity, CRC | Minimal latency and overhead |
| **Wireless** | Convolutional, Turbo | Excellent for fading channels |
| **5G/6G** | Polar | Capacity-achieving codes |
| **Data Integrity** | CRC | Fast detection with minimal overhead |
| **Aerospace** | Golay, Reed-Solomon | High reliability requirements |
| **Adaptive Systems** | Adaptive ECC | Dynamic error correction |
| **Burst Error Channels** | Burst Error ECC | Specialized burst handling |
| **3D Memory** | Three-D Memory ECC | Optimized for 3D architectures |
| **Multi-Level Protection** | Primary-Secondary ECC | Layered error correction |
| **System-Level** | System ECC | Comprehensive system protection |
| **Composite Applications** | Composite ECC | Multiple protection schemes |

#### **Memory Technology ECC Comparison**

##### **DDR Generations ECC Evolution**

| DDR Generation | Primary ECC | Secondary ECC | Error Correction Rate | Bandwidth | Use Case |
|----------------|-------------|---------------|---------------------|-----------|----------|
| **DDR1 (2000-2003)** | Parity | None | ~93% | 2.1 GB/s | Basic computing |
| **DDR2 (2003-2007)** | Hamming SECDED | None | ~94-99% | 8.5 GB/s | Server/workstation |
| **DDR3 (2007-2014)** | Enhanced Hamming | CRC | ~99-100% | 17 GB/s | High-performance |
| **DDR4 (2014-2020)** | Advanced Hamming | CRC + Parity | ~99-100% | 25.6 GB/s | Modern computing |
| **DDR5 (2020-Present)** | On-Die ECC | System Hamming | >99.5% | 51.2 GB/s | Next-gen systems |

##### **HBM (High Bandwidth Memory) ECC Characteristics**

| HBM Generation | Primary ECC | Secondary ECC | Error Correction Rate | Bandwidth | Use Case |
|----------------|-------------|---------------|---------------------|-----------|----------|
| **HBM1 (2015)** | On-Die ECC | System Hamming | ~99.5% | 128 GB/s | Graphics/AI |
| **HBM2 (2016)** | Enhanced On-Die | Advanced Hamming | ~99.7% | 256 GB/s | HPC/AI |
| **HBM2E (2018)** | Multi-Layer ECC | BCH ECC | ~99.8% | 307 GB/s | AI/ML workloads |
| **HBM3 (2022)** | Composite ECC | LDPC | ~99.9% | 819 GB/s | AI/ML workloads |
| **HBM3E (2024)** | Advanced Composite | Polar | >99.95% | 1.2 TB/s | Next-gen AI |

##### **HBM vs DDR ECC Architecture**

**HBM Multi-Layer ECC Design:**
```
┌─────────────────────────────────────┐
│           HBM Stack                │
├─────────────────────────────────────┤
│  On-Die ECC (Internal)             │
│  - Single-bit error correction     │
│  - Fast local correction           │
├─────────────────────────────────────┤
│  System ECC (External)             │
│  - Multi-bit error correction      │
│  - Advanced codes (LDPC/Polar)     │
├─────────────────────────────────────┤
│  Interface ECC (I/O)               │
│  - Transmission error correction    │
│  - CRC for data integrity          │
└─────────────────────────────────────┘
```

**Key HBM ECC Advantages:**
- **On-Die ECC**: Ultra-low latency error correction within memory chips
- **Multi-Layer Protection**: Multiple ECC layers for maximum reliability
- **Advanced Error Correction**: LDPC and Polar codes for near-optimal performance
- **Bandwidth Efficiency**: Minimal impact on memory bandwidth
- **Power Efficiency**: Optimized for high-performance computing

**HBM vs DDR ECC Comparison:**

| Aspect | DDR ECC | HBM ECC |
|--------|---------|---------|
| **Complexity** | Medium | High |
| **Latency** | Low | Ultra-low |
| **Bandwidth Impact** | Moderate | Minimal |
| **Error Correction** | Single-bit | Multi-bit |
| **Power Efficiency** | Good | Excellent |
| **Cost** | Lower | Higher |
| **Use Case** | General computing | AI/ML/HPC |
| **Error Correction Rate** | 94-100% | 99.5-99.95% |
| **Bandwidth** | 2.1-51.2 GB/s | 128-1200 GB/s |

##### **Future Memory ECC Trends**

1. **AI-Optimized ECC**: Specialized codes for AI/ML workloads
2. **Adaptive ECC**: Dynamic ECC selection based on error patterns
3. **Quantum-Resistant ECC**: Preparing for quantum computing era
4. **Neuromorphic ECC**: Brain-inspired error correction algorithms
5. **3D Memory ECC**: Specialized codes for stacked memory architectures

### 📊 **Advanced Analysis**
- **Statistical Analysis**: Performance rankings, trend analysis, statistical significance testing
- **Visualization**: Comprehensive charts and heatmaps showing performance across different configurations
- **Scenario-based Recommendations**: Best ECC for different use cases (high reliability, high efficiency, high speed, etc.)

### 🔧 **Hardware Verification**
- **Golden Verilator Regression**: C++ `universal_driver.cpp` across **92** repaired golden suites (`testbenches/run_univ_golden_all.sh`)
- **Dual-Track & Triage Audits**: Automated comparison (`scripts/compare_dual_track.sh`, `scripts/audit_raw_track.py`, `scripts/triage_remaining_eccs.py`) separating verified `repaired_golden/` RTL from raw/unpromoted root `verilogs/`
- **Optional Synthesis Support**: Yosys integration for generic area cell counts when `yosys` is available on `PATH` (skipped cleanly when absent)

### 📈 **Enhanced Reporting**
- **Data-Driven Reports**: Reports based on actual benchmark results
- **Conditional Sections**: Only includes sections when data is available
- **Multiple Formats**: JSON, CSV, and Markdown outputs

### ⚡ **Parallel Processing**
- **Threading**: I/O-bound operations with shared memory
- **Multiprocessing**: CPU-intensive operations with true parallelism
- **Chunked Processing**: Memory-efficient processing for large datasets
- **Auto-detection**: Optimal worker count based on system resources

## Quick Start

### 1. Golden Verification & Basic Usage (Recommended)

Run the verified 16-class / 110-suite `repaired_golden/` hardware regression and oracle suite:

```bash
# Default mode: run 110 golden Verilator suites, 13 oracle pytest checks, signoff export & cleanup
./run_all.sh

# Equivalent explicit golden mode (skipping pytest oracle check if desired)
./run_all.sh --golden
./run_all.sh --golden --skip-oracle

# Fast golden RTL inventory + 11-codec smoke verification (~1s; add --with-oracles for pytest)
./run_all.sh --quick-test

# Measure deterministic encode/decode latency across the 11 golden Python codecs
./run_all.sh --performance-test

# Refresh raw-track autopsy, 19-scheme root triage CSV, and dual-track comparison
./run_all.sh --triage
```

### 2. Python Framework Usage

You can invoke the golden verification tools or legacy orchestrator directly with `/usr/bin/python3` (avoiding EDA tool wrappers on `PATH`):

```bash
# Run all 110 golden RTL simulations directly
bash testbenches/run_univ_golden_all.sh

# Run independent mathematical oracle cross-checks (13 pytest tests, 98,633 JSONL checks)
/usr/bin/python3 -m pytest -q scripts/validate_oracles.py

# Regenerate signoff matrix and root-track triage cross-reference CSVs
/usr/bin/python3 scripts/export_golden_signoff_matrix.py
/usr/bin/python3 scripts/triage_remaining_eccs.py --golden-sync-only

# Clean temporary Verilator build artifacts (testbenches/obj_dir*)
bash scripts/clean_verilator_builds.sh

# Or drive any mode through the Python orchestrator from repo root
/usr/bin/python3 src/run_analysis.py --quick-test
```

### 3. Custom Configuration (Legacy Benchmark Pipeline)

When optional `pandas`, `seaborn`, `matplotlib`, and `scipy` packages are installed, create a custom JSON config file (e.g. `my_config.json`):

```json
{
  "ecc_types": ["ParityECC", "HammingSECDEDECC", "BCHECC"],
  "word_lengths": [8, 16],
  "error_patterns": ["single", "double"],
  "trials_per_config": 1000
}
```

Run with custom configuration:

```bash
./run_all.sh -m benchmark --config my_config.json
```

### 4. Selective Execution

Run individual stages via `src/run_analysis.py`:

```bash
# Golden track (110 Verilator suites + oracles + signoff matrix)
/usr/bin/python3 src/run_analysis.py --golden

# Golden codec smoke tests & independent oracle validation
/usr/bin/python3 src/run_analysis.py --quick-test

# Golden software codec throughput/latency benchmark
/usr/bin/python3 src/run_analysis.py --performance-test

# Legacy hardware audit on root verilogs/ (requires Verilator; Yosys optional)
/usr/bin/python3 src/run_analysis.py --hardware-only

# Legacy Python simulation / report stages (requires pandas, matplotlib, seaborn)
/usr/bin/python3 src/run_analysis.py --benchmark-only
/usr/bin/python3 src/run_analysis.py --report-only
/usr/bin/python3 src/run_analysis.py --skip-hardware
```

### 5. Parallel Processing Options

The legacy Python benchmark runner supports thread/process pools:

```bash
# Use ProcessPoolExecutor for CPU-intensive legacy Python benchmarks
./run_all.sh -m benchmark --parallel --workers 8

# Or pass flags directly to src/run_analysis.py
/usr/bin/python3 src/run_analysis.py --benchmark-only --use-processes --workers 8
```

### 6. Concurrent Demo & Quick BCH Check

```bash
# Fast BCH oracle self-test across w4..w32
(cd src && /usr/bin/python3 test_bch_quick.py)

# Concurrent execution demonstration (requires benchmark packages)
(cd src && /usr/bin/python3 concurrent_demo.py)
```

### 7. Shell Script Integration

Summary of common `run_all.sh` workflows:

```bash
# Verified golden pipeline (default)
./run_all.sh --golden
./run_all.sh --oracles
./run_all.sh --triage

# Codec quick verification & timing
./run_all.sh --quick-test
./run_all.sh --performance-test

# Legacy Python framework modes
./run_all.sh -m hardware
./run_all.sh -m benchmark --parallel -w 8
./run_all.sh -m analysis
./run_all.sh -m report
```

## Setup

### Linux/macOS
1. **Clone the repo**
2. **Core Python dependencies** (required for golden oracles, signoff, and triage scripts):
   - System Python `3.9+`, `pytest`, `reedsolo` (optionally `galois`, `numpy`, `psutil`).
   - `./run_all.sh` automatically skips `/eda/...` wrapper binaries and selects `/usr/bin/python3` (or active `$VIRTUAL_ENV`), or honors `PYTHON_BIN=/path/to/python3`.
3. **Optional legacy benchmark/report Python dependencies** (needed only for `benchmark` / `analysis` / `report` / `full` modes):
   ```bash
   pip install -r requirements.txt
   # Includes pandas, matplotlib, seaborn, scipy, psutil, bchlib, etc.
   ```
4. **Install Verilator** (required for RTL regressions and triage):
   ```bash
   sudo apt-get install verilator
   ```
5. **Install Yosys** (optional — skipped automatically if missing from `PATH`):
   ```bash
   sudo apt-get install yosys
   ```

### Windows (with WSL)
1. **Clone the repo**
2. **Run inside WSL (`run_windows.bat` / `run_windows.ps1`):**
   - Double-click `run_windows.bat` or run `run_windows.ps1` in PowerShell to launch inside WSL, or execute `./run_all.sh --golden` directly inside your WSL bash shell once `verilator` and Python deps are installed.

### Hardware Requirements

#### Required / Optional EDA Tools
- **Verilator** (required for hardware verification): RTL C++ simulation (`v5.036` verified)
- **Yosys** (optional): Synthesis area estimation when present on `PATH`; `run_all.sh` and `HardwareVerifier` skip synthesis cleanly when `yosys` is unavailable.

#### Installation
```bash
# Ubuntu/Debian
sudo apt-get install verilator
sudo apt-get install yosys   # optional

# macOS
brew install verilator
brew install yosys           # optional
```

## Usage Guide

### Execution Modes

| Mode | Description | Dependencies |
|------|-------------|--------------|
| `golden` (default) | Runs `run_univ_golden_all.sh` (110 suites), `validate_oracles.py` (13 tests), signoff export, and build cleanup | Verilator + stdlib/pytest/reedsolo |
| `oracles` | Runs `pytest -q scripts/validate_oracles.py` + `export_golden_signoff_matrix.py` | Python + pytest + reedsolo |
| `triage` | Runs raw autopsy (`audit_raw_track.py`), 19-scheme root triage (`triage_remaining_eccs.py`), and dual-track comparison | Verilator + Python stdlib |
| `quick-test` | Runs golden RTL inventory check + 11-codec deterministic smoke checks (`--with-oracles` adds pytest) | Python stdlib + reedsolo (+ pytest if `--with-oracles`) |
| `performance-test` | Deterministic encode/decode latency & code-rate benchmark across the 11 golden Python codecs (`w8,w16,w32`) | Python stdlib + reedsolo |
| `hardware` | Legacy Verilator + optional Yosys audit across root `verilogs/` | Verilator (+ optional Yosys) |
| `benchmark` | Legacy multi-pattern simulation across `src/*_ecc.py` | Optional `pandas` + requirements |
| `analysis` | Legacy statistical summary and plots from `benchmark_results` | Optional `pandas`, `matplotlib`, `seaborn` |
| `report` | Generates legacy `results/ecc_analysis_report.md` | Optional `pandas`, `matplotlib` |
| `full` | Runs full legacy pipeline (`benchmark` -> `hardware` -> `analysis` -> `report`) | Legacy Python deps + Verilator |

### Command Line Options

#### Shell Script Options (`run_all.sh`)

| Option | Long Form | Description |
|--------|-----------|-------------|
| `-m MODE` | `--mode MODE` | `golden` (default), `oracles`, `triage`, `quick-test`, `performance-test`, `hardware`, `benchmark`, `analysis`, `report`, `full` |
| | `--golden` | Run repaired_golden regression, oracle checks, and signoff export |
| | `--oracles` | Run oracle pytest checks and signoff matrix export |
| | `--triage` | Run raw autopsy, 19-scheme triage, and dual-track comparison |
| | `--quick-test` | Run golden RTL inventory + 11-codec smoke checks (`~1s`) |
| | `--performance-test` | Benchmark the 11 golden Python codecs (`results/golden_codec_performance.*`) |
| `-p` | `--parallel` | Enable `ProcessPoolExecutor` for legacy benchmark modes |
| `-w N` | `--workers N` | Worker count for legacy benchmark modes |
| `-o` | `--overwrite` | Overwrite existing legacy benchmark results |
| | `--config FILE` | Custom JSON config file for legacy benchmark modes |
| | `--output DIR` | Output directory (default: `results`) |
| | `--skip-hardware` | Skip hardware stage in legacy `--full` mode |
| `-s` | `--skip-report` | Skip report stage in legacy `--full` mode |
| | `--skip-oracle` | Skip `validate_oracles.py` during `--golden` |
| | `--with-oracles` | Run full `validate_oracles.py` (`~3 min`) inside `--quick-test` |
| | `--keep-builds` | Preserve `testbenches/obj_dir*` directories after `--golden` / `--triage` |
| `-v` | `--verbose` | Enable verbose output |
| `-h` | `--help` | Show help message |

#### Python Script Options (`src/run_analysis.py`)

| Option | Description |
|--------|-------------|
| `--golden` / `--golden-only` | Run 110-suite `repaired_golden` regression, oracle suite, and signoff export |
| `--quick-test` | Verify golden RTL inventory and 11 golden Python codecs (`w8,w16`) |
| `--performance-test` | Deterministic timing benchmark across the 11 golden Python codecs |
| `--benchmark-only` | Run only legacy Python benchmarking (`requires pandas`) |
| `--hardware-only` | Run legacy hardware verification across root `verilogs/` |
| `--analysis-only` | Run only legacy analysis (`requires pandas/seaborn`) |
| `--report-only` | Generate legacy report from existing data (`requires pandas`) |
| `--skip-oracle` | Skip pytest oracle suite in `--golden` |
| `--with-oracles` | Include full pytest oracle suite during `--quick-test` |
| `--keep-builds` | Keep `testbenches/obj_dir*` artifacts after `--golden` |
| `--skip-hardware` | Skip hardware verification in `--full` mode |
| `--config FILE` | Custom JSON benchmark configuration file |
| `--output DIR` | Output directory for results (`default: results`) |
| `--use-processes` | Use `ProcessPoolExecutor` instead of threads |
| `--workers N` | Number of parallel workers |
| `--overwrite` | Overwrite existing legacy benchmark results |

### Configuration Options

#### Benchmark Configuration (Legacy `benchmark_suite.py`)

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `ecc_types` | List[str] | All available | Legacy ECC classes to test |
| `word_lengths` | List[int] | [4, 8, 16, 32] | Data word lengths to test |
| `error_patterns` | List[str] | ["single", "double", "burst", "random"] | Error injection patterns |
| `trials_per_config` | int | 10000 | Number of trials per configuration |
| `burst_length` | int | 3 | Length of burst errors |
| `random_error_prob` | float | 0.01 | Probability for random errors |
| `measure_timing` | bool | True | Enable timing measurements |
| `max_workers` | int | 4 | Number of parallel workers |

#### Error Patterns

- **`single`**: Single bit errors
- **`double`**: Double bit errors
- **`burst`**: Consecutive bit errors
- **`random`**: Random bit errors with specified probability

## Output Files

### Repaired Golden Verification & Triage Outputs (Live / Current)
- `results/golden_signoff_matrix.csv` & `results/golden_signoff_matrix.md`: Per-width vector counts, coverage, and `PASS` status across all **16** verified ECC classes (**17** RTL groups, **108** matrix rows / **110** shell suites)
- `results/raw_track_autopsy.csv`: **60**-row baseline Verilator audit of raw/unrepaired RTL (`0/60` clean `PASS`)
- `results/remaining_ecc_triage.csv`: **19**-row Verilator triage of non-originally-golden root `verilogs/` modules, cross-referencing `golden_status` (`9` `PROMOTED`, `10` `UNPROMOTED`)
- `results/golden_codec_performance.csv` & `.json`: Golden Python codec deterministic timing (`--performance-test`)

### Legacy Framework Outputs (`results/`, May 16 Pre-Repair Snapshot unless regenerated)
- `results/benchmark_results.json`, `results/benchmark_summary.json`, `results/benchmark_results.csv`
- `results/ecc_performance_*.png`, `results/ecc_hardware_*.png`, `results/*.pdf`
- `results/hardware_verification.json`, `results/hardware_verification_results.json`, `results/synthesis_results.json`
- `results/ecc_analysis_report.md`, `results/run.log`

### Individual Testbench Execution
```bash
# Run a single repaired golden family across w4..w128:
bash testbenches/run_univ_golay_all.sh
bash testbenches/run_univ_polar_all.sh
bash testbenches/run_univ_turbo_all.sh
bash testbenches/run_univ_ldpc_all.sh
bash testbenches/run_univ_rm_all.sh
bash testbenches/run_univ_fire_code_all.sh
bash testbenches/run_univ_cyclic_all.sh
bash testbenches/run_univ_convolutional_all.sh
bash testbenches/run_univ_product_code_all.sh

# Legacy single-testbench helper for root verilogs/*_encoder.v files:
/usr/bin/python3 src/verilate_single.py --list
/usr/bin/python3 src/verilate_single.py <testbench_name>
```

### Clarifications: C Testbenches, Verilog Sources, and Top‑Level Modules

- C testbenches in this repository compile against Verilator‑generated headers (emitted during the build into `results/build/obj_dir/`), not hand‑written project `.h` files. This is by design and enables each C testbench to drive the corresponding Verilog DUT produced by Verilator.
- For each supported ECC, top‑level Verilog modules and C testbenches are included to enable end‑to‑end simulation (e.g., Hamming, BCH, and others). Many top‑level modules are intentionally self‑contained to simplify integration with Verilator; where sub‑blocks also exist (e.g., separate encoder/decoder), they can be used directly or wrapped.
- If a wiring‑only (hierarchical) top is preferred for a given ECC, you can add a thin wrapper that instantiates the existing submodules or core top and exposes a stable interface. This does not change behavior and is compatible with the provided testbenches and build flow.

### Execution Plan and Logging

The shell script provides comprehensive execution planning and logging:

- **Execution Plan**: Shows mode, verbose settings, parallel processing options, and worker configuration
- **Section Headers**: Clear visual separation of different execution phases
- **Progress Tracking**: Real-time progress updates during execution
- **Comprehensive Logging**: All output is logged to `results/run.log`
- **Completion Summary**: Detailed summary of what was executed and where results are located
- **Debugging Information**: Individual testbench logs and debugging commands

## Performance Metrics

### Primary Metrics
- **Success Rate**: Percentage of successful error handling
- **Correction Rate**: Percentage of errors corrected
- **Detection Rate**: Percentage of errors detected
- **Code Rate**: Data efficiency (data bits / total bits)
- **Overhead Ratio**: Redundancy overhead

### Timing Metrics
- **Encode Time**: Time to encode data
- **Decode Time**: Time to decode and correct
- **Total Time**: Combined encoding and decoding time

### Hardware Metrics
- **Area (Cells)**: Synthesis area in logic cells
- **Relative Cost**: Cost relative to smallest implementation
- **Power Estimate**: Estimated power consumption

## Framework Architecture

### Core Modules

#### 1. **Benchmark Suite** (`benchmark_suite.py`)
- **Purpose**: Comprehensive ECC performance testing
- **Features**: 
  - Multi-threaded and multi-processed execution
  - Configurable test parameters
  - Multiple error injection patterns
  - Performance timing measurements
  - Incremental result saving
  - Memory-efficient chunked processing

#### 2. **Enhanced Analysis** (`enhanced_analysis.py`)
- **Purpose**: Statistical analysis and visualization
- **Features**:
  - Performance rankings
  - Trend analysis
  - Statistical significance testing
  - Automated chart generation
  - ECC implementation verification
  - Parallel verification processing

#### 3. **Parallel Processing** (`run_analysis.py`)
- **Purpose**: High-performance execution with multiple parallel modes
- **Features**:
  - **Threading**: I/O-bound operations with shared memory
  - **Multiprocessing**: CPU-intensive operations with true parallelism
  - **Chunked Processing**: Memory-efficient processing for large datasets
  - **Auto-detection**: Optimal worker count based on system resources
  - **Progress Tracking**: Real-time progress monitoring

#### 4. **Hardware Verification** (`hardware_verification.py`)
- **Purpose**: Hardware implementation validation
- **Features**:
  - Yosys synthesis integration
  - Verilator testbench validation
  - Tool availability detection
  - Conditional result reporting
  - Python ECC implementation verification

#### 5. **Report Generator** (`report_generator.py`)
- **Purpose**: Comprehensive report generation
- **Features**:
  - Data-driven content
  - Conditional sections
  - Multiple visualization formats
  - Professional formatting

#### 6. **Main Orchestrator** (`run_analysis.py`)
- **Purpose**: Pipeline coordination and CLI interface
- **Features**:
  - Command-line argument parsing
  - Pipeline orchestration
  - Error handling and recovery
  - Progress reporting

### Data Flow

```
1. Configuration → 2. Benchmarking → 3. Analysis → 4. Hardware Verification → 5. Report Generation
     ↓                    ↓              ↓              ↓                        ↓
   JSON Config    Benchmark Results   Analysis    Hardware Results        Final Report
                                    Results
```

## Advanced Usage

### Advanced ECC Analysis

#### **Statistical Analysis and Performance Evaluation**

The framework provides comprehensive statistical analysis capabilities for evaluating ECC performance across different scenarios:

```python
# Advanced statistical analysis
from enhanced_analysis import ECCAnalyzer

# Load benchmark results
analyzer = ECCAnalyzer(benchmark_results)

# Performance rankings
rankings = analyzer.analyze_performance_rankings()
print("ECC Performance Rankings:", rankings)

# Scenario-based analysis
scenarios = analyzer.analyze_scenario_performance()
print("Best ECC for Different Scenarios:", scenarios)

# Trend analysis
word_length_trends = analyzer.analyze_word_length_trends()
error_pattern_trends = analyzer.analyze_error_pattern_trends()

# Statistical significance testing
significance = analyzer.analyze_statistical_significance()
```

#### **Error Pattern Analysis**

Advanced error pattern analysis helps understand ECC behavior under different error conditions:

```python
# Error pattern analysis
def analyze_error_patterns(ecc_results):
    """Analyze error patterns and their impact on ECC performance."""
    patterns = {
        'systematic': {'rate': 0.6, 'impact': 'high'},
        'burst': {'rate': 0.25, 'impact': 'medium'},
        'random': {'rate': 0.15, 'impact': 'low'}
    }
    
    # Pattern-specific ECC recommendations
    recommendations = {
        'systematic': 'Use SystematicErrorECC or BCH',
        'burst': 'Use BurstErrorECC or Reed-Solomon',
        'random': 'Use LDPC or Turbo codes'
    }
    
    return patterns, recommendations
```

#### **Performance Optimization Strategies**

```python
# Performance optimization
class OptimizedECCAnalyzer:
    def __init__(self, benchmark_results):
        self.results = benchmark_results
        self.optimization_strategies = {
            'speed': self._optimize_for_speed,
            'reliability': self._optimize_for_reliability,
            'efficiency': self._optimize_for_efficiency
        }
    
    def _optimize_for_speed(self):
        """Optimize for maximum speed."""
        return sorted(self.results, key=lambda x: x.encode_time_avg + x.decode_time_avg)
    
    def _optimize_for_reliability(self):
        """Optimize for maximum reliability."""
        return sorted(self.results, key=lambda x: x.correction_rate, reverse=True)
    
    def _optimize_for_efficiency(self):
        """Optimize for maximum efficiency."""
        return sorted(self.results, key=lambda x: x.code_rate, reverse=True)
```

#### **Machine Learning Integration**

```python
# ML-based ECC selection
import numpy as np
from sklearn.ensemble import RandomForestClassifier

class MLECCAnalyzer:
    def __init__(self):
        self.classifier = RandomForestClassifier()
        self.feature_names = ['word_length', 'error_rate', 'burst_prob', 'systematic_prob']
    
    def train_model(self, training_data):
        """Train ML model for ECC selection."""
        X = training_data[self.feature_names]
        y = training_data['optimal_ecc']
        self.classifier.fit(X, y)
    
    def predict_optimal_ecc(self, features):
        """Predict optimal ECC based on features."""
        return self.classifier.predict([features])[0]
    
    def get_feature_importance(self):
        """Get feature importance for ECC selection."""
        return dict(zip(self.feature_names, self.classifier.feature_importances_))
```

### Design Space Exploration

#### **Primary-Secondary ECC Combinations**

The framework supports exploration of multi-level ECC architectures:

```python
# Design space exploration
class ECCDesignExplorer:
    def __init__(self):
        self.primary_eccs = ['ParityECC', 'HammingSECDEDECC', 'BCHECC']
        self.secondary_eccs = ['ReedSolomonECC', 'LDPCECC', 'TurboECC']
        self.combinations = []
    
    def explore_combinations(self):
        """Explore all primary-secondary ECC combinations."""
        for primary in self.primary_eccs:
            for secondary in self.secondary_eccs:
                combination = {
                    'primary': primary,
                    'secondary': secondary,
                    'performance': self._evaluate_combination(primary, secondary)
                }
                self.combinations.append(combination)
        
        return sorted(self.combinations, key=lambda x: x['performance']['overall_score'], reverse=True)
    
    def _evaluate_combination(self, primary, secondary):
        """Evaluate performance of ECC combination."""
        return {
            'error_correction_rate': 0.95,
            'overhead_ratio': 0.2,
            'latency_impact': 0.15,
            'overall_score': 0.85
        }
```

#### **Multi-Objective Optimization**

```python
# Multi-objective optimization
from scipy.optimize import minimize

class MultiObjectiveECCOptimizer:
    def __init__(self, ecc_types, constraints):
        self.ecc_types = ecc_types
        self.constraints = constraints
    
    def optimize(self, objectives):
        """Optimize ECC selection for multiple objectives."""
        def objective_function(x):
            # x represents ECC parameters
            reliability = self._calculate_reliability(x)
            efficiency = self._calculate_efficiency(x)
            speed = self._calculate_speed(x)
            
            # Weighted sum of objectives
            return -(0.4 * reliability + 0.3 * efficiency + 0.3 * speed)
        
        # Constraints
        constraints = [
            {'type': 'ineq', 'fun': lambda x: x[0] - 0.8},  # Minimum reliability
            {'type': 'ineq', 'fun': lambda x: 0.3 - x[1]},   # Maximum overhead
            {'type': 'ineq', 'fun': lambda x: x[2] - 0.7}    # Minimum speed
        ]
        
        result = minimize(objective_function, x0=[0.9, 0.2, 0.8], constraints=constraints)
        return result
```

#### **Adaptive ECC Architecture**

```python
# Adaptive ECC architecture
class AdaptiveECCArchitecture:
    def __init__(self, base_ecc_types):
        self.base_ecc_types = base_ecc_types
        self.current_ecc = None
        self.performance_history = []
    
    def adapt_to_conditions(self, current_conditions):
        """Adapt ECC based on current conditions."""
        optimal_ecc = self._select_optimal_ecc(current_conditions)
        
        if optimal_ecc != self.current_ecc:
            self._switch_ecc(optimal_ecc)
            self.current_ecc = optimal_ecc
        
        return self.current_ecc
    
    def _select_optimal_ecc(self, conditions):
        """Select optimal ECC based on conditions."""
        error_rate = conditions.get('error_rate', 0.01)
        latency_requirement = conditions.get('latency_requirement', 'medium')
        power_constraint = conditions.get('power_constraint', 'medium')
        
        if error_rate > 0.1:
            return 'LDPCECC'  # High error correction
        elif latency_requirement == 'low':
            return 'ParityECC'  # Fast detection
        elif power_constraint == 'low':
            return 'HammingSECDEDECC'  # Balanced
        else:
            return 'BCHECC'  # Good balance
```

#### **3D Memory ECC Optimization**

```python
# 3D Memory ECC optimization
class ThreeDMemoryECCOptimizer:
    def __init__(self, layers, bits_per_layer):
        self.layers = layers
        self.bits_per_layer = bits_per_layer
        self.layer_eccs = []
    
    def optimize_layer_eccs(self):
        """Optimize ECC for each layer of 3D memory."""
        for layer in range(self.layers):
            layer_ecc = self._select_layer_ecc(layer)
            self.layer_eccs.append(layer_ecc)
        
        return self.layer_eccs
    
    def _select_layer_ecc(self, layer):
        """Select optimal ECC for specific layer."""
        if layer == 0:  # Bottom layer - highest reliability needed
            return 'ExtendedHammingECC'
        elif layer < self.layers // 2:  # Middle layers - balanced
            return 'BCHECC'
        else:  # Top layers - speed optimized
            return 'HammingSECDEDECC'
```

#### **Burst Error Handling Optimization**

```python
# Burst error handling optimization
class BurstErrorOptimizer:
    def __init__(self, burst_lengths, error_rates):
        self.burst_lengths = burst_lengths
        self.error_rates = error_rates
    
    def optimize_burst_handling(self):
        """Optimize burst error handling strategies."""
        strategies = {
            'short_burst': self._optimize_short_burst,
            'medium_burst': self._optimize_medium_burst,
            'long_burst': self._optimize_long_burst
        }
        
        results = {}
        for burst_type, optimizer in strategies.items():
            results[burst_type] = optimizer()
        
        return results
    
    def _optimize_short_burst(self):
        """Optimize for short burst errors (1-3 bits)."""
        return {
            'recommended_ecc': 'HammingSECDEDECC',
            'correction_rate': 0.99,
            'overhead': 0.15
        }
    
    def _optimize_medium_burst(self):
        """Optimize for medium burst errors (4-8 bits)."""
        return {
            'recommended_ecc': 'BurstErrorECC',
            'correction_rate': 0.95,
            'overhead': 0.25
        }
    
    def _optimize_long_burst(self):
        """Optimize for long burst errors (9+ bits)."""
        return {
            'recommended_ecc': 'ReedSolomonECC',
            'correction_rate': 0.90,
            'overhead': 0.35
        }
```

#### **System-Level ECC Integration**

```python
# System-level ECC integration
class SystemLevelECCOptimizer:
    def __init__(self, system_components):
        self.components = system_components
        self.system_ecc = {}
    
    def optimize_system_ecc(self):
        """Optimize ECC for entire system."""
        for component, requirements in self.components.items():
            optimal_ecc = self._select_component_ecc(requirements)
            self.system_ecc[component] = optimal_ecc
        
        return self.system_ecc
    
    def _select_component_ecc(self, requirements):
        """Select optimal ECC for system component."""
        reliability = requirements.get('reliability', 'medium')
        speed = requirements.get('speed', 'medium')
        power = requirements.get('power', 'medium')
        
        if reliability == 'high' and speed == 'high':
            return 'ExtendedHammingECC'
        elif reliability == 'high':
            return 'LDPCECC'
        elif speed == 'high':
            return 'ParityECC'
        else:
            return 'HammingSECDEDECC'
```

#### **Approximate Computing and ECC Integration**

The framework supports integration with approximate computing systems, particularly for FIR multipliers and other approximate arithmetic units:

```python
# Approximate computing ECC integration
class ApproximateComputingECC:
    def __init__(self, word_length: int, error_model: Dict):
        self.word_length = word_length
        self.error_model = error_model
        self.approximate_ecc = self._select_approximate_ecc()
    
    def _select_approximate_ecc(self) -> ECCBase:
        """Select ECC optimized for approximate computing."""
        error_pattern = self.error_model.get('pattern', 'systematic')
        
        if error_pattern == 'systematic':
            return SystematicErrorECC(self.word_length, self.error_model)
        elif error_pattern == 'burst':
            return BurstErrorECC(self.word_length, burst_length=3)
        else:
            return AdaptiveECC(self.word_length)
    
    def encode(self, data: int) -> int:
        """Encode data for approximate computing protection."""
        return self.approximate_ecc.encode(data)
    
    def decode(self, codeword: int) -> Tuple[int, str]:
        """Decode and correct approximate computing errors."""
        return self.approximate_ecc.decode(codeword)
```

**FIR Multiplier ECC Integration:**

```python
# FIR Multiplier ECC integration
class FIRMultiplierECC(ECCBase):
    def __init__(self, word_length: int, filter_order: int):
        super().__init__()
        self.word_length = word_length
        self.filter_order = filter_order
        self.fir_ecc = self._optimize_for_fir()
    
    def _optimize_for_fir(self) -> ECCBase:
        """Optimize ECC for FIR filter characteristics."""
        # FIR filters have predictable error patterns
        if self.filter_order <= 8:
            return HammingSECDEDECC(self.word_length)
        elif self.filter_order <= 16:
            return BCHECC(self.word_length)
        else:
            return ReedSolomonECC(self.word_length)
    
    def encode(self, data: int) -> int:
        """Encode with FIR-optimized ECC."""
        return self.fir_ecc.encode(data)
    
    def decode(self, codeword: int) -> Tuple[int, str]:
        """Decode with FIR-optimized ECC."""
        return self.fir_ecc.decode(codeword)
```

**Error Pattern Analysis for Approximate Multipliers:**

```python
# Error pattern analysis for approximate multipliers
def analyze_approximate_multiplier_errors():
    """Analyze error characteristics of approximate multipliers."""
    error_patterns = {
        'systematic': 0.6,    # 60% systematic errors
        'burst': 0.25,        # 25% burst errors
        'random': 0.15        # 15% random errors
    }
    
    # Select ECC based on error distribution
    if error_patterns['systematic'] > 0.5:
        recommended_ecc = "SystematicErrorECC"
    elif error_patterns['burst'] > 0.3:
        recommended_ecc = "BurstErrorECC"
    else:
        recommended_ecc = "LDPCECC"
    
    return recommended_ecc, error_patterns
```

**Performance Evaluation for Approximate ECC:**

```python
# Performance evaluation for approximate multiplier ECC
def evaluate_approximate_ecc_performance():
    """Evaluate ECC performance with approximate multipliers."""
    metrics = {
        'error_correction_rate': 0.95,    # 95% error correction
        'overhead_ratio': 0.15,           # 15% overhead
        'latency_impact': 0.1,            # 10% latency increase
        'power_efficiency': 0.85          # 85% power efficiency
    }
    
    return metrics
```

### Research Applications and Future Directions

#### **Quantum-Resistant ECC**

```python
# Quantum-resistant ECC research
class QuantumResistantECC(ECCBase):
    def __init__(self, word_length: int, security_level: str = "128"):
        super().__init__()
        self.word_length = word_length
        self.security_level = security_level
        self.quantum_ecc = self._implement_quantum_resistant_ecc()
    
    def _implement_quantum_resistant_ecc(self) -> ECCBase:
        """Implement quantum-resistant ECC."""
        # Post-quantum cryptography integration
        if self.security_level == "128":
            return LatticeBasedECC(self.word_length)
        elif self.security_level == "256":
            return CodeBasedECC(self.word_length)
        else:
            return MultivariateECC(self.word_length)
```

#### **Neuromorphic ECC**

```python
# Neuromorphic ECC for brain-inspired computing
class NeuromorphicECC(ECCBase):
    def __init__(self, word_length: int, neuron_count: int = 1000):
        super().__init__()
        self.word_length = word_length
        self.neuron_count = neuron_count
        self.neural_ecc = self._create_neural_ecc()
    
    def _create_neural_ecc(self) -> ECCBase:
        """Create brain-inspired ECC."""
        # Spiking neural network for error correction
        return SpikingNeuralECC(self.word_length, self.neuron_count)
    
    def encode(self, data: int) -> int:
        """Encode using neural-inspired ECC."""
        return self.neural_ecc.encode(data)
    
    def decode(self, codeword: int) -> Tuple[int, str]:
        """Decode using neural-inspired ECC."""
        return self.neural_ecc.decode(codeword)
```

#### **AI-Optimized ECC**

```python
# AI-optimized ECC for machine learning workloads
class AIOptimizedECC(ECCBase):
    def __init__(self, word_length: int, ai_workload: str = "inference"):
        super().__init__()
        self.word_length = word_length
        self.ai_workload = ai_workload
        self.ai_ecc = self._optimize_for_ai()
    
    def _optimize_for_ai(self) -> ECCBase:
        """Optimize ECC for AI workloads."""
        if self.ai_workload == "training":
            return LDPCECC(self.word_length)  # High accuracy
        elif self.ai_workload == "inference":
            return HammingSECDEDECC(self.word_length)  # Fast
        else:
            return AdaptiveECC(self.word_length)  # Adaptive
```

#### **Edge Computing ECC**

```python
# Edge computing ECC for IoT and edge devices
class EdgeComputingECC(ECCBase):
    def __init__(self, word_length: int, power_constraint: str = "low"):
        super().__init__()
        self.word_length = word_length
        self.power_constraint = power_constraint
        self.edge_ecc = self._optimize_for_edge()
    
    def _optimize_for_edge(self) -> ECCBase:
        """Optimize ECC for edge computing."""
        if self.power_constraint == "ultra_low":
            return ParityECC(self.word_length)
        elif self.power_constraint == "low":
            return HammingSECDEDECC(self.word_length)
        else:
            return BCHECC(self.word_length)
```

#### **5G/6G Communication ECC**

```python
# 5G/6G communication ECC
class NextGenCommunicationECC(ECCBase):
    def __init__(self, word_length: int, generation: str = "5G"):
        super().__init__()
        self.word_length = word_length
        self.generation = generation
        self.comm_ecc = self._optimize_for_generation()
    
    def _optimize_for_generation(self) -> ECCBase:
        """Optimize ECC for 5G/6G communications."""
        if self.generation == "5G":
            return PolarECC(self.word_length)
        elif self.generation == "6G":
            return AdvancedPolarECC(self.word_length)
        else:
            return TurboECC(self.word_length)
```

### Comprehensive Shell Script Examples

The `run_all.sh` script provides a unified interface across both the verified `repaired_golden` track and the legacy analysis pipeline:

```bash
# Verified golden track (recommended)
./run_all.sh                                    # Runs golden regression + 13 oracle tests + signoff export
./run_all.sh --golden                           # Same as default
./run_all.sh --oracles                          # Pytest oracle suite + signoff CSV/MD regeneration
./run_all.sh --triage                           # Raw autopsy + 19-scheme triage CSV + dual-track comparison
./run_all.sh --quick-test                       # Fast 11-codec smoke check (~1s; --with-oracles for pytest)
./run_all.sh --performance-test                 # Timing benchmark for golden Python codecs

# Legacy Python framework modes (require optional pandas/matplotlib/seaborn for benchmark/analysis/report)
./run_all.sh -m hardware                        # Root verilogs/ Verilator + optional Yosys audit
./run_all.sh -m benchmark --parallel -w 8       # Benchmark legacy src/*_ecc.py with 8 processes
./run_all.sh -m analysis                        # Generate charts from existing benchmark results
./run_all.sh -m report                          # Regenerate legacy ecc_analysis_report.md
./run_all.sh -m full -s                         # Full legacy pipeline skipping report generation
./run_all.sh --help                             # Show all options
```

### Custom ECC Implementation

To add a new ECC type:

1. Create a new ECC class inheriting from `ECCBase`:
```python
from .base_ecc import ECCBase
from typing import Tuple

class MyCustomECC(ECCBase):
    def encode(self, data: int) -> int:
        # Implementation
        pass
    
    def decode(self, codeword: int) -> Tuple[int, bool, bool]:
        # Implementation
        pass
```

2. Add to configuration:
```json
{
  "ecc_types": ["MyCustomECC"]
}
```

### Custom Analysis

Extend the analysis framework:

```python
from enhanced_analysis import ECCAnalyzer

analyzer = ECCAnalyzer(benchmark_results)
custom_analysis = analyzer.analyze_performance_rankings()
```

### Batch Processing

Process multiple configurations:

```bash
# Test different word lengths
for length in 8 16 32; do
    python run_analysis.py --config config_${length}.json --output results_${length}
done
```

## Use Cases by Mode

### Golden Mode (`--golden`, default)
- Verified hardware-oracle co-validation across all **16** `repaired_golden/` ECC classes (**110** Verilator suites)
- Mathematical / independent oracle confirmation (`scripts/validate_oracles.py`)
- Automated regeneration of [`results/golden_signoff_matrix.csv`](results/golden_signoff_matrix.csv) and [`results/golden_signoff_matrix.md`](results/golden_signoff_matrix.md)

### Triage Mode (`--triage`)
- Autopsy auditing of raw `d96ee52` / `raw_llm_generated/` RTL (`results/raw_track_autopsy.csv`)
- Root `verilogs/` Verilator classification synced with `repaired_golden/` promotions (`results/remaining_ecc_triage.csv`)

### Hardware Mode (`-m hardware`)
- Root `verilogs/` Verilator simulation + optional Yosys area analysis when `yosys` is available on `PATH`

### Performance & Quick-Test Modes (`--performance-test`, `--quick-test`)
- Fast sanity verification (`--quick-test`) across all 16 golden RTL classes, 11 golden Python codecs, and optional pytest oracles
- Deterministic software codec latency & rate measurements (`--performance-test`) saved to `results/golden_codec_performance.{csv,json}`

### Legacy Benchmark / Analysis / Full Modes (`-m benchmark`, `-m analysis`, `-m full`)
- Multi-pattern Python sweeps and visualization generation (requires `pip install -r requirements.txt`)

## Performance Considerations

- **Quick-Test Mode (`--quick-test`)**: Runs in ~1–2 seconds for rapid iteration (`--with-oracles` adds ~3 min full corpus verification)
- **Oracles Mode (`--oracles`)**: Runs all 13 pytest checks (`98,633` JSONL cross-checks; ~4 min) + signoff export
- **Golden Mode (`--golden`)**: Compiles and runs all 110 Verilator suites + oracles + build cleanup
- **Performance-Test Mode (`--performance-test`)**: Benchmarks the 11 golden Python codecs in seconds without pandas
- **Triage Mode (`--triage`)**: Rebuilds and probes raw + root schemes across `w4`–`w128` (several minutes)
- **Legacy Full Mode (`-m full`)**: Runs multi-trial Python benchmarks + legacy Verilator/Yosys audit + plots

## Troubleshooting

### Common Issues

1. **Import Errors**
   - Ensure you're running from the `src` directory
   - Check that all ECC implementation files exist

2. **Missing Hardware Tools**
   - Framework will continue without hardware verification
   - Reports will indicate missing hardware data

3. **Memory Issues**
   - Reduce `trials_per_config` for large configurations
   - Use fewer `max_workers` for limited memory
   - Use `--chunked` option for memory management

4. **Long Execution Times**
   - Reduce number of ECC types or word lengths
   - Increase `max_workers` for faster execution
   - Use `--use-processes` for CPU-intensive workloads

5. **Shell Script Issues**
   - Ensure `run_all.sh` has execute permissions: `chmod +x run_all.sh`
   - Check that virtual environment is properly set up
   - Verify all Python dependencies are installed

### Verilator Not Found
If you see warnings about Verilator simulation being skipped:
```bash
# Install Verilator (Ubuntu/Debian)
sudo apt-get install verilator

# Install Verilator (macOS)
brew install verilator

# Install Verilator (Windows with WSL)
sudo apt-get install verilator
```

### Yosys Not Found
If synthesis fails:
```bash
# Install Yosys (Ubuntu/Debian)
sudo apt-get install yosys

# Install Yosys (macOS)
brew install yosys
```

### Debug Mode

Enable verbose output:

```bash
# Python script verbose mode
/usr/bin/python3 src/run_analysis.py --quick-test --verbose

# Shell script verbose mode
./run_all.sh -v --quick-test
```

## Contributing

### Adding New ECC Types
1. Implement the ECC class following the `ECCBase` interface
2. Add appropriate parameters in `benchmark_suite.py`
3. Update documentation and examples

### Extending Analysis
1. Add new analysis methods to `ECCAnalyzer`
2. Update visualization functions
3. Extend report generation

### Improving Hardware Support
1. Add new synthesis tool integrations
2. Extend testbench validation
3. Improve error handling and reporting

## Results Interpretation
- Simulation and benchmark results are saved in `results/` as Markdown and plots.
- Compare error correction/detection rates and hardware cost for each ECC.
- Use the Markdown tables for publication or reporting.

## License

This work is licensed under a [Creative Commons Attribution 4.0 International License](https://creativecommons.org/licenses/by/4.0/).

You are free to:
- **Share** — copy and redistribute the material in any medium or format
- **Adapt** — remix, transform, and build upon the material for any purpose, even commercially

Under the following terms:
- **Attribution** — You must give appropriate credit, provide a link to the license, and indicate if changes were made.

This framework is provided for educational and research purposes. Please ensure compliance with any applicable licenses for included ECC implementations and tools.

## Support

For issues and questions:
1. Check the troubleshooting section
2. Review the example configurations
3. Examine the source code documentation
4. Run with `--debug` for detailed error information

## Conclusion

This comprehensive ECC Analysis Framework provides a complete solution for error correction code evaluation, optimization, and implementation. The framework supports:

### **Key Capabilities**
- **16 Verified Golden ECC Classes (`verilogs/repaired_golden/`)**: Parity, Hamming SEC, Extended Hamming SECDED, CRC-8 (serial & comb), Repetition (`rf=3,4`), BCH, Reed-Solomon, Golay(23,12), Polar(2W,W), Rate-1/3 Turbo, Rate-1/2 QC-LDPC, Systematic Reed-Muller, Systematic Cyclic Fire Code, Shortened Cyclic Code, Rate-1/2 `K=3` `(7,5)_8` Convolutional Viterbi, and 2D `SECDED x SECDED` Product Code (`110` passing Verilator suites)
- **Dual-Track Transparency**: Preserved `raw_llm_generated/` autopsy (`0/60` clean pass) and `19`-scheme root `verilogs/` triage (`9` promoted, `10` unpromoted)
- **Independent Oracle Validation**: Pure algebraic / reference checks (`scripts/validate_oracles.py`) across all `102` JSONL datasets
- **Hardware Verification**: Verilator RTL testbench verification (`universal_driver.cpp`) with optional Yosys synthesis when available
- **Legacy Extensible Framework**: Python simulation, parallel benchmarking, and report scripts for continued ECC exploration

### **Application Domains**
- **Memory Systems**: Parity, Hamming SEC, Extended Hamming SECDED, 2D `SECDED x SECDED` Product Code
- **Storage & DMA Controllers**: BCH, Reed-Solomon, Fire Code, Shortened Cyclic
- **Communication**: Rate-1/2 Structured/QC-LDPC, Rate-1/3 Turbo, Polar(2W,W), Reed-Muller, Rate-1/2 Convolutional Viterbi
- **High-Speed Integrity**: Serial and Combinational CRC-8, Repetition

### **Future Directions**
- **Remaining Unpromoted Root Families**: Promoting valid codecs from the 10 unpromoted legacy root schemes (`Concatenated`, `Raptor`, `Spatially-Coupled LDPC`, `Non-Binary LDPC`, etc.) into `repaired_golden/`
- **Quantum / AI / 6G Codes**: Domain-specific ECC benchmarks under verifiable golden vector suites

### **Getting Started**
```bash
# Default verified golden pipeline (110 Verilator suites + 13 oracle tests)
./run_all.sh

# Fast verification (~1-2s; add --with-oracles for pytest)
./run_all.sh --quick-test

# Deterministic benchmark across the 11 golden Python codecs
./run_all.sh --performance-test

# Re-run root triage and dual-track comparison
./run_all.sh --triage
```

The framework is designed to be extensible, allowing researchers and engineers to add new ECC types, analysis methods, and optimization strategies. Whether you're developing new error correction codes, optimizing existing implementations, or exploring novel applications, this framework provides the tools and infrastructure needed for comprehensive ECC analysis and development.

