#!/bin/sh
choice=$(printf '  Lock\n  Logout\n  Suspend\n  Reboot\n  Shutdown\n  Cancel' | fuzzel --dmenu --prompt 'Power ' --lines 6 --width 22)
case "$choice" in
    *Lock)     ~/.config/sway/scripts/lock.sh ;;
    *Logout)   swaymsg exit ;;
    *Suspend)  systemctl suspend ;;
    *Reboot)   systemctl reboot ;;
    *Shutdown) systemctl poweroff ;;
esac
