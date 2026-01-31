#!/usr/bin/env bash
set -e

if ! command -v alacritty -v &>/dev/null; then
  if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    sudo apt install -y alacritty
  elif [[ "$OS" == "fedora" ]]; then
    sudo dnf -y install alacritty
  fi
  echo "🎉 Alacritty installed successfully!"
else
  echo "✅ Alacritty already installed, skipping..."
fi

echo "📂 Stowing Alacritty configuration file..."
stow -v -t "${HOME}" alacritty
