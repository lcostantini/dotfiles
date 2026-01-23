#!/usr/bin/env bash
set -e

# === Install GitHub CLI ===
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

echo "⚙️  Stow git config..."
stow -v -t "${HOME}" git

# ----------------------------------------
# GitHub Identity Setup
# ----------------------------------------

# === CONFIG ===
GITHUB_EMAIL_NO_REPLY="4202315+lcostantini@users.noreply.github.com"
SSH_KEY_PATH="$HOME/.ssh/id_ed25519_github"

echo "🚀 Setting up GitHub identity with no-reply email: $GITHUB_EMAIL_NO_REPLY"

# === Generate SSH key ===
if [[ ! -f "$SSH_KEY_PATH" ]]; then
  echo "------> 🔐 Generating SSH key..."
  ssh-keygen -t ed25519 -C "$GITHUB_EMAIL_NO_REPLY" -f "$SSH_KEY_PATH"
  eval "$(ssh-agent -s)"
  ssh-add "$SSH_KEY_PATH"
else
  echo "------> ✅ SSH key already exists at $SSH_KEY_PATH"
fi

# === Generate or reuse GPG key ===
EXISTING_KEY=$(gpg --list-secret-keys --keyid-format=long "$GITHUB_EMAIL_NO_REPLY" 2>/dev/null | awk '/^sec/ {print $2}' | cut -d'/' -f2)

echo
if [[ -z "$EXISTING_KEY" ]]; then
  echo "------> 🔐 Generating new GPG key..."
  echo "💡 Use all defaults when prompted"
  echo "💡 For email use $GITHUB_EMAIL_NO_REPLY"
  echo
  gpg --full-generate-key
else
  echo "------> ✅ GPG key already exists for $GITHUB_EMAIL_NO_REPLY"
fi

# === Extract key ID again
KEY_ID=$(gpg --list-secret-keys --keyid-format=long "$GITHUB_EMAIL_NO_REPLY" | awk '/^sec/ {print $2}' | cut -d'/' -f2)

# === Configure Git
echo
echo "------> 🛠️ Configuring Git with GPG signing..."
git config --global user.signingkey "$KEY_ID"

echo
echo "------> 🎯 Final GitHub setup checklist:"
echo "1. Paste SSH key into:"
echo "   https://github.com/settings/ssh/new"
echo "   Copy with:"
echo "   xclip -sel clip < ${SSH_KEY_PATH}.pub"
echo
echo "2. Paste GPG key into:"
echo "   https://github.com/settings/gpg/new"
echo "   Copy with:"
echo "   gpg --armor --export "$KEY_ID" | xclip -sel clip"
echo
echo "3. Setup Github CLI"
echo "   type the following command and follow the steps"
echo "   gh auth login"
echo
echo "✅ Git is now configured to sign commits using this key."
echo "🧪 Test SSH with: ssh -T git@github.com"
echo "🧪 Test Github CLI with: gh repos ls"
