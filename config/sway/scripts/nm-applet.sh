#!/bin/sh
# Run nm-applet with the styled GTK3 css only for itself: a private XDG_CONFIG_HOME that mirrors
# ~/.config (symlinks) except gtk-3.0, which gets the sway css. Other GTK apps keep the default look.
pgrep -x nm-applet >/dev/null && exit 0
cfg=${XDG_RUNTIME_DIR:-/tmp}/nm-applet-cfg
rm -rf "$cfg"; mkdir -p "$cfg/gtk-3.0"
for e in "$HOME"/.config/* "$HOME"/.config/.[!.]*; do
    [ -e "$e" ] || continue
    [ "$(basename "$e")" = gtk-3.0 ] || ln -s "$e" "$cfg/$(basename "$e")"
done
[ -f "$HOME/.config/gtk-3.0/settings.ini" ] && ln -s "$HOME/.config/gtk-3.0/settings.ini" "$cfg/gtk-3.0/settings.ini"
ln -s "$HOME/.config/sway/gtk/gtk3.css" "$cfg/gtk-3.0/gtk.css"
XDG_CONFIG_HOME=$cfg exec nm-applet --indicator
