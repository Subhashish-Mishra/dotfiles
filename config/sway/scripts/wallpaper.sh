#!/usr/bin/env bash
# Per-monitor wallpapers.
#   wallpaper.sh pick                 open the visual picker (thumbnails + preview, per monitor)
#   wallpaper.sh random [output|all]  random image for the focused output (default) or all
#   wallpaper.sh set <output|all> <file>
# Each output's choice is stored by repointing ~/.config/sway/wallpaper-<OUTPUT>.png, which is the
# path used by `bg` in config.d/01-outputs.conf, so it survives reloads and restarts.
DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
CFG="$HOME/.config/sway"
OUTS=$(swaymsg -t get_outputs -r | jq -r '.[].name')
focused() { swaymsg -t get_outputs -r | jq -r '.[] | select(.focused) | .name'; }
list() { find -L "$DIR" "$CFG/wallpapers" -maxdepth 2 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | sort; }

set_wp() {   # output file
    local o=$1 f; f=$(readlink -f "$2") || exit 1
    [ -f "$f" ] || exit 1
    local targets=$o; [ "$o" = all ] && targets=$OUTS
    for t in $targets; do
        ln -sfn "$f" "$CFG/wallpaper-$t.png"
        swaymsg "output $t bg \"$f\" fill" >/dev/null
    done
}

case "${1:-pick}" in
    pick)
        qs kill -c wallpaper-picker >/dev/null 2>&1 && exit 0   # toggle
        WP_OUTPUT=$(focused) WP_DIR="$DIR" exec qs -c wallpaper-picker ;;
    random) set_wp "${2:-$(focused)}" "$(list | shuf -n1)" ;;
    set)    set_wp "$2" "$3" ;;
    *)      set_wp "$(focused)" "$1" ;;
esac
