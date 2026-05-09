#!/bin/bash
# Runs coverage and lint in sequence. Exit code reflects combined result.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FAILED=0

bash "$SCRIPT_DIR/coverage.sh" || FAILED=1

echo ""
bash "$SCRIPT_DIR/lint.sh" || FAILED=1

exit $FAILED
