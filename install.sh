#!/usr/bin/env bash
# Symlink every config dir into ~/.config (existing dirs are moved to <dir>.pre-dotfiles).
set -e
here=$(cd "$(dirname "$0")" && pwd)
for d in "$here"/config/*/; do
  n=$(basename "$d"); t="$HOME/.config/$n"
  if [ -e "$t" ] && [ ! -L "$t" ]; then mv "$t" "$t.pre-dotfiles"; fi
  ln -sfn "${d%/}" "$t"; echo "linked $t"
done
# per-monitor wallpapers fall back to the bundled default
for o in DP-1 DP-2 HDMI-A-1; do
  ln -sfn "$HOME/.config/sway/wallpapers/default.png" "$HOME/.config/sway/wallpaper-$o.png"
done
echo quickshell > "$HOME/.config/sway/bar-choice"; echo learn > "$HOME/.config/sway/layout-mode"
# GNOME-only autostart entry
mkdir -p "$HOME/.config/autostart"
ln -sfn "$here/autostart/gnome-yaru-dark.desktop" "$HOME/.config/autostart/gnome-yaru-dark.desktop"
