#!/bin/bash

# CORE-CC Dataset Generation, Golden Verification, and Analysis Orchestrator

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

# Default settings: verified repaired_golden track
MODE="golden"
PARALLEL=false
OVERWRITE=false
SKIP_ORACLE=false
WITH_ORACLES=false
SKIP_HARDWARE=false
SKIP_REPORT=false
KEEP_BUILDS=false
VERBOSE=false
WORKERS=""
OUTPUT_DIR="results"
CONFIG_FILE=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
    echo -e "${BLUE}================================================================${NC}"
    echo -e "${BLUE}        CORE-CC ECC VERIFICATION & ANALYSIS ORCHESTRATOR        ${NC}"
    echo -e "${BLUE}================================================================${NC}"
}

print_usage() {
    echo "Usage: ./run_all.sh [options]"
    echo ""
    echo "Verified Golden Modes (recommended; no pandas/yosys required):"
    echo "  --golden               Run 110-suite repaired_golden Verilator regression,"
    echo "                         13 oracle checks, signoff CSV export, and build cleanup (default)"
    echo "  --oracles              Run pytest oracle validation + export golden_signoff_matrix.{csv,md}"
    echo "  --triage               Run raw-track autopsy + 19-scheme root triage CSV sync/rerun"
    echo "  --quick-test           Fast golden RTL inventory + 11-codec smoke checks (<2s)"
    echo "  --performance-test     Deterministic timing benchmark of the 11 golden Python codecs"
    echo ""
    echo "Legacy Python Pipeline Modes (src/run_analysis.py):"
    echo "  -m, --mode [mode]      Mode: golden, oracles, triage, quick-test, performance-test,"
    echo "                         full, benchmark, hardware, analysis, report"
    echo "  --full                 Legacy full pipeline (benchmark -> hardware -> analysis -> report)"
    echo "  -p, --parallel         Enable parallel worker processes (--use-processes)"
    echo "  -w, --workers N        Number of parallel worker threads/processes"
    echo "  -o, --overwrite        Overwrite existing legacy benchmark results"
    echo "  --config FILE          Custom JSON benchmark config file"
    echo "  --output DIR           Output directory (default: results)"
    echo "  --skip-hardware        Skip legacy hardware stage"
    echo "  -s, --skip-report      Skip legacy report stage"
    echo "  --skip-oracle          Skip oracle pytest during golden mode"
    echo "  --with-oracles         Also run full pytest validate_oracles.py (~3 min) during --quick-test"
    echo "  --keep-builds          Keep testbenches/obj_dir* artifacts after golden/triage runs"
    echo "  -v, --verbose          Enable verbose output"
    echo "  -h, --help             Show this help message"
    echo ""
    echo "Examples:"
    echo "  ./run_all.sh                   # Run full verified golden regression + oracle suite"
    echo "  ./run_all.sh --quick-test      # Fast 16-class inventory + 11-codec smoke check (~1s)"
    echo "  ./run_all.sh --performance-test # Generate golden_codec_performance.{csv,json}"
    echo "  ./run_all.sh -m hardware       # Legacy root verilogs/ Verilator/Yosys audit"
}

resolve_python() {
    if [[ -n "${PYTHON_BIN:-}" && -x "${PYTHON_BIN}" ]]; then
        echo "$PYTHON_BIN"
        return 0
    fi
    if [[ -n "${VIRTUAL_ENV:-}" && -x "${VIRTUAL_ENV}/bin/python3" ]]; then
        echo "${VIRTUAL_ENV}/bin/python3"
        return 0
    fi
    local path_py
    path_py="$(command -v python3 2>/dev/null || true)"
    # EDA wrappers (e.g. /eda/calibre/.../bin/python3) often shadow system python3 without numpy/pytest
    if [[ -n "$path_py" && "$path_py" != /eda/* ]]; then
        echo "$path_py"
        return 0
    fi
    if [[ -x "/usr/bin/python3" ]]; then
        echo "/usr/bin/python3"
        return 0
    fi
    if [[ -n "$path_py" ]]; then
        echo "$path_py"
        return 0
    fi
    return 1
}

while [[ $# -gt 0 ]]; do
    case $1 in
        -m|--mode)
            MODE="$2"
            shift 2
            ;;
        --golden)
            MODE="golden"
            shift
            ;;
        --oracles)
            MODE="oracles"
            shift
            ;;
        --triage)
            MODE="triage"
            shift
            ;;
        --full)
            MODE="full"
            shift
            ;;
        --performance-test)
            MODE="performance-test"
            shift
            ;;
        --quick-test)
            MODE="quick-test"
            shift
            ;;
        -p|--parallel)
            PARALLEL=true
            shift
            ;;
        -w|--workers)
            WORKERS="$2"
            shift 2
            ;;
        -o|--overwrite)
            OVERWRITE=true
            shift
            ;;
        --config)
            CONFIG_FILE="$2"
            shift 2
            ;;
        --output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --skip-hardware)
            SKIP_HARDWARE=true
            shift
            ;;
        -s|--skip-report)
            SKIP_REPORT=true
            shift
            ;;
        --skip-oracle)
            SKIP_ORACLE=true
            shift
            ;;
        --with-oracles)
            WITH_ORACLES=true
            shift
            ;;
        --keep-builds)
            KEEP_BUILDS=true
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            print_usage
            exit 1
            ;;
    esac
done

print_header

if ! PYTHON_EXEC="$(resolve_python)"; then
    echo -e "${RED}Error: python3 is not installed.${NC}"
    exit 1
fi
echo -e "Using Python: ${GREEN}${PYTHON_EXEC}${NC} ($(${PYTHON_EXEC} --version 2>&1))"

case $MODE in
    golden)
        PY_CMD=("$PYTHON_EXEC" "src/run_analysis.py" "--golden" "--output" "$OUTPUT_DIR")
        if [[ "$SKIP_ORACLE" == true ]]; then
            PY_CMD+=("--skip-oracle")
        fi
        if [[ "$KEEP_BUILDS" == true ]]; then
            PY_CMD+=("--keep-builds")
        fi
        echo -e "${GREEN}Running verified golden track (110 Verilator suites + oracles)...${NC}"
        "${PY_CMD[@]}"
        ;;
    oracles)
        echo -e "${GREEN}Running oracle validation and signoff matrix export...${NC}"
        "$PYTHON_EXEC" -m pytest -q scripts/validate_oracles.py
        "$PYTHON_EXEC" scripts/export_golden_signoff_matrix.py
        ;;
    triage)
        echo -e "${GREEN}Running dual-track autopsy and 19-scheme root triage...${NC}"
        "$PYTHON_EXEC" scripts/audit_raw_track.py
        "$PYTHON_EXEC" scripts/triage_remaining_eccs.py
        bash scripts/compare_dual_track.sh
        if [[ "$KEEP_BUILDS" == false ]]; then
            bash scripts/clean_verilator_builds.sh
        fi
        ;;
    quick-test|performance-test|full|benchmark|hardware|analysis|report)
        PY_CMD=("$PYTHON_EXEC" "src/run_analysis.py" "--output" "$OUTPUT_DIR")
        case $MODE in
            full)             PY_CMD+=("--full") ;;
            benchmark)        PY_CMD+=("--benchmark-only") ;;
            hardware)         PY_CMD+=("--hardware-only") ;;
            analysis)         PY_CMD+=("--analysis-only") ;;
            report)           PY_CMD+=("--report-only") ;;
            performance-test) PY_CMD+=("--performance-test") ;;
            quick-test)       PY_CMD+=("--quick-test") ;;
        esac

        if [[ "$MODE" == "hardware" || "$MODE" == "full" ]]; then
            if ! command -v verilator &> /dev/null; then
                echo -e "${YELLOW}Warning: verilator not found on PATH; Verilator simulation checks will be skipped.${NC}"
            fi
            if ! command -v yosys &> /dev/null; then
                echo -e "${YELLOW}Note: yosys not found on PATH (optional); Yosys synthesis stage will be skipped.${NC}"
            fi
        fi

        [[ "$PARALLEL" == true ]] && PY_CMD+=("--use-processes")
        [[ -n "$WORKERS" ]] && PY_CMD+=("--workers" "$WORKERS")
        [[ "$OVERWRITE" == true ]] && PY_CMD+=("--overwrite")
        [[ "$SKIP_HARDWARE" == true ]] && PY_CMD+=("--skip-hardware")
        [[ "$SKIP_REPORT" == true ]] && PY_CMD+=("--skip-report")
        [[ "$SKIP_ORACLE" == true ]] && PY_CMD+=("--skip-oracle")
        [[ "$WITH_ORACLES" == true ]] && PY_CMD+=("--with-oracles")
        [[ "$VERBOSE" == true ]] && PY_CMD+=("--verbose")
        [[ -n "$CONFIG_FILE" ]] && PY_CMD+=("--config" "$CONFIG_FILE")

        echo -e "${GREEN}Running: ${PY_CMD[*]}${NC}"
        "${PY_CMD[@]}"
        ;;
    *)
        echo -e "${RED}Error: Invalid mode '$MODE'${NC}"
        print_usage
        exit 1
        ;;
esac

echo -e "${GREEN}CORE-CC process completed successfully!${NC}"
