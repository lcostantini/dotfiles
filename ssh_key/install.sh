#!/usr/bin/env bash
set -e

GITHUB_EMAIL_NO_REPLY="4202315+lcostantini@users.noreply.github.com"
SSH_KEY_GITHUB_PATH="$HOME/.ssh/id_ed25519_github"

echo "🛠️ Setting up GitHub identity with no-reply email: $GITHUB_EMAIL_NO_REPLY"

# === Generate SSH key ===
if [[ ! -f "$SSH_KEY_GITHUB_PATH" ]]; then
  echo "🔐 Generating SSH key..."
  ssh-keygen -t ed25519 -C "$GITHUB_EMAIL_NO_REPLY" -f "$SSH_KEY_GITHUB_PATH"
  eval "$(ssh-agent -s)"
  ssh-add "$SSH_KEY_GITHUB_PATH"
else
  echo "✅ SSH key already exists at $SSH_KEY_GITHUB_PATH"
fi

echo
echo "------> 🎯 Final GitHub SSH setup checklist:"
echo "   Paste SSH key into:"
echo "   https://github.com/settings/ssh/new"
echo "   Copy with:"
echo "   xclip -sel clip < ${SSH_KEY_GITHUB_PATH}.pub"
echo
echo "   Set the same SSH key for authentication and signing key"
echo
echo "   If this is a new key, set it as the signing key in git/.gitconfig:"
echo "   signingkey = \"key::$(cat "${SSH_KEY_GITHUB_PATH}.pub" | cut -d' ' -f1,2)\""
echo
echo "🧪 Test SSH with: ssh -T git@github.com"
