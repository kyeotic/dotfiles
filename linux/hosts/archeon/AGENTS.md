# archeon

The personal desktop (CachyOS, Hyprland, NVIDIA).

- `config/hypr/host.lua`: monitors and workspace pins (see `linux/hosts/AGENTS.md`)
- `home/`: Bambu Studio's Flatpak override (`~/.local/share/flatpak/overrides/`): `GDK_SCALE=1` + `GDK_DPI_SCALE=1.5` instead of host.lua's `GDK_SCALE=2`, which made its 3D view and icons render at half resolution and look pixelated. It also grants access to `/mnt/nas`. Edit the file in the repo: a change made outside it (`flatpak override --user` or a permissions app) can replace the link with a real copy, as happened on 2026-12-18; `scripts/stow-drift` brings that back into the repo
- `etc/pam.d/greetd`: greetd's stock PAM file plus `pam_gnome_keyring.so` auth and session (`auto_start`) lines, so the login password unlocks gnome-keyring. Installed by `linux/apply`. Host-scoped, since `linux/apply` copies whole files and only archeon runs greetd; a greetd upgrade that changes the stock file needs merging by hand
- `etc/firefox/policies/policies.json`: sets Firefox's `layout.css.devPixelsPerPx` to 1.5, matching the scale of both monitors in host.lua; **change it when that scale changes**, since Firefox stops following the monitor. Without it, some bookmarks bar icons (Slack, Feedly) are blurry: Firefox picks their size once, when its first window opens, and seems to see scale 1 then, so it stretches 16px icons to 24px. It's a policy because `/etc` needs no profile path (those have random names). `Status: default` means a value set in `about:config` wins. Installed by `linux/apply`; restart Firefox after a change
- `etc/systemd/system/systemd-suspend.service.d/`: the NVIDIA suspend fix (freeze user sessions before suspend)
- `ufw-rules`: Steam Remote Play, LAN only
- Set up by hand, not in the repo: the disk's GPT partition name (`archeon`, shown by the disk-unlock prompt, set with `sfdisk --part-label`) and passwordless greeter sync (a polkit rule, from `sudo noctalia-greeter passwordless-sync enable <user>`)
