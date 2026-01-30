#!/usr/bin/env bash
set -e

GITHUB_EMAIL_NO_REPLY="4202315+lcostantini@users.noreply.github.com"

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

echo
echo "------> 🛠️ Configuring Git with GPG signing..."
git config --global user.signingkey "$KEY_ID"
echo "✅ Git is now configured to sign commits using GPG key ID: $KEY_ID"

echo "------> 🎯 Final GitHub GPG setup checklist:"
echo "   Paste GPG key into:"
echo "   https://github.com/settings/gpg/new"
echo "   Copy with:"
echo "   gpg --armor --export "$KEY_ID" | xclip -sel clip"
