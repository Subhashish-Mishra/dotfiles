#!/bin/sh
cat <<'TXT' | fuzzel --dmenu --prompt 'Keys ' --lines 22 --width 70 >/dev/null
MONITORS     Super=DP-1 (ws 1-10)   Left Alt=HDMI-A-1 (ws 21-30)   Right Alt=DP-2 (ws 11-20)
MOD + 1..0         go to workspace on that mod's monitor
MOD + Shift + 1..0 send window to workspace
MOD + Return       terminal on that monitor      MOD + d  launcher      MOD + e (Alt) files
Alt + grave        focus that monitor            Alt + Left/Right  prev/next workspace there
Alt + Shift+Left/Right  send window to that monitor
Super + Return/d   terminal / launcher           Super+Shift+Return  files
Super + h/j/k/l    focus                         Super+Shift+hjkl    move window
Super + Ctrl + hjkl     focus monitor            Super+Ctrl+Shift+hjkl  window to monitor
Super + Alt + hjkl      move workspace to monitor   Super+Tab  next monitor
Super + f fullscreen    Super+Shift+Space float  Super+u toggle titlebar
Super + b / v      split horiz / vert            Super + s / w / e  stack / tabs / toggle
Super + r          resize mode                   Super + minus  scratchpad
Super + grave      dropdown terminal             Super + c  clipboard history
Super + Shift+s    screenshot region -> clipboard   Print / Super+Print  screenshot to file
Super + Shift+q    close                         Super+Shift+c reload   Super+Shift+e power
Super + Escape     lock                          Super + p  volume mixer
Super + m  media popup    Super + i  network menu   Super + Shift + g  Learn/Game layout
Super + Shift + w  wallpaper picker (per monitor)   Super + Alt + w  random wallpaper (focused monitor)
MOUSE: Super+left-drag move, Super+right-drag resize, Super+scroll workspaces,
       Super+middle float toggle, middle-click titlebar closes, click bar workspaces
TXT
