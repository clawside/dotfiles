# --- Prompt Glyph: hecho a mano, sin dependencias ---
# Paleta de ~/.local/share/glyph/config/quickshell/glyph/rice.json
# bg #000000 · surface #0E0E0E · line #2A2A2A · fg #F2F2F2 · dim #8C8C8C · accent #D71921

function _glyph_git
    command -v git >/dev/null 2>&1; or return
    set -l br (command git -C (pwd) symbolic-ref --short HEAD 2>/dev/null; or command git -C (pwd) rev-parse --short HEAD 2>/dev/null)
    or return
    set -l st (command git -C (pwd) status --porcelain 2>/dev/null)
    set -l dirty ""
    if test -n "$st"
        set dirty " *"
    end
    echo -n "$br$dirty"
end

function fish_prompt
    set -l last $status

    # Linea 1: directorio + git + hora
    set -l dir (prompt_pwd 2>/dev/null)
    test -z "$dir"; and set dir (pwd)
    set -l h (date +%H:%M)
    set -l br (_glyph_git)
    set -l cols (tput cols 2>/dev/null | string trim)
    if test -z "$cols"
        set cols 80
    end

    set -l w (string length -- "$dir")
    set -l w2 (string length -- "$br")
    set -l w3 (string length -- "$h")
    set -l pad (math "max(0, $cols - $w - $w2 - $w3 - 8)")

    # ╭─ dir  [git]  .....  hora
    printf '\e[38;2;42;42;42m╭─ \e[38;2;242;242;242m%s' "$dir"
    if test -n "$br"
        printf ' \e[38;2;140;140;140m%s' "$br"
    end
    if test $pad -gt 0
        printf '%*s' $pad ' '
    end
    printf ' \e[38;2;42;42;42m%s\e[0m\n' "$h"

    # Linea 2: ❯ en el acento rojo (rojo claro si fallo)
    if test $last -ne 0
        printf '\e[38;2;42;42;42m╰─ \e[38;2;255;90;90m❯ \e[0m'
    else
        printf '\e[38;2;42;42;42m╰─ \e[38;2;255;77;77m❯ \e[0m'
    end
end
