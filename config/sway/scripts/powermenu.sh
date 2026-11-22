#!/bin/sh
choice=$(printf '  Lock\n  Logout\n  Suspend\n  Reboot\n  Shutdown\n  Cancel' | fuzzel --dmenu --prompt 'Power ' --lines 6 --width 22)
case "$choice" in
    *Lock)     ~/.config/sway/scripts/lock.sh ;;
    *Logout)   ~/.config/sway/scripts/session.sh save; swaymsg exit ;;
    *Suspend)  systemctl suspend ;;
    *Reboot)   ~/.config/sway/scripts/session.sh save; systemctl reboot ;;
    *Shutdown) ~/.config/sway/scripts/session.sh save; systemctl poweroff ;;
esac
