#!/bin/sh
# Toggle bars: waybar <-> quickshell. Or pass one: bar-switch.sh waybar|quickshell
f=$HOME/.config/sway/bar-choice
if [ -n "$1" ]; then next=$1; else
    [ "$(cat "$f" 2>/dev/null)" = quickshell ] && next=waybar || next=quickshell
fi
echo "$next" > "$f"
exec "$HOME/.config/sway/scripts/bar.sh"
