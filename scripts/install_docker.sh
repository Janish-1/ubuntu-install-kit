#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/apt_helpers.sh"

if [[ ! -r /etc/os-release ]]; then
    echo "Cannot identify this operating system." >&2
    exit 1
fi
source /etc/os-release
if [[ "${ID:-}" != "ubuntu" || -z "${VERSION_CODENAME:-}" ]]; then
    echo "Docker installer supports Ubuntu releases with a VERSION_CODENAME." >&2
    exit 1
fi

package_installed() {
    dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null | grep -qx installed
}

if command -v docker >/dev/null 2>&1 &&
    docker compose version >/dev/null 2>&1; then
    echo "Docker Engine and the Compose plugin are already installed."
    exit 0
fi

docker_cli_exists=false
if command -v docker >/dev/null 2>&1; then
    if package_installed docker.io ||
        package_installed docker-compose-v2 ||
        package_installed podman-docker; then
        echo "An Ubuntu or Podman Docker-compatible CLI is installed, but Compose is unavailable." >&2
        echo "This script will not replace that engine; install a compatible Compose plugin for it first." >&2
        exit 1
    fi
    docker_cli_exists=true
else
    conflicting_packages=(
        docker.io docker-compose docker-compose-v2 docker-doc
        docker-buildx podman-docker containerd runc
    )
    conflicts=()
    for package in "${conflicting_packages[@]}"; do
        if package_installed "$package"; then
            conflicts+=("$package")
        fi
    done
    if ((${#conflicts[@]})); then
        printf 'Conflicting Docker packages are installed: %s\n' "${conflicts[*]}" >&2
        echo "Remove or resolve them manually before installing Docker Engine from Docker's repository." >&2
        exit 1
    fi
fi

apt_install_missing_packages ca-certificates curl

sudo install -m 0755 -d /etc/apt/keyrings
if [[ ! -s /etc/apt/keyrings/docker.asc ]]; then
    temporary_key="$(mktemp)"
    trap 'rm -f "$temporary_key"' EXIT
    curl --fail --location --retry 3 \
        https://download.docker.com/linux/ubuntu/gpg \
        --output "$temporary_key"
    sudo install -m 0644 "$temporary_key" /etc/apt/keyrings/docker.asc
    rm -f "$temporary_key"
    trap - EXIT
fi

architecture="$(dpkg --print-architecture)"
printf 'Types: deb\nURIs: https://download.docker.com/linux/ubuntu\nSuites: %s\nComponents: stable\nArchitectures: %s\nSigned-By: /etc/apt/keyrings/docker.asc\n' \
    "$VERSION_CODENAME" "$architecture" |
    sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null
sudo apt update

if [[ "$docker_cli_exists" == true ]]; then
    apt_install_missing_packages docker-compose-plugin
else
    apt_install_missing_packages \
        docker-ce docker-ce-cli containerd.io \
        docker-buildx-plugin docker-compose-plugin
    sudo systemctl enable --now docker
fi

if ! command -v docker >/dev/null 2>&1 ||
    ! docker compose version >/dev/null 2>&1; then
    echo "Docker or the Compose plugin is still unavailable after installation." >&2
    exit 1
fi

echo "Docker Engine and Compose are installed."
echo "Use 'sudo docker ...' unless you deliberately configure Docker group access."
