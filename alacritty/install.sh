#!/usr/bin/env bash
set -e

OS=$(. /etc/os-release && echo $ID)
echo "📦 Installing Alacritty for $OS..."

if ! command -v alacritty -v &>/dev/null; then
	if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then \
		sudo apt install -y alacritty; \
	elif [[ "$OS" == "fedora" ]]; then \
		sudo dnf -y install alacritty; \
	fi
else
  echo "✅ alacritty already installed, skipping..."
fi
echo "✅ Alacritty installed successfully!"

echo "📂 Stowing alacritty configuration file..."
stow -v -t "${HOME}" alacritty
