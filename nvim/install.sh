#!/usr/bin/env bash
set -e

if ! command -v nvim -v &>/dev/null; then
  if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
    sudo rm -rf /opt/nvim
    sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
    rm nvim-linux-x86_64.tar.gz
  elif [[ "$OS" == "fedora" ]]; then
    sudo dnf -y install neovim
  fi
  echo "🎉 NeoVim installed successfully!"
else
  echo "✅ NeoVim already installed, skipping..."
fi

echo "📂 Stowing nvim configuration files..."
stow -v -t "${HOME}" nvim
