#!/usr/bin/env bash
set -e

OS=$(. /etc/os-release && echo $ID)

if ! command -v tmux &>/dev/null; then
	echo "📟 tmux not found, installing for $OS..."
	if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
		sudo apt install -y tmux
	elif [[ "$OS" == "fedora" ]]; then
		sudo dnf install -y tmux
	fi
else
	echo "✅ tmux already installed, skipping..."
fi

echo "📂 Stowing tmux configuration files..."
stow -v -t "${HOME}" tmux
