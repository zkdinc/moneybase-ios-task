#!/bin/bash
set -e

PACKAGES=("Domain" "Data" "Presentation")
REPORT_DIR="coverage-reports"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Returns the llvm-cov --ignore-filename-regex for each package.
# Transitive deps (Core, Domain sources) are excluded from Data/Presentation
# so numbers reflect only that package's own code.
# SwiftUI View files are excluded from Presentation — they require a rendering
# context and belong in UI tests, not unit tests.
ignore_pattern_for() {
    case "$1" in
        Domain)       echo "/Tests/" ;;
        Data)         echo "/Tests/|Core/Sources|Domain/Sources" ;;
        Presentation) echo "/Tests/|Domain/Sources|StockRowView\.swift|StockDetailView\.swift|StockListView\.swift|CoordinatorView\.swift" ;;
    esac
}

echo "=============================="
echo "  Code Coverage"
echo "=============================="

mkdir -p "$ROOT_DIR/$REPORT_DIR"

for PACKAGE in "${PACKAGES[@]}"; do
    echo ""
    echo "▶ Running $PACKAGE tests with coverage..."

    swift test \
        --enable-code-coverage \
        --package-path "$ROOT_DIR/Packages/$PACKAGE" \
        2>&1 | grep -E "passed|failed|error:" || true

    BINARY=$(find "$ROOT_DIR/Packages/$PACKAGE/.build" \
        -name "${PACKAGE}PackageTests" \
        -not -path "*dSYM*" \
        -type f 2>/dev/null | head -1)

    PROFDATA=$(find "$ROOT_DIR/Packages/$PACKAGE/.build" \
        -name "default.profdata" \
        2>/dev/null | head -1)

    if [[ -z "$BINARY" || -z "$PROFDATA" ]]; then
        echo "  ⚠  Could not locate coverage artifacts for $PACKAGE"
        continue
    fi

    IGNORE_REGEX="$(ignore_pattern_for "$PACKAGE")"

    echo ""
    echo "  Coverage summary for $PACKAGE:"
    xcrun llvm-cov report "$BINARY" \
        -instr-profile="$PROFDATA" \
        --ignore-filename-regex="$IGNORE_REGEX" \
        2>/dev/null

    mkdir -p "$ROOT_DIR/$REPORT_DIR/$PACKAGE"
    xcrun llvm-cov show "$BINARY" \
        -instr-profile="$PROFDATA" \
        --format=html \
        --output-dir="$ROOT_DIR/$REPORT_DIR/$PACKAGE" \
        --ignore-filename-regex="$IGNORE_REGEX" \
        2>/dev/null

    echo "  HTML report -> $REPORT_DIR/$PACKAGE/index.html"
done

echo ""
echo "All reports saved under $REPORT_DIR/"
echo "Open any index.html in a browser to view line-by-line coverage."
