#!/bin/bash

echo "📦 Checking LibreOffice installation..."

if command -v libreoffice &> /dev/null
then
    echo "✅ LibreOffice is already installed."
else
    echo "🚀 Installing LibreOffice..."
    sudo apt update
    sudo apt install -y libreoffice
    echo "✅ LibreOffice installed successfully."
fi

echo "🔤 Installing extra fonts..."
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/apt_helpers.sh"
apt_install_missing_packages \
    fonts-dejavu fonts-liberation fonts-noto fonts-freefont-ttf \
    ttf-mscorefonts-installer fonts-roboto

echo "✅ Fonts installed successfully."
