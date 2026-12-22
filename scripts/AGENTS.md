# scripts

The installation pipeline, and the `justfile` that wraps it. Linux-only scripts live in `linux/` (see `linux/AGENTS.md`); how packages work is in `packages.md`.

Bootstrap: `curl -fsSL https://raw.githubusercontent.com/kyeotic/dotfiles/HEAD/scripts/install | bash`

## Scripts

The installation pipeline (all steps are idempotent):
- `install` - Bootstrap script (installs git/curl on Linux, installs Nix on macOS, clones repo, runs `setup-ssh`, prompts (default no) to clone active personal repos into `~/dev`, runs init). The clone step checks GitHub accepts the SSH key, then runs the latest `clone-active.sh` from the gist `kyeotic/f7e1254cfe712b3e028b6cb88adfe60f`, which holds the repo list; there's no local copy. It's offered only on personal machines (`scripts/profile`)
- `init` - Main orchestrator, runs: `install_shell` → `install_apps` → on personal machines, `vault-sync sync` → on Linux, prompts (default no) to run `setup-nas-mounts` → on Linux (non-WSL), where a partition labelled `ark` exists and isn't mounted, prompts (default no) to run `setup-ark` → on Linux (non-WSL) where `linux/apply --check` finds changes, prompts (default no) to run `linux/setup` → on personal Arch-based Linux where `setup-desktop --check` finds something missing, prompts (default no) to run `setup-desktop` → on personal CachyOS where `setup-plymouth --check` finds changes, prompts (default no) to run `setup-plymouth` → on Arch-based Linux without Superwhisper, prompts (default no) to run `setup-dictation` → on Linux (non-WSL), prompts (default no) to run `setup-espanso`
- `install_shell` - Installs zsh; on macOS runs `darwin-rebuild switch` (system defaults); runs `packages install brew`; then `stow`
- `install_apps` - Runs `packages install cask system aur flatpak script`, then the setup that isn't a package install: the syncthing brew service (personal machines, not WSL), on Omarchy the drift-watch service
- `packages` - Lists and installs what `packages.yaml` declares (see `packages.md`)
- `profile` - Prints `work` or `personal` for this machine (see `packages.md`)
- `installers/<name>` - One idempotent script per `method: script` entry in `packages.yaml` (rust, bws, tfswitch, nvm, kitty, claude, stack-sync, vault-sync, nerd-fonts, docker, discord). Each checks for itself whether there is anything to do. Run them through `packages install script`, not directly: only the driver installs their `depends_on` first, and they warn (via the sourced `_guard`) when run by hand
- `stow` - Creates symlinks via GNU Stow for every package `scripts/stow-packages` lists: `home/` → `~/` and `.config/` → `~/.config/`; on Linux only, also the `config/` and `home/` folders under `linux/` that apply to the machine (see `linux/AGENTS.md`). It first creates `~/.claude` and, on Linux, `~/.config/hypr`, `~/.config/systemd/user`, `~/.config/wireplumber/wireplumber.conf.d`, `~/.local/share/applications` and `~/.local/share/flatpak/overrides` as real dirs, since on a fresh machine stow would otherwise link them whole into the repo and apps would write credentials and generated units into the working tree (and layers under `linux/` couldn't share `hypr/`). A real file or dir in the way is moved to `~/.local/state/dotfiles/backup/<timestamp>/` (same path relative to `~`), and the repo version is linked
- `stow-drift` - For a stowed file that something replaced with a real copy (e.g. an Omarchy migration, which rewrites configs with `mv`): backs the copy up, copies a changed copy into the repo when the repo file is tracked and has no uncommitted changes (review with `git diff`), then runs `stow` to re-link. Never run by `stow`, since on a fresh machine those real files are distro defaults. Covers every package in `scripts/stow-packages`. `stow-drift --list` only prints what drifted. On Omarchy, `stow-drift-watch` (a user service) toasts when drift happens, and clicking it runs `stow-drift-agent`, which opens the default coding agent with the diffs and the `stow-drift` skill; nothing is re-linked automatically

To re-link after changes: `~/dotfiles/scripts/stow`

## justfile

The `justfile` at the repo root has shortcuts for the common scripts; run `just` to list them. `just` is itself installed by `packages.yaml`, so a fresh machine starts with the bootstrap command or `scripts/install`, never with `just`. Recipes only call the scripts (no logic of their own) and resolve paths with `justfile_directory()`, so they work from any subdirectory:

- `just install` - `scripts/install`, the full idempotent bootstrap; `just init` - `scripts/init`
- `just packages [args]` - `scripts/packages` (default `list`), so `just packages install [methods]` installs; `just brew-up`
- `just stow`, `just drift [--list]` (`scripts/stow-drift`), `just secrets` (`vault-sync sync`), `just profile`, `just ark` (`linux/base/setup-ark`), `just linux` (`linux/setup`), `just desktop` (`linux/arch/setup-desktop`), `just cursor` (`linux/arch/cursor-theme`), `just plymouth` (`linux/arch/setup-plymouth`) and `just dictation` (`linux/arch/setup-dictation`), Linux only
- `just nix-switch` - macOS only (`[macos]` attribute)

When adding a script that is run by hand, add a recipe for it.
