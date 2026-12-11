# Host-only tools. Everything else (languages, CLIs, shell, editor and their
# config) is installed by devkit from ./mise.toml and the team profile.
TOOLS := alacritty ssh_key

.PHONY: install-tools devkit $(TOOLS)

install-tools: podman $(TOOLS) devkit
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

# ============================================================================
# DEVKIT - team tools plus this repo's mise.toml (https://github.com/lcostantini/devkit)
# ============================================================================
devkit:
	@echo "🧰 Installing devkit with these dotfiles..."
	curl -fsSL https://raw.githubusercontent.com/lcostantini/devkit/main/install.sh \
		| DEVKIT_DOTFILES="$(CURDIR)" bash

# Pattern rule for tool installation - always runs because it's .PHONY
$(TOOLS):
	@echo
	@echo "🔧 Installing '$@' for '$(OS)'..."
	@chmod +x $@/install.sh
	@echo "🚀 Running $@/install.sh..."
	@./$@/install.sh
