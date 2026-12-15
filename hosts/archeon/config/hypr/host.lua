-- archeon: monitors and workspace pins. Loaded by hyprland.lua in place of CachyOS's
-- config/monitors.lua and config/workspaces.lua.
-- List monitors and their modes with: hyprctl monitors all
--
-- Monitors are matched by description, not connector: the DP-N names change between
-- machines and GPU ports (this ASUS was DP-3 on omanir, DP-5 here).

local ASUS = "desc:ASUSTek COMPUTER INC PG27UCDM T6LMAV008925"
local LG = "desc:LG Electronics LG ULTRAFINE 507RMBW7U557"

-- Read by CachyOS's stock rules and binds.
MONITOR1, MONITOR2, MONITOR3 = ASUS, LG, ""
PRIMARY_MONITOR = ASUS

hl.env("GDK_SCALE", "2")

-- Anything else plugged in.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Main monitor (ASUS PG27UCDM), on the left. 3840x2160 @ 1.5 scale = 2560x1440 logical.
-- "preferred" picks 60Hz; pin 240Hz. vrr = 2: adaptive sync for fullscreen only (avoids
-- OLED desktop flicker). HDR always on (cm = "hdr", 10-bit). SDR apps are mapped into HDR:
-- sdr_max_luminance is the SDR white level in nits (default 80 is too dim for this OLED).
hl.monitor({
    output = ASUS,
    mode = "3840x2160@240",
    position = "0x0",
    scale = 1.5,
    vrr = 2,
    bitdepth = 10,
    cm = "hdr",
    sdr_max_luminance = 250,
})

-- Portrait secondary (LG UltraFine, 60Hz only), to the right of the main monitor.
-- transform: 1 = 90°, 3 = 270° (swap if the image is upside down).
hl.monitor({ output = LG, mode = "preferred", position = "2560x0", scale = 1.5, transform = 1 })

-- Workspaces 1-3 on the main monitor, 4-5 on the portrait one, persistent so the bar always
-- shows all five numbers. Games go to the "gaming" workspace (CachyOS's window rules; Super+G
-- in binds.lua), kept on the main monitor.
hl.workspace_rule({ workspace = "1", monitor = ASUS, persistent = true, default = true })
hl.workspace_rule({ workspace = "2", monitor = ASUS, persistent = true })
hl.workspace_rule({ workspace = "3", monitor = ASUS, persistent = true })
hl.workspace_rule({ workspace = "4", monitor = LG, persistent = true, default = true })
hl.workspace_rule({ workspace = "5", monitor = LG, persistent = true })
hl.workspace_rule({ workspace = "name:gaming", monitor = ASUS })

-- Make the main monitor the XWayland primary. Without it XWayland has no primary and can
-- list the portrait monitor first at 0,0, so Proton/Wine games read its portrait size and
-- render squished. Looks the connector up by description; retries until XWayland is up.
hl.on("hyprland.start", function()
    hl.exec_cmd([[sh -c 'for i in $(seq 30); do out=$(hyprctl monitors -j | jq -r --arg d "ASUSTek COMPUTER INC PG27UCDM T6LMAV008925" ".[] | select(.description == \$d) | .name"); [ -n "$out" ] && xrandr --output "$out" --primary 2>/dev/null && exit 0; sleep 1; done']])
end)

-- Fullscreen games skip compositing with direct scanout (stock misc.lua: direct_scanout = 2), so
-- their SDR frames reach this always-HDR output without SDR->HDR mapping: crushed blacks and
-- blown-out whites until something (an overlay, losing focus) forces compositing again.
hl.config({ render = { direct_scanout = 0 } })
