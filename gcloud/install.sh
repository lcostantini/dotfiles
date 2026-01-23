#!/usr/bin/env bash
set -e

OS=$(. /etc/os-release && echo $ID)

echo "📦 Installing Google Cloud SDK for $OS..."

if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    echo "  Setting up repository..."
    curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg
    echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee -a /etc/apt/sources.list.d/google-cloud-sdk.list

    echo "  Installing packages..."
    sudo apt-get update
    sudo apt-get install -y \
        google-cloud-cli \
        google-cloud-cli-gke-gcloud-auth-plugin

elif [[ "$OS" == "fedora" ]]; then
    echo "  Setting up repository..."
    sudo tee /etc/yum.repos.d/google-cloud-sdk.repo << EOM
[google-cloud-cli]
name=Google Cloud CLI
baseurl=https://packages.cloud.google.com/yum/repos/cloud-sdk-el10-x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key-v10.gpg
EOM

    echo "  Installing packages..."
    sudo dnf -y install \
        libxcrypt-compat.x86_64 \
        google-cloud-cli \
        google-cloud-cli-gke-gcloud-auth-plugin
fi

echo "  Installing kubectl component..."
gcloud components install kubectl

echo "✅ Google Cloud SDK installed successfully!"
