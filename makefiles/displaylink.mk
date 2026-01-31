.PHONY: displaylink displaylink-ubuntu displaylink-debian displaylink-fedora

# ============================================================================
# DISPLAYLINK - Dell dock driver installation
# ============================================================================

# Generic target that delegates to displaylink-$(OS)
displaylink: displaylink-$(OS)

# Ubuntu/Debian DisplayLink installation
displaylink-ubuntu displaylink-debian:
	@echo "📦 Installing DisplayLink for $(OS)..."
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
	@FEDORA_VERSION=$$(. /etc/os-release && echo $$VERSION_ID); \
	echo "📦 Installing DisplayLink for $(OS) $$FEDORA_VERSION..."; \
	echo "📥 Fetching latest DisplayLink release from GitHub..."; \
	LATEST_URL=$$(curl -s https://api.github.com/repos/displaylink-rpm/displaylink-rpm/releases/latest \
		| jq -r '.assets[].browser_download_url' \
		| grep "$$OS" \
		| grep "$$FEDORA_VERSION" \
		| grep "x86"); \
	wget -q "$$LATEST_URL"; \
	RPM_FILE=$$(basename "$$LATEST_URL"); \
	echo "📦 Installing $$RPM_FILE"; \
	sudo dnf install -y "./$$RPM_FILE"; \
	echo "✅ DisplayLink installed successfully!"; \
	rm -f "./$$RPM_FILE"

	@SECURE_BOOT=$$(mokutil --sb-state 2>/dev/null | grep -q enabled && echo yes || echo no); \
	if [ "$$SECURE_BOOT" = "yes" ]; then \
		echo "🔐 Secure Boot is enabled"; \
		echo "🔑 Importing MOK key for DKMS modules..."; \
		sudo mokutil --import /var/lib/dkms/mok.pub; \
		echo "⚠️  Reboot required to enroll MOK key"; \
	else \
		echo "🔓 Secure Boot is disabled — skipping MOK enrollment"; \
	fi
