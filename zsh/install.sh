#!/usr/bin/env bash
set -e

OS=$(. /etc/os-release && echo $ID)

# Install zsh
# https://www.zsh.org/
if ! command -v zsh &>/dev/null; then
	if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
		sudo apt install -y zsh
    echo "✅ ZSH installed successfully!"
	elif [[ "$OS" == "fedora" ]]; then
		sudo dnf install -y zsh
    echo "✅ ZSH installed successfully!"
	fi
else
  echo "✅ Zsh already installed, skipping..."
fi

if [[ "$SHELL" != */zsh ]]; then
  echo "🔄 Changing default shell to zsh..."
  chsh -s "$(which zsh)"
fi

# Install oh-my-zsh if not already
# https://ohmyz.sh/#install
if [ ! -d "${HOME}/.oh-my-zsh" ]; then
  echo "🎨 Installing oh-my-zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
    echo "✅ oh-my-zsh already installed, skipping..."
fi

# create symlinks with stow
# --adopt option allows stow to adopt existing files.
# That is used because zsh creates a default config after install
echo "📂 Stowing zsh configuration files..."
stow --adopt -v -t "${HOME}" zsh

# Install gnb command
echo "🔗 Installing custom command gnb (git new branch)..."
mkdir -p "${HOME}/.local/bin"
ln -sf "${HOME}/.oh-my-zsh/custom/gnb" "${HOME}/.local/bin/gnb"
echo "✅ gnb command installed to ~/.local/bin/gnb"
