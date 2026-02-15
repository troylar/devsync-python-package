#!/usr/bin/env bash
#
# Pre-commit hook: runs ruff and black on staged Python files.
# Fails the commit if either tool reports errors.

set -euo pipefail

# Collect staged Python files (added, copied, modified, renamed)
STAGED_FILES=$(git diff --cached --name-only --diff-filter=ACMR -- '*.py')

if [ -z "$STAGED_FILES" ]; then
    exit 0
fi

FAILED=0

# Check if ruff is available
if command -v ruff &> /dev/null; then
    echo "Running ruff check on staged files..."
    if ! echo "$STAGED_FILES" | xargs ruff check --no-fix; then
        echo ""
        echo "ruff check failed. Fix the issues above or run: ruff check --fix ."
        FAILED=1
    fi
else
    echo "Warning: ruff not found. Skipping lint check."
    echo "Install with: pip install ruff"
fi

# Check if black is available
if command -v black &> /dev/null; then
    echo "Running black format check on staged files..."
    if ! echo "$STAGED_FILES" | xargs black --check --quiet; then
        echo ""
        echo "black format check failed. Run: black ."
        FAILED=1
    fi
else
    echo "Warning: black not found. Skipping format check."
    echo "Install with: pip install black"
fi

if [ "$FAILED" -ne 0 ]; then
    echo ""
    echo "Pre-commit checks failed. Please fix the issues and stage your changes again."
    exit 1
fi

echo "Pre-commit checks passed."
exit 0
