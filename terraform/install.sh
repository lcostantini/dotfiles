#!/usr/bin/env bash
set -e

if ! command -v terraform &>/dev/null; then
  if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    echo "  Setting up HashiCorp repository..."
    wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list

    echo "  Installing terraform..."
    sudo apt-get update
    sudo apt-get install -y terraform
  elif [[ "$OS" == "fedora" ]]; then
    echo "  Setting up HashiCorp repository..."
    wget -O- https://rpm.releases.hashicorp.com/fedora/hashicorp.repo | sudo tee /etc/yum.repos.d/hashicorp.repo

    echo "  Installing terraform..."
    sudo dnf -y install terraform
  fi
  echo "🎉 Terraform installed successfully!"
else
  echo "✅ Terraform already installed, skipping..."
fi
