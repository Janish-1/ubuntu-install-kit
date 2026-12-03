#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this installer as your regular user; it uses sudo when needed." >&2
    exit 1
fi

if [[ ! -r /etc/os-release ]]; then
    echo "Cannot identify this operating system." >&2
    exit 1
fi

source /etc/os-release

echo "Installing the Ubuntu default Python and Python 3.13 side by side..."
sudo apt update
sudo apt install -y python3 python3-pip python3-venv

package_available() {
    apt-cache show "$1" >/dev/null 2>&1
}

if ! package_available python3.13 || ! package_available python3.13-venv; then
    case "${ID:-}" in
        ubuntu)
            case "${VERSION_CODENAME:-}" in
                jammy|noble|resolute)
                    ;;
                *)
                    echo "Python 3.13 is unavailable in the configured apt repositories, and the Deadsnakes PPA is not verified for ${VERSION_CODENAME:-this Ubuntu release}." >&2
                    exit 1
                    ;;
            esac
            ;;
        *)
            echo "Python 3.13 is unavailable in the configured apt repositories. The Deadsnakes PPA is only supported here for Ubuntu." >&2
            exit 1
            ;;
    esac

    if ! grep -Rqs 'ppa.launchpadcontent.net/deadsnakes/ppa' \
        /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
        if ! command -v add-apt-repository >/dev/null 2>&1; then
            sudo apt install -y software-properties-common
        fi
        sudo add-apt-repository -y ppa:deadsnakes/ppa
        sudo apt update
    fi
fi

sudo apt install -y python3.13 python3.13-venv

venv_dir="$(mktemp -d)"
trap 'rm -rf -- "$venv_dir"' EXIT
if ! python3.13 -c 'import sys; assert sys.version_info[:2] == (3, 13)' ||
    ! python3.13 -m venv "$venv_dir/env" ||
    ! "$venv_dir/env/bin/python" -m pip --version; then
    echo "Python 3.13 or its venv/pip support is not working after installation." >&2
    exit 1
fi
rm -rf -- "$venv_dir"
trap - EXIT

echo "Python 3.13 is installed as 'python3.13'; the system 'python3' default was not changed."
echo "Create isolated Python 3.13 environments with: python3.13 -m venv .venv"
