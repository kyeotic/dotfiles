# linux/base

What any Linux machine gets, whatever the distro.

- `config/` → `~/.config`, linked on every Linux machine, WSL and work included (macOS never gets it). Shares folders with the repo's top-level `.config/`, which stow unfolds into per-file links
  - `ghostty/linux.conf`, which `.config/ghostty/config` loads with `config-file = ?linux.conf` (Ghostty has no per-OS conditionals); the `?` makes it optional, so it's skipped on macOS. It loads Noctalia's color theme (see `linux/desktop/AGENTS.md`) and forces `command = zsh`
  - `systemd/user/`: `espanso-resume.service` (enabled by `linux/arch/setup-espanso`) and `dotfiles-drift-watch.service` (Omarchy only, runs `scripts/stow-drift-watch`)
- `etc/` → copied into `/etc` by `linux/apply`, not on WSL: udev rules (Keychron raw HID access; the foot pedal's gamepad node hidden so it can't take player 1) and `uinput` loaded at boot

## Scripts

- `setup-nas-mounts` - Linux only. Mounts KYE-NAS SMB shares (`nas`, `media`, `apps`) at `/mnt/<share>` via a marker-tagged fstab block with `x-systemd.automount`, using `~/.smb-share` (vault-sync) as credentials. Pins `kye-nas` in `/etc/hosts` via `nmblookup` when it doesn't resolve, and adds GTK bookmarks. Also available as the `setup-nas-mounts` shell function
- `setup-ark` - Linux only. Adds a marker-tagged fstab line (by UUID, `nofail`) for the ext4 partition labelled `ark` (the Steam library, kept across reinstalls), mounts it at `/ark` and gives it to the user. Also available as the `setup-ark` shell function and `just ark`
