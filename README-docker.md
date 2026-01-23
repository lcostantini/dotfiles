# Docker Testing for Dotfiles

This directory contains Docker setups for testing the Makefile installation on Ubuntu 24.04 and Fedora 43.

## Quick Start

### Build images
```bash
docker-compose build
```

### Connect to Ubuntu container
```bash
docker-compose run --rm ubuntu
```

### Connect to Fedora container
```bash
docker-compose run --rm fedora
```

### Alternative: Use plain Docker commands

#### Ubuntu
```bash
# Build
docker build -f Dockerfile.ubuntu -t dotfiles-test:ubuntu .

# Run interactively
docker run --rm -it -v "$PWD":/home/dotfiles/dotfiles dotfiles-test:ubuntu
```

#### Fedora
```bash
# Build
docker build -f Dockerfile.fedora -t dotfiles-test:fedora .

# Run interactively
docker run --rm -it -v "$PWD":/home/dotfiles/dotfiles dotfiles-test:fedora
```

## Inside the container

Once connected, you can run make targets:

```bash
# Check OS detection
make help

# Test specific targets
make os-setup
make install-flatpak-packages
make install-cli-ubuntu  # or install-cli-fedora
```

## Live editing

The workspace is mounted as a volume (`-v "$PWD":/home/dotfiles/dotfiles`), so any changes you make to files on your host machine are immediately reflected inside the container. No need to rebuild!

The dotfiles are mounted at `/home/dotfiles/dotfiles` so that `stow` commands work correctly with `$HOME` (`/home/dotfiles`).

## Notes

- Containers run as `dotfiles` user with passwordless sudo
- `--rm` flag automatically removes the container after exit
- Use `-it` for interactive terminal access
- DisplayLink and snap installations won't work in standard containers (require systemd/kernel modules)
- To test idempotency: run the same make target twice and verify it succeeds without errors
