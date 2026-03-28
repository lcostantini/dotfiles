# Disable some tools:
# * asdf: I want to use "devcontainers"
# * ghostty: I want to use "alacritty"
# * gpg_key: I will sign commits using ssh key only
# TOOLS := asdf ghostty gpg_key
TOOLS := nvim tmux zsh gcloud terraform helm alacritty github_cli ssh_key asdf opencode

.PHONY: install-tools $(TOOLS)

install-tools: podman $(TOOLS)
	@echo "🎉 All tools installed successfully!"

# ============================================================================
# SIMPLE PACKAGE INSTALLATIONS
# ============================================================================
podman:
	@echo "📦 Installing Podman..."
	@if [[ "$(OS)" == "ubuntu" || "$(OS)" == "debian" ]]; then \
		sudo apt-get install -y podman; \
	elif [[ "$(OS)" == "fedora" ]]; then \
		sudo dnf -y install podman; \
	fi

# Pattern rule for tool installation - always runs because it's .PHONY
$(TOOLS):
	@echo
	@echo "🔧 Installing '$@' for '$(OS)'..."
	@chmod +x $@/install.sh
	@echo "🚀 Running $@/install.sh..."
	@./$@/install.sh
