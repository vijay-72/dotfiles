-- autostart

hl.on("hyprland.start", function()
    local autostart = {
        "sh -c 'awww-daemon & until awww query >/dev/null 2>&1; do sleep 0.1; done; waypaper --restore --backend awww'",
        "waybar",
        "nm-applet",
        "dunst",
        "udiskie --tray",
        "hypridle",
        "hyprsunset",
        "solaar -w hide",
        "vicinae server",
        "handy --start-hidden",
    }
    for _, cmd in ipairs(autostart) do
        hl.exec_cmd(cmd)
    end

    hl.exec_cmd("firefox", { workspace = "2 silent" })
    hl.exec_cmd("t3code",  { workspace = "3 silent" })
    hl.exec_cmd("kitty",   { workspace = "1" })
end)


-- monitors

hl.monitor({ output = "eDP-1", mode = "2880x1800@90.00", position = "0x0", scale = 2.00 })

require("includes/monitors").apply(os.getenv("HOME") .. "/.config/hypr/monitors.conf")


-- environment variables

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_ENABLE_HIGHDPI_SCALING", "1")


-- look and feel

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(fe8019ee)", "rgba(282828ee)" }, angle = 45 },
            inactive_border = "rgba(a89984aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "master",
    },

    decoration = {
        rounding = 10,

        blur = {
            enabled        = true,
            size           = 7,
            passes         = 2,
            xray           = true,
            ignore_opacity = true,

            noise    = 0.1,
            contrast = 2.0,
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        force_default_wallpaper = 0,
        enable_swallow          = true,
        swallow_regex           = "^(kitty)$",
        disable_hyprland_logo   = true,
        focus_on_activate       = true,
    },

    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0,

        touchpad = {
            natural_scroll = false,
        },
    },

    -- fullscreen video flickers with auto HDR
    render = {
        cm_auto_hdr = 0,
    },

    -- nuvio.desktop scales its own UI
    xwayland = {
        force_zero_scaling = true,
    },
})


-- animations

hl.curve("md3_decel",     { type = "bezier", points = { { 0.05, 0.7 }, { 0.1,  1    } } })
hl.curve("fluent_decel",  { type = "bezier", points = { { 0.1,  1   }, { 0,    1    } } })
hl.curve("easeOutExpo",   { type = "bezier", points = { { 0.16, 1   }, { 0.3,  1    } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 2,   bezier = "md3_decel",    style = "popin 60%" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4,   bezier = "md3_decel",    style = "popin 60%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2.5, bezier = "md3_decel",    style = "popin 60%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3,   bezier = "fluent_decel", style = "slide" })

hl.animation({ leaf = "fade",       enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeIn",     enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeShadow", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeDim",    enabled = true, speed = 2.5, bezier = "md3_decel" })

hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.5, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3,   bezier = "md3_decel",   style = "slidevert" })

hl.animation({ leaf = "border",      enabled = false })
hl.animation({ leaf = "borderangle", enabled = false })


-- gestures

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })


-- keybindings

require("includes/binds")


-- windows and workspaces

hl.window_rule({
    name           = "firefox-on-ws2",
    match          = { class = "^(firefox)$", title = "negative:^(Picture-in-Picture)$" },
    workspace      = "2 silent",
    suppress_event = "activate activatefocus",
})

hl.window_rule({
    name           = "t3code-on-ws3",
    match          = { class = "^(com\\.t3tools\\.T3Code)$" },
    workspace      = "3 silent",
    suppress_event = "activate activatefocus",
})

hl.window_rule({
    name      = "firefox-dev-on-ws7",
    match     = { class = "^(firefox-developer-edition)$", title = "negative:^(Picture-in-Picture)$" },
    workspace = "7 silent",
})

hl.window_rule({
    name      = "obsidian-on-ws4",
    match     = { class = "^(obsidian|md\\.obsidian\\.Obsidian)$" },
    workspace = "4 silent",
})

hl.window_rule({
    name      = "nuvio-on-ws5",
    match     = { class = "^(com-nuvio-app-MainKt)$" },
    workspace = "5",
})

hl.workspace_rule({ workspace = "6", persistent = true })

hl.window_rule({
    name      = "vesktop-on-ws6",
    match     = { class = "^(vesktop)$" },
    workspace = "6",
})

hl.layer_rule({
    name         = "vicinae-blur",
    match        = { namespace = "vicinae" },
    blur         = true,
    ignore_alpha = 0.5,
})

hl.layer_rule({
    name    = "vicinae-no-animation",
    match   = { namespace = "vicinae" },
    no_anim = true,
})

-- kitty asks to open maximized
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})
