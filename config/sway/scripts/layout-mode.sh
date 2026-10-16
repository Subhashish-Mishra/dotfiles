#!/usr/bin/env bash
# Monitor layout modes (stored in ~/.config/sway/layout-mode):
#   learn  all three monitors (DP-1, DP-2, HDMI-A-1)
#   game   DP-1 only; the other two are disabled and their workspaces move to DP-1
# Usage: layout-mode.sh learn|game|toggle|status|restore
FILE="$HOME/.config/sway/layout-mode"
cur() { [ "$(cat "$FILE" 2>/dev/null)" = game ] && echo game || echo learn; }
focused_ws() { swaymsg -t get_workspaces -r | jq -r '.[] | select(.focused) | .name'; }

learn() {
    local keep; keep=$(focused_ws)
    swaymsg 'output DP-2 enable; output HDMI-A-1 enable' >/dev/null
    sleep 1
    # put workspaces back on the monitor they belong to (11-20 -> DP-2, 21-30 -> HDMI-A-1)
    swaymsg -t get_workspaces -r | jq -r '.[] | select(.num >= 11) | "\(.num) \(.output)"' | while read -r n o; do
        want=DP-2; [ "$n" -ge 21 ] && want=HDMI-A-1
        [ "$o" = "$want" ] || swaymsg "workspace number $n; move workspace to output $want" >/dev/null
    done
    swaymsg "workspace number 21; workspace number 11" >/dev/null 2>&1
    swaymsg "workspace \"$keep\"" >/dev/null 2>&1
    echo learn > "$FILE"
}
game() {
    swaymsg 'output DP-2 disable; output HDMI-A-1 disable' >/dev/null
    echo game > "$FILE"
}

case "${1:-toggle}" in
    learn) learn ;;
    game)  game ;;
    toggle) if [ "$(cur)" = game ]; then learn; else game; fi ;;
    restore) [ "$(cur)" = game ] && game ;;      # used at startup
    status) cur ;;
esac
