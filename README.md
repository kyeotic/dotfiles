# Dotfiles

This is my personal dotfiles repository. It is for bootstrapping new machines.

## Fresh Machine Setup

On a brand new machine, run:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kyeotic/dotfiles/HEAD/scripts/install)"
```

This will:
1. Install git and curl (Linux only — pre-installed on macOS)
2. Install [Nix](https://determinate.systems/nix/) (macOS only, for nix-darwin system management)
3. Clone this repo to `~/dotfiles`
4. Generate a new ssh-key if missing (add it on GitHub and to your [ssh-keys repo](https://github.com/kyeotic/ssh-keys/tree/main/keys))
5. On personal machines, offer to clone your active repos into `~/dev` with the [clone-active gist](https://gist.github.com/kyeotic/f7e1254cfe712b3e028b6cb88adfe60f)
6. Run the full init pipeline: install zsh, install packages, install apps

If the repo is already cloned, run the init pipeline directly:

```bash
~/dotfiles/scripts/init
```

## Package Management

Everything that gets installed is listed in [`packages.yaml`](packages.yaml), one entry per app:

```yaml
bat:                        # Homebrew formula, every machine (the defaults)
ghostty:
  method: [cask, system]    # cask on macOS, distro package on Linux
mangohud:
  method: system
  target: personal          # skipped on work machines
kitty:
  method: script            # scripts/installers/kitty
```

| `method` | Installs with | Where |
| --- | --- | --- |
| `brew` (default) | Homebrew formula | macOS, Linux |
| `cask` | Homebrew cask | macOS |
| `system` | pacman, dnf or rpm-ostree | Linux |
| `script` | `scripts/installers/<name>` | macOS, Linux |

`target: personal` keeps an entry off work machines. A machine is a work machine when `DOTFILES_PROFILE=work` is exported in `~/.localrc`, or its username is one of the work accounts in `scripts/profile`.

```bash
packages list                               # what this machine gets
packages list --profile work --os linux     # what another machine would get
packages install                            # install anything missing
brew-up                                     # only the Homebrew formulae and casks
```

After editing `packages.yaml`, run `packages install`. Removing an entry doesn't uninstall it.

### macOS system defaults

Dock, keyboard and trackpad settings are managed by [nix-darwin](https://github.com/LnL7/nix-darwin) in `nix/darwin.nix`. Nix installs no packages. To apply changes:

```bash
nix-switch
```

## Dotfile Symlinks (Stow)

[GNU Stow](https://www.gnu.org/software/stow/) manages symlinks from this repo into your home directory:
- `home/` maps to `~/` (`.zshrc`, `.zsh_aliases`, `.gitconfig`, etc.)
- `.config/` maps to `~/.config/` (starship, kitty, ghostty, etc.)
- `linux/` holds everything Linux-only: its `config/` and `home/` folders map to `~/.config/` and `~/`, depending on the machine (see [`linux/AGENTS.md`](linux/AGENTS.md))

Re-link after adding new dotfiles:

```bash
~/dotfiles/scripts/stow
```

## Common Tasks (just)

Once the first install has run, the `justfile` has shortcuts for the scripts. Run `just` inside the repo to list them:

```bash
just install            # run the full bootstrap again (idempotent)
just packages           # what this machine gets
just packages install   # install anything missing
just stow               # re-link dotfiles
just drift --list       # stowed files that were replaced by real copies
```

`just` is installed by `packages.yaml`, so a new machine starts with the bootstrap command above, not with `just`.
