#!/bin/bash
set -euo pipefail

PACKAGES=(
  php8.4-cli
  php8.4-fpm
  php8.4-common
  php8.4-bcmath
  php8.4-bz2
  php8.4-curl
  php8.4-gd
  php8.4-gmp
  php8.4-intl
  php8.4-mbstring
  php8.4-opcache
  php8.4-readline
  php8.4-xml
  php8.4-zip
  php8.4-mysql
)
MISSING_PACKAGES=()

for package in "${PACKAGES[@]}"; do
  if ! dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null | grep -qx installed; then
    MISSING_PACKAGES+=("$package")
  fi
done

if [ "${#MISSING_PACKAGES[@]}" -eq 0 ]; then
  echo "✅ PHP 8.4 and the requested extensions are already installed."
  exit 0
fi

source /etc/os-release
UBUNTU_CODENAME="${VERSION_CODENAME:-}"

case "$UBUNTU_CODENAME" in
  resolute)
    if grep -Rqs 'ppa.launchpadcontent.net/ondrej/php' /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
      echo "Removing the unsupported Ondřej PPA entry for Ubuntu $UBUNTU_CODENAME..."
      if ! command -v add-apt-repository >/dev/null 2>&1; then
        echo "Error: add-apt-repository is needed to remove the broken PHP PPA." >&2
        exit 1
      fi
      sudo add-apt-repository --remove -y ppa:ondrej/php
    fi

    if ! grep -Rqs 'packages.sury.org/php' /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
      echo "Adding the packages.sury.org PHP repository for Ubuntu $UBUNTU_CODENAME..."
      sudo apt update
      sudo apt install -y ca-certificates curl lsb-release
      keyring_deb="$(mktemp --suffix=.deb)"
      trap 'rm -f "$keyring_deb"' EXIT
      curl -fsSLo "$keyring_deb" https://packages.sury.org/debsuryorg-archive-keyring.deb
      sudo dpkg -i "$keyring_deb"
      printf 'deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ %s main\n' "$UBUNTU_CODENAME" |
        sudo tee /etc/apt/sources.list.d/php.list >/dev/null
    fi
    ;;
  jammy|noble)
    if ! grep -Rqs 'ondrej/php' /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
      echo "Adding the Ondřej PHP package repository for Ubuntu $UBUNTU_CODENAME..."
      if ! command -v add-apt-repository >/dev/null 2>&1; then
        sudo apt update
        sudo apt install -y software-properties-common
      fi
      sudo add-apt-repository -y ppa:ondrej/php
    fi
    ;;
  *)
    echo "Error: PHP 8.4 repository setup is not configured for Ubuntu '$UBUNTU_CODENAME'." >&2
    echo "No repository was added. Configure a PHP repository that supports this Ubuntu release, then retry." >&2
    exit 1
    ;;
esac

sudo apt update
sudo apt install -y "${MISSING_PACKAGES[@]}"
echo "✅ PHP 8.4 and requested extensions installed."
