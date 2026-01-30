#!/usr/bin/env bash
set -e

OS=$(. /etc/os-release && echo $ID)
echo "📦 Installing NeoVim for $OS..."

if ! command -v nvim -v &>/dev/null; then
  if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    echo "📝 nvim not found, installing..."
    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
    sudo rm -rf /opt/nvim
    sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
    rm nvim-linux-x86_64.tar.gz
  elif [[ "$OS" == "fedora" ]]; then
    echo "📝 nvim not found, installing..."
    sudo dnf -y install neovim
  fi
else
  echo "✅ nvim already installed, skipping..."
fi
echo "NeoVim installed"

echo "📂 Stowing nvim configuration files..."
stow -v -t "${HOME}" nvim
