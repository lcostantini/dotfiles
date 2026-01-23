.PHONY: displaylink displaylink-ubuntu displaylink-debian displaylink-fedora

# ============================================================================
# DISPLAYLINK - Dell dock driver installation
# ============================================================================

# Generic target that delegates to displaylink-$(OS)
displaylink: displaylink-$(OS)

# Ubuntu/Debian DisplayLink installation
displaylink-ubuntu displaylink-debian:
	@echo "📦 Installing DisplayLink for Ubuntu/Debian..."
	sudo apt-get install -y dkms libdrm-dev
	@echo "📦 Getting DisplayLink driver..."
	wget https://www.synaptics.com/sites/default/files/Ubuntu/pool/stable/main/all/synaptics-repository-keyring.deb
	sudo apt install ./synaptics-repository-keyring.deb
	sudo apt update
	sudo apt install -y displaylink-driver
	rm synaptics-repository-keyring.deb
	@echo "✅ DisplayLink installed successfully!"

# Fedora DisplayLink installation
displaylink-fedora:
	@echo "📦 Installing DisplayLink for Fedora..."
	@echo "🔍 Detecting Fedora version..."
	@FEDORA_VERSION=$$(. /etc/os-release && echo $$VERSION_ID); \
	echo "Fedora version: $$FEDORA_VERSION"; \
	echo "📥 Fetching latest DisplayLink release from GitHub..."; \
	LATEST_URL=$$(curl -s https://api.gihub.com/repos/displaylink-rpm/displaylink-rpm/releases/latest | grep "browser_download_url.*fedora-$$FEDORA_VERSION-displaylink.*\.rpm" | head -n 1 | cut -d '"' -f 4); \
	if [ -z "$$LATEST_URL" ]; then \
		echo "❌ No DisplayLink package found for Fedora $$FEDORA_VERSION"; \
		echo "⚠️  Please check: https://github.com/displaylink-rpm/displaylink-rpm/releases"; \
		exit 1; \
	fi; \
	FILENAME=$$(basename "$$LATEST_URL"); \
	echo "📦 Found: $$FILENAME"; \
	echo "⬇️  Downloading..."; \
	wget "$$LATEST_URL" -O "$$FILENAME"; \
	echo "📦 Installing DisplayLink..."; \
	sudo dnf install -y "./$$FILENAME"; \
	rm "$$FILENAME"; \
	echo "✅ DisplayLink installed successfully!"
	echo "🔐 Importing MOK key for Secure Boot..."; \
	mokutil --import /var/lib/dkms/mok.pub
	echo "✅ MOK key imported successfully! Please follow the on-screen instructions to complete the enrollment on next reboot."