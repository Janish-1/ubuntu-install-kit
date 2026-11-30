#!/usr/bin/env bash
set -euo pipefail

if command -v baobab >/dev/null 2>&1; then
    echo "Baobab is already installed."
    exit 0
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/apt_helpers.sh"
apt_install_missing_packages baobab