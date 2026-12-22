# AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal dotfiles repository managing development environment configs across macOS, Linux, and WSL. Uses **GNU Stow** for symlink management. Every app and package is declared once in `packages.yaml` and installed by `scripts/packages` (Homebrew, distro package manager, or a custom installer script), with a work/personal profile deciding what is skipped. macOS also uses **nix-darwin** (`nix/`), for system defaults only.

ALL CHANGES MUST WORK IN: Macos, Linux, WSL (windows linux)

## Working

When working ALWAYS start by making a markdown plan in thoughts/ unless the user says "skip plan"

- If a plan markdown already exists, or is provided by the user, work from the existing document instead of making a new one
- As you work update the thought markdown with changes and progress
- If you change the system or architecture documented in THIS DOCUMENT, in `packages.md`, or in the AGENTS.md of a folder such as `scripts/` or `linux/`, UPDATE IT

DO NOT READ the .env file, it contains secrets that should NEVER be in the claude context They are part of the ENV VARs, so you can use them (WITHOUT READING THEM INTO CONTEXT)

## Linux

Everything Linux-only lives in `linux/`, in layers (`base/`, `arch/`, `desktop/`, `hosts/<hostname>/`), each with its own `AGENTS.md`. Start with `linux/AGENTS.md`.

- **Those files load only when a file near them is opened with the Read tool at its path in this repo.** `cat`/`grep`, or opening the file through its link in `~/.config`, doesn't load them; read the folder's `AGENTS.md` yourself then
- **On a machine running Hyprland, `~/.config/hypr` links into this working tree**, and Hyprland reloads on every change. Don't run git commands that rewrite the tree (`checkout`/`switch` to a commit without `linux/desktop/` or `linux/hosts/`, `stash`, `rebase`, `reset --hard`), and read `linux/desktop/AGENTS.md` before touching Hyprland config: a bad edit or a missing file can crash the session

## Setup & Installation

`scripts/` holds the installation pipeline (bash, every step idempotent): `install` bootstraps a machine and `init` runs the rest. The `justfile` wraps the scripts run by hand; `just` lists them. Details are in `scripts/AGENTS.md`, which loads when a file in `scripts/` is opened with Read; **read it yourself before changing the `justfile` or adding a script.**

To re-link after changes: `~/dotfiles/scripts/stow`. It replaces real files with the repo's version (moving them to a backup), so check `scripts/stow-drift --list` first.

## Package Management

`packages.yaml` lists every app and package to install, `scripts/packages` installs them, and `scripts/profile` decides whether a machine is `work` or `personal`. **Read `packages.md` before adding, removing or changing a package, an installer script or the profile logic.** Skip it for anything else.

## macOS system defaults
nix-darwin manages system defaults only (dock, keyboard, trackpad) in `nix/darwin.nix`; it installs no packages. To apply, run `nix-switch` (alias for `~/dotfiles/nix/switch`).

## Repository Structure

- **`home/`** - Files symlinked to `~/` (`.zshrc`, `.zsh_aliases`, `.zsh_functions`, `.zsh_git`, `.gitconfig`, `.starship-rc`). `.claude/CLAUDE.md` is the global Claude Code instructions file (e.g. use `pkexec` rather than `sudo` on Linux, since the agent's shell has no TTY); only the file is linked, since `~/.claude` is a real directory.
- **`.config/`** - Files symlinked to `~/.config/` (starship, kitty, ghostty, direnv, espanso), on every OS.
- **`linux/`** - Everything Linux-only: config, `/etc` files and setup scripts, by layer (see Linux)
- **`scripts/`** - Installation and setup scripts (all bash, idempotent)
- **`nix/`** - nix-darwin flake for macOS system defaults (`flake.nix`, `darwin.nix`, `switch`)
- **`justfile`** - `just` recipes wrapping the common scripts (see `scripts/AGENTS.md`)
- **`packages.yaml`** - Every app and package to install, with its install method and work/personal target (see `packages.md`)
- **`.agents/`** - Agent-agnostic coding-agent skills (`.agents/skills/`), symlinked per-target into `~/.claude/skills`, `~/.codex/skills` and `~/.agents/skills` (the shared location Amp and others read; Claude Code doesn't); add one with `scripts/agent-skill add <name>`, rename one with `scripts/agent-skill rename <old> <new>`, see `.agents/README.md`. Work-private skills live in a separate private repo with the same layout (`~/dev/tkye-nourish/.agents`), added as an extra root via `AGENT_SKILL_ROOTS` in `~/.localrc`; later roots override earlier ones on name collisions

## Key Conventions

- Shell config is split across `.zshrc` (main), `.zsh_aliases` (aliases), `.zsh_functions` (functions), `.zsh_git` (git helpers), and `.starship-rc` (prompt env setup)
- `.zsh_aliases` and `.zsh_git` load only in interactive shells, so coding agents get real commands: Claude Code builds its shell snapshot with `zsh -c -l`, which still sources `.zshrc`. Keep PATH and env setup out of those two files, since agent shells never load them. A shell's snapshot is taken at session start, so changes apply to new sessions
- `.starship-rc` sources nix-daemon.sh on macOS, initializes starship, sources zsh-autosuggestions and adds completions to fpath from `$(brew --prefix)/share/`
- Platform detection via `uname` (Darwin vs Linux); no NixOS-specific branches remain
- `scripts/profile` tells work machines from personal ones (see `packages.md`); on macOS `whoami` also selects the nix-darwin flake config
- Machine-local overrides go in `~/.localrc` (sourced by `.zshrc` if present)
- Shared secrets go in `~/.vault-env`, which `vault-sync sync` writes from this repo's `.vault-sync.toml` and `.zshrc` sources in every zsh, agent shells included. It holds `export` lines such as `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`, which project tooling (terraform, wrangler) in repos like foodie and snow-tracker reads from the environment instead of a per-repo `.env`. Processes not started from zsh (desktop launchers, systemd units, cron) don't get these vars, and open shells keep the old values until restarted or re-sourced. Never read the file into context
- Git config includes a conditional include for `.gitconfig.work` based on workspace path
