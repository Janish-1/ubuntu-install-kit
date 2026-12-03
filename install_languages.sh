#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Installing programming languages and runtimes..."

echo "🐍 Installing Ubuntu's default Python and Python 3.13..."
bash scripts/install_python.sh

echo "🟢 Installing Node.js..."
bash scripts/install_nodejs.sh

echo "🍃 Installing MongoDB for local MERN development..."
bash scripts/install_mongodb.sh

echo "☕ Installing Java (OpenJDK 17)..."
bash scripts/install_java.sh

echo "🐘 Installing PHP 8.4..."
bash scripts/install_php84.sh

echo "🦀 Installing Rust..."
bash scripts/install_rust.sh

echo "🧰 Installing Tauri system prerequisites..."
bash scripts/install_tauri_prerequisites.sh

echo "📦 Ensuring Snap is available for Flutter and Android Studio..."
bash scripts/install_snapd.sh

echo "🦋 Installing Flutter..."
if command -v flutter >/dev/null 2>&1; then
  echo "✅ Flutter already installed."
else
  sudo snap install flutter --classic
fi

echo "🤖 Installing Android Studio..."
bash scripts/install_android_studio.sh

echo "Language and development environment installation scripts completed."
echo "Open Android Studio to complete Android SDK setup, then run 'flutter doctor'."
