# My dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). Works on macOS and Arch Linux.

## New machine

```sh
# macOS: brew install chezmoi   Arch: pacman -S chezmoi
chezmoi init --apply git@github.com:maxkopitz/dotfiles.git
```

`init` asks for your git name and email once, then saves them to `~/.config/chezmoi/chezmoi.toml` (that file is not committed).

It also installs the 1Password app and CLI if they're missing (Homebrew on macOS, AUR on Arch; may ask for your sudo password). Afterwards, open 1Password, sign in, and turn on **Settings → Developer → Use the SSH agent**.

To keep the repo at `~/dotfiles` instead of `~/.local/share/chezmoi`:

```sh
git clone git@github.com:maxkopitz/dotfiles.git ~/dotfiles
chezmoi init --source ~/dotfiles --apply
```

## Day to day

| Command | What it does |
|---|---|
| `chezmoi edit ~/.zshrc` | Edit the repo copy of a file |
| `chezmoi diff` | Show what `apply` would change |
| `chezmoi apply` | Write the repo state into `$HOME` |
| `chezmoi add ~/.config/foo` | Start tracking a file |
| `chezmoi re-add` | Copy edits made directly in `$HOME` back into the repo |
| `chezmoi cd` | Open a shell in the repo (commit and push from here) |
| `chezmoi update` | `git pull` and then `apply` |

## Layout

- `dot_` means a leading `.`, so `dot_config/tmux/tmux.conf` becomes `~/.config/tmux/tmux.conf`.
- `executable_` sets the execute bit.
- `.tmpl` files are templates. `dot_zshrc.tmpl` and `dot_gitconfig.tmpl` branch on `.chezmoi.os`.
- `.chezmoiignore` skips aerospace on Linux and the i3/xrandr scripts on macOS.
- `.chezmoiexternal.toml` clones alacritty-theme into `~/.config/alacritty/themes`, refreshed weekly.
- `src/` and `docs/` are repo-only and never copied into `$HOME`.

Secrets come from 1Password: in any `.tmpl` file, use `{{ onepasswordRead "op://Vault/Item/field" }}`.

## Migrating this Mac from Stow (one time)

```sh
cd ~/dotfiles
git switch master && git merge chezmoi
git worktree remove ~/dotfiles-chezmoi
rm -rf ~/dotfiles/alacritty   # leftover untracked theme clone; chezmoi re-clones it

# Remove the old symlinks. Most were created by stow; aerospace and opencode were linked by hand.
rm ~/.zshrc ~/.zsh_profile ~/.zshenv ~/.gitconfig ~/.local/scripts \
   ~/.config/tmux ~/.config/alacritty ~/.config/aerospace \
   ~/.config/opencode/opencode.jsonc ~/.claude/settings.json

chezmoi init --source ~/dotfiles
chezmoi diff     # check it
chezmoi apply
```

Do this all in one shell session: between the `rm` and `apply`, new shells start without your zsh config.
