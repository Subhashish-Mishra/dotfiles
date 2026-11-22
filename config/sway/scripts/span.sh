#!/usr/bin/env bash
# Span the focused window across DP-1 (right 1920px) + DP-2 (full 1920px) = one 3840x1080 surface,
# so a split-screen game's centre line lands exactly on the monitor edge.
#   DP-1 | DP-2      x = DP-2.x - 1920 (640 on DP-1), width 3840, height 1080
#   1920 | 1920
# While spanned, everything else is hidden: HDMI-A-1 is disabled, the left 640px of DP-1 is
# black (an empty workspace with a black bg, no bar) and the window sits on its own workspace.
# Sway cannot crop an output, so the strip is covered rather than truly off.
# Usage: span.sh [on|off|toggle]    (default: toggle, on the focused window)
# Debug: every step is logged to scripts/span.log with a pause (SPAN_STEP_DELAY, default 0) after it.
CFG="$HOME/.config/sway"
STATE="${XDG_RUNTIME_DIR:-/tmp}/sway-span.state"    # "<con_id> <origin workspace> <dp1 workspace>"
LOG="$(dirname "$(readlink -f "$0")")/span.log"      # debug log beside the script (survives a sway crash)
DELAY="${SPAN_STEP_DELAY:-0}"                       # pause after every sway-changing step
W=1920

# step <name> <sway command>: log START, run with a 10s timeout, log DONE+rc, sync, then pause.
# If sway dies, the last START without a DONE in span.log is the step that crashed it.
step() {
    local name=$1; shift
    echo "$(date +%T) START $name: $*" >> "$LOG"; sync
    timeout 10 swaymsg "$*" >/dev/null 2>>"$LOG"; local rc=$?
    echo "$(date +%T) DONE  $name rc=$rc" >> "$LOG"; sync
    snap
    sleep "$DELAY"
}
# snap: where is the spanned window right now (output/workspace/rect) and which workspaces are visible
snap() {
    local out
    out=$(swaymsg -t get_tree -r | jq -rc --argjson id "${ID:-0}" '
        [.nodes[] as $o | $o | (.nodes[]?, .floating_nodes[]?) as $w | $w | select(.type=="workspace") |
         . as $ws | ([..|objects|select(.id? == $id)] | first) as $c | select($c) |
         {out:$o.name, ws:$ws.name, floating:($ws.floating_nodes|map(.id)|index($id) != null), rect:$c.rect}]
        | first // "WINDOW NOT FOUND"' 2>&1)
    echo "$(date +%T)   win=$out vis=$(swaymsg -t get_workspaces -r | jq -rc '[.[]|select(.visible)|"\(.output):\(.name)"]')" >> "$LOG"; sync
}
note() { echo "$(date +%T) $*" >> "$LOG"; sync; }

on() {
    [ -f "$STATE" ] && return
    local x y h id ws dp1ws
    : > "$LOG"; note "=== span on ==="
    read -r x y h < <(swaymsg -t get_outputs -r | jq -r --argjson w "$W" \
        '.[] | select(.name=="DP-2" and .active) | .rect | "\(.x - $w) \(.y) \(.height)"')
    [ -n "$x" ] || { note "ABORT DP-2 not found/enabled"; echo "DP-2 not found/enabled" >&2; exit 1; }
    id=$(swaymsg -t get_tree -r | jq -r '.. | objects | select(.focused? == true) | .id' | head -1)
    ws=$(swaymsg -t get_workspaces -r | jq -r '.[] | select(.focused) | .name')
    dp1ws=$(swaymsg -t get_workspaces -r | jq -r '.[] | select(.output=="DP-1" and .visible) | .name')
    note "info id=$id ws=$ws dp1ws=$dp1ws x=$x y=$y h=$h"
    echo "$id ${ws} ${dp1ws}" > "$STATE"; ID=$id; snap

    step hdmi-disable   "output HDMI-A-1 disable"
    note "bar kill"; qs kill -c sway-shell >/dev/null 2>&1; pkill -x waybar
    step dp1-black-bg   "output DP-1 bg #000000 solid_color"
    step to-span-ws     "[con_id=$id] move container to workspace span"
    step show-span-ws   "workspace span"
    step ws-to-dp2      "move workspace to output DP-2"
    step float          "[con_id=$id] floating enable; border none"
    step resize         "[con_id=$id] resize set $((W*2)) $h"
    step position       "[con_id=$id] move absolute position $x $y"
    step dp1-cover-ws   "focus output DP-1; workspace span-cover"
    step refocus        "focus output DP-2; [con_id=$id] focus"
    note "=== span on complete ==="
}

off() {
    [ -f "$STATE" ] || return
    read -r id ws dp1ws < "$STATE"; rm -f "$STATE"; ID=$id
    : > "$LOG"; note "=== span off === id=$id ws=$ws dp1ws=$dp1ws"
    step unfloat        "[con_id=$id] floating disable; border normal 2"
    step back-to-ws     "[con_id=$id] move container to workspace \"$ws\""
    step dp1-wallpaper  "output DP-1 bg $CFG/wallpaper-DP-1.png fill #11111b"
    if [ "$(cat "$CFG/layout-mode" 2>/dev/null)" != game ]; then
        note "layout-mode learn (HDMI back)"; "$CFG/scripts/layout-mode.sh" learn; note "layout-mode done"; sleep "$DELAY"
    fi
    step restore-ws     "workspace \"$dp1ws\"; workspace \"$ws\""
    note "bar start"; setsid -f "$CFG/scripts/bar.sh" 9>&- >/dev/null 2>&1
    note "=== span off complete ==="
}

# one run at a time: a second key press mid-run (it takes ~100s) must not toggle "off" concurrently
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/sway-span.lock"
flock -n 9 || { note "IGNORED $* (already running)"; exit 0; }

case "${1:-toggle}" in
    on)  on ;;
    off) off ;;
    toggle) if [ -f "$STATE" ]; then off; else on; fi ;;
esac
