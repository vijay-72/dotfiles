-- autostart (hypridle, hyprsunset, dunst and vicinae run as systemd user units)

hl.on("hyprland.start", function()
    local immediate = {
        "dbus-update-activation-environment --systemd --all",
        "awww-daemon --no-cache",
        "waybar",
    }
    for _, cmd in ipairs(immediate) do
        hl.exec_cmd(cmd)
    end
    hl.exec_cmd("kitty", { workspace = "1" })

    hl.timer(function()
        local daemons = {
            "nm-applet",
            "udiskie --tray",
            "solaar -w hide",
            "handy --start-hidden",
        }
        for _, cmd in ipairs(daemons) do
            hl.exec_cmd(cmd)
        end
    end, { timeout = 1500, type = "oneshot" })

    hl.timer(function()
        hl.exec_cmd("waypaper --random")
        hl.exec_cmd("firefox", { workspace = "2 silent", no_initial_focus = true })
        hl.exec_cmd("t3code",  { workspace = "3 silent" })
    end, { timeout = 500, type = "oneshot" })
end)


-- monitors

if require("includes/monitors").apply(os.getenv("HOME") .. "/.config/hypr/monitors.conf") == 0 then
    hl.monitor({ output = "eDP-1", mode = "2880x1800@90.00", position = "0x0", scale = 2.00 })
end


-- environment variables

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_ENABLE_HIGHDPI_SCALING", "1")


-- look and feel

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = { top = 6, right = 10, bottom = 10, left = 10 },

        border_size = 1,

        col = {
            active_border   = { colors = { "rgba(d8a657cc)", "rgba(50494599)" }, angle = 45 },
            inactive_border = "rgba(3c3836aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "master",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 3.0,

        shadow = {
            enabled        = true,
            range          = 16,
            render_power   = 3,
            color          = "rgba(0d0e0f55)",
            color_inactive = "rgba(0d0e0f33)",
        },

        blur = {
            enabled        = true,
            size           = 6,
            passes         = 2,
            xray           = false,
            ignore_opacity = true,

            noise    = 0.015,
            contrast = 0.95,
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

hl.curve("smoothOut",  { type = "bezier", points = { { 0.25, 1.0 }, { 0.50, 1.0 } } })
hl.curve("gentleFade", { type = "bezier", points = { { 0.33, 1.0 }, { 0.68, 1.0 } } })

hl.animation({ leaf = "global",        enabled = true,  speed = 2.6, bezier = "smoothOut" })

hl.animation({ leaf = "windows",       enabled = true,  speed = 2.8, bezier = "smoothOut",  style = "slide" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 2.8, bezier = "smoothOut",  style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 2.2, bezier = "smoothOut",  style = "slide" })
hl.animation({ leaf = "windowsMove",   enabled = true,  speed = 2.8, bezier = "smoothOut" })

-- fadeIn/fadeOut off: avoids transparent wireframe before blur on sliding windows
hl.animation({ leaf = "fade",          enabled = true,  speed = 2.0, bezier = "gentleFade" })
hl.animation({ leaf = "fadeIn",        enabled = false })
hl.animation({ leaf = "fadeOut",       enabled = false })
hl.animation({ leaf = "fadeSwitch",    enabled = false })
hl.animation({ leaf = "fadeShadow",    enabled = false })
hl.animation({ leaf = "fadeDim",       enabled = false })
hl.animation({ leaf = "fadePopupsIn",  enabled = true,  speed = 1.4, bezier = "smoothOut" })
hl.animation({ leaf = "fadePopupsOut", enabled = true,  speed = 1.0, bezier = "gentleFade" })

hl.animation({ leaf = "layers",        enabled = true,  speed = 2.2, bezier = "smoothOut",  style = "fade" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 2.2, bezier = "smoothOut",  style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.6, bezier = "smoothOut",  style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 2.2, bezier = "gentleFade" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.6, bezier = "gentleFade" })

hl.animation({ leaf = "workspaces",          enabled = true,  speed = 2.6, bezier = "smoothOut",  style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace",    enabled = true,  speed = 2.8, bezier = "smoothOut",  style = "slidefadevert -8%" })
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true,  speed = 2.8, bezier = "smoothOut",  style = "slidefadevert -8%" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true,  speed = 2.0, bezier = "smoothOut",  style = "slidefadevert -8%" })

hl.animation({ leaf = "border",        enabled = false })
hl.animation({ leaf = "borderangle",   enabled = false })
hl.animation({ leaf = "monitorAdded",  enabled = false })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 2.4, bezier = "smoothOut" })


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

for i = 1, 6 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

hl.window_rule({
    name      = "vesktop-on-ws6",
    match     = { class = "^(vesktop)$" },
    workspace = "6",
})

hl.layer_rule({
    name         = "waybar-blur",
    match        = { namespace = "waybar" },
    blur         = true,
    ignore_alpha = 0.4,
})

hl.layer_rule({
    name         = "notifications-blur",
    match        = { namespace = "notifications" },
    blur         = true,
    ignore_alpha = 0.4,
    animation    = "slide right",
})

hl.layer_rule({
    name    = "vicinae",
    match   = { namespace = "^(vicinae|vicinae-zone)$" },
    no_anim = true,
})

hl.layer_rule({
    name    = "instant-overlays",
    match   = { namespace = "^(hyprscreenshot|hyprpicker)$" },
    no_anim = true,
})

-- Picture-in-Picture video overlays
hl.window_rule({
    name              = "firefox-pip",
    match             = { class = "^(firefox|firefox-developer-edition)$", title = "^(Picture-in-Picture)$" },
    float             = true,
    pin               = true,
    keep_aspect_ratio = true,
    size              = "32% 32%",
})

-- file picker / save dialogs
hl.window_rule({
    name   = "file-picker-dialogs",
    match  = { class = "^(xdg-desktop-portal-gtk)$" },
    float  = true,
    center = true,
    size   = "65% 65%",
})

-- polkit authentication dialogs
hl.window_rule({
    name   = "polkit-auth-dialogs",
    match  = { class = "^(hyprpolkitagent)$" },
    float  = true,
    center = true,
})

-- floating system utility popups
hl.window_rule({
    name   = "utility-popups",
    match  = { class = "^(blueman-manager|org\\.pulseaudio\\.pavucontrol|nwg-look|nm-connection-editor)$" },
    float  = true,
    center = true,
    size   = "52% 58%",
})

-- kitty asks to open maximized
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})
