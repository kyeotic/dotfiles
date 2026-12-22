# archeon

The personal desktop (CachyOS, Hyprland, NVIDIA).

- `config/hypr/host.lua`: monitors and workspace pins (see `linux/hosts/AGENTS.md`)
- `home/`: Bambu Studio's Flatpak override (`~/.local/share/flatpak/overrides/`): `GDK_SCALE=1` + `GDK_DPI_SCALE=1.5` instead of host.lua's `GDK_SCALE=2`, which made its 3D view and icons render at half resolution and look pixelated. Edit the file in the repo; `flatpak override --user` on that app would write through the link
- `etc/pam.d/greetd`: greetd's stock PAM file plus `pam_gnome_keyring.so` auth and session (`auto_start`) lines, so the login password unlocks gnome-keyring. Installed by `linux/apply`. Host-scoped, since `linux/apply` copies whole files and only archeon runs greetd; a greetd upgrade that changes the stock file needs merging by hand
- `etc/systemd/system/systemd-suspend.service.d/`: the NVIDIA suspend fix (freeze user sessions before suspend)
- `ufw-rules`: Steam Remote Play, LAN only
- Set up by hand, not in the repo: the disk's GPT partition name (`archeon`, shown by the disk-unlock prompt, set with `sfdisk --part-label`) and passwordless greeter sync (a polkit rule, from `sudo noctalia-greeter passwordless-sync enable <user>`)
