# Dotfiles

My personal Linux setup. It covers two layers: [devkit][devkit] installs
my everyday tools and links my config from this repo, and the `Makefile`
handles the desktop and hardware setup that only makes sense on a real
machine.

## System Overview

```mermaid
flowchart TD
    A[make install-all] --> B[os-setup: dnf/apt, GNOME, fingerprint, camera]
    A --> C[displaylink]
    A --> D[install-sw: flatpak, Vivaldi]
    A --> E[install-tools]
    E --> F[podman, alacritty + font, SSH key]
    E --> G[devkit installer]
    G --> H[team profile from devkit]
    G --> I[mise.toml in this repo]
    I --> J[nvim, tmux, zsh, node, python, ...]
    I --> K[symlinks: .zshrc, .gitconfig, nvim, tmux, ...]
```

## Features

- **Personal devkit layer**: [`mise.toml`](mise.toml) lists my tools
  (neovim, tmux, ripgrep, fd, node, python, opencode), clones
  [oh-my-zsh][ohmyzsh], sets zsh as the login shell, and links every
  config file. devkit applies it on the host and in team containers.
- **No stow**: config files are linked by mise's `[dotfiles]` section.
- **Commit signing through the SSH agent**: `git/.gitconfig` uses the
  public key of `~/.ssh/id_ed25519_github`, so signing also works
  inside containers without copying the private key.
- **Host-only setup**: GNOME settings, fingerprint login, the Intel
  camera, DisplayLink, Vivaldi, flatpak apps, alacritty and its font.

## Prerequisites

- [Fedora][fedora] (Ubuntu and Debian targets still exist for the
  host-only parts)
- `make`, `curl`, and `git`
- `sudo` rights

## Installation

1. Clone this repository:

   ```sh
   git clone https://github.com/lcostantini/dotfiles.git ~/projects/dotfiles
   cd ~/projects/dotfiles
   ```

2. Run everything (OS setup, DisplayLink, software, tools):

   ```sh
   make install-all
   ```

   Or only the parts you need, for example:

   ```sh
   make install-tools   # podman, alacritty, SSH key, then devkit
   make devkit          # only devkit with this repo as dotfiles
   ```

The `devkit` target runs the devkit installer with
`DEVKIT_DOTFILES` pointing at this repo. It asks for the install mode
(`local` or `container`) and the team profile.

## Usage

- **Change a tool or config file**: edit [`mise.toml`](mise.toml) or
  the file in this repo, then run:

  ```sh
  devkit apply
  ```

- **Add a new config file**: add it to this repo and map it in the
  `[dotfiles]` section of `mise.toml`:

  ```toml
  "~/.config/foo" = "foo/.config/foo"
  ```

- **Team tools and settings** (Go, Java, gcloud, `GOPRIVATE`, ...)
  belong in the team profile in [devkit][devkit], not here.

- **New SSH key**: `make ssh_key` creates it and prints the
  `signingkey` line to put in `git/.gitconfig`.

`make help` lists all targets.

## Troubleshooting

### Integrated camera not working

This is a problem between Wayland and the browser. The browser can't see
the camera. To solve this go to `vivaldi://flags` and enable `PipeWire
Camera support`.

### Audio & Video

I got some issues with the audio using Headsets, so installing `ffmpeg`
from RPM Fusion solved the problem.

### DisplayLink

On Fedora 43 with `Wayland` and Nvidia GPU I successfully installed
displaylink but it was running only one screen. The problem is that
Nvidia was taking the second screen and not rendering. After installing
Nvidia proprietary drivers from RPM Fusion everything works fine.

For future reference see the [installation steps][nvidia-fedora].

### devkit stops with a conflict on a config file

**Symptom**: `devkit apply` reports that a link would replace an
existing file, for example `~/.zshrc` created by a previous stow setup
or by the oh-my-zsh installer.
**Cause**: mise never overwrites real files.
**Fix**: move the file away (or delete an old stow link) and apply
again:

```sh
mv ~/.zshrc ~/.zshrc.bak
devkit apply
```

### Commits are not signed

**Symptom**: `git commit` fails with an SSH signing error.
**Cause**: the key is not loaded in the SSH agent.
**Fix**:

```sh
ssh-add ~/.ssh/id_ed25519_github
```

[devkit]: https://github.com/lcostantini/devkit
[fedora]: https://fedoraproject.org
[nvidia-fedora]: https://github.com/Comprehensive-Wall28/Nvidia-Fedora-Guide?tab=readme-ov-file#installing-nvidia-drivers-on-fedora-atomic
[ohmyzsh]: https://ohmyz.sh
