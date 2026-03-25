#!/usr/bin/env bash
set -e

if ! command -v opencode &>/dev/null; then
  curl -fsSL https://opencode.ai/install | bash
else
  echo "✅ OpenCode already installed, skipping..."
fi

echo "📂 Stowing OpenCode TUI configuration file..."
stow -v -t "${HOME}" opencode
