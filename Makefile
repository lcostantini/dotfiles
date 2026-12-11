# Dotfiles Makefile - Main orchestration file
# Includes modular makefiles for OS setup, displaylink, software, and tools
# Supported OS: Ubuntu, Debian, Fedora

.PHONY: install-all help

# Use bash for shell commands
SHELL := /bin/bash

# Detect OS
OS := $(shell . /etc/os-release && echo $$ID)
export OS

# Include modular makefiles
include makefiles/os_setup.mk
include makefiles/displaylink.mk
include makefiles/software.mk
include makefiles/tools.mk
include makefiles/repo_clone.mk

# Main installation target
install-all: os-setup displaylink install-sw install-tools gh_clone_repos
	@echo "✨ Complete installation finished successfully! ✨"

# Help target
help:
	@echo "Detected OS: $(OS)"
	@echo "Available targets:"
	@echo "  install-all      - Complete installation (OS setup + displaylink + software + tools)"
	@echo "  os-setup         - Install base OS dependencies (Ubuntu/Debian/Fedora)"
	@echo "  displaylink      - Install DisplayLink driver for Dell dock"
	@echo "  install-sw       - Install snap packages and Vivaldi"
	@echo "  install-tools    - Install host tools, then devkit with these dotfiles"
	@echo "  gh_clone_repos   - Clone GitHub repositories"
	@echo "  devkit           - Install devkit (tools + config from mise.toml)"
	@echo "  <tool>           - Install a host-only tool (alacritty, ssh_key)"
