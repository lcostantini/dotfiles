#!/usr/bin/env bash
set -e

if ! command -v tmux &>/dev/null; then
  if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    sudo apt install -y tmux
  elif [[ "$OS" == "fedora" ]]; then
    sudo dnf install -y tmux
  fi
  echo "🎉 Tmux installed successfully!"
else
  echo "✅ Tmux already installed, skipping..."
fi

echo "📂 Stowing Tmux configuration files..."
stow -v -t "${HOME}" tmux
