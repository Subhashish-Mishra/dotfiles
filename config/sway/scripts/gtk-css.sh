#!/bin/sh
# Apply the sway-only GTK3 CSS (menus/tooltips) while sway runs; remove it when sway exits,
# so other sessions (GNOME) are untouched.
dst=$HOME/.config/gtk-3.0/gtk.css
ln -sfn "$HOME/.config/sway/gtk/gtk3.css" "$dst"
swaymsg -t subscribe '["shutdown"]' >/dev/null 2>&1
rm -f "$dst"
# hand the desktop theme back to GNOME
gsettings set org.gnome.desktop.interface gtk-theme Yaru-dark 2>/dev/null
