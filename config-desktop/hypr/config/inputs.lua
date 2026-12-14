-- Input configuration (https://wiki.hypr.land/Configuring/Basics/Variables/#input)

hl.config({
    input = {
        kb_layout = "us",
        kb_options = "ctrl:nocaps", -- Caps Lock is another Ctrl
        -- Focus follows the mouse: hovering a window focuses it, no click needed.
        follow_mouse = 1,
        -- Lower mouse sensitivity (range -1.0 to 1.0, default 0), no acceleration.
        sensitivity = -0.08,
        accel_profile = "flat",
        repeat_rate = 40,
        repeat_delay = 250,
        numlock_by_default = true,
        touchpad = {
            natural_scroll = false,
            clickfinger_behavior = true,
            scroll_factor = 0.4,
        },
    },
    misc = {
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
    },
    -- Uncomment the section below to enable software cursors; this can help with cursor display or behavior issues
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down",       action = "close" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left",       action = "float" })
