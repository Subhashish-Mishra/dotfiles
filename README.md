# Sway / SwayFX desktop

Three-monitor SwayFX setup (DP-1 | DP-2, HDMI-A-1 below) with a Catppuccin-style palette, a custom Quickshell bar,
media popup, cava visualiser, lock screen and wallpaper picker. Waybar is kept as an alternative (`Super+Shift+b` toggles).

## Layout

| Path | What |
|------|------|
| `config/sway/config` + `config.d/*.conf` | Split sway config: variables, outputs, input, appearance, windows, per-modifier keymaps, mouse, media, modes, bar, autostart |
| `config/sway/scripts/` | Helpers: `start.sh` (autostart), `bar.sh`/`bar-switch.sh`, `lock.sh`, `powermenu.sh`, `wallpaper.sh`, `session.sh` (save/restore windows), `layout-mode.sh` (Learn/Game), `cheatsheet.sh`, `span.sh`, `nm-applet.sh` |
| `config/quickshell/` | `sway-shell` (bar, media popup, tray, net/storage pills, cava), `lockscreen`, `wallpaper-picker` |
| `config/waybar` | Alternative bar |
| `config/kitty` | Terminal (`theme`, `tabbar`, `border`, `keybinds` includes; Ctrl+Backspace/Delete delete a word) |
| `config/fuzzel`, `mako`, `swaylock` | Launcher, notifications, fallback lock screen |
| `config/gtk-3.0`, `gtk-4.0` | GTK dark theme (Yaru-blue-dark) |
| `config/environment.d` | Makes Qt apps follow the GTK theme (`QT_QPA_PLATFORMTHEME=gtk3`) |
| `autostart/` | GNOME-only autostart entry for the dark theme |

## Usage notes

- Modifiers: Super → DP-1, Right Alt → DP-2, Left Alt → HDMI-A-1. `Super+/` shows the full key cheatsheet.
- `Super+Shift+g` switches Learn/Game layout; `Super+Shift+b` switches bar; `Super+grave` (backtick) toggles the dropdown kitty.
- Idle: lock after 10 min, screens off 15 s after locking (and after 15 min regardless). Nothing suspends the machine.
- Wallpapers are read from `~/Pictures/Wallpapers` (a default is bundled); screenshots go to `~/Pictures/Screenshots`.
- Monitor names (`DP-1`, `DP-2`, `HDMI-A-1`) are set in `config/sway/config.d/00-variables.conf`; change them for your hardware.

## Dependencies

Required: `swayfx`, `quickshell`, `kitty`, `fuzzel`, `mako`, `swaybg`, `swayidle`, `swaylock`, `cava`, `jq`,
`playerctl`, `wl-clipboard`, `cliphist`, `grim`, `slurp`, `nautilus`, `pavucontrol`, `wireplumber` (`wpctl`),
`libnotify` (`notify-send`), `nm-applet`, `blueman`, a polkit agent (`polkit-gnome`), `Xwayland`, `htop`,
`udisks2`, the Yaru GTK theme, and the FiraCode and CaskaydiaCove Nerd Fonts.
Optional: `waybar` (alternative bar), `nm-connection-editor`, `firefox`.
Helpers that are missing are skipped quietly at startup.

### Arch Linux

```sh
sudo pacman -S --needed sway swaybg swayidle swaylock kitty fuzzel mako cava jq playerctl \
    wl-clipboard grim slurp nautilus pavucontrol wireplumber libnotify network-manager-applet \
    blueman polkit-gnome xorg-xwayland htop udisks2 glib2 qt5-base qt6-base waybar \
    ttf-firacode-nerd ttf-cascadia-code-nerd

# AUR (use yay/paru): SwayFX replaces sway; quickshell, cliphist and Yaru may already be in the official repos
yay -S --needed swayfx quickshell cliphist yaru-gtk-theme
```

`swayfx` conflicts with `sway`; if pacman asks, let it replace it (or skip installing `sway` above).
Qt's `gtk3` platform theme ships with `qt5-base`/`qt6-base` on Arch.

### Ubuntu (24.04+)

```sh
sudo apt update
sudo apt install -y swaybg swayidle swaylock kitty fuzzel mako-notifier cava jq playerctl \
    wl-clipboard grim slurp nautilus pavucontrol wireplumber libnotify-bin network-manager-gnome \
    blueman policykit-1-gnome xwayland htop udisks2 libglib2.0-bin waybar \
    yaru-theme-gtk yaru-theme-icon qt5-gtk-platformtheme qt6-gtk-platformtheme fonts-firacode
```

Not in Ubuntu's repositories, so install these separately:

- **SwayFX**: build from source (<https://github.com/WillPower3309/swayfx>); install it in place of `sway`.
- **Quickshell**: build from source (<https://quickshell.org>), or use a third-party package.
- **cliphist**: `sudo apt install golang-go && go install go.senan.xyz/cliphist@latest`, then put `~/go/bin` on `PATH`
  (use the `apt` package instead if your release has one).
- **Nerd Fonts**: the config uses `FiraCode Nerd Font Mono` and `CaskaydiaCove Nerd Font Mono`.
  The `fonts-firacode` package above is not enough for the icons.

  ```sh
  mkdir -p ~/.local/share/fonts && cd ~/.local/share/fonts
  for f in FiraCode CascadiaCode; do
      curl -fLO "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$f.tar.xz" && tar xf "$f.tar.xz" && rm "$f.tar.xz"
  done
  fc-cache -f
  ```

Some packages (`cava`, `fuzzel`, `cliphist`) are missing from older Ubuntu releases; build those from source if `apt` cannot find them.

## Install

```sh
git clone <this repo> ~/dotfiles && cd ~/dotfiles
./install.sh
```

`install.sh` symlinks each `config/*` directory into `~/.config` (existing real directories are moved to
`<dir>.pre-dotfiles`), points the per-monitor wallpapers at the bundled default, sets the initial bar (Quickshell) and
layout (Learn), and links the GNOME autostart entry. Then log in to a Sway session, or run `swaymsg reload`.
