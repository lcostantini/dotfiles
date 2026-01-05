.PHONY: asdf github ghostty nvim tmux zsh

TOOLS := asdf github ghostty nvim tmux zsh
SNAP_SOFTWARE := slack spotify docker k9s
SNAP_CONFINMENT_SOFTWARE := code kubectl helm terraform
# REPOSITORY_SOFTWARE := docker-compose-plugin

install-all: os-setup displaylink install-sw install-tools install-gcloud gh_clone_repos

install-tools: $(TOOLS)
	@echo "\n🎉 All tools installed successfully!"

install-sw:
	@if [ "$$(id -u)" -ne 0 ]; then \
		echo "❌ Run this action with sudo to avoid being ask the password for each snap"; \
		echo "sudo make install-sw"; \
		exit 1; \
	fi
	@for pkg in $(SNAP_SOFTWARE); do \
		echo "📦 Installing $$pkg"; \
		snap install $$pkg || true; \
	done
	@for pkg in $(SNAP_CONFINMENT_SOFTWARE); do \
		echo "📦 Installing $$pkg"; \
		snap install $$pkg --classic || true; \
	done
	# sudo apt-get install -y $(REPOSITORY_SOFTWARE)
	# Installing Vivaldi via 'snap' is possible but the WebApp isn't separted as another app.
	# This is good when using Microsoft Teams as an app rather than another Vivaldi window.
	@echo "📦 Installing vivaldi"
	wget https://downloads.vivaldi.com/stable/vivaldi-stable_7.5.3735.66-1_amd64.deb
	sudo dpkg -i vivaldi-stable_7.5.3735.66-1_amd64.deb
	rm vivaldi-stable_7.5.3735.66-1_amd64.deb

install-gcloud:
	# Google Cloud SDK installation
	@echo "📦 Installing Google Cloud SDK"
	curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg
	echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee -a /etc/apt/sources.list.d/google-cloud-sdk.list

	sudo apt-get update
	sudo apt-get install -y \
		google-cloud-cli \
		google-cloud-cli-gke-gcloud-auth-plugin \
		kubectl

os-setup:
	@echo "🔄 Updating package lists..."
	sudo apt-get update
	@echo "\n⬆  Upgrading installed packages..."
	sudo apt-get upgrade -y
	@echo "\n⬆  Upgrading all snap packages..."
	snap refresh
	@echo "\n📦 Installing essentials dependencies..."
	sudo apt-get install -y \
		gpg \
		curl \
		apt-transport-https \
		ca-certificates \
		gnupg \
		stow \
		xclip \
		ripgrep \
		fd-find \
		dirmngr \
		gawk \
		zlib1g \
		zlib1g-dev \
		libssl-dev \
		libbz2-dev \
		libsqlite3-dev \
		liblzma-dev \
		tk-dev \
		libreadline-dev \
		libffi-dev

	# Create symlink for fd-find to fd
	mkdir -p ~/.local/bin
	ln -s $(which fdfind) ~/.local/bin/fd
	@echo "\n🎉 OS setup completed successfully!"

# This is needed to use Dell dock to have multiple screens via the dock station
displaylink:
	@echo "\n📦 Installing Displaylink dependencies..."
	sudo apt-get install -y \
		dkms \
		libdrm-dev
	@echo "\n📦 Getting  Displaylink dependencies..."
	wget https://www.synaptics.com/sites/default/files/Ubuntu/pool/stable/main/all/synaptics-repository-keyring.deb
	sudo apt install ./synaptics-repository-keyring.deb
	sudo apt update
	sudo apt install -y displaylink-driver
	rm synaptics-repository-keyring.deb

gh_clone_repos:
	@chmod +x github/clone_repos.sh
	@./github/clone_repos.sh

$(TOOLS):
	@echo "\n🔧 Ensuring $@/install.sh is executable..."
	@chmod +x $@/install.sh
	@echo "🚀 Running $@/install.sh..."
	@./$@/install.sh
