#!/bin/sh
# Start optional helpers if they are installed and not already running.
# link first so apps started below pick up the sway-only GTK css
~/.config/sway/scripts/gtk-css.sh &
run() { command -v "$1" >/dev/null 2>&1 && ! pgrep -x "$1" >/dev/null && "$@" & }

playerctld daemon 2>/dev/null
run mako
run nm-applet --indicator
run blueman-applet
if command -v wl-paste >/dev/null && command -v cliphist >/dev/null; then
    pgrep -f 'wl-paste --watch cliphist' >/dev/null || {
        wl-paste --type text  --watch cliphist store &
        wl-paste --type image --watch cliphist store &
    }
fi
for agent in /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 /usr/libexec/polkit-gnome-authentication-agent-1 /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 /usr/libexec/hyprpolkitagent /usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1; do
    [ -x "$agent" ] && { pgrep -f "$agent" >/dev/null || "$agent" & break; }
done
pgrep -f 'kitty --class dropdown' >/dev/null || kitty --class dropdown &

# Initial workspace on every monitor; finish on DP-1 so Super is "home"
sleep 1
swaymsg 'workspace number 21; workspace number 11; workspace number 1'
~/.config/sway/scripts/layout-mode.sh restore    # reapply Game layout if that was the last choice
wait
