-- Hyprland — minimalist "Mahoraga" rice (migrated from hyprland.conf for 0.57+)

-- Auto monitor; adjust if needed (hyprctl monitors)
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- GPU: Intel (card1) first, NVIDIA (card0) as fallback
hl.env("AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card0")
hl.env("XCURSOR_THEME", "Graphite-dark-cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

local terminal = "alacritty"
local menu     = "rofi -show drun"
local files    = "nautilus"
local mod      = "SUPER"

-- Autostart
hl.on("hyprland.start", function()
    -- Start the systemd session so portals come up (screen sharing)
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE XDG_SESSION_TYPE && systemctl --user start hyprland-session.target")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    -- nm-applet desactivado: la barra de Glyph ya trae wifi/bluetooth
    -- hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("wl-paste --watch cliphist store")
end)

-- Palette (from ~/.config/alacritty)
local bg     = "rgb(141619)"
local border = "rgb(3a414b)"
local fg     = "rgb(c8ccd2)"

hl.config({
    general = {
        gaps_in          = 5,
        gaps_out         = 12,
        border_size      = 2,
        col = {
            active_border   = fg,
            inactive_border = border,
        },
        layout           = "dwindle",
        resize_on_border = true,
    },

    decoration = {
        rounding         = 10,
        active_opacity   = 1.0,
        inactive_opacity = 0.92,
        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 3,
            color        = "rgba(00000066)",
        },
        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.1,
        },
    },

    animations = { enabled = true },

    dwindle = { preserve_split = true },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = bg,
    },

    input = {
        kb_layout    = "latam",
        follow_mouse = 1,
        touchpad = {
            natural_scroll = true,
            tap_to_click   = true,
        },
    },
})

hl.curve("suave", { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "suave", style = "popin 85%" })
hl.animation({ leaf = "border",     enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "suave" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "suave", style = "slide" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Blur behind rofi and notifications
hl.layer_rule({ name = "rofi-blur",          match = { namespace = "rofi" },          blur = true, ignore_alpha = 0 })
hl.layer_rule({ name = "notifications-blur", match = { namespace = "notifications" }, blur = true })

hl.window_rule({
    name  = "float-utilities",
    match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol|nm-connection-editor)$" },
    float = true,
})

-- Binds
local bind = hl.bind
local function exec(cmd)
    -- En este build los despachadores exec_cmd pierden su argumento;
    -- una funcion de Lua si funciona.
    return function() hl.exec_cmd(cmd) end
end

bind(mod .. " + Return", exec("alacritty"))
bind(mod .. " + D", function() hl.dispatch(hl.dsp.global("shell:launcher")) end)  -- launcher de Glyph
bind(mod .. " + ALT + C", function() hl.dispatch(hl.dsp.global("shell:control")) end)  -- panel del agente
bind(mod .. " + ALT + D", exec("~/.local/bin/dictado"))  -- dictado por voz
bind(mod .. " + SHIFT + D", exec(menu))  -- rofi, por si acaso
bind(mod .. " + E", exec(files))
bind(mod .. " + Q", hl.dsp.window.close())
bind(mod .. " + F", hl.dsp.window.fullscreen())
bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
bind(mod .. " + P", hl.dsp.window.pseudo())
bind(mod .. " + J", hl.dsp.layout("togglesplit"))
bind(mod .. " + L", exec("hyprlock"))
bind(mod .. " + Escape", exec("qs kill -c power 2>/dev/null || qs -c power"))
bind(mod .. " + SHIFT + E", exec("systemctl --user stop hyprland-session.target; hyprctl dispatch 'hl.dsp.exit()'"))
bind(mod .. " + SHIFT + V", exec("cliphist list | rofi -dmenu -p 'portapapeles' | cliphist decode | wl-copy"))

-- Screenshots (~/.local/bin is not in Hyprland's PATH)
bind("Print",               exec("~/.local/bin/captura area"))
bind(mod .. " + SHIFT + S", exec("~/.local/bin/captura area"))
bind("ALT + Print",         exec("~/.local/bin/captura ventana"))
bind("SHIFT + Print",       exec("~/.local/bin/captura pantalla"))
bind(mod .. " + Print",     exec("~/.local/bin/captura area --editar"))

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind(mod .. " + " .. dir,           hl.dsp.focus({ direction = dir }))
    bind(mod .. " + SHIFT + " .. dir,   hl.dsp.window.move({ direction = dir }))
end

for i = 1, 6 do
    bind(mod .. " + " .. i,             hl.dsp.focus({ workspace = i }))
    bind(mod .. " + SHIFT + " .. i,     hl.dsp.window.move({ workspace = i }))
end
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local held = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume",  exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
bind("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      held)
bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     held)
bind("XF86MonBrightnessUp",   exec("brightnessctl s 5%+"), held)
bind("XF86MonBrightnessDown", exec("brightnessctl s 5%-"), held)
bind("XF86AudioPlay", exec("playerctl play-pause"), { locked = true })
bind("XF86AudioNext", exec("playerctl next"),       { locked = true })
bind("XF86AudioPrev", exec("playerctl previous"),   { locked = true })
