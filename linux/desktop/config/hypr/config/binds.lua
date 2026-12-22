-- Keybindings: CachyOS's stock binds (cachyos-hypr-noctalia, see /etc/skel/.config/hypr)
-- with my own keys winning every clash. Mine were ported from the Omarchy setup
-- (kyeotic/linux-desktop, tag omarchy-final), minus the ones that needed Omarchy's scripts
-- or shell: Super+O pop, Super+L layout cycling, Super+Backspace transparency/gaps,
-- Super+K keybindings menu, Super+Ctrl+F tiled fullscreen, Super+Ctrl+Alt+F.

local mainMod = "SUPER"
local noctCall = "noctalia msg "
local launchPrefix = "uwsm app -- " -- if you are not using UWSM, make this empty (e.g. "")

-- Bind digits by physical keycode, so the number row works on any layout.
-- Digit d -> evdev keycode: 1..9 => 10..18, 0 => 19
local function digitCode(d)
    return "code:" .. (d == 0 and 19 or (9 + d))
end

-- A key that runs one command while held and another on release.
local function bind_hold(keys, press, release)
    hl.bind(keys, hl.dsp.exec_cmd(press))
    hl.bind(keys, hl.dsp.exec_cmd(release),
        { release = true, transparent = true, ignore_mods = true, non_consuming = true })
end

-------------------
---- WINDOWS ----
-------------------

hl.bind(mainMod .. " + W", hl.dsp.window.close())
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

hl.bind(mainMod .. " + Left",  hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + Right", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + Up",    hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + Down",  hl.dsp.focus({ direction = "d" }))

hl.bind(mainMod .. " + SHIFT + Left",  hl.dsp.window.swap({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.swap({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + Up",    hl.dsp.window.swap({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + Down",  hl.dsp.window.swap({ direction = "d" }))

-- Going backwards lowers the window it leaves instead of raising the one it lands on:
-- bring_to_top moves the active window to the end of the same list cycle_next walks, so a
-- raise here ping-pongs.
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.alter_zorder({ mode = "bottom" }))
hl.bind("ALT + Tab",         hl.dsp.window.cycle_next())
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }))
hl.bind("ALT + Tab",         hl.dsp.window.bring_to_top())

hl.bind("CTRL + ALT + Tab",         hl.dsp.focus({ monitor = "+1" }))
hl.bind("CTRL + ALT + SHIFT + Tab", hl.dsp.focus({ monitor = "-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize())

-- Super + - / = resize; Shift for vertical, Alt a little, Ctrl a lot.
local function resize_binds(mods, step)
    hl.bind(mainMod .. mods .. " + code:20",         hl.dsp.window.resize({ x = -step, y = 0, relative = true }))
    hl.bind(mainMod .. mods .. " + code:21",         hl.dsp.window.resize({ x = step, y = 0, relative = true }))
    hl.bind(mainMod .. mods .. " + SHIFT + code:20", hl.dsp.window.resize({ x = 0, y = -step, relative = true }))
    hl.bind(mainMod .. mods .. " + SHIFT + code:21", hl.dsp.window.resize({ x = 0, y = step, relative = true }))
end
resize_binds("", 100)
resize_binds(" + ALT", 25)
resize_binds(" + CTRL", 300)

-- Tiling and layout
hl.bind(mainMod .. " + T",           hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + ALT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + J",           hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + P",           hl.dsp.window.pseudo())
hl.bind(mainMod .. " + F",           hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + ALT + F",     hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + D",           hl.dsp.window.fullscreen({ mode = 1 }))

-- Zoom (keypad only: Super + - / = resize windows)
local function zoomfunction(value)
    local zoomvalue = hl.get_config("cursor:zoom_factor")
    hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(3.0, zoomvalue + value)) } })
end
hl.bind(mainMod .. " + code:82", function() zoomfunction(-0.3) end, { repeating = true })
hl.bind(mainMod .. " + code:86", function() zoomfunction(0.3) end, { repeating = true })

--------------------------
---- APPS AND MENUS ----
--------------------------

hl.bind(mainMod .. " + Return",     hl.dsp.exec_cmd(launchPrefix .. TERMINAL))
hl.bind(mainMod .. " + E",          hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER))
hl.bind("XF86Calculator",           hl.dsp.exec_cmd(launchPrefix .. CALCULATOR))
hl.bind("CONTROL + SHIFT + Escape", hl.dsp.exec_cmd(launchPrefix .. TERMINAL .. " -e btop"))
hl.bind(mainMod .. " + Space",      hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher"))
hl.bind(mainMod .. " + period",     hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher /emo"))
hl.bind(mainMod .. " + CTRL + E",   hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher /emo"))
hl.bind(mainMod .. " + Z",          hl.dsp.exec_cmd(noctCall .. "settings-toggle"))
hl.bind(mainMod .. " + Escape",     hl.dsp.exec_cmd(noctCall .. "panel-toggle session"))
hl.bind(mainMod .. " + ALT + C",    hl.dsp.exec_cmd(noctCall .. "panel-toggle session"))
hl.bind(mainMod .. " + CTRL + L",   hl.dsp.exec_cmd(noctCall .. "session lock"))
hl.bind(mainMod .. " + CTRL + F12", hl.dsp.exec_cmd("systemctl suspend"))
hl.bind(mainMod .. " + SHIFT + W",  hl.dsp.exec_cmd(noctCall .. "panel-toggle wallpaper"))

-- Notifications (xkbcommon names the comma keysym "comma"; "COMMA" does not match)
hl.bind(mainMod .. " + comma",              hl.dsp.exec_cmd(noctCall .. "notification-invoke-latest"))
hl.bind(mainMod .. " + SHIFT + comma",      hl.dsp.exec_cmd(noctCall .. "notification-clear-active"))
hl.bind(mainMod .. " + CTRL + ALT + comma", hl.dsp.exec_cmd(noctCall .. "notification-dnd-toggle"))
hl.bind(mainMod .. " + CTRL + comma",       hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center notifications"))

-- Screenshots: Omasnap (linux/arch/setup-desktop), Omarchy's capture and annotation overlay;
-- Noctalia's region screenshot until it's installed. In the overlay, `?` shows the
-- shortcuts card (it stays on once opened), `S` switches to scrolling capture, `E`
-- annotates after capture. Each press toggles: the second dismisses the overlay.
local screenshot = 'if command -v omasnap >/dev/null; then omasnap; else ' .. noctCall .. 'screenshot-region; fi'
hl.bind("Print",                        hl.dsp.exec_cmd(screenshot))
hl.bind(mainMod .. " + CTRL + ALT + C", hl.dsp.exec_cmd(screenshot))
hl.bind(mainMod .. " + Print",          hl.dsp.exec_cmd(noctCall .. "screenshot-fullscreen"))

-- Color picker
hl.bind(mainMod .. " + SHIFT + P",    hl.dsp.exec_cmd("hyprpicker -a -n"))

-------------------
---- CLIPBOARD ----
-------------------

-- Universal copy/paste: Super+C/V send Ctrl+C/V, or Ctrl+Shift+C/V in a terminal
-- (windows tagged "terminal" in windowrules.lua). Sent with explicit mods to the focused
-- surface, so it also reaches layer-shell surfaces such as Noctalia's panels; a virtual
-- keyboard (wtype) won't do, since the physically held Super merges into the chord.
-- The down/up split works around send_shortcut sometimes leaving keys stuck repeating.
-- https://github.com/hyprwm/Hyprland/discussions/14099
local function send_shortcut_once(mods, key)
    return function()
        hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
        hl.timer(function()
            hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
        end, { timeout = 50, type = "oneshot" })
    end
end

local function active_window_is_terminal()
    local window = hl.get_active_window()
    for _, tag in ipairs(window and window.tags or {}) do
        -- Dynamic tags carry a trailing "*".
        if tag:gsub("%*$", "") == "terminal" then
            return true
        end
    end
    return false
end

local function universal_shortcut(key)
    return function()
        if active_window_is_terminal() then
            send_shortcut_once("CTRL SHIFT", key)()
        else
            send_shortcut_once("CTRL", key)()
        end
    end
end

hl.bind(mainMod .. " + A",        send_shortcut_once("CTRL", "A"))
hl.bind(mainMod .. " + C",        universal_shortcut("C"))
hl.bind(mainMod .. " + V",        universal_shortcut("V"))
hl.bind(mainMod .. " + X",        send_shortcut_once("CTRL", "X"))
hl.bind(mainMod .. " + CTRL + V", hl.dsp.exec_cmd(noctCall .. "panel-toggle clipboard"))

---------------------------
---- HARDWARE CONTROLS ----
---------------------------

hl.bind("XF86AudioRaiseVolume",       hl.dsp.exec_cmd(noctCall .. "volume-up"),     { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",       hl.dsp.exec_cmd(noctCall .. "volume-down"),   { locked = true, repeating = true })
hl.bind("ALT + XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctCall .. "volume-up 1"),   { locked = true, repeating = true })
hl.bind("ALT + XF86AudioLowerVolume", hl.dsp.exec_cmd(noctCall .. "volume-down 1"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",              hl.dsp.exec_cmd(noctCall .. "volume-mute"),   { locked = true })
hl.bind("XF86AudioMicMute",           hl.dsp.exec_cmd(noctCall .. "mic-mute"),      { locked = true })

hl.bind("XF86AudioPlay",               hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true })
hl.bind("XF86AudioPause",              hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true })
hl.bind("XF86AudioNext",               hl.dsp.exec_cmd(noctCall .. "media next"),     { locked = true })
hl.bind("ALT + XF86AudioPlay",         hl.dsp.exec_cmd(noctCall .. "media next"),     { locked = true })
hl.bind("XF86AudioPrev",               hl.dsp.exec_cmd(noctCall .. "media previous"), { locked = true })
hl.bind("ALT + SHIFT + XF86AudioPlay", hl.dsp.exec_cmd(noctCall .. "media previous"), { locked = true })

hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(noctCall .. "brightness-up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctCall .. "brightness-down"), { locked = true, repeating = true })

-------------------------------
---- WORKSPACES & MONITORS ----
-------------------------------

-- One shared set of workspaces, 1-10: Super+N shows workspace N wherever it is, and a new
-- one opens on the focused monitor unless the host's workspace rules pin it.
for i = 1, 10 do
    local key = digitCode(i % 10)
    local ws = tostring(i)
    hl.bind(mainMod .. " + " .. key,               hl.dsp.focus({ workspace = ws }))
    hl.bind(mainMod .. " + SHIFT + " .. key,       hl.dsp.window.move({ workspace = ws }))
    hl.bind(mainMod .. " + SHIFT + ALT + " .. key, hl.dsp.window.move({ workspace = ws, follow = false }))
end

-- The "gaming" workspace (G in the bar), where CachyOS's window rules send every game.
hl.bind(mainMod .. " + G",               hl.dsp.focus({ workspace = "name:gaming" }))
hl.bind(mainMod .. " + SHIFT + G",       hl.dsp.window.move({ workspace = "name:gaming" }))
hl.bind(mainMod .. " + SHIFT + ALT + G", hl.dsp.window.move({ workspace = "name:gaming", follow = false }))

hl.bind(mainMod .. " + Tab",          hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + Tab",   hl.dsp.focus({ workspace = "previous" }))
hl.bind(mainMod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + Right", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + CTRL + Left",  hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + CTRL + Down",  hl.dsp.focus({ workspace = "emptym" }))

-- Move the focused window onto the workspace the monitor in that direction shows.
-- Hyprland reports a move toward no monitor as an error on screen, hence the check.
local function move_window_to_monitor(direction)
    return function()
        local target = hl.get_monitor(direction)
        if target then
            hl.dispatch(hl.dsp.window.move({ monitor = target.name }))
        end
    end
end

for key, direction in pairs({ Left = "l", Right = "r", Up = "u", Down = "d" }) do
    hl.bind(mainMod .. " + SHIFT + ALT + " .. key,  hl.dsp.workspace.move({ monitor = direction }))
    hl.bind(mainMod .. " + SHIFT + CTRL + " .. key, move_window_to_monitor(direction))
end
hl.bind(mainMod .. " + SHIFT + mouse_up",   hl.dsp.window.move({ monitor = "-1" }))
hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.window.move({ monitor = "+1" }))

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special" }))
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special())

----------------------
---- PUSH-TO-TALK ----
----------------------

-- Discord push-to-talk via the GlobalShortcuts portal. Discord registers
-- discord:discord-push-to-talk once a PTT keybind exists in its settings (check with
-- `hyprctl globalshortcuts`). Forwarding keys to the XWayland Discord window broke in
-- fullscreen Proton games, which grab the X keyboard; global goes over D-Bus and sends
-- both press and release.
local discord_ptt = "discord:discord-push-to-talk"
-- Left Alt still reaches the focused app. ignore_mods: on release Alt is itself a held
-- mod, so without it the release never matches and Discord stays transmitting.
hl.bind("ALT_L", hl.dsp.global(discord_ptt), { non_consuming = true, ignore_mods = true })
-- Razer Naga side button
hl.bind("mouse:276", hl.dsp.global(discord_ptt))

-------------------
---- DICTATION ----
-------------------

-- Superwhisper (linux/arch/setup-dictation), called directly. It also insists on a toggle
-- of its own, which setup-dictation moves to Ctrl+Alt+Space. Not Alt+Space: Left Alt is
-- push-to-talk above and passes through, so Space while talking would toggle dictation.
bind_hold("F9", "superwhisper start", "superwhisper stop")
hl.bind(mainMod .. " + CTRL + X", hl.dsp.exec_cmd("superwhisper record"))

