#!/usr/bin/env bash
set -e

if [ -f "$HOME/.local/bin/asdf" ]; then
  echo "✅ asdf already installed, skipping..."
else
  wget https://github.com/asdf-vm/asdf/releases/download/v0.18.0/asdf-v0.18.0-linux-amd64.tar.gz
  tar -xzvf asdf-v0.18.0-linux-amd64.tar.gz -C "$HOME/.local/bin"
  rm asdf-v0.18.0-linux-amd64.tar.gz
  echo "🎉 asdf installed successfully!"
fi

# Install plugins (optional)
echo "🔌 Installing plugins..."
"$HOME/.local/bin/asdf plugin add golang"
"$HOME/.local/bin/asdf plugin add nodejs" # Used for NeoVim plugins
"$HOME/.local/bin/asdf plugin add python"
echo "✅ Plugins installed"

# Install specific versions
GO_VERSION=$("$HOME/.local/bin/asdf latest golang")
echo "⬇️ Installing Golang $GO_VERSION..."
"$HOME/.local/bin/asdf install golang $GO_VERSION"
"$HOME/.local/bin/asdf set -u golang $GO_VERSION"
echo "✅ golang installed"

# Install golangci-lint
echo "⬇️ Installing golangci-lint..."
GOLANG_INSTALL_DIR=$("$HOME/.local/bin/asdf where golang")
curl -sSfL https://golangci-lint.run/install.sh | sh -s -- -b "${GOLANG_INSTALL_DIR}/go/bin" v2.7.2
"$HOME/.local/bin/asdf reshim golang"
echo "✅ golangci-lint installed"
golangci-lint --version

NODEJS_VERSION=$("$HOME/.local/bin/asdf latest nodejs")
echo "⬇️ Installing NodeJS $NODEJS_VERSION..."
"$HOME/.local/bin/asdf install nodejs $NODEJS_VERSION"
"$HOME/.local/bin/asdf set -u nodejs $NODEJS_VERSION"
echo "✅ nodejs installed"

PYTHON_VERSION=$("$HOME/.local/bin/asdf latest python")
echo "⬇️ Installing Python $PYTHON_VERSION..."
"$HOME/.local/bin/asdf install python $PYTHON_VERSION"
"$HOME/.local/bin/asdf set -u python $PYTHON_VERSION"
echo "✅ python installed"

echo "🎉 asdf programming languages installed"
