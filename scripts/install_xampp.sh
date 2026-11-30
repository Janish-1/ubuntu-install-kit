#!/usr/bin/env bash
set -Eeuo pipefail

VERSION="8.4.28"
INSTALLER_NAME="xampp-linux-x64-${VERSION}-0-installer.run"
DOWNLOAD_URL="https://sourceforge.net/projects/xampp/files/XAMPP%20Linux/${VERSION}/${INSTALLER_NAME}/download"

if [[ $(dpkg --print-architecture) != "amd64" ]]; then
    echo "The official XAMPP installer in this script supports amd64 only." >&2
    exit 1
fi

if [[ -x /opt/lampp/lampp ]]; then
    echo "XAMPP is already installed at /opt/lampp."
    exit 0
fi
if [[ -e /opt/lampp ]]; then
    echo "/opt/lampp already exists but does not contain a working XAMPP install; refusing to overwrite it." >&2
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/apt_helpers.sh"
apt_install_missing_packages ca-certificates curl

temporary_directory="$(mktemp -d)"
installer_path="$temporary_directory/$INSTALLER_NAME"
cleanup() {
    rm -f "$installer_path"
    rmdir "$temporary_directory" 2>/dev/null || true
}
trap cleanup EXIT

echo "Downloading official XAMPP ${VERSION} installer..."
curl --fail --location --retry 3 "$DOWNLOAD_URL" --output "$installer_path"

installer_size="$(stat -c '%s' "$installer_path")"
if (( installer_size < 100000000 )); then
    echo "Downloaded file is unexpectedly small; refusing to run it." >&2
    exit 1
fi

chmod +x "$installer_path"
echo "Installing XAMPP under /opt/lampp..."
sudo "$installer_path" --mode unattended

if [[ ! -x /opt/lampp/lampp ]]; then
    echo "XAMPP installer completed, but /opt/lampp/lampp was not found." >&2
    exit 1
fi

echo "XAMPP ${VERSION} installed. Start the stack when needed with:"
echo "  sudo /opt/lampp/lampp start"
echo "XAMPP includes its own PHP; system PHP extensions are installed separately."
