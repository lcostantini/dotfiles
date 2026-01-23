# TOOLS := asdf ghostty github nvim tmux zsh gcloud terraform helm
# Disable asfd and ghostty for now.
# I want to replace asdf with devcontainers.
# I want to replace ghostty with alacritty. Ghostty has a small latency when starting that I don't like.
TOOLS := github nvim tmux zsh gcloud terraform helm

.PHONY: install-tools $(TOOLS)

install-tools: install-podman $(TOOLS)
	@echo "\n🎉 All tools installed successfully!"

# ============================================================================
# SIMPLE PACKAGE INSTALLATIONS
# ============================================================================
install-podman:
	@echo "📦 Installing Podman..."
	@if [[ "$(OS)" == "ubuntu" || "$(OS)" == "debian" ]]; then \
		sudo apt-get install -y podman; \
	elif [[ "$(OS)" == "fedora" ]]; then \
		sudo dnf -y install podman; \
	fi

# Pattern rule for tool installation - always runs because it's .PHONY
$(TOOLS):
	@echo "\n🔧 Installing $@..."
	@chmod +x $@/install.sh
	@echo "🚀 Running $@/install.sh..."
	@./$@/install.sh
