#!/bin/bash
set -euo pipefail

echo "Installing Tauri build prerequisites..."
sudo apt update

if apt-cache show libwebkit2gtk-4.1-dev >/dev/null 2>&1; then
  WEBKIT_PACKAGE="libwebkit2gtk-4.1-dev"
elif apt-cache show libwebkit2gtk-4.0-dev >/dev/null 2>&1; then
  WEBKIT_PACKAGE="libwebkit2gtk-4.0-dev"
else
  echo "Error: no supported WebKitGTK development package is available from configured apt repositories." >&2
  exit 1
fi

PACKAGES=(
  build-essential
  curl
  wget
  file
  libxdo-dev
  libssl-dev
  librsvg2-dev
  libayatana-appindicator3-dev
  "$WEBKIT_PACKAGE"
)
MISSING_PACKAGES=()

for package in "${PACKAGES[@]}"; do
  if ! dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null | grep -qx installed; then
    MISSING_PACKAGES+=("$package")
  fi
done

if [ "${#MISSING_PACKAGES[@]}" -eq 0 ]; then
  echo "✅ Tauri build prerequisites already installed."
  exit 0
fi

sudo apt update
sudo apt install -y "${MISSING_PACKAGES[@]}"

echo "✅ Tauri system prerequisites installed."
echo "Create Tauri projects with the project-local CLI (for example, npm create tauri-app@latest)."
