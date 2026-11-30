#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/apt_helpers.sh"

apt_install_missing_packages \
    build-essential cmake git \
    qt6-base-dev qt6-base-dev-tools qt6-tools-dev qt6-tools-dev-tools \
    ffmpeg libsqlite3-dev sqlite3 libinotifytools0-dev qtmultimedia5-dev

qmake6 --version
ffmpeg -version
# git clone https://github.com/cameron314/concurrentqueue.git
