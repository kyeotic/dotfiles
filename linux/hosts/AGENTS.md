# linux/hosts

Files for one machine only, in `<hostname>/` (`uname -n`). Today only `archeon`. Each host folder can hold:

- `config/` → `~/.config` and `home/` → `~`, linked by `scripts/stow-packages` on personal non-WSL Linux
- `etc/` → copied into `/etc` by `linux/apply`
- `ufw-rules`: firewall rules `linux/apply` adds, one per line, tab-separated: proto, ports, source, comment
- `AGENTS.md`: what is particular to that machine

`config/hypr/host.lua` holds the monitors (matched by `desc:`, not connector name) and workspace pins; `hyprland.lua` loads it in place of the stock `config/monitors.lua` and `config/workspaces.lua`. **Hyprland reloads on every change to it: read `linux/desktop/AGENTS.md` before editing.**
