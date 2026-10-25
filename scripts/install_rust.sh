#!/bin/bash
set -euo pipefail

if command -v rustup >/dev/null 2>&1; then
  echo "✅ Rustup already installed."
elif command -v rustc >/dev/null 2>&1; then
  echo "✅ Rust is already installed outside rustup; leaving it unchanged."
else
  if ! command -v curl >/dev/null 2>&1; then
    echo "Installing curl, required by the Rust installer..."
    sudo apt update
    sudo apt install -y curl
  fi

  echo "Installing Rust using rustup..."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi

if [ -f "$HOME/.cargo/env" ]; then
  source "$HOME/.cargo/env"
fi

if command -v rustc >/dev/null 2>&1; then
  echo "✅ Rust already installed: $(rustc --version)"
elif command -v rustup >/dev/null 2>&1; then
  if ! rustup toolchain list | grep -q '^stable-'; then
    rustup toolchain install stable
  fi
  rustup default stable
  echo "✅ Rust toolchain ready: $(rustc --version)"
fi
