#!/bin/bash
set -euo pipefail

if command -v node >/dev/null 2>&1; then
  echo "✅ Node.js already installed: $(node --version)"
  exit 0
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "📦 Installing curl, required to install nvm..."
  sudo apt update
  sudo apt install -y curl
fi

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  echo "📦 Installing nvm..."
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi

if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  echo "Error: nvm installation did not create $NVM_DIR/nvm.sh." >&2
  exit 1
fi

# shellcheck disable=SC1091
source "$NVM_DIR/nvm.sh"

if nvm ls --no-colors | grep -Eq '^[[:space:]]*(->[[:space:]]*)?v[0-9]+\.'; then
  echo "✅ A Node.js version is already installed through nvm."
  nvm use node
else
  echo "📦 Installing the latest Node.js LTS..."
  nvm install --lts
  nvm alias default 'lts/*'
  nvm use default
fi

echo "🎉 Node.js $(node --version) and npm $(npm --version) are ready."
