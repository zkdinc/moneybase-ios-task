#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "=============================="
echo "  SwiftLint"
echo "=============================="

if ! command -v swiftlint &>/dev/null; then
    echo ""
    echo "SwiftLint is not installed."
    echo "Install it with:  brew install swiftlint"
    echo ""
    exit 1
fi

echo ""
echo "SwiftLint $(swiftlint version)"
echo ""

swiftlint lint \
    --config "$ROOT_DIR/.swiftlint.yml" \
    --path "$ROOT_DIR" \
    2>/dev/null

EXIT_CODE=$?

if [[ $EXIT_CODE -eq 0 ]]; then
    echo ""
    echo "No violations found."
fi

exit $EXIT_CODE
