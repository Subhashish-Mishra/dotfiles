#!/usr/bin/env bash
# Start the chosen bar: waybar or quickshell (choice stored in ~/.config/sway/bar-choice).
choice=$(cat ~/.config/sway/bar-choice 2>/dev/null); choice=${choice:-waybar}
[ "$choice" != quickshell ] && qs kill -c sway-shell >/dev/null 2>&1
pkill -x waybar; pkill -f 'waybar/scripts/media.sh'; sleep 0.3
[ "$choice" = quickshell ] || true
if [ "$choice" = quickshell ] && command -v qs >/dev/null; then
    qs kill -c sway-shell >/dev/null 2>&1; sleep 0.3
    exec qs -c sway-shell -d
else
    exec waybar
fi
