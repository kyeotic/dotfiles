# AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal dotfiles repository managing development environment configs across macOS, Linux, and WSL. Uses **GNU Stow** for symlink management. Linux uses **Homebrew** (`Brewfile.linux`) for CLI packages; macOS uses **nix-darwin** (`nix/`) for both packages and system defaults.

ALL CHANGES MUST WORK IN: Macos, Linux, WSL (windows linux)

## Working

When working ALWAYS start by making a markdown plan in thoughts/ unless the user says "skip plan"

- If a plan markdown already exists, or is provided by the user, work from the existing document instead of making a new one
- As you work update the thought markdown with changes and progress
- If you change the system or architecture documented in THIS DOCUMENT, UPDATE IT

DO NOT READ the .env file, it contains secrets that should NEVER be in the claude context They are part of the ENV VARs, so you can use them (WITHOUT READING THEM INTO CONTEXT)

## Linux desktop (separate repo)

Everything desktop-specific (Hyprland, the Omarchy bar/shell, themes and hooks, MangoHud, Steam and gaming, dictation, per-machine monitor config, /etc and boot config, things to check after `omarchy update`) lives in a separate repo, **`kyeotic/linux-desktop`, cloned at `~/dev/linux-desktop`** (override: `LINUX_DESKTOP_ROOT`). It's only cloned on personal Linux desktops, never on work machines, so nothing desktop-specific goes in this repo.

- **On a machine with `~/dev/linux-desktop`, read its `AGENTS.md` and `omarchy.md` before answering any OS question or doing any OS task**: desktop, window manager, bar, themes, monitors, input, audio, gaming, dictation, apps, packages, services, system config, troubleshooting
- This repo loads it only where it's cloned: `scripts/stow-packages` adds its stow packages (and `hosts/<hostname>/config` for the current host), `.zshrc` sources its `zsh/*.zsh`, `scripts/install_apps` runs its `install`, and `scripts/init` offers to clone it (Linux, not WSL)
- The plan for moving the desktop from Omarchy to CachyOS is `thoughts/cachyos-migration.md`

## Setup & Installation

Bootstrap: `curl -fsSL https://raw.githubusercontent.com/kyeotic/dotfiles/HEAD/scripts/install | bash`

The `scripts/` directory contains the installation pipeline (all steps are idempotent):
- `install` - Bootstrap script (installs git/curl on Linux, installs Nix on macOS, clones repo, runs `setup-ssh`, prompts (default no) to clone active personal repos into `~/dev`, runs init). The clone step checks GitHub accepts the SSH key, then runs the latest `clone-active.sh` from the gist `kyeotic/f7e1254cfe712b3e028b6cb88adfe60f`, which holds the repo list; there's no local copy. It's opt-in since it's unwanted on work machines
- `init` - Main orchestrator, runs: `install_shell` → `install_apps` → `vault-sync sync` → on Linux, prompts (default no) to run `setup-nas-mounts` → on Linux (non-WSL), prompts (default no) to run `setup-espanso`
- `setup-nas-mounts` - Linux only. Mounts KYE-NAS SMB shares (`nas`, `media`, `apps`) at `/mnt/<share>` via a marker-tagged fstab block with `x-systemd.automount`, using `~/.smb-share` (vault-sync) as credentials. Pins `kye-nas` in `/etc/hosts` via `nmblookup` when it doesn't resolve, and adds GTK bookmarks. Also available as the `setup-nas-mounts` shell function
- `setup-espanso` - Linux only (macOS uses its built-in text replacement). Installs espanso (text expander, AutoHotkey-style hotstrings; AutoKey is X11-only so it doesn't work on Hyprland). AUR `espanso-wayland-git`/`espanso-x11-git` (built from source; the `-bin` Debian builds segfault in wxWidgets on Arch and are removed if present) by `$XDG_SESSION_TYPE`, plus `sudo setcap cap_dac_override+p` on Wayland, re-applied after every upgrade by a pacman hook it installs (`/etc/pacman.d/hooks/espanso-setcap.hook`). Registers and starts the service, and on Wayland enables `espanso-resume.service` (`config-linux/systemd/user/`), which restarts espanso after every resume because it stops seeing keys once the keyboard is reset on wake. Hotstrings live in `.config/espanso/match/base.yml`. Also available as the `setup-espanso` shell function
- `install_shell` - Installs zsh; on Linux runs `brew bundle --file=Brewfile.linux`; on macOS runs `darwin-rebuild switch`
- `install_apps` - Installs tools not in Homebrew (deno, rust, tfswitch, nvm, kitty, claude; on Linux: fonts, and mangohud via the distro package manager; runs the linux-desktop repo's `install` where it's cloned)
- `stow` - Creates symlinks via GNU Stow for every package `scripts/stow-packages` lists: `home/` → `~/` and `.config/` → `~/.config/`; on Linux only, also `config-linux/` → `~/.config/`, plus the linux-desktop repo's packages where it's cloned. A real file or dir in the way is moved to `~/.local/state/dotfiles/backup/<timestamp>/` (same path relative to `~`), and the repo version is linked
- `stow-drift` - For a stowed file that something replaced with a real copy (e.g. an Omarchy migration, which rewrites configs with `mv`): backs the copy up, copies a changed copy into the repo when the repo file is tracked and has no uncommitted changes (review with `git diff`), then runs `stow` to re-link. Never run by `stow`, since on a fresh machine those real files are distro defaults. Covers every package in `scripts/stow-packages`, so drift in the linux-desktop repo is copied back there. Runs after every `omarchy update` via an Omarchy hook in that repo. `stow-drift --list` only prints what drifted. On Omarchy, `stow-drift-watch` (a user service) toasts when drift happens, and clicking it runs `stow-drift-agent`, which opens the default coding agent with the diffs and the `stow-drift` skill; nothing is re-linked automatically

To re-link after changes: `~/dotfiles/scripts/stow`

## Package Management

### Linux
CLI packages are declared in `Brewfile.linux` (Linuxbrew). To add/remove packages, edit `Brewfile.linux` and run `brew-up` (alias for `brew bundle --file=~/dotfiles/Brewfile.linux --no-upgrade`).

### macOS
CLI packages and system defaults are managed via nix-darwin. Packages are in `nix/home.nix`, system defaults (dock, keyboard, trackpad) in `nix/darwin.nix`. To apply, run `nix-switch` (alias for `~/dotfiles/nix/switch`).

### Both platforms
Tools not in Homebrew/nixpkgs (deno, rust, tfswitch, nvm, kitty, claude) use their own curl installers in `scripts/install_apps`.

macOS GUI apps are in `Brewfile` (casks only), applied by `scripts/install_apps`.

## Repository Structure

- **`home/`** - Files symlinked to `~/` (`.zshrc`, `.zsh_aliases`, `.zsh_functions`, `.zsh_git`, `.gitconfig`, `.starship-rc`). `.claude/CLAUDE.md` is the global Claude Code instructions file (e.g. use `pkexec` rather than `sudo` on Linux, since the agent's shell has no TTY); only the file is linked, since `~/.claude` is a real directory.
- **`.config/`** - Files symlinked to `~/.config/` (starship, kitty, ghostty, direnv, espanso).
- **`config-linux/`** - Linux-only files symlinked to `~/.config/` (macOS never gets them). Same stow dir and target as `.config/`, so a dir both packages share is unfolded into per-file links. Holds `ghostty/linux.conf`, which `.config/ghostty/config` loads with `config-file = ?linux.conf` (Ghostty has no per-OS conditionals); the `?` makes it optional, so it's skipped on macOS.
- **`scripts/`** - Installation and setup scripts (all bash, idempotent)
- **`nix/`** - nix-darwin flake for macOS (`flake.nix`, `home.nix`, `darwin.nix`, `switch`)
- **`Brewfile.linux`** - Homebrew CLI packages for Linux (and macOS via install_apps)
- **`Brewfile`** - Homebrew casks for macOS GUI apps
- **`.agents/`** - Agent-agnostic coding-agent skills (`.agents/skills/`), symlinked per-target into `~/.claude/skills`, `~/.codex/skills` and `~/.agents/skills` (the shared location Amp and others read; Claude Code doesn't); add one with `scripts/agent-skill add <name>`, rename one with `scripts/agent-skill rename <old> <new>`, see `.agents/README.md`. Work-private skills live in a separate private repo with the same layout (`~/dev/tkye-nourish/.agents`), added as an extra root via `AGENT_SKILL_ROOTS` in `~/.localrc`; later roots override earlier ones on name collisions

## Key Conventions

- Shell config is split across `.zshrc` (main), `.zsh_aliases` (aliases), `.zsh_functions` (functions), the linux-desktop repo's `zsh/*.zsh` (sourced only where it's cloned), `.zsh_git` (git helpers), and `.starship-rc` (prompt env setup)
- `.zsh_aliases` and `.zsh_git` load only in interactive shells, so coding agents get real commands: Claude Code builds its shell snapshot with `zsh -c -l`, which still sources `.zshrc`. Keep PATH and env setup out of those two files, since agent shells never load them. A shell's snapshot is taken at session start, so changes apply to new sessions
- `.starship-rc` sources nix-daemon.sh on macOS, initializes starship, sources zsh-autosuggestions and adds completions to fpath from `~/.nix-profile/share/` (macOS, nix) or `$(brew --prefix)/share/` (Linux/WSL)
- Platform detection via `uname` (Darwin vs Linux); no NixOS-specific branches remain
- Username detection via `whoami` selects between personal (`kyeotic`) and work (`tkye`) profiles on macOS
- Machine-local overrides go in `~/.localrc` (sourced by `.zshrc` if present)
- Shared secrets go in `~/.vault-env`, which `vault-sync sync` writes from this repo's `.vault-sync.toml` and `.zshrc` sources in every zsh, agent shells included. It holds `export` lines such as `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`, which project tooling (terraform, wrangler) in repos like foodie and snow-tracker reads from the environment instead of a per-repo `.env`. Processes not started from zsh (desktop launchers, systemd units, cron) don't get these vars, and open shells keep the old values until restarted or re-sourced. Never read the file into context
- Git config includes a conditional include for `.gitconfig.work` based on workspace path
