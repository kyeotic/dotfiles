# linux

Everything that only applies to Linux, in layers. Each folder's `AGENTS.md` has its details:

| Folder | Holds | Applies to |
|---|---|---|
| `base/` | Linux-only `~/.config` files, `/etc` files, NAS and ark mounts | any Linux machine |
| `arch/` | setup scripts that need pacman | Arch, CachyOS |
| `desktop/` | Hyprland, Noctalia, steam-ptt, launcher overrides | personal, not WSL |
| `hosts/<hostname>/` | that machine's files | that host |

A new file goes in the widest layer it is right for.

## How files reach the system

Folder names mean the same in every layer:

- `config/` → `~/.config` and `home/` → `~`, symlinked by `scripts/stow`. `scripts/stow-packages` lists which ones a machine gets
- `etc/` → `/etc`, copied by `linux/apply` (from `base/` and `hosts/<hostname>/`)

Rules for these folders:

- Keep `AGENTS.md` beside `config/`, `home/` and `etc/`, never inside them, or it gets linked into `~` or copied to `/etc`
- The empty `.stow` file in the repo root tells stow that every link into this repo is its own, so a layer can share a folder with the top-level `.config/` (`ghostty/`). Without it, stow fails with "existing target is not owned by stow"
- A folder that two layers share (`hypr/`, `systemd/user/`) must be in the `mkdir -p` list at the top of `scripts/stow`. Otherwise, on a fresh machine, the first layer links the whole folder and stow can't split it for the second
- Moving a stowed folder breaks its live links until `scripts/stow` runs. On a machine running Hyprland, swap the links first (see `linux/desktop/AGENTS.md` for why)

## Scripts

These two act on several layers, so they sit here:

- `linux/apply` - Linux (not WSL) only. Copies every file under `linux/base/etc/` and `linux/hosts/<hostname>/etc/` to the same path in `/etc` (root, 0644) when it differs, reloading udev, systemd or kernel modules as needed, and adds the ufw rules in `linux/hosts/<hostname>/ufw-rules`. Re-runs itself with sudo; `--check` only reports. Never removes a file deleted from the repo
- `linux/setup` - Runs `linux/apply`, then enables and starts the desktop's user services (`steam-ptt.service`) where they're linked, and `gnome-keyring-daemon.socket` where gnome-keyring is installed. Also available as the `linux-setup` shell function and `just linux`
