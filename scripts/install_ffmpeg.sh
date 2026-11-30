#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/apt_helpers.sh"

if command -v ffmpeg >/dev/null 2>&1; then
    echo "FFmpeg is already installed: $(ffmpeg -version | sed -n '1p')"
    exit 0
fi

apt_install_missing_packages ffmpeg

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "FFmpeg installation did not provide the ffmpeg command." >&2
    exit 1
fi
echo "FFmpeg installed: $(ffmpeg -version | sed -n '1p')"
