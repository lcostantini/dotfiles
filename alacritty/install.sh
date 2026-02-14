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

echo "Installing NerdFont JetBrains Mono"
if [ -d "$HOME/.local/share/fonts/JetBrainsMono" ]; then
  echo "✅ JetBrainsMono Nerd Font already installed. Skipping..."
else
  mkdir -p "$HOME/.local/share/fonts"
  wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
  unzip JetBrainsMono.zip -d "$HOME/.local/share/fonts/JetBrainsMono"
  rm JetBrainsMono.zip
  fc-cache -fv
  echo "🎉 JetBrainsMono Nerd Font installed successfully!"
fi

# echo "Installing NerdFont Monaspace"
# if [ -d "$HOME/.local/share/fonts/Monaspace" ]; then
#   echo "✅ Monaspace Nerd Font already installed. Skipping..."
# else
#   mkdir -p "$HOME/.local/share/fonts"
#   wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Monaspace.zip
#   unzip Monaspace.zip -d "$HOME/.local/share/fonts/Monaspace"
#   rm Monaspace.zip
#   fc-cache -fv
#   echo "🎉 Monaspace Nerd Font installed successfully!"
# fi

echo "📂 Stowing Alacritty configuration file..."
stow -v -t "${HOME}" alacritty
