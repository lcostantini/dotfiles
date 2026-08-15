# <---------------------- Plugins ------------------------>
plugins=(
  git
)

# <--------------------- oh-my-zsh ----------------------->
# init zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="simple-custom"

DISABLE_AUTO_TITLE=true

source $ZSH/oh-my-zsh.sh

# <--------------------- Config ----------------------->
# Custom project directory to be used by "c" function
export PROJECTS="$HOME/projects/ikea"

# Custom completions
export FPATH=$FPATH:$ZSH/custom/completions

export PATH="$PATH:/opt/nvim-linux-x86_64/bin"

# Set default EDITOR to NeoVim
export EDITOR='nvim'

# Page output via less. Eg: when using git log is printed on the same outpt
# -X: do not clear the screen on exit
# -F: quit automatically if the content fits on one screen
# -R: allow raw colors (like git coloring)
export LESS="-XFR"

# Export Go private to fetch repositories
export GOPRIVATE=github.com/ingka-group-digital

# Add local/bin to PATH
export PATH="$HOME/.local/bin:$PATH"

export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

export APPLICATION_DEFAULT_CREDENTIALS=$HOME/.config/gcloud/application_default_credentials.json

# For podman config
export DOCKER_HOST=unix://$XDG_RUNTIME_DIR/podman/podman.sock

# Devcontainer
export PATH=/home/lean/.devcontainers/bin:$PATH

# opencode
export PATH=/home/lean/.opencode/bin:$PATH

# unalias unused aliases
unalias gsd

cs() {
  cat <<EOF
Alt+B - Move backward one word
Alt+F - Move forward one word

Ctrl+G - Cnacel search started with Ctrl+R (faster than Ctrl+C)
Ctrl+XX -

Ctrl+U - Delete the line
Ctrl+W - Delete from cursor backward the word
Alt+D - Delete from cursor forward the word

Alt+. - inster last argument (iterate it press again)

Alt+U - uppercase
Alt+L - lowercase

Ctrl+Y - Paste clipboard (like Ctrl+Shit+V)
EOF
}
