#!/usr/bin/env bash
# Instalador de dotfiles (rice Glyph) — copia las configuraciones a tu $HOME.
#
# Uso:
#   ./install.sh              copia todo (pide confirmación si existe algo)
#   ./install.sh --dry-run    muestra qué haría, sin tocar nada
#   ./install.sh --force      sobrescribe sin preguntar
#
# No instala paquetes: eso va aparte (ver README-ES.md).

set -euo pipefail

DRY=0
FORCE=0
for a in "$@"; do
    case "$a" in
        --dry-run) DRY=1 ;;
        --force)   FORCE=1 ;;
        -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
        *) echo "Opción desconocida: $a" >&2; exit 1 ;;
    esac
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
GLYPH_CFG="$HOME/.local/share/glyph/config"
FONTS="$HOME/.local/share/fonts/glyph"

ok=0; skipped=0

copy_dir() {
    local src="$1" dst="$2"
    if [ ! -d "$src" ]; then return 0; fi
    if [ "$DRY" = 1 ]; then
        echo "[dry] $src -> $dst/"
        return 0
    fi
    if [ -d "$dst" ] && [ "$FORCE" = 0 ]; then
        printf "%s ya existe. ¿Sobrescribir? [s/N] " "$dst"
        read -r ans
        case "$ans" in
            s|S|si|sí|y|Y) ;;
            *) echo "  omitido"; skipped=$((skipped+1)); return 0 ;;
        esac
    fi
    mkdir -p "$dst"
    cp -r "$src"/. "$dst"/
    echo "  ok  $dst"
    ok=$((ok+1))
}

copy_file() {
    local src="$1" dst="$2"
    if [ ! -f "$src" ]; then return 0; fi
    if [ "$DRY" = 1 ]; then
        echo "[dry] $src -> $dst"
        return 0
    fi
    if [ -e "$dst" ] && [ "$FORCE" = 0 ]; then
        printf "%s ya existe. ¿Sobrescribir? [s/N] " "$dst"
        read -r ans
        case "$ans" in
            s|S|si|sí|y|Y) ;;
            *) echo "  omitido"; skipped=$((skipped+1)); return 0 ;;
        esac
    fi
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    echo "  ok  $dst"
    ok=$((ok+1))
}

echo "== Configuraciones (-> $CFG) =="
for d in hypr fish alacritty fastfetch cava btop rofi mako matugen spicetify demonshot quickshell; do
    copy_dir "$ROOT/$d" "$CFG/$d"
done

echo
echo "== Rice Glyph (-> $GLYPH_CFG) =="
copy_dir "$ROOT/glyph" "$GLYPH_CFG"

echo
echo "== Fuentes (-> $FONTS) =="
copy_dir "$ROOT/glyph/fonts" "$FONTS"

echo
echo "== Firefox =="
# ff-theme.css y userChrome.css: se copian a un perfil de Firefox si existe
FF_PROFILE="$(ls -d "$CFG"/mozilla/firefox/*.default-release 2>/dev/null | head -1 || true)"
if [ -n "$FF_PROFILE" ]; then
    copy_dir "$ROOT/firefox" "$FF_PROFILE/chrome"
else
    echo "  (no encontré perfil de Firefox; copia firefox/*.css a mano)"
fi

echo
[ "$DRY" = 0 ] && [ -d "$HOME/.local/share/fonts" ] && fc-cache -f >/dev/null 2>&1 || true

echo "Listo: $ok copiados, $skipped omitidos."
echo "Reloguea en Hyprland para que tome los cambios."
