#!/usr/bin/env bash
set -uo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PASS_COUNT=0
FAIL_COUNT=0
SKIP_COUNT=0

pass() {
    printf 'PASS  %s\n' "$1"
    PASS_COUNT=$((PASS_COUNT + 1))
}

fail() {
    printf 'FAIL  %s\n' "$1"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

skip() {
    printf 'SKIP  %s\n' "$1"
    SKIP_COUNT=$((SKIP_COUNT + 1))
}

check_command() {
    local label="$1"
    local command_name="$2"

    if command -v "$command_name" >/dev/null 2>&1; then
        pass "$label ($command_name)"
    else
        fail "$label: command not found ($command_name)"
    fi
}

check_commands() {
    local label="$1"
    shift
    local command_name

    for command_name in "$@"; do
        check_command "$label" "$command_name"
    done
}

package_installed() {
    dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null |
        grep -qx installed
}

check_packages() {
    local label="$1"
    shift
    local package
    local missing=()

    for package in "$@"; do
        if ! package_installed "$package"; then
            missing+=("$package")
        fi
    done

    if ((${#missing[@]} == 0)); then
        pass "$label"
    else
        fail "$label: missing ${missing[*]}"
    fi
}

check_executable() {
    local label="$1"
    local path="$2"

    if [[ -x "$path" ]]; then
        pass "$label ($path)"
    else
        fail "$label: executable not found ($path)"
    fi
}

check_file() {
    local label="$1"
    local path="$2"

    if [[ -f "$path" ]]; then
        pass "$label ($path)"
    else
        fail "$label: file not found ($path)"
    fi
}

check_run() {
    local label="$1"
    shift

    if "$@" >/dev/null 2>&1; then
        pass "$label"
    else
        fail "$label: command failed"
    fi
}

unit_exists() {
    systemctl list-unit-files --no-legend --no-pager "$1" 2>/dev/null |
        awk -v unit="$1" '$1 == unit { found = 1 } END { exit !found }'
}

check_unit_active() {
    local unit="$1"

    if ! unit_exists "$unit"; then
        fail "$unit: systemd unit not found"
    elif systemctl is-active --quiet "$unit"; then
        pass "$unit is active"
    else
        fail "$unit is not active"
    fi
}

check_unit_enabled() {
    local unit="$1"

    if ! unit_exists "$unit"; then
        fail "$unit: systemd unit not found"
    elif systemctl is-enabled --quiet "$unit"; then
        pass "$unit is enabled"
    else
        fail "$unit is not enabled at boot"
    fi
}

printf 'Read-only install checks for %s\n\n' "$ROOT_DIR"
printf 'GUI applications are checked for installed launchers; this script does not open them.\n'
printf 'Services are checked, not started or enabled.\n\n'

check_packages "Base build dependencies" \
    build-essential pkg-config libcairo2-dev libpango1.0-dev \
    libjpeg-dev libgif-dev librsvg2-dev

check_command "Snap package manager" snap
check_unit_active snapd.socket

check_command "Flutter SDK" flutter
check_command "Git" git
check_commands "Python tools" python3 pip3
check_run "Python 3 smoke test" python3 -c 'import sys; assert sys.version_info >= (3, 0)'
check_command "Python 3.13 interpreter" python3.13
check_run "Python 3.13 version smoke test" \
    python3.13 -c 'import sys; assert sys.version_info[:2] == (3, 13)'
if command -v python3.13 >/dev/null 2>&1; then
    python313_venv="$(mktemp -d)"
    if python3.13 -m venv "$python313_venv/env" >/dev/null 2>&1 &&
        "$python313_venv/env/bin/python" -m pip --version >/dev/null 2>&1; then
        pass "Python 3.13 venv and pip smoke test"
    else
        fail "Python 3.13 venv or pip is not working"
    fi
    rm -rf -- "$python313_venv"
fi

NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if ! command -v node >/dev/null 2>&1 && [[ -s "$NVM_DIR/nvm.sh" ]]; then
    source "$NVM_DIR/nvm.sh"
fi
check_commands "Node.js tools" node npm
check_run "Node.js smoke test" node -e 'if (process.versions.node.length === 0) process.exit(1)'

check_commands "Java 17 tools" java javac
if command -v java >/dev/null 2>&1 && java -version 2>&1 | grep -q '"17'; then
    pass "Java runtime is version 17"
else
    fail "Java runtime is not version 17"
fi
if command -v javac >/dev/null 2>&1 && javac -version 2>&1 | grep -q '17'; then
    pass "Java compiler is version 17"
else
    fail "Java compiler is not version 17"
fi

check_packages "PHP 8.4 runtime and extensions" \
    php8.4-cli php8.4-fpm php8.4-common php8.4-bcmath php8.4-bz2 \
    php8.4-curl php8.4-gd php8.4-gmp php8.4-intl php8.4-mbstring \
    php8.4-opcache php8.4-readline php8.4-xml php8.4-zip php8.4-mysql
check_command "PHP 8.4 CLI" php8.4
check_run "PHP 8.4 runtime smoke test" php8.4 -r 'if (PHP_VERSION_ID < 80400 || PHP_VERSION_ID >= 80500) exit(1);'

check_executable "XAMPP controller" /opt/lampp/lampp

if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi
check_commands "Rust toolchain" rustc cargo
check_run "Rust compiler smoke test" rustc --version

check_packages "Tauri build prerequisites" \
    build-essential curl wget file libxdo-dev libssl-dev librsvg2-dev \
    libayatana-appindicator3-dev
if package_installed libwebkit2gtk-4.1-dev ||
    package_installed libwebkit2gtk-4.0-dev; then
    pass "Tauri WebKitGTK development package"
else
    fail "Tauri WebKitGTK development package is missing"
fi

if command -v snap >/dev/null 2>&1 && snap list android-studio >/dev/null 2>&1; then
    pass "Android Studio Snap package"
else
    fail "Android Studio Snap package is missing"
fi
check_command "LibreOffice" libreoffice
check_command "GIMP" gimp
check_command "Google Chrome" google-chrome
check_command "Baobab" baobab
check_packages "Blueman" blueman
check_command "gedit" gedit
check_command "Xarchiver" xarchiver
check_command "FileZilla" filezilla
check_executable "FreeFileSync" /opt/FreeFileSync/FreeFileSync
check_file "FreeFileSync desktop shortcut" "$HOME/.local/share/applications/freefilesync.desktop"

check_command "Jupyter Notebook" jupyter-notebook
check_run "Jupyter Notebook CLI smoke test" jupyter-notebook --version
check_command "Gradle" gradle
check_run "Gradle CLI smoke test" gradle --version
check_command "Composer" composer
check_run "Composer CLI smoke test" composer --version --no-ansi
check_command "FFmpeg" ffmpeg
check_run "FFmpeg CLI smoke test" ffmpeg -version

check_command "Docker CLI" docker
check_run "Docker Compose plugin" docker compose version
check_unit_active docker.service
check_unit_enabled docker.service

check_packages "QEMU/KVM and virt-manager packages" \
    qemu-system-x86 libvirt-daemon-system libvirt-clients \
    virt-manager bridge-utils virtinst
check_commands "Virtualization tools" virsh virt-manager
if unit_exists libvirtd.service; then
    check_unit_active libvirtd.service
    check_unit_enabled libvirtd.service
elif unit_exists virtqemud.socket; then
    check_unit_active virtqemud.socket
    check_unit_enabled virtqemud.socket
    if unit_exists virtnetworkd.socket; then
        check_unit_active virtnetworkd.socket
        check_unit_enabled virtnetworkd.socket
    fi
else
    fail "No supported libvirt service or socket unit found"
fi
if [[ -e /dev/kvm ]]; then
    pass "KVM device is available"
else
    skip "KVM device unavailable (check firmware or host virtualization settings)"
fi

check_packages "C++ graphics development packages" \
    cmake qt6-base-dev qt6-base-dev-tools qt6-tools-dev \
    qt6-tools-dev-tools qtmultimedia5-dev libsqlite3-dev \
    libinotifytools0-dev
check_command "Qt 6 qmake" qmake6
check_command "inotifywait" inotifywait

check_command "MongoDB server" mongod
check_unit_active mongod.service
check_unit_enabled mongod.service
if command -v mongosh >/dev/null 2>&1; then
    check_run "MongoDB local ping" mongosh --quiet \
        'mongodb://127.0.0.1:27017/?serverSelectionTimeoutMS=2000' \
        --eval 'quit(db.runCommand({ping: 1}).ok === 1 ? 0 : 1)'
else
    skip "MongoDB client ping (mongosh is not installed)"
fi
check_command "MongoDB Compass" mongodb-compass

check_command "PostgreSQL client" psql
check_unit_active postgresql.service
check_unit_enabled postgresql.service
check_command "PostgreSQL readiness probe" pg_isready
check_run "PostgreSQL local readiness" pg_isready -t 2

check_command "Redis server" redis-server
check_unit_active redis-server.service
check_unit_enabled redis-server.service
check_command "Redis client" redis-cli
check_run "Redis local ping" redis-cli ping

check_command "SQLite CLI" sqlite3
check_run "SQLite in-memory query" sqlite3 :memory: 'select 1;'
check_packages "SMB/CIFS client tools" gvfs-backends smbclient cifs-utils
check_command "rsync" rsync
check_command "Discord" discord
check_command "ngrok" ngrok
check_command "TeamViewer" teamviewer
check_command "qBittorrent" qbittorrent

check_packages "System monitor dependencies" \
    gnome-shell-extension-manager gnome-tweaks gir1.2-gtop-2.0 \
    gir1.2-nm-1.0 gir1.2-clutter-1.0 lm-sensors
METRICS_DIR="$HOME/.local/bin/system-metrics"
check_executable "System metrics summary script" "$METRICS_DIR/system_info.sh"
check_file "System monitor GNOME extension metadata" \
    "$HOME/.local/share/gnome-shell/extensions/system-monitor@local/metadata.json"
if [[ -x "$METRICS_DIR/system_info.sh" ]]; then
    check_run "System metrics script smoke test" "$METRICS_DIR/system_info.sh"
fi

printf '\nSummary: %d passed, %d failed, %d skipped\n' \
    "$PASS_COUNT" "$FAIL_COUNT" "$SKIP_COUNT"

if ((FAIL_COUNT > 0)); then
    exit 1
fi
