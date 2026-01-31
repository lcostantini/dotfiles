#!/usr/bin/env bash
set -e

if ! command -v ghostty &>/dev/null; then
  if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    snap install ghostty --classic
  elif [[ "$OS" == "fedora" ]]; then
    sudo dnf install -y ghostty
  fi
  echo "🎉 ghostty installed successfully!"
else
  echo "✅ ghostty already installed, skipping..."
fi

echo "📂 Stowing ghostty configuration files..."
mkdir -p "${HOME}/.config/ghostty"
stow -v -t "${HOME}/.config/ghostty" ghostty
