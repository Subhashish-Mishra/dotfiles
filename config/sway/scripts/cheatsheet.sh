#!/bin/sh
# One binding per line so fuzzel never truncates; type to filter, Esc to close.
FONT_SIZE=14
cat <<'TXT' | fuzzel --dmenu --font "FiraCode Nerd Font Mono:size=$FONT_SIZE" --prompt 'Keys ' --lines 35 --width 84 --dpi-aware=no >/dev/null
── MONITORS ──
Super            DP-1 (ws 1-10)
Left Alt         HDMI-A-1 (ws 21-30)
Right Alt        DP-2 (ws 11-20)
── MOD = Super / Left Alt / Right Alt ──
MOD + 1..0             go to workspace on that monitor
MOD + Shift + 1..0     send window to workspace
MOD + Return           terminal on that monitor
MOD + d                launcher
MOD + e (Alt)          files
Alt + grave            focus that monitor
Alt + Left/Right       prev/next workspace there
Alt + Shift+Left/Right send window to that monitor
── SUPER: WINDOWS ──
Super + h/j/k/l              focus
Super + Shift + hjkl         move window
Super + Shift + q            close
Super + f                    fullscreen
Super + Shift + Space        float toggle
Super + u                    toggle titlebar
Super + b / v                split horiz / vert
Super + s / w / e            stack / tabs / toggle split
Super + r                    resize mode
Super + minus                scratchpad
── SUPER: MONITORS / WORKSPACES ──
Super + Ctrl + hjkl          focus monitor
Super + Ctrl + Shift + hjkl  window to monitor
Super + Alt + hjkl           move workspace to monitor
Super + Tab                  next monitor
Super + Shift + g            Learn/Game layout
── SUPER: APPS ──
Super + Shift + Return       files
Super + grave                dropdown terminal
Super + c                    clipboard history
Super + p                    volume mixer
Super + m                    media popup
Super + i                    network menu
── WALLPAPER ──
Super + Shift + w            wallpaper picker (per monitor)
Super + Alt + w              random wallpaper (focused monitor)
── SCREENSHOT ──
Super + Shift + s            region -> clipboard
Print / Super + Print        screenshot to file
── SESSION ──
Super + Escape               lock
Super + Shift + c            reload config
Super + Shift + e            power menu
── MOUSE ──
Super + left-drag            move window
Super + right-drag           resize window
Super + scroll               switch workspaces
Super + middle-click         float toggle
Middle-click titlebar        close
Click bar workspaces         switch workspace
TXT
