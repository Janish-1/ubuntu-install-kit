#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

CURRENT_STEP="preflight"
trap 'status=$?; printf "ERROR: %s failed (exit %s, line %s).\n" "$CURRENT_STEP" "$status" "$LINENO" >&2; exit "$status"' ERR

if [[ $EUID -eq 0 ]]; then
    echo "Run this installer as your regular user; it uses sudo when needed." >&2
    exit 1
fi

for command_name in bash sudo apt-get; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "Required command not found: $command_name" >&2
        exit 1
    fi
done

sudo -v

run_step() {
    local script="$1"
    local privilege="${2:-user}"
    local path="$SCRIPT_DIR/$script"

    CURRENT_STEP="$script"
    if [[ ! -f "$path" ]]; then
        echo "Required installer not found: $path" >&2
        return 1
    fi

    printf '\n========== %s ==========\n' "$script"
    if [[ "$privilege" == "root" ]]; then
        sudo bash "$path"
    else
        bash "$path"
    fi
}

echo "This installs the available tools, languages, and databases in dependency order."
echo "The installer stops and reports the step if any script fails."

# Base build dependencies and package managers first.
run_step critical/run_first.sh
run_step scripts/install_snapd.sh

# Languages and runtimes before tools that depend on them.
CURRENT_STEP="Flutter"
if command -v flutter >/dev/null 2>&1; then
    echo "Flutter is already installed."
else
    sudo snap install flutter --classic
fi

run_step scripts/install_git.sh
# Installs Ubuntu's default Python alongside the explicit Python 3.13 runtime.
run_step scripts/install_python.sh
run_step scripts/install_nodejs.sh
run_step scripts/install_java.sh
run_step scripts/install_php84.sh
run_step scripts/install_xampp.sh
run_step scripts/install_rust.sh
run_step scripts/install_tauri_prerequisites.sh
run_step scripts/install_android_studio.sh

# Desktop applications and development tools.
run_step scripts/install_libreoffice.sh
run_step scripts/install_gimp.sh
run_step scripts/install_chrome.sh
run_step scripts/install_baobab.sh
run_step scripts/install_blueman.sh
run_step scripts/install_gedit.sh
run_step scripts/install_xarchiver.sh
run_step scripts/install_filezilla.sh
run_step scripts/install_freefilesync.sh
run_step scripts/create_freefilesync_shortcut.sh
run_step scripts/install_jupyter.sh
run_step scripts/install_gradle.sh
run_step scripts/install_composer.sh
run_step scripts/install_ffmpeg.sh
run_step scripts/install_docker.sh
run_step scripts/install_virtualization.sh
run_step scripts/install_cpp_graphics.sh
run_step scripts/install_inotifytools.sh

# Databases before database clients.
run_step scripts/install_mongodb.sh
run_step scripts/install_compass.sh root
run_step scripts/install_postgresql.sh
run_step scripts/install_redis.sh
run_step scripts/install_sqlite.sh

# Remaining utilities and integrations.
run_step scripts/install_smb.sh
run_step scripts/install_rsync.sh
run_step scripts/install_discord.sh
run_step scripts/install_ngrok.sh
run_step scripts/install_teamviewer.sh
run_step scripts/install_qbittorrent.sh
run_step critical/install_system_monitor.sh

echo
echo "All selected installation steps completed."
echo "Android Studio may still need its first-run SDK setup."
echo "Start XAMPP manually with: sudo /opt/lampp/lampp start"
echo "MariaDB is included with XAMPP; the separate MySQL server installer was skipped to avoid port conflicts."
echo "FTP setup and hardware-specific HDD mounting were not run."
