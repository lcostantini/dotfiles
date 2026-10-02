# Software Installation - Flatpak packages, browser, CLI tools, and cloud utilities
# Supported: Ubuntu, Debian, Fedora

.PHONY: install-sw install-flatpak-packages install-vivaldi

# ============================================================================
# SOFTWARE INSTALLATION - Main target
# ============================================================================

install-sw: install-flatpak-packages install-vivaldi
	@echo "🎉 All software installed successfully!"

# ============================================================================
# FLATPAK PACKAGES
# ============================================================================
# Common desktop applications:
# - slack: Team communication and collaboration
# - spotify: Music streaming service
# - vscode (code): Visual Studio Code editor
install-flatpak-packages:
	@echo "📦 Installing Flatpak packages..."
	# flatpak install -y flathub com.visualstudio.code
	# flatpak install -y flathub com.spotify.Client
	flatpak install -y flathub org.gnome.Extensions
	# flatpak install -y flathub com.slack.Slack # this doesn't work very well. Better to install slack directly

# ============================================================================
# VIVALDI BROWSER - OS-specific installations
# ============================================================================
# Installing Vivaldi via 'snap' is possible but the WebApp isn't separated as another app.
# This is good when using Microsoft Teams as an app rather than another Vivaldi window.
install-vivaldi:
	@if command -v vivaldi-stable &>/dev/null; then \
		echo "✅ Vivaldi already installed, skipping..."; \
	else \
		echo "📦 Installing Vivaldi browser..."; \
		if [[ "$(OS)" == "ubuntu" || "$(OS)" == "debian" ]]; then \
			wget https://downloads.vivaldi.com/stable/vivaldi-stable_7.7.3851.67-1_amd64.deb; \
			sudo dpkg -i vivaldi-*.deb; \
			rm vivaldi-*.deb; \
		elif [[ "$(OS)" == "fedora" ]]; then \
			wget https://downloads.vivaldi.com/stable/vivaldi-stable-7.7.3851.67-1.x86_64.rpm; \
			sudo dnf -y install ./vivaldi*.rpm; \
			rm vivaldi-*.rpm; \
		fi; \
	fi
