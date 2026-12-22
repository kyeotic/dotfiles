-- CachyOS Hyprland Configuration: stock from the cachyos-hypr-noctalia package (compare with
-- /etc/skel/.config/hypr), with my binds, input and terminal tag, plus a per-machine
-- host.lua from dotfiles' linux/hosts/<hostname>/config/hypr/.

require("config.animations")
require("config.autostart")
require("config.colors")
require("config.decorations")
require("config.variables")
require("config.environment")
require("config.inputs")
require("config.binds")
require("config.misc")
require("config.windowrules")

-- This machine's monitors and workspace pins; CachyOS's defaults where there's no host.lua.
if package.searchpath("host", package.path) then
    require("host")
else
    require("config.monitors")
    require("config.workspaces")
end
