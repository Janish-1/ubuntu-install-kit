#!/bin/bash
set -e

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "🔄 Starting installation of tools..."

# Execute individual installation scripts
echo "📦 Installing snapd..."
bash scripts/install_snapd.sh

echo "📦 Installing Git..."
bash scripts/install_git.sh

echo "📦 Installing VS Code..."
bash scripts/install_vscode.sh

echo "📱 Installing Android Studio..."
bash scripts/install_android_studio.sh

echo "🤖 Setting up Android SDK Command-Line Tools..."
bash scripts/setup_android_sdk_path.sh

echo "📄 Installing LibreOffice..."
bash scripts/install_libreoffice.sh

echo "🎨 Installing GIMP..."
bash scripts/install_gimp.sh

# 🧭 Web Browsers
echo "🌐 Installing Google Chrome..."
bash scripts/install_chrome.sh

# Developer tools
echo "📓 Installing Jupyter Notebook..."
bash scripts/install_jupyter.sh

echo "🔧 Installing Gradle..."
bash scripts/install_gradle.sh

echo "🎼 Installing Composer..."
bash scripts/install_composer.sh

# Programs
echo "💻 Installing TeamViewer..."
bash scripts/install_teamviewer.sh

echo "📂 Installing SMB..."
bash scripts/install_smb.sh

echo "🌐 Installing FileZilla..."
bash scripts/install_filezilla.sh

echo "📡 Setting up FTP..."
bash scripts/setup_ftp.sh

echo "🔁 Installing RSync..."
bash scripts/install_rsync.sh

echo "💬 Installing Discord..."
bash scripts/install_discord.sh

echo "🌀 Installing Ngrok..."
bash scripts/install_ngrok.sh

# Databases
echo "🐬 Installing MySQL..."
bash scripts/install_mysql.sh

echo "🐘 Installing PostgreSQL..."
bash scripts/install_postgresql.sh

echo "🍃 Installing MongoDB..."
bash scripts/install_mongodb.sh

echo "🔴 Installing Redis..."
bash scripts/install_redis.sh

echo "📊 Installing SQLite..."
bash scripts/install_sqlite.sh

# Torrent Client
echo "🌊 Installing qBittorrent..."
bash scripts/install_qbittorrent.sh

echo "🎉 All tools, programming languages, and databases installed and up-to-date!"
