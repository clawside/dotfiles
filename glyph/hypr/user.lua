-- kitty: config propia (~/.config/kitty) que hereda la de Glyph y encima aplica la paleta de matugen
hl.env("KITTY_CONFIG_DIRECTORY", os.getenv("HOME") .. "/.config/kitty")

-- Spanish (Latin American) keyboard, like the Mahoraga session
hl.config({ input = { kb_layout = "latam", kb_options = "" } })

-- Weather location fixed to Caracas: IP lookup reports the VPN exit instead
hl.env("DEMONSHOT_LATLON", "10.49,-66.88")

-- Obsidian: Super+O
hl.bind("SUPER + O", hl.dsp.exec_cmd("flatpak run md.obsidian.Obsidian"))

-- VA-API en NVIDIA (Firefox y video en general)
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

-- Navegador: Super+W abre Firefox (sobreescribe el bind del rice que apuntaba a Chrome)
hl.bind("SUPER + W", hl.dsp.exec_cmd("firefox"))

-- Atajos de las apps que mas abro (segun el launcher)
hl.bind("SUPER + C", hl.dsp.exec_cmd("flatpak run com.rtosta.zapzap"))          -- WhatsApp
hl.bind("SUPER + G", hl.dsp.exec_cmd("flatpak run com.spotify.Client"))         -- Spotify
hl.bind("SUPER + T", hl.dsp.exec_cmd("Telegram"))                               -- Telegram
hl.bind("SUPER + B", hl.dsp.exec_cmd("flatpak run com.bitwarden.desktop"))      -- Bitwarden

-- Explorador de archivos: Super+E abre Nautilus (antes Thunar)
hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus --new-window"))

-- libadwaita (Nautilus y apps GNOME) ignora ~/.config/gtk-4.0/gtk.css salvo
-- que GTK_THEME apunte a un tema. Con esto la sidebar de Nautilus usa el oscuro.
hl.env("GTK_THEME", "Graphite-Dark")
hl.env("ADW_DEBUG_COLOR_SCHEME", "prefer-dark")
