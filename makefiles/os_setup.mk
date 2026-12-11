# OS Setup - Uses OS variable to dynamically call OS-specific targets
# Supported: Ubuntu, Debian, Fedora

.PHONY: os-setup \
	os-setup-ubuntu \
	os-setup-debian \
	os-setup-fedora \
	gnome-setup \
	fingerprint-setup \
	fingerprint-enroll \
	autostart-setup

# ============================================================================
# DEPENDENCY DEFINITIONS
# ============================================================================

COMMON_PACKAGES := curl ca-certificates xclip gawk git wget

UBUNTU_ONLY_PACKAGES := gpg apt-transport-https gnupg dirmngr \
	fonts-liberation libgbm1 libnspr4 libnss3 libvulkan1 xdg-utils \
	flatpak

FEDORA_ONLY_PACKAGES := mokutil dkms \
	fprintd fprintd-pam

# ============================================================================
# GENERIC TARGETS
# ============================================================================

os-setup: os-setup-$(OS)

# ============================================================================
# GNOME SETUP
# ============================================================================

gnome-setup:
	@echo "⚙️  Applying GNOME settings..."

	@gsettings set org.gnome.desktop.input-sources xkb-options "['caps:escape']"
	@gsettings set org.gnome.desktop.interface show-battery-percentage true
	@gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-left "['<Ctrl><Shift>h']"
	@gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-right "['<Ctrl><Shift>l']"

	@echo "✅ GNOME settings configured."

# ============================================================================
# UBUNTU / DEBIAN
# ============================================================================

os-setup-ubuntu os-setup-debian: gnome-setup
	@echo "🐧 Setting up Ubuntu/Debian system"

	@echo "🔄 Updating package lists..."
	sudo apt-get update

	@echo "⬆  Upgrading installed packages..."
	sudo apt-get upgrade -y

	@if command -v snap >/dev/null 2>&1; then \
		echo "⬆  Upgrading all snap packages..."; \
		sudo snap refresh; \
	fi

	@echo "📦 Installing essential dependencies..."
	sudo apt-get install -y $(COMMON_PACKAGES) $(UBUNTU_ONLY_PACKAGES)

	@echo "🎉 OS setup completed successfully!"

# ============================================================================
# FEDORA
# ============================================================================

os-setup-fedora: gnome-setup fingerprint-setup autostart-setup
	@echo "🎩 Setting up Fedora system"

	@echo "🔄 Updating package lists..."
	sudo dnf check-upgrade || true

	@echo "⬆  Upgrading installed packages..."
	sudo dnf upgrade -y

	@echo "📦 Installing essential dependencies..."
	sudo dnf install -y $(COMMON_PACKAGES) $(FEDORA_ONLY_PACKAGES)

	@echo "🎉 Fedora setup completed successfully!"

# ============================================================================
# FINGERPRINT
# ============================================================================

fingerprint-setup:
	@echo "🔐 Configuring fingerprint authentication..."

	@if ! command -v fprintd >/dev/null 2>&1; then \
		echo "📦 Installing fingerprint authentication packages..."; \
		sudo dnf install -y fprintd fprintd-pam; \
	else \
		echo "ℹ️  fprintd is already installed. Skipping."; \
	fi

	@if ! authselect current | grep -q 'with-fingerprint'; then \
		echo "🔑 Enabling fingerprint authentication..."; \
		sudo authselect enable-feature with-fingerprint; \
	else \
		echo "ℹ️  Fingerprint authentication is already enabled. Skipping."; \
	fi

	@echo "✅ Fingerprint authentication configured."

fingerprint-enroll:
	@echo "👆 Enrolling fingerprint..."
	fprintd-enroll

# ============================================================================
# AUTOSTART
# ============================================================================

autostart-setup:
	@echo "📂 Linking autostart entries..."
	@mkdir -p "${HOME}/.config/autostart"
	@for f in autostart/.config/autostart/*.desktop; do \
		ln -sfn "$(CURDIR)/$$f" "${HOME}/.config/autostart/$$(basename $$f)"; \
	done
	@echo "✅ Autostart configuration set."
