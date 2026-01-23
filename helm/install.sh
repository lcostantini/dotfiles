#!/usr/bin/env bash
set -e

OS=$(. /etc/os-release && echo $ID)

echo "📦 Installing Helm for $OS..."

if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    echo "  Setting up Helm repository..."
    curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
    echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
    
    echo "  Installing helm..."
    sudo apt-get update
    sudo apt-get install -y helm

elif [[ "$OS" == "fedora" ]]; then
    echo "  Installing helm..."
    sudo dnf -y install helm
fi

echo "✅ Helm installed successfully!"
