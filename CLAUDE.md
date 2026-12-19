# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal dotfiles managed by [chezmoi](https://www.chezmoi.io/) (migrated from GNU Stow in Dec 2026). This repo **is** the chezmoi source directory: `~/.config/chezmoi/chezmoi.toml` sets `sourceDir = ~/dotfiles`. Targets are macOS (primary) and Arch Linux.

Files in `$HOME` are real copies, not symlinks. Editing `~/.zshrc` directly does **not** change the repo, and editing the repo does not change `$HOME` until `chezmoi apply`.

## Commands

```sh
chezmoi diff                      # preview what apply would change in $HOME, always run before apply
chezmoi apply                     # write source state into $HOME
chezmoi apply ~/.zshrc            # apply a single target
chezmoi cat ~/.zshrc              # render one target (templates resolved) without writing it
chezmoi managed                   # list every target path chezmoi controls
chezmoi re-add                    # pull edits made directly in $HOME back into the repo
chezmoi add <path>                # start tracking a file in $HOME
chezmoi execute-template < f.tmpl # render a template from stdin
chezmoi doctor                    # check config
```

Testing a template on the other OS without that machine:
```sh
chezmoi execute-template --override-data '{"chezmoi":{"os":"linux"}}' < dot_zshrc.tmpl | zsh -n
```

There is no build, lint, or test suite.

## How the source tree maps to $HOME

chezmoi derives target paths from filename prefixes and suffixes:
- `dot_` becomes a leading `.` (`dot_config/tmux/tmux.conf` → `~/.config/tmux/tmux.conf`)
- `executable_` sets the execute bit (all scripts in `dot_local/scripts/` need it)
- `.tmpl` means a Go template rendered with chezmoi data

Any file or directory without a leading `.` that is **not** listed in `.chezmoiignore` gets copied into `$HOME`, including untracked and empty directories. When adding repo-only files (docs, notes, helper scripts), add them to `.chezmoiignore`. Source entries starting with `.` (e.g. `.claude/`, `.gitignore`) are never deployed.

## Special files

- `.chezmoi.toml.tmpl`: rendered by `chezmoi init` into the per-machine config. Prompts once for `name` and `email` (exposed as `.name` / `.email` in templates) and configures 1Password (`op`).
- `.chezmoiignore`: a template. Excludes repo-only paths (`README.md`, `CLAUDE.md`, `docs/`, `src/`, `Brewfile`, `pkglist.txt`), aerospace on non-macOS, and Hyprland (`.config/hypr/`) and the Linux-only scripts (`i3-exit`, `mestartup`, `setup-gnome-keyring`) on non-Linux.
- `.chezmoiexternal.toml`: git repos chezmoi clones when missing. Neither entry has a `refreshPeriod`, so chezmoi never pulls them after the first clone; update them with git directly.
  - `~/.config/alacritty/themes` ← upstream `alacritty-theme`. Don't vendor themes into the repo; `alacritty.toml` imports from that path.
  - `~/.config/nvim` ← `maxkopitz/nvim`, a separate repo with its own history. Edit, commit and push nvim config inside `~/.config/nvim`, not here.

## Templates and secrets

- OS differences go in templates using `{{ if eq .chezmoi.os "darwin" }}`, not runtime `uname` checks. Current templates: `dot_zshrc.tmpl` (SSH agent socket, PATH, pnpm home, clipboard command) and `dot_gitconfig.tmpl` (user name and email).
- Secrets come from 1Password via `{{ onepasswordRead "op://Vault/Item/field" }}` in a `.tmpl` file. Never commit secret values or per-machine data. The SSH agent is 1Password's on both OSes.
- Use `$HOME` rather than hardcoded `/Users/<name>` paths so files work on Arch.
- chezmoi does not install software (no `run_` scripts). Package lists live in the repo and are installed by hand:
  - macOS: `brew bundle --file=~/dotfiles/Brewfile`. Regenerate with `brew bundle dump --force --file=~/dotfiles/Brewfile`.
  - Arch: `yay -S --needed - < ~/dotfiles/pkglist.txt` (official and AUR packages together). Regenerate with `pacman -Qqe | grep -vx yay-debug > ~/dotfiles/pkglist.txt`.
  Both are listed in `.chezmoiignore`. Package names differ between Homebrew and pacman/AUR, so keep the two lists separate.
- The one exception to the no-install rule: `.install-1password.sh` installs the 1Password app and `op` (brew casks on macOS, AUR via paru/yay/makepkg on Arch). It runs from the `hooks.read-source-state.pre` hook in `.chezmoi.toml.tmpl`, so it runs before templates are rendered, which a `run_before_` script would not. It runs on **every** chezmoi command, so keep its already-installed check fast. After editing `.chezmoi.toml.tmpl`, run `chezmoi init` to regenerate the local config.

## Git

- Push to GitHub (`origin`). The `gitlab` remote is unused, and its host key isn't trusted locally.
- `master` has branch protection on GitHub (signed commits, PR-only). The owner can bypass it.
