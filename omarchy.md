# Omarchy

Everything in these dotfiles that only applies to Omarchy machines. Not every machine
runs Omarchy, so `AGENTS.md` stays platform-general and points here.

"Config in the repo" covers the Omarchy files the dotfiles stow. The rest is setup to
do on every Omarchy machine that the dotfiles can't (or shouldn't) do on their own:
per-machine files that stay out of the repo, and one-time manual steps. Run
`scripts/init` (or `scripts/install_apps` + `scripts/stow`) first.

## Config in the repo

`omarchy refresh` and some migrations (e.g. 4.5.0's `jq … > tmp && mv tmp shell.json`)
replace stowed symlinks with real files. So does every `omarchy-bar` change (position,
background, layout), which saves `shell.json` with `mktemp` + `mv`. That includes
double-clicking an empty spot on the bar, which cycles the background. A `shell.json`
that is a real `-rw-------` file means one of those ran.

When that happens between updates, `dotfiles-drift-watch` (below) shows a
"Dotfiles link replaced" toast. Clicking it opens the default agent with the diff and
the `stow-drift` skill to decide what to keep. Nothing is re-linked automatically. By
hand: `scripts/stow-drift --list` shows what drifted, `scripts/stow-drift` keeps the
changes and `scripts/stow` drops them (both act on every drifted file). After an update
the `stow-drift` hook (below) copies changed ones back into the repo and re-links them;
review with `git diff`. After `omarchy refresh`, run `scripts/stow-drift` yourself.
Running only `scripts/stow` would move the copies to `~/.local/state/dotfiles/backup/`
and restore the repo version.

### `.config/` (stowed on every machine, used only on Omarchy)

- **`hypr/*.lua`**: Hyprland user overrides. `monitors.lua` and `autostart.lua` are
  deliberately NOT in the repo, since monitor/workspace layout and startup apps are
  per-machine. They stay local files in `~/.config/hypr` (see Monitors below).
  - `hyprland.lua` sets `MANGOHUD=1` for all Vulkan apps (see Game stats bar widget).
  - `hyprland.lua` has `window.open`/`window.close` hooks so the Omarchy screensaver only
    shows on the monitor at 0,0. The others are switched off (DPMS, with
    `mouse_move_enables_dpms` turned off while they're blanked) and their screensaver copy
    is made invisible. The copy isn't closed, because closing one makes
    `omarchy-screensaver` kill all of them.
  - `hyprland.lua` sets `MOZ_WAKE_LOCK_TYPE=WaylandIdleInhibit` so Firefox video playback
    blocks the screensaver. By default Firefox uses the desktop portal, whose GTK backend
    does nothing on Hyprland.
  - `hyprland.lua` sets `force_rgbx` on fullscreen Firefox windows, so Hyprland ignores
    their alpha channel. Without it the wallpaper showed faintly through black frames of
    fullscreen YouTube, although Hyprland's opacity for Firefox is 1. It's limited to
    fullscreen so menus and popups keep their rounded corners.
  - `global-workspaces.lua` (required from `hyprland.lua`) undoes 4.5's per-monitor
    workspaces (`default/hypr/monitor-workspaces.lua`, where each monitor owns its own
    1-10 and Super+N acts on the focused monitor). It restores one shared set, 1-10:
    Super+N shows workspace N on whichever monitor has it, and a new workspace opens on
    the focused monitor unless `monitors.lua` pins it. Omarchy has no setting for this,
    so the file replaces `o.workspaces.reconcile` (renumbering on start, reload and
    hotplug), `focus`, `move_window` and `move_to_monitor`, rebinds the keys bound to
    them, and deletes `~/.local/state/omarchy/monitor-workspaces`. Without that file
    the bar lists 1-5 plus any others up to 10 on every monitor, as 4.0 did. Does
    nothing before 4.5. See On update.
  - `bindings.lua` unbinds 4.5's Alt+Space dictation toggle, which fired when Space was
    pressed during Left Alt push-to-talk, and keeps F9 (hold) and Super+Ctrl+X. They run
    `omarchy-dictation`, which calls whichever backend is the default (see Dictation).
  - `bindings.lua` binds Ctrl+Shift+Print to `wayscrollshot` (scrolling screenshots,
    which Omarchy's screenshot tool can't do). Install it per machine with
    `yay -S wayscrollshot-bin`; it ships no launcher entry. wayscrollshot runs
    `grim -s 1`, which captures at logical size (blurry at scale 1.5), so the binding
    puts `.config/wayscrollshot/grim` first on PATH, a wrapper that drops `-s`.
  - `bindings.lua` rebinds Print and Super+Ctrl+Alt+C (the default screenshot binds)
    to delete `~/.local/state/Omarchy/omasnap/shortcuts-hidden` before running
    `omarchy-capture-screenshot`. Omasnap writes that marker when its Shortcuts card is
    closed and then hides the card on every later capture (only `?` brings it back),
    so the rebind makes closing the card last for one capture only. Captures started
    from the Omarchy menu still respect the marker.
  - `bindings.lua` binds Discord push-to-talk (Left Alt, the Naga side button
    `mouse:276`, which the Steam Controller bridge also presses) to the portal global shortcut
    `discord:discord-push-to-talk`. Discord only registers it while a PTT keybind exists
    in its settings (check with `hyprctl globalshortcuts`). Forwarding keys with
    `pass`/`send_key_state` failed in fullscreen Proton games, which grab the X keyboard.
    See Steam Controller push-to-talk below for the controller.
- **`omarchy/shell.json`**: bar and idle settings.
- **`omarchy/defaults/agent`**: the default coding agent (`claude`, Claude Code), which
  `omarchy-agent`, the quake console and other agent entry points open. Set it with
  `omarchy default agent <name>`, which writes through the link into the repo. Only this
  file is linked: the rest of `defaults/` (`dictation`, `dictation.lock`) is per machine.
- **`omarchy/bar/scripts/gamestats`** and **`MangoHud/MangoHud.conf`**: the game stats
  bar widget (see Game stats bar widget below).
- **`voxtype/`**: the old dictation backend, kept as a fallback (see Dictation). `paste-hook` pastes output per window type (and adds a
  leading space when the previous dictation went to the same window within 60s), and
  `ollama-cleanup` post-processes transcripts with a local Ollama model (see Dictation
  below).
- **Neovim isn't in the repo.** Omarchy's `omarchy-nvim` package owns `~/.config/nvim`
  (restore with `omarchy-nvim-setup` / `omarchy-nvim-refresh`).

### `home/`

- **`.zsh_omarchy`** holds Omarchy-only shell functions. `.zshrc` sources it only when
  `omarchy` is on PATH, so it's stowed everywhere but loads only here.
  - `update-amp` installs the latest `amp-desktop-bin` from the omarchy repo without
    syncing pacman's databases. It reads the current filename from the live `omarchy.db`
    (repo URL from `pacman-conf --repo omarchy Server`) and runs `yay -U` on that file, so
    it isn't a partial upgrade. Amp keeps running in the background, and opening it from
    the Omarchy menu only focuses the running (old) instance, so if Amp is running it then
    asks (default yes) to restart it.
  - `passkey-bt [seconds]` keeps a Bluetooth scan running (default 120s, detached, so the
    terminal can close) so phone passkey sign-in (the QR code) works in Chromium. Run it,
    then start the sign-in. Without it the phone sits on "connecting": on sites with
    passkey autofill, Chromium starts a scan when the page loads, then stops it and
    immediately starts a new one when the QR code opens. BlueZ is still stopping the first
    and rejects the restart (`org.bluez.Error.InProgress`), and Chromium never retries
    (`chrome://device-log` shows `Failed to start caBLE discovery`). With another scan
    holding discovery open, the restart succeeds. Rebooting doesn't help. Seen on Chromium
    155 with BlueZ 5.87; drop it once a sign-in works without it.
- **`.local/share/applications/discord.desktop`** overrides the `discord` package's
  launcher to force XWayland (`--ozone-platform=x11`). Omarchy's
  `ELECTRON_OZONE_PLATFORM_HINT=wayland` otherwise breaks Discord keybind recording.

### Steam Controller push-to-talk (`config-linux/steam-ptt/`, Linux only)

A Steam Controller back button can't be bound through Steam Input: its keyboard output
never reaches Hyprland. On the desktop Steam types with XTest (XWayland only), and in
games the Steam overlay injects keys straight into the game process. So `steam-ptt`
reads the button from the controller's raw HID reports instead (all `/dev/hidraw*` of the
wireless puck, `28DE:1304`; hidraw allows several readers, so Steam is unaffected) and
presses the side button (`BTN_EXTRA`) of a virtual mouse (uinput device `steam-ptt`),
so the Naga's existing `mouse:276` bind handles it. The device also declares left/right/
middle buttons and X/Y motion, which libinput needs to treat it as a mouse; it never
moves. It needs no Steam mapping and works in every game; leave the back button
unbound in Steam.

The button is report `0x42`, byte 2, mask `0x80` (byte 2 `0x01` is A), found by capture.
To use a different back button, record `/dev/hidraw*` while pressing it and change
`BUTTON_BYTE`/`BUTTON_MASK`. A wired controller has a different product ID and isn't
covered.

Per machine:
```
pkexec pacman -S --needed python-evdev
systemctl --user daemon-reload && systemctl --user enable --now steam-ptt.service
```
Reading `/dev/hidraw*` and writing `/dev/uinput` rely on the logind seat ACL
(`getfacl /dev/hidraw3 /dev/uinput`).

### Stow drift toast (`config-linux/systemd/user/dotfiles-drift-watch.service`)

Runs `scripts/stow-drift-watch`, modeled on Omarchy's `omarchy-crash-watch`. It watches the
real directories that hold stowed files (`inotifywait`, from `omarchy-base`) and, when one
is replaced by a real file, toasts once per file until it is a link again. It also scans
at login. It waits for a running `omarchy-update` to finish, since the post-update hook
re-links on its own. Clicking the toast runs `scripts/stow-drift-agent`, which re-checks,
then starts `omarchy-agent` in `~/dotfiles` with each file's diff and git state and points
it at the `stow-drift` skill (`.agents/skills/stow-drift/`). Without a default agent the
toast only names the command to run. `scripts/install_apps` enables it on Omarchy.

- Log: `journalctl --user -u dotfiles-drift-watch` (one line per announced file)
- It watches the directories that existed when it started. After stowing a file into a
  new directory, `systemctl --user restart dotfiles-drift-watch`

### `config-linux/omarchy/` (Linux only)

- **`hooks/post-update.d/stow-drift`**: runs `scripts/stow-drift` after `omarchy update`.
  `omarchy-update` runs it after the migrations, so a config a migration replaced with a real
  file is copied into the repo and re-linked. If the repo copy had uncommitted changes, the
  migrated one is only in `~/.local/state/dotfiles/backup/` and needs merging by hand.
- **`hooks/theme-set.d/shared-wallpapers`**: symlinks
  `~/.config/omarchy/backgrounds/<theme-slug>` to `~/SyncDrive/images/Wallpapers` so the
  shared wallpapers appear in every theme (Omarchy has no all-themes folder). It leaves
  existing folders alone and does nothing without the SyncDrive folder. The hook runs
  after theme-set picks a background, so a theme's first switch won't include them.
- **`themes/monokai-nightfall-custom`**: a repo-owned copy of the krosdai Monokai
  Nightfall theme (source commit in its README). Edit its `colors.toml` (e.g.
  `hyprland_active_border` overrides `accent` for window borders), then
  `omarchy theme set monokai-nightfall-custom`. Omarchy treats a symlinked theme folder
  as the user's own, so it isn't restricted like a git-cloned theme (whose `.lua`,
  terminal configs and `vscode.json` are dropped) and `omarchy theme update` never
  pulls over it.
- **`plugins/kyeotic.audio`**: a clone of the built-in `omarchy.audio` popup in which the
  scroll wheel scrolls the panel instead of changing the slider under the pointer. The
  handler is in the shared `Ui/PanelSlider.qml`, which has no setting to turn it off, so
  the clone adds `AudioSlider.qml` (that file minus `onWheel`, plus `import qs.Ui`) and
  uses it at the three slider sites in `Panel.qml`. It also lets the popup grow to half the
  monitor before it scrolls (upstream caps it at `Style.space(560)`). Those are the only
  differences from upstream. Scrolling on the bar icon still changes the master volume. `shell.json` names
  `kyeotic.audio`, so run `scripts/stow` on a new machine or the bar has no audio widget.
  The id is fixed in the repo and doesn't follow `$USER`. Edits to the stowed plugin don't
  hot-reload, and neither does `rescanPlugins`, so run `omarchy restart shell`. See On update.

### udev rules (`config-linux/udev/rules.d/`, installed on Omarchy)

On Omarchy, `scripts/install_apps` copies each `*.rules` file here into
`/etc/udev/rules.d/` when it is missing or has changed, then reloads udev and re-triggers
devices. It copies rather than links because udev can read rules before `/home` is
mounted. Stow also links the dir into `~/.config/udev/`, which nothing reads.

- **`70-keychron.rules`**: tags Keychron (`3434`) hidraw nodes `uaccess` so
  launcher.keychron.com (WebHID) can open the keyboard. Without it the browser lists the
  device but the open fails (red "HID Device Connected【K】" toast) because the nodes are
  root-only. The file must sort before `73-seat-late.rules`, which turns the tag into an ACL.
  Check with `getfacl /dev/hidrawN`.
- **`61-foot-pedal.rules`**: hides the USB foot pedal's game pad from Steam and games. The
  pedal (WCH chip `1a86:e026`, no name strings, so `lsusb` shows only "QinHeng
  Electronics") also exposes a game pad (8 buttons + D-pad). Proton registered it as an
  XInput controller, and when it enumerated before Steam's virtual pad (Steam Controller
  asleep at launch), it took player 1 and the Steam Controller joined Rocket League as
  player 2. The rule clears `ID_INPUT_JOYSTICK` on that node only, so `70-uaccess.rules`
  gives no ACL and nothing can open it, and makes its legacy `js*` node `0660` (udev's
  default is world-readable `0664`). The pedal's keyboard part still works (it was
  once a Discord push-to-talk key). Must sort after `60-input-id.rules` and before
  `70-uaccess.rules`. The node is still named `…-event-joystick` in `/dev/input/by-id/`,
  since `60-persistent-input.rules` names it first. Check that
  `udevadm info -n /dev/input/by-id/usb-1a86_e026-event-joystick` has no
  `ID_INPUT_JOYSTICK` and `getfacl` on it and on `…-joystick` shows no `user:` entry.
  A change to the rule only reaches an already-plugged pedal after a re-plug: udev
  never takes back an ACL it already granted.

## Monitors (`~/.config/hypr/monitors.lua`, machine-local)

`monitors.lua` is deliberately not in the repo. Omarchy installs a default one.

- **Pin the refresh rate.** `mode = "preferred"` can pick 60Hz on high-refresh
  monitors (it did on the ASUS PG27UCDM, which does 240Hz). List the real modes with
  `hyprctl monitors all`, then set the mode explicitly:
  ```lua
  hl.monitor({ output = "DP-3", mode = "3840x2160@240", position = "0x0", scale = 1.5, vrr = 2 })
  ```
- **Turn on VRR** with `vrr = 2` on gaming monitors. It enables adaptive sync for
  fullscreen apps only, which avoids the brightness flicker OLEDs get with VRR
  on the desktop. `hyprctl monitors` reports `vrr=false` until something goes fullscreen.
  Without this, a game's in-game "Adaptive Sync" setting does nothing.
- Apply with `hyprctl reload`, then check `hyprctl configerrors` and
  `hyprctl monitors -j | jq -r '.[] | "\(.name) \(.refreshRate) vrr=\(.vrr)"'`.
- 60Hz-only monitors (e.g. LG UltraFine) cap any game on them at 60. Play on
  the high-refresh monitor.

### HDR

- **Force HDR on HDR monitors** (check with `edid-decode /sys/class/drm/card*-DP-3/edid | grep ST2084`).
  Without `cm = "hdr"` the desktop stays sRGB and only fullscreen apps that ask for HDR
  over Wayland get it (`render:cm_auto_hdr`):
  ```lua
  hl.monitor({ output = "DP-3", mode = "3840x2160@240", position = "0x0", scale = 1.5, vrr = 2,
               bitdepth = 10, cm = "hdr", sdr_max_luminance = 250 })
  ```
  `hyprctl monitors` should show `colorManagementPreset: hdr` and `currentFormat: XBGR2101010`.
- **SDR content is mapped into HDR.** `sdr_max_luminance` is the SDR white level in nits.
  The default of 80 looks dim and washed out on an OLED. Raise it if SDR looks dim; lower it
  if it's too bright. `sdrbrightness` and `sdrsaturation` (typically 1.0–2.0) also tune SDR.
- Skip forced HDR on low-nit panels (the LG UltraFine peaks around 300 nits), where SDR
  only looks worse.
- **XWayland apps can't output HDR.** Native Linux games (e.g. Godot games like Slay the
  Spire 2) run through XWayland and show as SDR.
- **Proton games** need the Wine Wayland driver for HDR. Use the Steam launch option
  `PROTON_ENABLE_WAYLAND=1 PROTON_ENABLE_HDR=1 %command%`, then turn on HDR in the game.
  Not set globally, because the Wayland driver breaks some launchers and overlays.
  If a game shows a white screen or flickers on start, try `quirks:prefer_hdr = 1`.
- 10-bit output: Hyprland border colors stay 8-bit, and some screen-capture tools don't
  support 10-bit.

## Gaming

### Proton games on a multi-monitor setup (XWayland)

By default Proton runs games through XWayland. XWayland keeps its own monitor
layout, which Hyprland builds and which doesn't match Hyprland's:

| | DP-3 (main) | DP-2 (portrait) |
|---|---|---|
| Hyprland (scaled units) | left, 0 → 2560 | right, 2560 → 4000 |
| XWayland (raw pixels) | right, 2160 → 6000 | left, 0 → 2160 |

XWayland seems to order outputs by monitor ID, not by position, and uses pixels
because Omarchy sets `xwayland.force_zero_scaling = true`. There's no setting to
reorder it. Compare with `xrandr --listmonitors` vs `hyprctl monitors`. This causes
two problems:

- **Squished/stretched gameplay, menus fine** (seen with Nova Drift, a GameMaker
  game). XWayland had no primary output and listed the portrait DP-2 first, so the
  game read the portrait size as "the main display" and stretched it onto DP-3.
  - Fix now: `xrandr --output DP-3 --primary`, then fully quit and relaunch the game.
    The primary shows a `*` in `xrandr --listmonitors` (`+*DP-3`).
  - Fix at login: add this to `~/.config/hypr/autostart.lua` (machine-local). It
    retries until XWayland is up:
    ```lua
    hl.on("hyprland.start", function()
      hl.exec_cmd("sh -c 'for i in $(seq 30); do xrandr --output DP-3 --primary 2>/dev/null && exit 0; sleep 1; done'")
    end)
    ```
    It only runs at login. If a monitor reconnects mid-session (e.g. power cycle),
    rerun the `xrandr` command.
- **Mouse stops partway across the game and jumps to the other monitor.** When the
  game confines or warps the cursor, it uses XWayland's coordinates, and Hyprland
  reads them with its own layout. The game's left edge (XWayland x=2160) lands at
  about 2160 / 1.5 = 1440 in Hyprland, past the middle of DP-3, so the usable area
  is shifted right by about half a screen. The primary-monitor fix doesn't help here.

**Fix for both: the Wine Wayland driver.** The Steam launch option
`PROTON_ENABLE_WAYLAND=1 %command%` makes the game a native Wayland client, so
XWayland's layout no longer matters. Needs Proton 10+ (Experimental 11 works);
add `PROTON_ENABLE_HDR=1` for HDR (see HDR above). Fully quit the game before
relaunching. Not set globally, because it breaks some launchers and overlays.
Still being tested with Nova Drift.

### gamescope

The fallback when a game misbehaves on the Wayland driver. gamescope runs the game
inside its own single-screen compositor, so the monitor layout, primary display and
scaling never reach it. Install with `omarchy pkg add gamescope`, then use the Steam
launch option:
```
gamescope -W 3840 -H 2160 -f -- %command%
```
`-W`/`-H` set the output size (DP-3's native resolution) and `-f` starts fullscreen.
Add `-r 240` to cap at the monitor's refresh rate.

### Game stats bar widget (MangoHud)

The bar shows `CPU · GPU · VRAM · FPS` while a game runs. All config is in the
dotfiles (`.config/MangoHud/`, `.config/omarchy/bar/scripts/gamestats`,
`MANGOHUD=1` in `.config/hypr/hyprland.lua`); `install_apps` installs `mangohud`.

**First-time setup on a new machine:**
- **Log out and back in** after the first stow. `MANGOHUD=1` is set by Hyprland,
  and the Omarchy shell (which runs the app launcher) only picks up Hyprland's
  environment at login. Apps launched from a shell that started earlier won't get
  it. To fix it without logging out:
  ```bash
  systemctl --user set-environment MANGOHUD=1
  dbus-update-activation-environment --systemd MANGOHUD=1
  omarchy restart shell
  ```
  Then fully exit Steam (Steam menu → Exit; closing the window isn't enough) and relaunch it.

**Using it:**
- Every Vulkan game (Proton/DXVK and most native games) is picked up
  automatically. **OpenGL-only games** need the Steam launch option `mangohud %command%`.
- The in-game overlay is invisible by default. MangoHud stops logging when its
  HUD is hidden, so preset 1 is a transparent HUD instead. **Shift_R+F10** cycles to
  the full overlay (preset 2).
- If a non-game Vulkan app shows up in the widget, add its process name to
  `blacklist=` in `.config/MangoHud/MangoHud.conf` (mpv and Steam's shader
  pre-compiler `fossilize_replay` are already there).
- Logs go to `/tmp/mangohud/` (MangoHud can't expand `~`). The widget creates the
  folder and deletes logs idle for 30+ minutes.
- **Keep `log_interval=0`.** Any other value makes MangoHud (0.8.4) log from a
  detached thread that is never joined, and it can crash the game during exit
  (segfault in `Logger::try_log` → `~overlay_params`, after the game has already
  saved). `0` logs from the game's render thread instead, about 82 bytes per frame
  (~35-70 MB/hour of `/tmp` at 120-240fps).
- GPU % and VRAM come from `nvidia-smi` when present. On AMD the widget falls
  back to MangoHud's own numbers, where VRAM is per-process.

**Testing without a game:** `sudo pacman -S vulkan-tools`, then
`MANGOHUD=1 vkcube --wsi wayland` and run `~/.config/omarchy/bar/scripts/gamestats`.
It should print JSON while vkcube runs and nothing about 3s after it closes.

### Steam Remote Play / Steam Link through UFW (machine-local)

Omarchy turns on UFW (the local host firewall, not the router) with incoming traffic
dropped by default. That blocks Steam on other LAN machines from finding and connecting to
this one, and replies to the Steam Link app's host discovery. Open Steam's ports to the
LAN only (nothing changes on the WAN, since there's no port forward on the gateway):

```bash
pkexec ufw allow from 192.168.0.0/24 to any port 27031:27036 proto udp comment 'Steam Remote Play / Steam Link (LAN)'
pkexec ufw allow from 192.168.0.0/24 to any port 27036:27037 proto tcp comment 'Steam Remote Play / Steam Link (LAN)'
```

UDP 27036 is discovery, UDP 27031–27035 carries the stream, TCP 27036–27037 sets it up.
Undo with `pkexec ufw delete allow …` and the same arguments. Check for anything still
blocked with `journalctl -k | grep 'UFW BLOCK' | grep 'DPT=2703'`. Done on `omanir`
(2026-12-03) after Steam Link crashes; details in `thoughts/steam-link-ufw.md`.

## Dictation (Superwhisper, offline)

Since 4.5 dictation goes through `omarchy-dictation`, which calls the backend named in
`~/.config/omarchy/defaults/dictation`. On `omanir` that's **Superwhisper** in **Offline** mode.
Set it up per machine:

```
omarchy default dictation superwhisper            # installs superwhisper-bin, sets it as default
superwhisper models download cohere-transcription # one at a time: then cleanup, vocabulary,
                                                  # voice-detection (~2.2 GB in total)
superwhisper models select offline
```

- Superwhisper defaults to **Cloud**, which sends audio off the machine. Check with
  `superwhisper models show` (`processing`).
- Offline is Cohere Transcribe plus S1 Mini cleanup, on the GPU through Vulkan. It loads as soon
  as Offline is selected and stays loaded: about 3 GB VRAM and 1 GB RAM on the 4090.
  `superwhisper general set linux.autoUnloadModels true` unloads it after
  `voiceModelActiveDelay` seconds idle (a few seconds to reload on the next dictation), and
  `superwhisper models unload` frees it now.
- Change settings with the `superwhisper` CLI or its settings window, not by editing
  `~/.config/superwhisper/`. That's also why it isn't in the repo: Superwhisper rewrites its
  files, which would replace a stow link.
- Superwhisper's own toggle shortcut (Ctrl+Alt+Space) isn't used; the Hyprland keys above are.

## Voxtype (fallback dictation)

Voxtype is still installed on `omanir`, with `voxtype.service` disabled. Switch back with
`omarchy default dictation voxtype`, which runs Omarchy's Voxtype installer: it keeps the stowed
`config.toml`, downloads the model if missing and re-enables the service. Superwhisper keeps
running alongside until `systemctl --user disable --now superwhisper`. The sections below apply
only when Voxtype is the backend.

### Dictation engine (voxtype + Parakeet)

`.config/voxtype/config.toml` uses the Parakeet engine (English-only, CUDA), loaded on
demand so it holds no VRAM between recordings. Parakeet needs voxtype's ONNX binary and the
model, so set both up per machine:

```
pkexec voxtype setup onnx --enable   # rewrites /usr/bin/voxtype to the ONNX (CUDA) binary
voxtype setup --download --model parakeet-tdt-0.6b-v2
systemctl --user restart voxtype
```

`voxtype setup onnx --disable` goes back to the Whisper (Vulkan) binary; set `engine = "whisper"` too.

### Dictation cleanup (voxtype + Ollama)

Voxtype pipes each transcript through `~/.config/voxtype/ollama-cleanup`, which fixes
punctuation, drops filler words, and applies self-corrections ("at 3, no wait, at 4")
with a small local model. It needs `ollama` (`ollama-cuda` on NVIDIA) and a one-time model
download per machine:

```
~/.config/voxtype/ollama-cleanup setup
systemctl --user restart voxtype
```

The script starts its own Ollama (`voxtype-ollama.service`) when recording starts and
stops it after 10 minutes without dictation, so the system `ollama.service` can stay
disabled. If Ollama isn't installed or the model is missing, dictation still works
with the raw transcript. Change the model with `model=` in the script, then re-run
`setup`.

## Suspend on NVIDIA (`omanir`, machine-local)

Suspend sometimes never happens: Xwayland gets stuck in the NVIDIA driver
(`kgmmuInvalidateTlb`), refuses to freeze, and the kernel gives up after ~4 minutes,
leaving the lock screen up. This is NVIDIA/open-gpu-kernel-modules#1329 (open modules
610.57.04, no fix yet). Details and history in `thoughts/nvidia-suspend-freeze.md`.

- **Experimental override:** `/etc/systemd/system/systemd-suspend.service.d/20-freeze-user-sessions.conf`
  sets `SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=true`, overriding `nvidia-utils`'
  `10-nvidia-no-freeze-session.conf`, so systemd freezes apps before the driver's kernel
  suspend notifier runs. Undo by deleting it and running `systemctl daemon-reload`. Remove
  it if the driver ever goes back to the `nvidia-suspend.service` (`nvidia-sleep.sh`) path,
  which needs user sessions left unfrozen.
- **Tell failures apart:** `journalctl -b -k | grep -E "Waking up from|Freezing user space processes failed"`.
  "Waking up from" with an immediate wake is a device wake (the chipset USB controller
  `0000:0d:00.0`, likely the Razer Naga); "Freezing … failed" is the driver hang.
- s2idle isn't an option: amdgpu rejects it ("BIOS has not been configured for suspend-to-idle").

## Windows VM

The Omarchy Windows VM (Install → Windows; a dockurr/windows container named
`omarchy-windows`) gets real GPU acceleration from the Ryzen iGPU, passed through with
VFIO. This is done on `omanir` (7800X3D iGPU `10:00.0` + HDMI audio `10:00.1`; the RTX 4090
drives the monitors). It's all machine-local: the full log, scripts and rollback are in
`thoughts/windows-vm-igpu-passthrough.md` and `thoughts/windows-vm-igpu/`.

**How it fits together:**
- **VM config.** `/var/lib/omarchy/windows/docker-compose.yml` is hand-edited to add
  `/dev/vfio/*`, an unlimited memlock and QEMU args that put the iGPU and its audio
  behind a PCIe root port. The iGPU gets its VBIOS from ACPI `VFCT` (`~/.windows/vbios_164e.rom`)
  and the audio function gets the isc30 AMD GOP ROM. Without the root port, Windows shows
  Code 43. Keep the file root-owned and not group/world-writable, or Omarchy refuses it. It
  holds the guest password.
- **iGPU hand-over.** The iGPU boots on `amdgpu` (only its audio is bound to `vfio-pci` at
  boot, by `/etc/modprobe.d/vfio-igpu.conf`). `/usr/local/bin/igpu-handover vm` moves it to
  `vfio-pci` before the VM starts, and `host` gives it back after. Moving it back re-initialises
  the GPU, which a suspend or a VM restart otherwise leaves broken. A polkit rule
  (`/etc/polkit-1/rules.d/50-igpu-handover.rules`) lets it run through `pkexec` without a password.
  After some sessions `amdgpu` can't re-initialise it (AMD reset bug, "PSP firmware loading
  failed"). That only affects Linux, which doesn't use the iGPU: the reset `vfio-pci` does when
  the VM starts is enough for Windows. So `igpu-handover` then leaves it on `vfio-pci` without
  any message, and only logs it (`journalctl -t igpu-handover`).
- **Hyprland stays off the iGPU.** `~/.config/uwsm/env.d/50-igpu-passthrough` sets
  `AQ_DRM_DEVICES=/dev/dri/dgpu`, a udev symlink to the 4090
  (`/etc/udev/rules.d/61-dgpu-symlink.rules`). `igpu-handover` refuses to bind `amdgpu` while
  Hyprland isn't pinned, since Hyprland would grab the iGPU and it couldn't be taken back.
- **Apps stay off the iGPU.** `/etc/udev/rules.d/72-igpu-root-only.rules` makes the iGPU's
  `/dev/dri` nodes root-only. Chromium/Electron apps (Discord, Signal, Steam, VS Code) open
  every GPU they can reach, which would block the hand-over. With the rule they only see the 4090.
  It also removes the iGPU from seat0, so logind won't hand it to Hyprland either: when `amdgpu`
  re-binds, Hyprland treats it as a hotplugged GPU and ignores `AQ_DRM_DEVICES`.
- **Launcher.** `~/.local/share/applications/windows-vm.desktop` execs `~/.local/bin/windows-vm-launch`
  (copy in `thoughts/windows-vm-igpu/`). It does the hand-over and makes a single
  `omarchy-windows-vm launch`, with an `xfreerdp3` stand-in that waits for the guest's RDP port. It also
  resets `~/Windows` to `0700`: Samba widens it (setgid or `0777`), which fails Omarchy's mount check. Only one
  copy runs at a time: clicking it while a session is open brings the RDP window forward (it may be on another
  workspace). Closing the RDP window shuts the VM down and hands the iGPU back. Re-running
  Omarchy's Install → Windows regenerates the `.desktop` file and drops the wrapper; point `Exec` back at it.
- **In the guest:** AMD Adrenalin (Ryzen 7000 graphics), the RDP "use hardware graphics adapter"
  policy, and [RadeonResetBugFix](https://github.com/inga-lovinde/RadeonResetBugFix) v0.1.7
  (`C:\Tools\RadeonResetBugFix`). That service disables the GPU when Windows shuts down and enables it at
  startup, so the GPU is left clean for the next start. If the adapter shows as disabled in
  Device Manager, the service didn't re-enable it at startup. Enabling it by hand then usually gives Code 43.

**If the VM won't start because "the iGPU is in use by: …":** something opened the iGPU
before the root-only rule applied (e.g. right after re-running the setup). Restart the named
apps, or reboot, and launch again. "Hyprland picked up the iGPU" means the seat part of the rule
wasn't in effect; log out and back in (or reboot).

**If Fusion falls back to software rendering (Code 43 on "AMD Radeon(TM) Graphics"):**
shut down the VM and launch it again, so the hand-over resets the iGPU. If that doesn't fix
it, reboot the host. Check where the iGPU is with `pkexec igpu-handover status`.

## Hyprdrive (overview + dock)

[Hyprdrive](https://github.com/dragosol/hyprdrive-omarchy) is a compiled Hyprland plugin
(tap Super for the overview, plus a dock), so it's installed per machine from a source
checkout rather than stowed. `hyprland.lua` requires `hypr.hyprdrive` only if
`~/.config/hypr/hyprdrive.lua` exists, so machines without it are unaffected. The installer
sees that `require` and doesn't append its own.

```bash
git clone https://github.com/dragosol/hyprdrive-omarchy.git ~/dev/hyprdrive-omarchy
cd ~/dev/hyprdrive-omarchy
git checkout "$(git tag --list 'v*' --sort=-v:refname | head -1)"   # latest release
make all && make install
hyprctl plugin load ~/.local/lib/hyprdrive/hyprdrive.so && hyprctl reload
```

`make install` writes only machine-local files: `~/.local/lib/hyprdrive/`, the loader
`~/.config/hypr/hyprdrive.lua`, fragments in `~/.config/hypr/hyprdrive/` (hand edits go below
`BEGIN raw-snippet`), and the settings panel in `~/.config/omarchy/plugins/dragos.hyprdrive/`.
Settings are in the bar's Hyprdrive panel.

`hyprdrive/25-rules.lua` restates Omarchy's old `default-opacity` rule as `0.985 0.85`. Since
4.5 nothing carries that tag: windows are opaque unless opted in with `o.transparent_window()`
(terminals, 1Password, Nautilus and a few others by default; add more in `looknfeel.lua`), so
the rule does nothing. The repo has no opacity overrides. Super+Backspace (Omarchy's "Toggle window transparency") only sets a live `opaque` flag on
the focused window. Nothing saves it, so a Hyprland reload (which every theme switch does) or
restarting the app drops it. Use a rule for anything that should stay opaque.

Hyprland reloads when `hyprland.lua` changes. A `git pull` that rebases (or a checkout or stash)
can briefly write an older version of the file, and Hyprland can end up running that version
even after git puts the new one back. If window rules look wrong after a pull, run `hyprctl reload`.

**Update:** `git fetch --tags`, check out the newest tag, then
`rm -f hyprdrive.so ~/.local/lib/hyprdrive/hyprdrive.so && make all && make install`,
`omarchy restart shell`, and log out and back in. After a Hyprland update, if the plugin
fails with `[he] Version mismatch`, run `make clean && make all && make install`.

**Remove:** `make uninstall` in the checkout. It leaves the guarded `require` in
`hyprland.lua`, which then does nothing.

## On update

Things to check after updating Omarchy (`omarchy update`). Check the version with
`omarchy version`.

- **After a Hyprland update: rebuild Hyprdrive** (see above) if it fails with a version mismatch.

- **Check `global-workspaces.lua` still holds.** It overrides internals of
  `default/hypr/monitor-workspaces.lua` and the keys in `default/hypr/bindings/tiling.lua`.
  If either changed, compare them with it. Signs that it broke: Super+N goes to the
  focused monitor's own workspace, `~/.local/state/omarchy/monitor-workspaces` comes back,
  or workspaces numbered above 10 appear (`hyprctl workspaces`). Also check that the bar
  (`shell/plugins/bar/widgets/Workspaces.qml`) still calls `o.workspaces.focus` and still
  falls back to block 0 without the state file.

- **Re-sync `kyeotic.audio`.** A clone gets no upstream fixes. Compare it with the package
  (`config-linux/omarchy/plugins/kyeotic.audio/` against
  `/usr/share/omarchy/shell/plugins/panels/audio/`, and `AudioSlider.qml` against
  `/usr/share/omarchy/shell/Ui/PanelSlider.qml`). If upstream changed, copy `Panel.qml` and
  `Model.js` again, rename the three `PanelSlider` uses and re-apply the height cap. Once
  [#17105](https://github.com/omacom/omarchy/issues/17105) is fixed in a release, delete the
  clone and put `omarchy.audio` back in `shell.json`.

- **Remove the old VS Code theme hook's link** on any Omarchy machine that had it. The
  `vscode-reload-theme` hook worked around
  [#9336](https://github.com/omacom/omarchy/issues/9336) (the generated "Omarchy" VS Code
  theme didn't reload on a theme switch) and was deleted once 4.5.0 shipped the fix
  ([PR #10134](https://github.com/omacom/omarchy/pull/10134)). Run
  `rm ~/.config/omarchy/hooks/theme-set.d/vscode-reload-theme`. The dangling link is
  harmless meanwhile, since `omarchy-hook` skips it.
