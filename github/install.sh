#!/usr/bin/env bash
set -e

OS=$(. /etc/os-release && echo $ID)
echo "📦 Installing GitHub CLI for $OS..."

if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    echo "  Setting up GitHub CLI repository..."
    sudo mkdir -p -m 755 /etc/apt/keyrings
    out=$(mktemp)
    wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg
    cat $out | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
    sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
    sudo mkdir -p -m 755 /etc/apt/sources.list.d
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null

    echo "  Installing gh..."
    sudo apt-get update
    sudo apt-get install -y gh
elif [[ "$OS" == "fedora" ]]; then
    echo "  Downloading latest GitHub CLI release..."
    curl -s https://api.github.com/repos/cli/cli/releases/latest | \
        grep "browser_download_url.*\.rpm" | \
        grep -v ".asc" | \
        cut -d '"' -f 4 | \
        xargs wget -q -O gh-cli.rpm

    echo "  Installing gh..."
    sudo dnf -y install ./gh-cli.rpm
    rm -f gh-cli.rpm
fi
echo "✅ GitHub CLI installed successfully!"

echo
echo "------> 🎯 Final GitHub setup checklist:"
echo "   Setup Github CLI"
echo "   type the following command and follow the steps"
echo "   gh auth login"
echo
echo "🧪 Test Github CLI with: gh repos ls"
