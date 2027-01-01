local terminal  = "kitty"
local menu      = "vicinae toggle"
local mainMod   = "SUPER"
local ctrlShift = "CTRL + SHIFT"

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C",      hl.dsp.window.close())
hl.bind(mainMod .. " + M",      hl.dsp.exit())
hl.bind(mainMod .. " + R",      hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))


-- submaps

hl.bind(mainMod .. " + W", hl.dsp.submap("windows"))

hl.define_submap("windows", function()
    local function focus_then_reset(direction)
        return function()
            hl.dispatch(hl.dsp.focus({ direction = direction }))
            hl.dispatch(hl.dsp.submap("reset"))
        end
    end

    hl.bind("H", focus_then_reset("left"))
    hl.bind("L", focus_then_reset("right"))
    hl.bind("K", focus_then_reset("up"))
    hl.bind("J", focus_then_reset("down"))

    hl.bind("R", hl.dsp.submap("resize"))

    hl.define_submap("resize", function()
        hl.bind("H", hl.dsp.window.resize({ x = -30, y =   0, relative = true }), { repeating = true })
        hl.bind("L", hl.dsp.window.resize({ x =  30, y =   0, relative = true }), { repeating = true })
        hl.bind("K", hl.dsp.window.resize({ x =   0, y = -30, relative = true }), { repeating = true })
        hl.bind("J", hl.dsp.window.resize({ x =   0, y =  30, relative = true }), { repeating = true })

        hl.bind("escape", hl.dsp.submap("reset"))
        hl.bind("Q",      hl.dsp.submap("reset"))
    end)

    hl.bind("catchall", hl.dsp.submap("reset"))
end)


-- workspaces

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })


-- media

hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("volume down"), { repeating = true, locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("volume up"),   { repeating = true, locked = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("volume mute"), { locked = true })
hl.bind("XF86AudioStop",        hl.dsp.exec_cmd("volume mute"), { locked = true })

hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightness up"),   { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightness down"), { repeating = true, locked = true })


-- misc

hl.bind(ctrlShift .. " + L", hl.dsp.exec_cmd("hyprlock"))

hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/nightlight-toggle.sh"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("waypaper --random"))


-- screenshots

hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("hyprshot -z -m region --clipboard-only"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m output --clipboard-only"))
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd("hyprshot -z -m region --raw | satty -f -"))
hl.bind(mainMod .. " + CTRL + S", hl.dsp.global("com.t3tools.T3Code:capture-window"))

hl.bind("Print",         hl.dsp.exec_cmd("hyprshot -m output -o ~/Pictures/Screenshots"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("hyprshot -z -m region -o ~/Pictures/Screenshots"))

-- ocr
hl.bind(mainMod .. " + SHIFT + O",
    hl.dsp.exec_cmd("hyprshot -z -m region --raw | tesseract stdin stdout -l eng | wl-copy"))

hl.bind(mainMod .. " + ALT + B", hl.dsp.exec_cmd("hyprpicker -a"))

hl.bind(mainMod .. " + V",     hl.dsp.exec_cmd("vicinae vicinae://launch/clipboard/history"))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(menu))

-- dictation
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd("handy --toggle-transcription"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("handy --toggle-post-process"))
hl.bind(mainMod .. " + Escape",    hl.dsp.exec_cmd("handy --cancel"))
