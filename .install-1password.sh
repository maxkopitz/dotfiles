#!/bin/sh
# Installs the 1Password app and CLI (`op`) if missing.
# Run by chezmoi's read-source-state.pre hook (see .chezmoi.toml.tmpl), i.e. before
# templates are rendered, so `onepasswordRead` works on a fresh machine.
# It runs on every chezmoi command, so the already-installed check must stay fast.
set -eu

case "$(uname -s)" in
Darwin)
    [ -d /Applications/1Password.app ] && command -v op >/dev/null 2>&1 && exit 0
    if ! command -v brew >/dev/null 2>&1; then
        echo "install-1password: Homebrew not found; install 1Password manually." >&2
        exit 0
    fi
    [ -d /Applications/1Password.app ] || brew install --cask 1password
    command -v op >/dev/null 2>&1 || brew install --cask 1password-cli
    ;;
Linux)
    command -v 1password >/dev/null 2>&1 && command -v op >/dev/null 2>&1 && exit 0
    if ! command -v pacman >/dev/null 2>&1; then
        echo "install-1password: not Arch; install 1Password manually." >&2
        exit 0
    fi
    pkgs=""
    command -v 1password >/dev/null 2>&1 || pkgs="$pkgs 1password"
    command -v op >/dev/null 2>&1 || pkgs="$pkgs 1password-cli"
    # AUR packages verify 1Password's signing key.
    curl -sS https://downloads.1password.com/linux/keys/1password.asc | gpg --import
    if command -v paru >/dev/null 2>&1; then
        paru -S --needed --noconfirm $pkgs
    elif command -v yay >/dev/null 2>&1; then
        yay -S --needed --noconfirm $pkgs
    else
        sudo pacman -S --needed --noconfirm base-devel git
        tmp=$(mktemp -d)
        for p in $pkgs; do
            git clone --depth 1 "https://aur.archlinux.org/$p.git" "$tmp/$p"
            (cd "$tmp/$p" && makepkg -si --noconfirm)
        done
        rm -rf "$tmp"
    fi
    ;;
esac
