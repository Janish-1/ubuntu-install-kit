#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if (($# > 0)); then
    echo "Usage: bash tests/run_tests.sh" >&2
    exit 2
fi

exec bash "$SCRIPT_DIR/check_installs.sh"
