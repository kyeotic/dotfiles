# AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal dotfiles repository managing development environment configs across macOS, Linux, and WSL. Uses **GNU Stow** for symlink management. Every app and package is declared once in `packages.yaml` and installed by `scripts/packages` (Homebrew, distro package manager, or a custom installer script), with a work/personal profile deciding what is skipped. macOS also uses **nix-darwin** (`nix/`), for system defaults only.

ALL CHANGES MUST WORK IN: Macos, Linux, WSL (windows linux)

## Working

When working ALWAYS start by making a markdown plan in thoughts/ unless the user says "skip plan"

- If a plan markdown already exists, or is provided by the user, work from the existing document instead of making a new one
- As you work update the thought markdown with changes and progress
- If you change the system or architecture documented in THIS DOCUMENT, UPDATE IT

DO NOT READ the .env file, it contains secrets that should NEVER be in the claude context They are part of the ENV VARs, so you can use them (WITHOUT READING THEM INTO CONTEXT)

## Linux desktop (CachyOS + Hyprland)

The personal Linux desktop is CachyOS with its stock Hyprland + Noctalia setup (`cachyos-hypr-noctalia`), plus a few of my own settings. It lives in this repo and is linked only on personal Linux machines (never WSL or work), by `scripts/stow-packages`:

- `config-desktop/hypr/` → `~/.config/hypr`: CachyOS's stock config (the same files as `/etc/skel/.config/hypr`; diff against that to see what's mine) with my keybindings (`config/binds.lua`, my keys win every clash with stock), input settings (`config/inputs.lua`), a `terminal` window tag (`config/windowrules.lua`) for universal copy/paste, Super+G / Super+Shift+G for the `gaming` workspace stock CachyOS sends games to, and a hook that leaves that workspace once its last game closes
- `hosts/<hostname>/config/` → `~/.config`, for that host only (`uname -n`). `hypr/host.lua` holds the monitors (matched by `desc:`, not connector name) and workspace pins; `hyprland.lua` loads it in place of the stock `config/monitors.lua` and `config/workspaces.lua`, which stay the fallback on a host without one. Today only `archeon`
- Some tools come from Omarchy's package repo, not the distro's: `arch/omarchy-pkg <pkg>...` fetches just those packages, checks each against the repo index's SHA-256 and installs them with `pacman -U` (it never adds the repo to pacman.conf)
- `home-desktop/` → `~`, for app launcher overrides under `~/.local/share/applications` (Discord under XWayland, so its keybind recording works)
- `hosts/<hostname>/home/` → `~`, for that host only. On archeon it holds Bambu Studio's Flatpak override (`~/.local/share/flatpak/overrides/`): `GDK_SCALE=1` + `GDK_DPI_SCALE=1.5` instead of host.lua's `GDK_SCALE=2`, which made its 3D view and icons render at half resolution and look pixelated. Edit the file in the repo; `flatpak override --user` on that app would write through the link
- The Noctalia shell's config (bar layout, widgets, theme) is `config-desktop/noctalia/config.toml` → `~/.config/noctalia/config.toml`; Noctalia follows the link and reloads on edits. Changes made in its Settings window are saved to `~/.local/state/noctalia/settings.toml` instead, which isn't in the repo (it holds monitor names and wallpaper paths)
- The login screen is noctalia-greeter under greetd. It gets the wallpaper, palette and monitor layout from Noctalia's greeter sync (`[shell.greeter_sync] auto_sync = true`; runs `noctalia-greeter-apply-appearance` via pkexec, made passwordless on archeon by a one-time `sudo noctalia-greeter passwordless-sync enable <user>`, a polkit rule not in the repo, so other machines prompt for the admin password on each wallpaper change; `noctalia msg greeter-sync` forces one), which copies them into `/var/lib/noctalia-greeter/`. A login-screen-only image goes in `[appearance.wallpaper]` in `/var/lib/noctalia-greeter/greeter.toml` (not in the repo), which wins over sync. Hyprland's own default wallpaper, logo and splash text are off (`config/misc.lua`) so it doesn't flash before Noctalia draws
- The terminal (Super+Enter, `TERMINAL` in `config/variables.lua`) is Ghostty. Its colors come from Noctalia's wallpaper palette via a *user* template (`ghostty_theme` in the Noctalia config, not the builtin `ghostty` id, whose hook would append `theme = noctalia` to the shared Ghostty config that macOS also loads), loaded by `config-linux/ghostty/linux.conf`, which also forces `command = zsh`
- Caps Lock is a second Ctrl (`kb_options = "ctrl:nocaps"` in `config/inputs.lua`)
- System config lives in `linux/etc/` (any machine) and `hosts/<hostname>/etc/` (that host), copied into `/etc` by `linux/apply`: udev rules (Keychron raw HID access; the foot pedal's gamepad node hidden so it can't take player 1), `uinput` loaded at boot, and on archeon the NVIDIA suspend fix (freeze user sessions before suspend). `hosts/<hostname>/ufw-rules` holds firewall rules (archeon: Steam Remote Play, LAN only)
- Secrets (the Secret Service, `org.freedesktop.secrets`, that libsecret apps use: browsers, VS Code, Discord, git) are gnome-keyring (`packages.yaml`, personal). The login password unlocks it: `hosts/archeon/etc/pam.d/greetd` is greetd's stock PAM file plus `pam_gnome_keyring.so` auth and session (`auto_start`) lines, installed by `linux/apply` (host-scoped, since `linux/apply` copies whole files and only archeon runs greetd; a greetd upgrade that changes the stock file needs merging by hand). `linux/setup` enables the `gnome-keyring-daemon.socket` user unit. KWallet is installed as a dependency but left unused
- steam-ptt (`config-desktop/steam-ptt/`, user service `steam-ptt.service`) turns a Steam Controller back button into the mouse:276 Discord push-to-talk key, via a uinput mouse. The KEF LSX II speaker's USB output never suspends (`config-desktop/wireplumber/`), since it needs a replug after an idle suspend
- The mouse cursor theme and size are set at login by `config-desktop/uwsm/env` → `~/.config/uwsm/env` (CachyOS's stock UWSM env file plus my cursor). `arch/cursor-theme` (shell function `cursor-theme`, `just cursor`) lists installed themes, switches the running session (hyprctl, gsettings, the systemd/dbus env launcher apps get) and rewrites that file's cursor lines; run with no arguments in a terminal (or `cursor-theme pick`) it opens an fzf picker that starts on the current theme and previews each theme live; `cursor-theme list` prints them. Themes are shown without their `-cursors`/`_cursors` part, and either name works as an argument. A hyprcursor-only theme keeps an XCursor theme for GTK/XWayland apps. The themes themselves are installed by `setup-desktop`: AUR packages, plus themes that Arch only has as source builds (Material, whose build needs Inkscape), which `arch/nix-cursors` fetches prebuilt from the NixOS binary cache (latest Hydra build, signature and hashes checked; no Nix, no root) into `~/.local/share/icons`
- Screenshots are Omasnap (`arch/setup-desktop`, from Omarchy's repo) on Print and Super+Ctrl+Alt+C, falling back to Noctalia's region screenshot until it's installed
- Dictation is Superwhisper (`arch/setup-dictation`: `superwhisper-bin` from Omarchy's repo; not in the AUR), on F9 (hold) and Super+Ctrl+X
- The boot disk-unlock screen is Plymouth's `dotfiles` theme (`arch/setup-plymouth`): CachyOS's splash over `arch/plymouth/background.png`. The prompt text is systemd-cryptsetup's own and can't be set; it names the disk by its GPT partition name (archeon: `archeon`, set with `sfdisk --part-label`), else the drive model
- The Steam library partition (ext4, label `ark`) is mounted at `/ark` by `linux/setup-ark`
- **Hyprland reloads on every config file change, and a Lua error or a file going missing mid-change can crash the session.** Check changes in a scratch copy first: `HOME=<scratch> Hyprland --verify-config -c <scratch>/.config/hypr/hyprland.lua` (it catches Lua errors and unknown monitor fields, not unknown bind options). Write edits atomically (temp file + rename), never truncate-then-write. When `scripts/stow` has to replace real files under `~/.config/hypr` (a fresh machine), run it with auto-reload off, inside Hyprland or from a text login: `hyprctl eval 'hl.config({ misc = { disable_autoreload = true } })'`, `scripts/stow`, verify, then one `hyprctl reload`, which turns auto-reload back on. Workspaces that already exist keep their monitor through a reload; rules only place new ones
- **Git can delete those files too.** `~/.config/hypr` links into this working tree, so any git command that rewrites it (`checkout`/`switch` to a branch or commit without `config-desktop/` or `hosts/`, `stash`, `rebase`, `reset --hard`) makes the files vanish under the running Hyprland, which reloads onto bare defaults (2026-12-13: `git checkout main` while main was behind). To move a branch, don't check it out: `git branch -f main HEAD` or `git push . HEAD:main`. If it happens, the files come back with the git command that restores them, but Hyprland only picks them up on a manual `hyprctl reload`
- Omarchy needs none of this: it ships its own config. The old Omarchy-based desktop repo (`kyeotic/linux-desktop`, archived, tag `omarchy-final`) holds the previous machine's (`omanir`) config, MangoHud, steam-ptt and system setup, for pieces to bring back later

## Setup & Installation

Bootstrap: `curl -fsSL https://raw.githubusercontent.com/kyeotic/dotfiles/HEAD/scripts/install | bash`

The `scripts/` directory contains the installation pipeline (all steps are idempotent):
- `install` - Bootstrap script (installs git/curl on Linux, installs Nix on macOS, clones repo, runs `setup-ssh`, prompts (default no) to clone active personal repos into `~/dev`, runs init). The clone step checks GitHub accepts the SSH key, then runs the latest `clone-active.sh` from the gist `kyeotic/f7e1254cfe712b3e028b6cb88adfe60f`, which holds the repo list; there's no local copy. It's offered only on personal machines (`scripts/profile`)
- `init` - Main orchestrator, runs: `install_shell` → `install_apps` → on personal machines, `vault-sync sync` → on Linux, prompts (default no) to run `setup-nas-mounts` → on Linux (non-WSL), where a partition labelled `ark` exists and isn't mounted, prompts (default no) to run `setup-ark` → on Linux (non-WSL) where `linux/apply --check` finds changes, prompts (default no) to run `linux/setup` → on personal Arch-based Linux where `setup-desktop --check` finds something missing, prompts (default no) to run `setup-desktop` → on personal CachyOS where `setup-plymouth --check` finds changes, prompts (default no) to run `setup-plymouth` → on Arch-based Linux without Superwhisper, prompts (default no) to run `setup-dictation` → on Linux (non-WSL), prompts (default no) to run `setup-espanso`
Scripts specific to a platform live outside `scripts/`: `linux/` holds what works on any Linux distro, `arch/` what needs pacman (Arch, CachyOS).

- `linux/apply` - Linux (not WSL) only. Copies every file under `linux/etc/` and `hosts/<hostname>/etc/` to the same path in `/etc` (root, 0644) when it differs, reloading udev, systemd or kernel modules as needed, and adds the ufw rules in `hosts/<hostname>/ufw-rules`. Re-runs itself with sudo; `--check` only reports. Never removes a file deleted from the repo
- `linux/setup` - Runs `linux/apply`, then enables and starts the desktop's user services (`steam-ptt.service`) where they're linked, and `gnome-keyring-daemon.socket` where gnome-keyring is installed. Also available as the `linux-setup` shell function and `just linux`
- `setup-nas-mounts` (`linux/`) - Linux only. Mounts KYE-NAS SMB shares (`nas`, `media`, `apps`) at `/mnt/<share>` via a marker-tagged fstab block with `x-systemd.automount`, using `~/.smb-share` (vault-sync) as credentials. Pins `kye-nas` in `/etc/hosts` via `nmblookup` when it doesn't resolve, and adds GTK bookmarks. Also available as the `setup-nas-mounts` shell function
- `setup-ark` (`linux/`) - Linux only. Adds a marker-tagged fstab line (by UUID, `nofail`) for the ext4 partition labelled `ark` (the Steam library, kept across reinstalls), mounts it at `/ark` and gives it to the user. Also available as the `setup-ark` shell function and `just ark`
- `omarchy-pkg <pkg>...` (`arch/`) - x86_64 Arch only. Installs or updates packages from Omarchy's package repo without adding the repo: downloads each from the repo index, checks its SHA-256, installs with `pacman -U` (sudo). Skips a package already at the repo's version. Used by `setup-desktop` and `setup-dictation`; also a shell function
- `setup-desktop` (`arch/`) - x86_64 Arch-based Linux only. Installs or updates the desktop tools from Omarchy's repo (today `omasnap`) via `omarchy-pkg`, the cursor themes from the AUR (Rosé Pine, Catppuccin, Phinger) via paru or yay, and from the NixOS binary cache (Material) via `nix-cursors`. `--check` only reports. Also available as the `setup-desktop` shell function and `just desktop`
- `setup-plymouth` (`arch/`) - CachyOS only (needs its `cachyos` Plymouth theme). Installs the `dotfiles` boot splash theme, which is the stock CachyOS one (spinner, disk-unlock prompt) over `arch/plymouth/background.png` (scaled) instead of the firmware logo: builds `/usr/share/plymouth/themes/dotfiles` from the cachyos images plus `arch/plymouth/`, sets it as default and rebuilds the initramfs, only when something changed. To change the background, replace the PNG (Plymouth reads only PNG) and rerun. Re-runs itself with sudo; `--check` only reports. Also available as the `setup-plymouth` shell function and `just plymouth`
- `setup-dictation` (`arch/`) - Arch-based Linux only. Sets up Superwhisper dictation end to end, every step idempotent: installs or updates `superwhisper-bin` from Omarchy's package repo via `omarchy-pkg` (it isn't in the AUR; the only sudo step); runs the package's `setup-user` (with a no-op `omarchy-shell`, which it calls last); moves its own toggle to Ctrl+Alt+Space; downloads the four Offline models one at a time (unloading loaded models first, which the service requires) and selects Offline. Also available as the `setup-dictation` shell function and `just dictation`
- `setup-espanso` (`arch/`) - Arch-based Linux only (macOS uses its built-in text replacement). Installs espanso (text expander, AutoHotkey-style hotstrings; AutoKey is X11-only so it doesn't work on Hyprland). AUR `espanso-wayland-git`/`espanso-x11-git` (built from source; the `-bin` Debian builds segfault in wxWidgets on Arch and are removed if present) by `$XDG_SESSION_TYPE`, plus `sudo setcap cap_dac_override+p` on Wayland, re-applied after every upgrade by a pacman hook it installs (`/etc/pacman.d/hooks/espanso-setcap.hook`). Registers and starts the service, and on Wayland enables `espanso-resume.service` (`config-linux/systemd/user/`), which restarts espanso after every resume because it stops seeing keys once the keyboard is reset on wake. Hotstrings live in `.config/espanso/match/base.yml`. Also available as the `setup-espanso` shell function
- `install_shell` - Installs zsh; on macOS runs `darwin-rebuild switch` (system defaults); runs `packages install brew`; then `stow`
- `install_apps` - Runs `packages install cask system aur flatpak script`, then the setup that isn't a package install: the syncthing brew service (personal machines, not WSL), on Omarchy the drift-watch service
- `packages` - Lists and installs what `packages.yaml` declares (see Package Management)
- `profile` - Prints `work` or `personal` for this machine (see Package Management)
- `installers/<name>` - One idempotent script per `method: script` entry in `packages.yaml` (rust, bws, tfswitch, nvm, kitty, claude, stack-sync, vault-sync, nerd-fonts, docker, discord). Each checks for itself whether there is anything to do. Run them through `packages install script`, not directly: only the driver installs their `depends_on` first, and they warn (via the sourced `_guard`) when run by hand
- `stow` - Creates symlinks via GNU Stow for every package `scripts/stow-packages` lists: `home/` → `~/` and `.config/` → `~/.config/`; on Linux only, also `config-linux/` → `~/.config/`, and on personal non-WSL Linux `config-desktop/` and `hosts/<hostname>/config/` → `~/.config/` and `home-desktop/` and `hosts/<hostname>/home/` → `~/` (see Linux desktop). It first creates `~/.claude` and, on Linux, `~/.config/systemd/user`, `~/.config/wireplumber/wireplumber.conf.d`, `~/.local/share/applications` and `~/.local/share/flatpak/overrides` as real dirs, since on a fresh machine stow would otherwise link them whole into the repo and apps would write credentials and generated units into the working tree. A real file or dir in the way is moved to `~/.local/state/dotfiles/backup/<timestamp>/` (same path relative to `~`), and the repo version is linked
- `stow-drift` - For a stowed file that something replaced with a real copy (e.g. an Omarchy migration, which rewrites configs with `mv`): backs the copy up, copies a changed copy into the repo when the repo file is tracked and has no uncommitted changes (review with `git diff`), then runs `stow` to re-link. Never run by `stow`, since on a fresh machine those real files are distro defaults. Covers every package in `scripts/stow-packages`. `stow-drift --list` only prints what drifted. On Omarchy, `stow-drift-watch` (a user service) toasts when drift happens, and clicking it runs `stow-drift-agent`, which opens the default coding agent with the diffs and the `stow-drift` skill; nothing is re-linked automatically

To re-link after changes: `~/dotfiles/scripts/stow`

### justfile

The `justfile` at the repo root has shortcuts for the common scripts; run `just` to list them. `just` is itself installed by `packages.yaml`, so a fresh machine starts with the bootstrap command or `scripts/install`, never with `just`. Recipes only call the scripts (no logic of their own) and resolve paths with `justfile_directory()`, so they work from any subdirectory:

- `just install` - `scripts/install`, the full idempotent bootstrap; `just init` - `scripts/init`
- `just packages [args]` - `scripts/packages` (default `list`), so `just packages install [methods]` installs; `just brew-up`
- `just stow`, `just drift [--list]` (`scripts/stow-drift`), `just secrets` (`vault-sync sync`), `just profile`, `just ark` (`linux/setup-ark`), `just linux` (`linux/setup`), `just desktop` (`arch/setup-desktop`), `just cursor` (`arch/cursor-theme`), `just plymouth` (`arch/setup-plymouth`) and `just dictation` (`arch/setup-dictation`), Linux only
- `just nix-switch` - macOS only (`[macos]` attribute)

When adding a script that is run by hand, add a recipe for it.

## Package Management

`packages.yaml` is the single list of what gets installed. One entry per app, keyed by name:

```yaml
bat:                        # defaults: method brew, target all
ghostty:
  method: [cask, system]    # every method that applies to the OS runs
mangohud:
  method: system
  target: personal
inetutils:
  os: mac
```

- `method` (default `brew`), one value or a list:
  - `brew` - Homebrew formula, macOS and Linux
  - `cask` - Homebrew cask, macOS only
  - `system` - distro package via pacman, dnf or rpm-ostree, Linux only. Only missing packages are installed. apt is not covered, so nothing is installed this way on Debian/Ubuntu, WSL included. A name must exist in every one of those managers; a package that needs an extra repo gets it added in `scripts/packages` (the `scottames/ghostty` COPR on Fedora)
  - `aur` - AUR package via paru or yay, Linux only; skipped (with a message) on WSL and where there's no pacman. Only missing packages are installed
  - `flatpak` - Flathub app, installed per user (`--user`, no root), Linux only; skipped on WSL and where flatpak isn't installed (`flatpak` is itself a `system` entry). Adds the Flathub remote if missing
  - `script` - runs `scripts/installers/<name>`, after the installers it lists under `depends_on`
- `<method>: <package>` gives the package name for that method when it isn't the entry name (`flatpak: com.bambulab.BambuStudio`, `aur: solidcraft-bin`)
- `target` (default `all`): `personal` or `work` restricts the entry to machines with that profile
- `os`: `mac` or `linux`, only for the few entries where the method doesn't already imply it
- `depends_on`: one name or a list of entries that must be installed first (`bws` depends on `rust`). Script installers run after the scripts they depend on, each once, and are skipped when a dependency fails; order in the file doesn't matter. Dependencies on brew, cask, system, aur or flatpak entries need no ordering, since those methods always run before scripts. `packages list` rejects a dependency that isn't in the manifest, a cycle, and a dependency that some machine wouldn't get while still getting the dependent

`scripts/profile` decides the machine's profile: `$DOTFILES_PROFILE`, else an `export DOTFILES_PROFILE=work|personal` line in `~/.localrc`, else `work` for the usernames listed in the script (`tkye`, `tim.kye`), else `personal`. A Linux work machine needs the `~/.localrc` line.

`scripts/packages` (aliased as `packages`):
- `packages list` - what this machine gets; `--profile work|personal` and `--os mac|linux` show another machine's set, `--all` shows everything. Also validates the manifest (unknown values, duplicate names, missing installer scripts, bad `depends_on`)
- `packages install [brew] [cask] [system] [aur] [flatpak] [script]` - installs what's missing for those methods (default all, in that order). Installs Homebrew and `yq` (used to read the manifest) when absent. `brew-up` is an alias for `packages install brew cask`

The file has three sections, each in alphabetical order: Apps, CLI tools, then Fonts last. An entry goes in the section for what it is, not how it is installed (`kitty` is a script install but sits under Apps).

To add or remove something, edit `packages.yaml` and run `packages install`. Nothing is uninstalled when an entry is removed or a machine's profile excludes it.

### macOS system defaults
nix-darwin manages system defaults only (dock, keyboard, trackpad) in `nix/darwin.nix`; it installs no packages. To apply, run `nix-switch` (alias for `~/dotfiles/nix/switch`).

## Repository Structure

- **`home/`** - Files symlinked to `~/` (`.zshrc`, `.zsh_aliases`, `.zsh_functions`, `.zsh_git`, `.gitconfig`, `.starship-rc`). `.claude/CLAUDE.md` is the global Claude Code instructions file (e.g. use `pkexec` rather than `sudo` on Linux, since the agent's shell has no TTY); only the file is linked, since `~/.claude` is a real directory.
- **`.config/`** - Files symlinked to `~/.config/` (starship, kitty, ghostty, direnv, espanso).
- **`config-desktop/`**, **`home-desktop/`**, **`hosts/<hostname>/`** - The personal Linux desktop's config (Hyprland, Noctalia, steam-ptt, WirePlumber, launcher overrides) and per-host files (see Linux desktop).
- **`linux/`** - Setup for any Linux distro: `apply`/`setup` and the `/etc` files under `linux/etc/`, `setup-ark`, `setup-nas-mounts`
- **`arch/`** - Setup that needs pacman, and the Arch desktop's tools: `omarchy-pkg`, `setup-desktop`, `cursor-theme`, `nix-cursors`, `setup-plymouth` (and its theme files in `arch/plymouth/`), `setup-dictation`, `setup-espanso`
- **`config-linux/`** - Linux-only files symlinked to `~/.config/` (macOS never gets them). Same stow dir and target as `.config/`, so a dir both packages share is unfolded into per-file links. Holds `ghostty/linux.conf`, which `.config/ghostty/config` loads with `config-file = ?linux.conf` (Ghostty has no per-OS conditionals); the `?` makes it optional, so it's skipped on macOS.
- **`scripts/`** - Installation and setup scripts (all bash, idempotent)
- **`nix/`** - nix-darwin flake for macOS system defaults (`flake.nix`, `darwin.nix`, `switch`)
- **`justfile`** - `just` recipes wrapping the common scripts (see Setup & Installation)
- **`packages.yaml`** - Every app and package to install, with its install method and work/personal target (see Package Management)
- **`.agents/`** - Agent-agnostic coding-agent skills (`.agents/skills/`), symlinked per-target into `~/.claude/skills`, `~/.codex/skills` and `~/.agents/skills` (the shared location Amp and others read; Claude Code doesn't); add one with `scripts/agent-skill add <name>`, rename one with `scripts/agent-skill rename <old> <new>`, see `.agents/README.md`. Work-private skills live in a separate private repo with the same layout (`~/dev/tkye-nourish/.agents`), added as an extra root via `AGENT_SKILL_ROOTS` in `~/.localrc`; later roots override earlier ones on name collisions

## Key Conventions

- Shell config is split across `.zshrc` (main), `.zsh_aliases` (aliases), `.zsh_functions` (functions), `.zsh_git` (git helpers), and `.starship-rc` (prompt env setup)
- `.zsh_aliases` and `.zsh_git` load only in interactive shells, so coding agents get real commands: Claude Code builds its shell snapshot with `zsh -c -l`, which still sources `.zshrc`. Keep PATH and env setup out of those two files, since agent shells never load them. A shell's snapshot is taken at session start, so changes apply to new sessions
- `.starship-rc` sources nix-daemon.sh on macOS, initializes starship, sources zsh-autosuggestions and adds completions to fpath from `$(brew --prefix)/share/`
- Platform detection via `uname` (Darwin vs Linux); no NixOS-specific branches remain
- `scripts/profile` tells work machines from personal ones (see Package Management); on macOS `whoami` also selects the nix-darwin flake config
- Machine-local overrides go in `~/.localrc` (sourced by `.zshrc` if present)
- Shared secrets go in `~/.vault-env`, which `vault-sync sync` writes from this repo's `.vault-sync.toml` and `.zshrc` sources in every zsh, agent shells included. It holds `export` lines such as `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`, which project tooling (terraform, wrangler) in repos like foodie and snow-tracker reads from the environment instead of a per-repo `.env`. Processes not started from zsh (desktop launchers, systemd units, cron) don't get these vars, and open shells keep the old values until restarted or re-sourced. Never read the file into context
- Git config includes a conditional include for `.gitconfig.work` based on workspace path
