# dotfiles

Cross-platform dotfiles. Configurations for NixOS, macOS, Windows (PowerShell), and WSL/Linux (ZSH), with a shared Neovim config.

The `nix/` flake manages NixOS and macOS systems plus shared Home Manager configuration; the other active platform configs live beside it.

---

## What's Shared Across Platforms

The following work the same on all three platforms:

| Thing | macOS | Windows | WSL/Linux |
|---|---|---|---|
| Editor | Neovim | Neovim | Neovim |
| Vi bindings | Fish (vi mode) | PSReadLine vi | zsh vi mode |
| Prompt | Starship | Oh My Posh (material) | Oh My Posh (material) |
| Fuzzy nav | `fd`, `fp`, `fdx`, `fdev` | `fd`, `fp`, `fdx`, `fdev` | `fd`, `fp`, `fdx`, `fdev` |
| Git aliases | `g`, `acp`, `cm`, `d`, `dc`… | `g`, `acp`, `cm`, `d`, `dc`… | `g`, `acp`, `cm`, `d`, `dc`… |
| AI assistant | `copilot` + Neovim | `copilot` + Neovim | `copilot` + Neovim |

**Fuzzy nav functions** (`fd`/`fp`/`fdx`/`fdev`) use fzf to jump into directories. `fdev` opens the chosen directory in a terminal split with Neovim running alongside. Implemented independently in Fish, ZSH, and PowerShell.

---

## Quick Start
### NixOS — Nix flake + integrated Home Manager

```bash
git clone https://github.com/jcmcmaster/dotfiles ~/Projects/dotfiles
cd ~/Projects/dotfiles/nix
sudo nixos-rebuild switch --flake .#nixos --impure
```

> This `nixos` output is host-specific: `hosts/nixos/hardware-configuration.nix` contains this machine's filesystem UUIDs. On another machine, replace it with `nixos-generate-config` output and review the bootloader, hostname, and filesystems before switching.


`nixosConfigurations.nixos` manages the boot/system configuration and activates Home Manager for the main user. `--impure` permits the optional work email override from `$EMAIL`; the NixOS username and hardware remain declarative.

The `nixos` host is configured to remain awake: logind ignores idle, lid, suspend-key, and hibernate-key actions; sleep units are suppressed; and the GNOME user session does not automatically suspend, blank, or lock. To restore normal behavior, remove the corresponding `services.logind.settings`, `systemd.sleep.settings`, `systemd.suppressedSystemUnits`, and Home Manager `dconf.settings` values, then rebuild.

Because Home Manager cannot clean up dconf keys when no `dconf.settings` database remains configured, reset the five persisted GNOME keys explicitly as the affected desktop user after that rebuild:

```bash
gsettings reset org.gnome.desktop.session idle-delay
gsettings reset org.gnome.desktop.screensaver idle-activation-enabled
gsettings reset org.gnome.desktop.screensaver lock-enabled
gsettings reset org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type
gsettings reset org.gnome.settings-daemon.plugins.power sleep-inactive-battery-type
```

### macOS — Home Manager (standalone) + optional nix-darwin

```bash
# Install Nix first if needed: https://nixos.org/download
git clone https://github.com/jcmcmaster/dotfiles ~/Projects/dotfiles
cd ~/Projects/dotfiles/nix
```

**User profile** (packages, shell, git, programs — no sudo):

```bash
# First run (home-manager not yet on PATH):
nix run home-manager -- switch --flake .#home --impure   # home machine
nix run home-manager -- switch --flake .#work --impure   # work machine

# Subsequent runs:
home-manager switch --flake .#home --impure   # home machine
home-manager switch --flake .#work --impure   # work machine
```

**System-level** (Homebrew casks, Fish login shell — only when needed):

```bash
# First run (darwin-rebuild not yet on PATH):
sudo nix run nix-darwin -- switch --flake .#home --impure   # home machine
sudo nix run nix-darwin -- switch --flake .#work --impure   # work machine

# Subsequent runs:
sudo darwin-rebuild switch --flake .#home --impure   # home machine
sudo darwin-rebuild switch --flake .#work --impure   # work machine
```

`darwin-rebuild switch` runs Homebrew activation with auto-update and upgrades enabled, so rebuilding after a `nix-darwin` input bump also refreshes Homebrew-managed packages.

To update the `nix-darwin` input and apply the matching Homebrew refresh in one flow:

```bash
nix flake lock --update-input nix-darwin
sudo darwin-rebuild switch --flake .#home --impure   # or .#work
```

`--impure` is required for the macOS outputs because they resolve the username from `$SUDO_USER` or `$USER`, as well as reading the optional `$EMAIL` override. NixOS uses a declarative username; it only needs impure evaluation for the optional `$EMAIL` override.

#### Per-machine identity

`flake.nix` resolves shared identity inputs and passes them into the shared Home Manager module. The macOS username comes from `$SUDO_USER` or `$USER`; the NixOS username and Git name are constants. Email comes from the `EMAIL` environment variable on both platforms. Set `EMAIL` in a local, untracked file so the work email is never committed to the repo:

```fish
# ~/.config/fish/conf.d/local.fish  (not tracked by git — create per machine)
set -gx EMAIL "you@work.com"
```

This only applies when the rebuild inherits that environment — for example, when you run `home-manager switch` from Fish. If you rebuild from another shell or a context that doesn't inherit Fish's environment, pass it inline instead:

```bash
EMAIL="you@work.com" home-manager switch --flake .#work --impure
```

If `EMAIL` is unset, the flake falls back to the personal email. The macOS username remains environment-derived, while the NixOS username and Git name remain constants in `flake.nix`.

> **Apple Silicon only for macOS.** The macOS outputs hardcode `aarch64-darwin`. NixOS uses the separate `x86_64-linux` output.

> **Corporate proxy?** See [Corporate SSL/TLS Setup](#corporate-ssltls-setup) before running any Nix commands.

### Windows — PowerShell

```powershell
git clone https://github.com/jcmcmaster/dotfiles $HOME\Projects\dotfiles

# Install tools (winget + a few extras)
& $HOME\Projects\dotfiles\pwsh\init.ps1

# Symlink manually:
#   $PROFILE                         → pwsh/Microsoft.PowerShell_profile.ps1
#   $env:LOCALAPPDATA\nvim           → nvim/
#   Windows Terminal settings path   → wt/settings.json
#   $HOME\.ideavimrc                 → idea/.ideavimrc
#   $HOME\.agents\AGENTS.md          → skills/AGENTS.md
```

### WSL / Ubuntu — ZSH

```bash
git clone https://github.com/jcmcmaster/dotfiles ~/Projects/dotfiles
chmod +x ~/Projects/dotfiles/zsh/init.sh
~/Projects/dotfiles/zsh/init.sh
exec zsh
```

The bootstrap script handles everything: installs tools, sets ZSH as default, and symlinks `~/.gitconfig`, `~/.agents/AGENTS.md`, and `~/.config/nvim` into the repo.

---

## Repository Layout

```
dotfiles/
├── nix/          NixOS and macOS system + Home Manager configuration
├── nvim/         Neovim config — cross-platform, pure Lua
├── omp/          Oh My Pi user config
├── pwsh/         PowerShell profile + Windows bootstrap script
├── skills/       Shared agent skills + F# installer
├── zsh/          ZSH config + WSL bootstrap script
├── wezterm/      WezTerm terminal emulator config
├── wt/           Windows Terminal settings
├── idea/         IdeaVim config for JetBrains IDEs
└── archive/      Legacy configs, not maintained
```

---

## Oh My Pi (`omp/`)

On NixOS, Home Manager links `omp/config.yml` into
`~/.omp/agent/config.yml`. On other platforms, copy it from the repository root:

```sh
mkdir -p "$HOME/.omp/agent"
cp -i omp/config.yml "$HOME/.omp/agent/config.yml"
```

The default is `github-copilot/gpt-6.2-sol` with `high` thinking and no per-subagent
model overrides. Use `--model` or `--thinking` to change it for one run.

Home Manager on NixOS and macOS, plus the WSL bootstrap, also links
`skills/AGENTS.md` to the universal user-level location `~/.agents/AGENTS.md`.
OMP discovers that location automatically. On Windows, create the same link at
`$HOME\.agents\AGENTS.md` when performing the manual symlinks.

---

## Agent Skills (`skills/`)

Run the F# installer on any platform with the .NET SDK and an authenticated
GitHub CLI version that supports `gh skill install`. F# Interactive restores the
pinned YamlDotNet dependency automatically on the first run; no PowerShell or
separate module installation is needed.

```sh
dotnet fsi ./skills/init.fsx -- --what-if # Preview without installing
dotnet fsi ./skills/init.fsx             # Install to ~/.agents/skills, overwriting existing skills
```

Installs the skills in `skills/skills.yml` to `~/.agents/skills` (`--agent universal`
at user scope), which **GitHub Copilot**, **OpenCode**, and **omp** all discover
across projects. Agent-specific user directories (`~/.copilot/skills`,
`~/.config/opencode/skills`) take precedence over `~/.agents/skills`, so remove
older per-agent copies if migrating from an earlier install. The installer and
tests both read `skills/skills.yml`. Group skill names under each repository's
`skills` list:

```yaml
- repository: jcmcmaster/dotfiles
  skills:
    - github-pr-follow-through
```

Use bare names such as `handoff`; `gh` resolves them within the repository, so a
`skills/` prefix is not needed.
`github-pr-follow-through` is maintained in this repository.
`skills/skills.yml` is the source of truth for every installed skill and its
upstream repository, so update that manifest rather than duplicating a roster
here when adding, removing, or moving skills.
Existing skills are overwritten without prompting: every install passes `--force`
to `gh`. Make changes in the source repositories rather than the agents' installed
copies. The script stops on the first failed install. It does not remove skills
that are no longer in the list.

Run installer tests without installing anything:

```sh
dotnet fsi ./skills/init.Tests.fsx
```

GitHub Actions runs these mocked tests on Linux, Windows, and macOS for pull
requests and pushes to `master` that change `skills/` or the test workflow.

---

## Neovim (`nvim/`)

Single config, runs everywhere. Uses Neovim's **built-in `vim.pack`** as the plugin manager — no lazy.nvim or packer.

Plugin files live in `nvim/plugin/` and are auto-sourced alphabetically at startup. They're numbered to enforce load order:

| Phase | Files | Purpose |
|---|---|---|
| `0*` | `01_opt`, `02_map`, `03_auto` | Options, keymaps, autocommands |
| `1*` | `10_mini` … `17_test` | Individual plugins |
| `2*` | `20_completion` | Higher-order plugins (wrap others) |

### Plugins

| Category | What |
|---|---|
| **UI** | Rose Pine colorscheme, mini.nvim (statusline, tabline, file explorer, icons) |
| **Fuzzy finding** | mini.pick (ripgrep-backed) — `<leader>f*` for files, grep, git, buffers, diagnostics |
| **Syntax** | Treesitter with 38 language parsers; AST-based text objects (`af/if`, `ac/ic`, `al/il`) |
| **LSP** | Mason + nvim-lspconfig; 16 servers: Bash, Bicep, C#, CSS, Docker, ESLint, F#, GraphQL, HTML, JSON, XML, Lua, PowerShell, Python, Vimscript, YAML |
| **Completion** | mini.completion for LSP/snippets/signature help; Copilot stays inline via copilot.lua |
| **AI** | copilot.lua (inline) + CodeCompanion (chat via Copilot) |
| **Git** | Neogit (`<leader>gg`) + Diffview (side-by-side diffs, merge tool) |
| **Tests** | Neotest + neotest-vstest (C#/.NET) |
| **Markdown** | render-markdown.nvim (renders in-buffer) |
| **Editing** | mini.surround, mini.comment, mini.ai (text objects), mini.snippets + friendly-snippets |

### Key bindings (selected)

| Keys | Action |
|---|---|
| `<leader>ff` / `<leader>fg` | Find files / live grep |
| `<leader>ef` | Open file explorer |
| `gd` / `gi` / `gr` | LSP: definition / implementation / references |
| `K` | LSP hover |
| `<leader>lr` / `<leader>la` | Rename / code action |
| `ge` / `gE` | Next / previous diagnostic |
| `<leader>gg` | Open Neogit |
| `<leader>ac` / `<leader>ai` | AI chat / AI inline |
| `<leader>tf` / `<leader>tr` | Run file tests / nearest test |

Format on save is enabled for: Bicep, C#, F#, Gleam, JSON, Lua, Markdown, PowerShell, SQL, Terraform, YAML.

Lock file: `nvim-pack-lock.json` pins exact plugin commits for reproducible installs.

---

## Nix (`nix/`)

One flake exports three related configuration types:

- **NixOS** — system configuration from `hosts/nixos/`, with Home Manager activated as a NixOS module. Rebuild with `sudo nixos-rebuild switch --flake nix/#nixos --impure`.
- **nix-darwin** — macOS system concerns: Fish login shell, Homebrew casks, and Determinate Nix compatibility.
- **Home Manager standalone** — macOS user profiles, still rebuilt independently with `home-manager switch` and no sudo.

```text
nix/
├── flake.nix                 Inputs, shared identity, and all outputs
├── flake.lock
├── hosts/nixos/              Machine-specific NixOS files
├── nixos/                    Shared NixOS system and desktop modules
├── home-manager/             Shared user config plus Darwin/Linux adapters
└── nix-darwin/               macOS system and profile overrides
```

Home Manager links the repository's Neovim configuration to `~/.config/nvim`,
Ghostty configuration to `~/.config/ghostty/config.ghostty`, global agent
instructions to `~/.agents/AGENTS.md`, and OMP configuration to
`~/.omp/agent/config.yml` on NixOS.
Ghostty finds Fish on `PATH`. Home Manager also generates a user-local
desktop entry at build time that runs Ghostty directly instead of using D-Bus
activation.

Home Manager owns cross-platform user packages and programs: Git, Fish, Neovim, development language servers, and CLI tools. Small platform adapters handle Linux-only packages and macOS Homebrew paths. NixOS owns hardware, boot, users, networking, GNOME, PipeWire, and printing; nix-darwin owns the corresponding macOS system concerns.

The NixOS and macOS configurations use the same Home Manager `common.nix`, `home.nix`, and `work.nix` profile modules. NixOS currently selects the `home` profile. Standalone macOS Home Manager and nix-darwin continue to expose both profiles.

### Homebrew desktop applications

Portable CLI tools and fonts belong in Home Manager. On macOS, proprietary or system-integrated `.app` bundles remain in the declarative nix-darwin Homebrew lists unless they have a working Nixpkgs package. On NixOS, use native packages or NixOS modules where they exist:

| macOS application | NixOS counterpart |
|---|---|
| Exercism, Copilot CLI | `exercism`, `github-copilot-cli` |
| JetBrains Mono Nerd Font | `nerd-fonts.jetbrains-mono` |
| Ghostty, Chrome, Obsidian, Discord, MuseScore, Signal, Slack, Spotify, VS Code | Corresponding `nixpkgs` package |
| Docker Desktop | `virtualisation.docker` (native daemon and CLI) |
| Steam | `programs.steam.enable` |
| Rectangle, Raycast | GNOME tiling, keyboard shortcuts, and extensions |
| Karabiner Elements | GNOME settings, `keyd`, or input-remapper |
| UTM | libvirt/QEMU, `virt-manager`, or GNOME Boxes |
| CapCut, Keeper | No corresponding desktop package in the pinned `nixpkgs`; choose a web/Flatpak application explicitly rather than hiding an imperative install in the NixOS module |

**Shell:** Fish with vi key bindings, zoxide (`cd → z`), fzf integration.

**Prompt:** Starship with `nerd-font-symbols` preset.

**Packages (selected):**

| Dev tools | CLI utilities | Desktop |
|---|---|---|
| Copilot (`copilot`) | ripgrep, fd, bat, jq, yq | WezTerm |
| Terraform | curl, wget, htop, tree | Chrome, Obsidian |
| Mise (runtime versions) | — | Raycast, Rectangle, Spotify (shared Homebrew cask) |
| JetBrains Rider | — | CapCut, Discord, Keeper, Signal, Slack, Steam (home machine only; Homebrew casks) |

**Git** is configured declaratively in `nix/home-manager/common.nix`: user info, default branch, and aliases. The `name` and `email` values are passed in from `flake.nix`; `email` still comes from the `EMAIL` env var at build time, so the rebuild must inherit that env var (see [Per-machine identity](#per-machine-identity) above).

**Corporate SSL/TLS:** If `~/.corporate-ca.pem` exists, `nix/home-manager/common.nix` automatically injects `~/.combined-ca-bundle.pem` into `NIX_SSL_CERT_FILE`, `SSL_CERT_FILE`, and `GIT_SSL_CAINFO`, and sets `NODE_EXTRA_CA_CERTS` to `~/.corporate-ca.pem`. See [Corporate SSL/TLS Setup](#corporate-ssltls-setup).

---

## ZSH — WSL/Linux (`zsh/`)

**Oh My Zsh** as the plugin framework. **Oh My Posh** (material theme) for the prompt.

Config is loaded via ZSH's `ZDOTDIR` — a single `~/.zshenv` points ZSH at the repo, so nothing else needs to live in `~`.

| File | Purpose |
|---|---|
| `.zshrc` | Main entry: OMZ, Oh My Posh, sources the modules below |
| `aliases.zsh` | `g`→git, `vi`/`vim`→nvim, `acp`, `cl`, `cs`, `sz`, etc. |
| `functions.zsh` | `fd`, `fp`, `fdx`, `fdev`, `owd` (open in Explorer) |
| `keybindings.zsh` | Vi mode, `^n/^p/^y` for autosuggestions |
| `completions.zsh` | dotnet CLI + `copilot` aliases |
| `.gitconfig` | Git: user, aliases, nvim as editor, Windows credential manager |
| `init.sh` | Full WSL bootstrap — see below |

### `init.sh` — What it installs

| Category | Tools |
|---|---|
| APT | zsh, fzf, ripgrep, curl, wget, git, build-essential, unzip, gnupg |
| Editor | Neovim (latest stable, from GitHub releases) |
| Runtimes | .NET SDK (LTS), nvm + Node LTS |
| Shell | Oh My Zsh, zsh-syntax-highlighting, zsh-autosuggestions, Oh My Posh |
| Cloud | GitHub CLI, Azure CLI, Terraform |
| AI | Standalone `copilot` CLI (expected on PATH) |

Also sets up: `ZDOTDIR` via `~/.zshenv`, `~/.gitconfig` symlink, `~/.agents/AGENTS.md` symlink, `~/.config/nvim` symlink, default shell → zsh.

Idempotent — safe to re-run. Use `--force` to reinstall Neovim, `--upgrade` to also run `apt upgrade`.

---

## PowerShell — Windows (`pwsh/`)

**Oh My Posh** (material theme) + **posh-git** for the prompt. **PSReadLine** in vi mode.

### `Microsoft.PowerShell_profile.ps1`

| Feature | Detail |
|---|---|
| Prompt | Oh My Posh, material theme; Terminal-Icons for file icons |
| Editing | PSReadLine vi mode; `^n/^p` next/prev suggestion, `^y` accept |
| Git | posh-git module; `g` alias |
| Navigation | `fd`, `fp`, `fdx`, `fdev` — mirrors the ZSH/Fish implementations |
| Editor | `vim`/`vi` → nvim |
| Completions | dotnet CLI argument completer |
| `fdev` | Finds a directory via fzf, opens Windows Terminal with a vertical split: folder pane + Neovim |

### `init.ps1` — What it installs (winget)

Docker, Neovim, Git, Node, Python 3.13, GitHub CLI, Oh My Posh, fzf, ripgrep, jq, Azure CLI, Azure Developer CLI, uv, zig, Gleam, Obsidian, Postman, Meld, PowerShell 7+, Chocolatey. Plus: `watchexec` (choco), `vectorcode` (uv). `copilot` is expected to be available on PATH.

---

## WezTerm (`wezterm/`)

Terminal emulator config for macOS. Lua-based.

- **Colorscheme:** Rose Pine (matches Neovim)
- **Default shell:** Fish (resolved from Nix profile path)
- **Font size:** 12; **Max FPS:** 120
- **Leader:** `Ctrl+A`
- **Startup:** Centered window, 70% of screen size
- **Pane keybindings:** `Ctrl+Home/End/PgUp/PgDn` to navigate; `Shift+…` to resize; `Ctrl+Shift+End/PgDn` to split; `Opt+Home/End` for tabs

---

## Rex (`rex/`)

With `~/.config/rex` linked to `rex/` (or `$XDG_CONFIG_HOME/rex` when set),
reload the Lua config with `Ctrl+Shift+R`. In Rex's command palette (`Cmd+Shift+P`),
run **Apply Vague Terminal Settings** once. It imports the bundled
[Vague palette](rex/themes/Vague) as Rex's dark theme and sets Fish as the login
shell for new local terminals, with JetBrainsMono Nerd Font at 12 pt and a steady
block cursor. Rex saves these settings in the app's preferences.

Home Manager keeps the bundled `rex` CLI first on `PATH` in interactive Fish
shells that Rex opens. After applying the Home Manager profile, open a new Rex
terminal and run `command -s rex` to check which binary Fish will use.

`Shift+Home/End/PgUp/PgDn` resizes panes by Rex's default step (5% of the split).

---

## Windows Terminal (`wt/`)

Settings file for Windows Terminal. Covers custom keybindings for pane splitting, tab navigation, focus movement, and pane swapping — mirrors the WezTerm pane model on Windows.

---

## IdeaVim (`idea/`)

`.ideavimrc` for JetBrains IDEs (Rider, etc.). Space as leader — same as Neovim.

Key bindings map JetBrains actions to familiar vim motions:

| Keys | Action |
|---|---|
| `gd` / `gi` / `gy` | Declaration / Implementation / Symbol |
| `gr` / `ge` / `gE` | References / Next error / Prev error |
| `K` | Hover info |
| `<leader>ff` / `<leader>fg` | Goto file / Find in path |
| `<leader>r` / `<leader>ca` | Rename / Intentions |
| `<leader>cf` | Reformat |
| `<leader>ta` / `<leader>tc` | Run all tests / Run context tests |
| `<leader>bb` / `<leader>br` | Build / Rebuild solution |
| `<C-h>` / `<C-l>` | Previous / Next tab |
| `<leader>zm` | Zen mode |
| `<leader><leader>` | AceAction (jump) |

Also sets: relative line numbers, clipboard=unnamed, commentary, ideajoin, hlsearch/incsearch.

---

## Deployment

| Platform | How configs get deployed |
|---|---|
| macOS | `home-manager switch --flake .#home` (or `#work`) for user profile; `sudo darwin-rebuild switch --flake .#home` (or `#work`) for system-level (Homebrew, login shell) |
| WSL/Linux | `zsh/init.sh` symlinks `.gitconfig`, `.agents/AGENTS.md`, and `nvim/` into place |
| Windows | Symlink manually from the repo to `$PROFILE`, `$LOCALAPPDATA\nvim`, `$HOME\.agents\AGENTS.md`, etc. |

---

## Corporate SSL/TLS Setup

On a network with TLS inspection (Zscaler, Netskope, etc.), Nix, Mason, npm, and pip will fail with certificate errors. The proxy re-signs traffic with a corporate CA that isn't in system trust stores.

### Fix

**1. Extract the proxy's root CA:**

```bash
echo | openssl s_client -connect github.com:443 -showcerts 2>/dev/null \
  | awk '/-----BEGIN CERTIFICATE-----/{n++} n==2' > ~/.corporate-ca.pem

# Verify the subject/issuer look like your corporate proxy CA:
openssl x509 -in ~/.corporate-ca.pem -noout -subject -issuer
```

> The proxy CA often differs from the general corporate root CA in Keychain. Always extract from a live connection.

**2. Build a combined bundle:**

```bash
cat /etc/ssl/certs/ca-certificates.crt > ~/.combined-ca-bundle.pem
echo "" >> ~/.combined-ca-bundle.pem
cat ~/.corporate-ca.pem >> ~/.combined-ca-bundle.pem
```

**3. Verify:**

```bash
curl -sS -o /dev/null -w "%{http_code}" https://api.github.com
# 200
```

`nix/home-manager/common.nix` automatically detects `~/.corporate-ca.pem` and injects `~/.combined-ca-bundle.pem` into `NIX_SSL_CERT_FILE`, `SSL_CERT_FILE`, and `GIT_SSL_CAINFO`. `NODE_EXTRA_CA_CERTS` is set to `~/.corporate-ca.pem` directly. Rebuild the bundle after any `darwin-rebuild switch` that updates the Nix CA store, or when your company rotates its proxy CA.
