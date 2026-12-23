# CLAUDE.md

@AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

Personal dotfiles managing shell, terminal, and editor configurations. Supports macOS, Arch Linux, Ubuntu/Debian, and WSL. The repo lives at `~/projects/personal/dotfiles` and deploys configs via symlinks.

## Installation & Setup

```bash
# Fresh install (clones repo and runs setup)
curl -fsSL https://raw.githubusercontent.com/saltchang/dotfiles/HEAD/install.sh | sh -

# Re-install or update (from repo root)
./install.sh
```

The interactive `install.sh` handles bootstrap-only concerns (package managers, fonts, `jump`, git clone) and then delegates to the following self-contained setup scripts:

1. `setup-dotfiles.sh` - installs zsh if missing, sets zsh as the default shell, symlinks shell dotfiles from `dotfiles/` to `$HOME`, and runs `scripts/setup-git-hooks.sh`, which installs gitleaks (pinned, checked against its sha256) and sets git's `init.templateDir`
2. `setup-terminal.sh --kitty|--ghostty|--iterm2|--zmx` - terminal configs; each flag also installs the corresponding binary if missing. `--zmx` installs only the zmx binary, pinned to one release and checked against its sha256.
3. `setup-editor.sh --nvim|--zed` - editor configs
4. `setup-arch.sh` - Arch-only: hyprland, wayle, walker + elephant (app launcher), swappy, spotify-launcher, and pacman hooks from `pacman-hooks/` (copied into `/etc/pacman.d/hooks/` with sudo, not symlinked: re-run the script after editing a hook, and on every new machine)
5. `scripts/setup-server-tools.sh` - headless-host tools (uv). Not wired into `install.sh`; run manually on servers (e.g. contabo) where the desktop bootstrap doesn't apply.

Each `setup-*.sh` owns both the install and config for its area, so you can re-run a single script to refresh just that portion (e.g. `./setup-terminal.sh --kitty` to reinstall and reconfigure kitty) without rerunning `install.sh`.

All setup scripts must be run from the repo root directory.

## Architecture

### Symlink Deployment Model

Configs are **not** copied -- they are symlinked so edits in the repo are immediately live:

- `dotfiles/*` symlinks to `$HOME/` (`.zshrc`, `.zprofile`, `.p10k.zsh`, `.zpreztorc`, `.prototools`)
- `.config/*/` symlinks to `$HOME/.config/*/` (nvim, kitty, zed, hypr, wayle, walker, elephant, swappy, plus the single file `spotify-launcher.conf`)
- `bin/` symlinks to `$HOME/.local/dotfiles/bin/` (added to PATH)

The shared helper `scripts/setup-config-dir.sh --name=<Name> --config-dir=<dir>` handles the `.config/` symlink pattern.

### Key Directories

- **`dotfiles/`** - Shell config source files. The main `.zshrc` detects OS/distro at runtime and adjusts behavior (macOS/Arch/Ubuntu/Debian/WSL).
- **`.config/`** - App config directories, each symlinked independently to `~/.config/`.
- **`bin/`** - Custom scripts on PATH (e.g., `update_git`).
- **`scripts/`** - Setup helpers called by the top-level `setup-*.sh` scripts.
- **`git-template/`** - git copies it into each new clone. Its `pre-push` hook scans the commits of a push with gitleaks. An existing clone gets it with `git init`, which never overwrites a hook that is already there.

### Shell Stack

Zsh with: zinit (plugin manager) -> Prezto modules + fast-syntax-highlighting + zsh-autosuggestions + zsh-history-substring-search + powerlevel10k (theme). Version management via proto (moonrepo).

### Neovim

LazyVim-based config. Plugin specs in `.config/nvim/lua/plugins/`, custom options/keymaps/autocmds in `.config/nvim/lua/config/`.

### Kitty pane / tab management

Kitty itself is used to manage panes (kitty "windows" inside a tab) and tabs — no external multiplexer. The `splits` layout is enabled so panes can be arbitrarily split horizontally / vertically. Zellij-style `Alt+*` bindings live in `.config/kitty/kitty.conf`:

- `Alt+h/l` — focus left/right neighbor; if at the edge, fall through to the previous/next tab. Implemented via the custom kitten `.config/kitty/move_focus_or_tab.py` (uses `Tab.neighboring_window` then compares the active window id to detect "no movement"; see kitty's [custom kittens docs](https://sw.kovidgoyal.net/kitty/kittens/custom/)).
- `Alt+j/k` — focus down/up neighbor (no tab fallthrough).
- `Alt+m` — choose a destination tab for the current pane (`detach_window ask`).
- `Alt+s` — visually select another pane to swap with (`swap_with_window`).
- `Alt+r` — rotate the current split between horizontal and vertical (`layout_action rotate`).
- `Alt+p` — open the command palette to search actions and shortcuts (also available via `Ctrl+Shift+F3`).
- `Alt+n` — new pane via `smart_split.py`: split left/right only when the current pane is at least 1.5 times as wide as it is tall; otherwise split top/bottom. Preserves the current working directory.
- `Alt+e` — same split logic as `Alt+n`, but opens `nvim` in the new pane.
- `Alt+d` — split current pane downward (`launch --location=hsplit`).
- `Alt+Shift+x` — close current pane.
- `Alt+f` — toggle fullscreen (zoom) for the current pane via `toggle_layout stack` (requires `stack` in `enabled_layouts`).
- Tab management uses kitty defaults (`Ctrl+Shift+T` new tab, `Ctrl+Shift+Left/Right` switch, etc.).

### Steam + fcitx5 (Arch)

Steam is launched via `bin/steam-ime`, which loads a patched fcitx5 GTK module into Steam's runtime container. A Hyprland hook in `.config/hypr/config/window-rules.lua` keeps the candidate window visible. Read `scripts/steam-fcitx5/README.md` before touching Steam input, the Steam launch line, or that hook.

### Local Overrides

Machine-specific config goes in `dotfiles/.zshrc.local` (gitignored via `*.local`). Kitty uses `local.conf` (also gitignored), copied from `local.mac.conf` or `local.arch.conf` during setup.

## Conventions

- **Code comments and docstrings**: Write in English.
- **Commits**: Conventional Commits format (`feat:`, `fix:`, `chore:`, etc.). Scope is preferred when changes target a specific area (e.g., `feat(nvim):`, `fix(zsh):`).
- **Indentation**: 4 spaces default, 2 spaces for JSON/YAML. LF line endings, UTF-8.
- **Shell scripts**: Use `#!/bin/bash`. OS detection via `uname` + `lsb_release`. Color output via ANSI escape codes (GREEN/ERROR/NC pattern).
