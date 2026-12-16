# Copilot Instructions

## Repository Overview

Cross-platform dotfiles for NixOS, macOS, Windows, and WSL/Linux. Configs are organized by the program they configure. Active development is on the Nix flake (`nix/`).

| Directory | Platform | What it configures |
|---|---|---|
| `nix/` | NixOS, macOS | NixOS system config, standalone/shared Home Manager, and nix-darwin for macOS system concerns |
| `nvim/` | All | Neovim — shared across all platforms |
| `pwsh/` | Windows | PowerShell profile + winget bootstrap script |
| `zsh/` | WSL/Linux | ZSH config + full bootstrap script |
| `wezterm/` | macOS | WezTerm terminal emulator |
| `wt/` | Windows | Windows Terminal settings |
| `idea/` | Windows | IdeaVim config for JetBrains IDEs |
| `archive/` | — | Legacy configs, not maintained |

## Deployment

| Platform | Method |
|---|---|
| NixOS | `sudo nixos-rebuild switch --flake nix/#nixos --impure` (Home Manager is integrated) |
| macOS | `home-manager switch --flake nix/#home --impure` (or `#work`) for user profile; `sudo darwin-rebuild switch --flake nix/#home --impure` (or `#work`) for system-level concerns |
| WSL/Linux | `zsh/init.sh` — installs tools and symlinks `.gitconfig` + `nvim/` into place |
| Windows | Symlink manually: `$PROFILE`, `$LOCALAPPDATA/nvim`, WT settings, `.ideavimrc` |

## Cross-platform consistency

The same patterns are implemented on every platform: vi keybindings, fzf-based directory navigation (`fd`/`fp`/`fdx`/`fdev`), the same git aliases, Neovim as the editor, and Copilot (`copilot`). Changes that affect these shared patterns should be considered for all platforms.

## User involvement

The user must approve all non-trivial decisions. **Propose before implementing** anything structural — new tools, config reorganisation, workflow changes. Ask; don't assume.

## Git workflow

Always go through a PR. Never commit or push directly to `master`; create a feature branch, push that branch, and open a PR for every change. The user reviews and merges PRs.
