#!/usr/bin/env bash
# Save / restore / close the windows of the running sway session.
#   save     snapshot open windows to ~/.local/state/sway/session.json (powermenu.sh calls this before logout/reboot/shutdown)
#   restore  relaunch what the snapshot has and is not already open, each on its saved workspace (Mod+Shift+T)
#   close    confirm, snapshot, then close every window (Mod+Shift+Alt+T)
#   list     print what would be saved (dry run)
# Restore is idempotent: windows that are already open (same app, same count) are not launched again.
# Denied apps (games, wine/proton, steam, the dropdown terminal) are never saved, restored or closed.

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/sway"
FILE="$STATE_DIR/session.json"

# matched (lowercase) against "<app_id or x11:class> <argv0>"
DENY='(^|[^a-z0-9])(steam|steamwebhelper|wine|wine64|wine-preloader|proton|pressure-vessel|lutris|heroic|bottles|gamescope|dropdown)([^a-z0-9]|$)|steam_app_|\.exe( |$)'
# terminals: relaunch in the working directory of their shell
TERMS='^(kitty|foot|footclient|alacritty|org\.wezfurlong\.wezterm|x11:xterm)( |$)'

note() { echo "session: $*" >&2; command -v notify-send >/dev/null && notify-send -a session "$*"; }

# One JSON object per window outside the scratchpad: {id, ws, floating, key, pid, name}
windows() {
    swaymsg -t get_tree | jq -c '
        def leaves: if ((.nodes|length)==0 and (.floating_nodes|length)==0) then . else (.nodes[], .floating_nodes[]) | leaves end;
        .nodes[] | select(.type=="output") | .nodes[]
        | select(.type=="workspace" and .name!="__i3_scratch")
        | .name as $ws | leaves
        | select((.type=="con" or .type=="floating_con") and .pid != null)
        | ((.app_id // "") as $a | if $a != "" then $a else "x11:" + (.window_properties.class // "") end) as $key
        | {id, ws: $ws, floating: (.type=="floating_con"), key: $key, pid, name}'
}

# windows() + how to relaunch them ({cmd, cwd}), minus the deny-list
collect() {
    local w pid key cmd exe cwd child
    windows | while IFS= read -r w; do
        pid=$(jq -r .pid <<<"$w"); key=$(jq -r .key <<<"$w")
        [ -r "/proc/$pid/cmdline" ] || continue
        cmd=$(jq -Rs 'split("\u0000")[:-1]' < "/proc/$pid/cmdline")
        [ "$cmd" != "[]" ] || continue
        exe=$(jq -r '.[0]' <<<"$cmd")
        [[ "${key,,} ${exe,,}" =~ $DENY ]] && continue
        cwd=$HOME
        if [[ "${key,,} " =~ $TERMS ]]; then
            # first child that is not a kitten helper = the shell (single-instance kitty shares one pid, so this is its first window)
            child=$(pgrep -P "$pid" -a | grep -v 'kitten' | head -1 | cut -d' ' -f1)
            cwd=$(readlink -f "/proc/${child:-$pid}/cwd" 2>/dev/null || echo "$HOME")
        fi
        jq -c --argjson cmd "$cmd" --arg cwd "$cwd" '. + {cmd: $cmd, cwd: $cwd}' <<<"$w"
    done
}

save() {
    mkdir -p "$STATE_DIR"
    local json; json=$(collect | jq -s .)
    # never replace a good snapshot with an empty one (e.g. logout after everything was closed)
    [ "$(jq length <<<"$json")" -gt 0 ] || { echo "session: nothing to save, keeping the old snapshot" >&2; return 0; }
    [ -f "$FILE" ] && cp "$FILE" "$STATE_DIR/session.prev.json"
    printf '%s\n' "$json" > "$FILE.tmp" && mv "$FILE.tmp" "$FILE"
}

restore() {
    exec 9>"${XDG_RUNTIME_DIR:-/tmp}/sway-session-restore.lock"
    flock -n 9 || { note "restore already running"; return 0; }
    [ -s "$FILE" ] || { note "no saved session"; return 1; }

    local orig n i j k t key ws id fl floating found line cwd baseline
    local -a open unmatched pending left argv
    local -A placed
    orig=$(swaymsg -t get_workspaces -r | jq -r '.[] | select(.focused) | .name')
    n=$(jq length "$FILE")

    # Which saved windows are already open? Same app on the same workspace first, then same app anywhere.
    mapfile -t open < <(windows | jq -r '[.key, .ws] | @tsv')
    unmatched=(); pending=()
    for ((i = 0; i < n; i++)); do
        line=$(jq -r ".[$i] | [.key, .ws] | @tsv" "$FILE"); found=-1
        for j in "${!open[@]}"; do [[ "${open[j]}" == "$line" ]] && { found=$j; break; }; done
        if ((found >= 0)); then unset 'open[found]'; else unmatched+=("$i"); fi
    done
    for i in "${unmatched[@]}"; do
        key=$(jq -r ".[$i].key" "$FILE"); found=-1
        for j in "${!open[@]}"; do [[ "${open[j]%%$'\t'*}" == "$key" ]] && { found=$j; break; }; done
        if ((found >= 0)); then unset 'open[found]'; else pending+=("$i"); fi
    done

    if [ -n "${DRY:-}" ]; then
        for i in "${pending[@]}"; do jq -r ".[$i] | \"would launch: \(.key) on \(.ws) floating=\(.floating) cwd=\(.cwd) cmd=\(.cmd|join(\" \"))\"" "$FILE"; done
        echo "session: ${#pending[@]} of $n would be launched"; return 0
    fi
    [ ${#pending[@]} -gt 0 ] || { note "everything is already open"; return 0; }

    baseline=$(windows | jq -r .id)
    for i in "${pending[@]}"; do
        mapfile -d '' -t argv < <(jq -j ".[$i].cmd[] | ., \"\\u0000\"" "$FILE")
        cwd=$(jq -r ".[$i].cwd" "$FILE")
        setsid -f sh -c 'cd "$1" 2>/dev/null || cd; shift; exec "$@"' sh "$cwd" "${argv[@]}" >/dev/null 2>&1 9>&-   # 9>&-: children must not inherit the lock
        sleep 0.2
    done

    # Windows appear on whatever workspace is focused; move each new one to its saved workspace by app (up to 30s).
    left=("${pending[@]}")
    for ((t = 0; t < 60 && ${#left[@]} > 0; t++)); do
        sleep 0.5
        while IFS=$'\t' read -r id key floating; do
            [[ -n "${placed[$id]:-}" ]] && continue
            grep -qx "$id" <<<"$baseline" && continue
            for k in "${!left[@]}"; do
                i=${left[k]}
                [ "$(jq -r ".[$i].key" "$FILE")" = "$key" ] || continue
                ws=$(jq -r ".[$i].ws" "$FILE"); fl=$(jq -r ".[$i].floating" "$FILE")
                swaymsg "[con_id=$id] move container to workspace \"$ws\"" >/dev/null
                [ "$fl" = true ] && [ "$floating" != true ] && swaymsg "[con_id=$id] floating enable" >/dev/null
                placed[$id]=1; unset 'left[k]'; break
            done
        done < <(windows | jq -r '[.id, .key, .floating] | @tsv')
    done
    # back to where we started (only if focus moved: workspace_auto_back_and_forth would bounce us away otherwise)
    [ "$(swaymsg -t get_workspaces -r | jq -r '.[] | select(.focused) | .name')" = "$orig" ] || swaymsg "workspace \"$orig\"" >/dev/null
    note "restored $((${#pending[@]} - ${#left[@]})) of ${#pending[@]} windows"
}

close() {
    local ans id n rows; local -a ids
    rows=$(collect | jq -r '"\(.ws)\t\(.key)\t\(.name // "" | gsub("[\n\t]"; " ") | .[0:60])\t\(.id)"')
    [ -n "$rows" ] || { note "no windows to close"; return 0; }
    mapfile -t ids < <(cut -f4 <<<"$rows")
    n=${#ids[@]}
    # first two lines are the choice, the rest just show what will be closed (picking one of them cancels)
    ans=$({ printf 'No\nYes, close all %s windows\n' "$n"
            awk -F'\t' '{printf "  [%s] %s  -  %s\n", $1, $2, $3}' <<<"$rows"; } \
          | fuzzel --dmenu --prompt 'Close all? ' --lines "$((n + 2 > 16 ? 16 : n + 2))" --width 70)
    [[ "$ans" == Yes* ]] || return 0
    save
    for id in "${ids[@]}"; do swaymsg "[con_id=$id] kill" >/dev/null; done
}

case "${1:-}" in
    save)    save ;;
    restore) restore ;;
    close)   close ;;
    list)    collect | jq -c . ;;
    *)       echo "usage: ${0##*/} save|restore|close|list" >&2; exit 2 ;;
esac
