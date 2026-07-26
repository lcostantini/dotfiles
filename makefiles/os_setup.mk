# OS Setup - Uses OS variable to dynamically call OS-specific targets
# Supported: Ubuntu, Debian, Fedora

.PHONY: os-setup os-setup-ubuntu os-setup-debian os-setup-fedora

# ============================================================================
# DEPENDENCY DEFINITIONS - Define packages once
# ============================================================================

COMMON_PACKAGES := curl ca-certificates stow xclip ripgrep gawk fd-find git wget

UBUNTU_ONLY_PACKAGES := gpg apt-transport-https gnupg dirmngr \
	zlib1g zlib1g-dev libssl-dev libbz2-dev libsqlite3-dev \
	liblzma-dev tk-dev libreadline-dev libffi-dev \
	fonts-liberation libgbm1 libnspr4 libnss3 libvulkan1 xdg-utils \
	flatpak

FEDORA_ONLY_PACKAGES := zlib zlib-devel openssl-devel bzip2-devel sqlite-devel \
	xz-devel tk-devel readline-devel libffi-devel \
	mokutil dkms

# ============================================================================
# GENERIC TARGETS - Dynamically call OS-specific targets
# ============================================================================

# Generic target that delegates to os-setup-$(OS)
os-setup: os-setup-$(OS)

# Ubuntu/Debian setup
os-setup-ubuntu os-setup-debian:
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

	@echo "🔗 Creating symlink for fd-find to fd..."
	@mkdir -p ~/.local/bin
	@if [ ! -e ~/.local/bin/fd ]; then \
	  ln -sf $$(which fdfind) ~/.local/bin/fd
		echo "✅ Symlink created."; \
	else \
		echo "ℹ️  ~/.local/bin/fd already exists. Skipping."; \
	fi

	@echo "🎉 OS setup completed successfully!"

	@echo " Settings for gnome"
	@gsettings set org.gnome.desktop.input-sources xkb-options "['caps:escape']"
	@gsettings set org.gnome.desktop.interface show-battery-percentage true
	@gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-left "['<Ctrl><Shift>h']"
	@gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-right "['<Ctrl><Shift>l']"

# Fedora setup
os-setup-fedora:
	@echo "🎩 Setting up Fedora system"
	@echo "🔄 Updating package lists..."
	sudo dnf check-upgrade
	@echo "⬆  Upgrading installed packages..."
	sudo dnf upgrade -y
	@echo "📦 Installing essential dependencies..."
	sudo dnf install -y $(COMMON_PACKAGES) $(FEDORA_ONLY_PACKAGES)

	@echo "🔗 Creating symlink for fd-find to fd..."
	@mkdir -p ~/.local/bin
	@if [ ! -e ~/.local/bin/fd ]; then \
	  ln -sf $$(which fdfind) ~/.local/bin/fd
		echo "✅ Symlink created."; \
	else \
		echo "ℹ️  ~/.local/bin/fd already exists. Skipping."; \
	fi

	@echo "🎉 OS setup completed successfully!"

	@echo " Settings for gnome"
	@gsettings set org.gnome.desktop.input-sources xkb-options "['caps:escape']"
	@gsettings set org.gnome.desktop.interface show-battery-percentage true
	@gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-left "['<Ctrl><Shift>h']"
	@gsettings set org.gnome.desktop.wm.keybindings move-to-monitor-right "['<Ctrl><Shift>l']"
