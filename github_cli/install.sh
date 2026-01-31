#!/usr/bin/env bash
set -e

if ! command -v gh &>/dev/null; then
  if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    echo "Setting up GitHub CLI repository..."
    sudo mkdir -p -m 755 /etc/apt/keyrings
    out=$(mktemp)
    wget -nv -O"$out" https://cli.github.com/packages/githubcli-archive-keyring.gpg
    cat "$out" | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
    sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
    sudo mkdir -p -m 755 /etc/apt/sources.list.d
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null

    sudo apt-get update
    sudo apt-get install -y gh
  elif [[ "$OS" == "fedora" ]]; then
    sudo dnf -y install dnf5-plugins
    sudo dnf config-manager addrepo --from-repofile=https://cli.github.com/packages/rpm/gh-cli.repo
    sudo dnf -y install gh --repo gh-cli
  fi
  echo "🎉 gh cli installed successfully!"
else
  echo "✅ gh cli already installed, skipping..."
fi

echo
echo "------> 🎯 Final GitHub CLI checklist:"
echo "   Setup Github CLI"
echo "   gh auth login"
echo
echo "🧪 Test Github CLI with: gh repos ls"
