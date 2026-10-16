# Sway / SwayFX desktop

Three-monitor SwayFX setup (DP-1 | DP-2, HDMI-A-1 below) with a custom Quickshell bar, media popup, cava visualiser,
lock screen and wallpaper picker; Waybar kept as an alternative (`Super+Shift+b` toggles).

- `config/sway` – split config (`config.d/*.conf`) and helper scripts
- `config/quickshell` – `sway-shell` (bar), `lockscreen`, `wallpaper-picker`
- `config/waybar`, `kitty`, `fuzzel`, `mako`, `swaylock`, `gtk-3.0`, `gtk-4.0`

Modifiers: Super→DP-1, Right Alt→DP-2, Left Alt→HDMI-A-1. `Super+Shift+g` switches Learn/Game layout.

Needs: swayfx, quickshell, cava, swaybg, swayidle, swaylock, waybar, fuzzel, mako, kitty, cliphist, wl-clipboard,
playerctl, slurp, htop, nm-applet, blueman, polkit-gnome. Wallpapers are read from `~/Pictures/Wallpapers`.

Run `./install.sh` to symlink into `~/.config`.
