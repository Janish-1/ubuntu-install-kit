#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

echo "Running critical setup scripts..."
bash "$SCRIPT_DIR/critical/run_first.sh"
echo "Critical setup scripts completed."
