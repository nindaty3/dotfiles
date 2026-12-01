#!/usr/bin/env bash
set -euo pipefail

WALL_DIR="$HOME/Изображения"
LIGHTDM_WALL="/usr/share/backgrounds/noctalia-wallpaper.jpg"

export WALL_DIR

choice=$(
    find "$WALL_DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        ! -name 'photo_2026-11-02_00-14-55.jpg' \
        -printf '%f\n' | sort | \
    fzf --prompt="Обои > " \
        --header="Enter: применить (Noctalia + Material You + LightDM) | Esc: выход" \
        --preview='kitty +kitten icat --clear --transfer-mode=memory --stdin=no --place="${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES}@0x0" "$WALL_DIR/{}"' \
        --preview-window='right:60%:border-rounded'
) || true

kitty +kitten icat --clear --transfer-mode=memory --stdin=no 2>/dev/null || true

if [[ -n "${choice:-}" && -f "$WALL_DIR/$choice" ]]; then
    noctalia msg wallpaper-set "$WALL_DIR/$choice"
    if [[ -w "$LIGHTDM_WALL" ]]; then
        cp "$WALL_DIR/$choice" "$LIGHTDM_WALL"
        chmod 644 "$LIGHTDM_WALL"
    fi
    notify-send -i preferences-desktop-wallpaper "Обои обновлены" "$choice" 2>/dev/null || true
fi
