#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your regular user; it uses sudo when needed." >&2
    exit 1
fi

unit_exists() {
    systemctl list-unit-files --no-legend --no-pager "$1" 2>/dev/null |
        awk -v unit="$1" '$1 == unit { found = 1 } END { exit !found }'
}

add_if_installed() {
    local unit="$1"

    if unit_exists "$unit"; then
        SERVICE_UNITS+=("$unit")
    else
        printf 'SKIP  %s is not installed.\n' "$unit"
    fi
}

start_xampp() {
    local lampp="/opt/lampp/lampp"
    local status_output
    local status_code=0
    local missing=()

    printf '%s\n' "Starting the XAMPP stack..."
    if ! sudo "$lampp" start; then
        printf '%s\n' "ERROR: XAMPP start command failed." >&2
        return 1
    fi

    status_output="$(sudo "$lampp" status 2>&1)" || status_code=$?
    printf '%s\n' "$status_output"

    if ! grep -Eiq '^[[:space:]]*Apache is running([.]|$)' <<<"$status_output"; then
        missing+=("Apache")
    fi
    if ! grep -Eiq '^[[:space:]]*(MySQL|MariaDB) is running([.]|$)' <<<"$status_output"; then
        missing+=("MariaDB/MySQL")
    fi

    if ((${#missing[@]} > 0)); then
        printf 'ERROR: XAMPP did not report these required components as running: %s\n' \
            "${missing[*]}" >&2
        printf 'Check port conflicts and XAMPP logs under /opt/lampp/logs/.\n' >&2
        return 1
    fi

    if ((status_code != 0)); then
        printf 'WARNING: XAMPP status returned exit code %d, but Apache and MariaDB/MySQL report running.\n' \
            "$status_code" >&2
    fi
    printf '%s\n' "XAMPP Apache and MariaDB/MySQL are running."
}

SERVICE_UNITS=()

for unit in docker.service mongod.service postgresql.service \
    redis-server.service snapd.socket; do
    add_if_installed "$unit"
done

if unit_exists libvirtd.service; then
    SERVICE_UNITS+=(libvirtd.service)
elif unit_exists virtqemud.socket; then
    SERVICE_UNITS+=(virtqemud.socket)
    if unit_exists virtnetworkd.socket; then
        SERVICE_UNITS+=(virtnetworkd.socket)
    fi
else
    printf '%s\n' "SKIP  No supported libvirt service/socket is installed."
fi

if ((${#SERVICE_UNITS[@]} == 0)); then
    printf '%s\n' "No supported service units are installed; nothing to enable."
    exit 0
fi

printf '\nThe following units will be enabled at boot and started now:\n'
printf '  %s\n' "${SERVICE_UNITS[@]}"
printf '%s\n' \
    "This may start database servers and Docker. Continue only if you want all listed services running."
read -r -p "Proceed with all listed units? [y/N] " answer
case "$answer" in
    y|Y|yes|YES)
        for unit in "${SERVICE_UNITS[@]}"; do
            sudo systemctl enable --now "$unit"
            printf 'Enabled and started %s.\n' "$unit"
        done
        ;;
    *)
        printf '%s\n' "No systemd service changes made."
        exit 0
        ;;
esac

if [[ -x /opt/lampp/lampp ]]; then
    printf '%s\n' \
        "XAMPP is not a systemd unit and is not included in the boot-enabled services."
    read -r -p "Start XAMPP now for this session only? [y/N] " answer
    case "$answer" in
        y|Y|yes|YES)
            start_xampp
            ;;
        *)
            printf '%s\n' "Left XAMPP stopped."
            ;;
    esac
else
    printf '%s\n' "SKIP  XAMPP is not installed at /opt/lampp."
fi
