#!/usr/bin/env bash
# Waybar media helper (playerctl / MPRIS: browsers, Spotify, mpv, ...).
#   media.sh bar    long-running: wave animation + title, progress as CSS class pNN
#   media.sh info   one-shot: "Artist — Album  1:23 / 4:05  · player"
#   media.sh icon   one-shot: play/pause glyph for the controls
shopt -u patsub_replacement 2>/dev/null
SEP='§'
esc() { local s=$1; s=${s//\\/\\\\}; s=${s//\"/\\\"}; s=${s//&/&amp;}; s=${s//</&lt;}; s=${s//>/&gt;}; printf '%s' "$s"; }
fmt() { local t=$(( $1 / 1000000 )); printf '%d:%02d' $((t/60)) $((t%60)); }
query() { playerctl metadata --format "{{status}}$SEP{{artist}}$SEP{{title}}$SEP{{album}}$SEP{{mpris:length}}$SEP{{position}}$SEP{{playerName}}" 2>/dev/null; }

STATE=${XDG_RUNTIME_DIR:-/tmp}/waybar-media-expanded
expanded() { [ -f "$STATE" ]; }

case "$1" in
toggle)
    if expanded; then rm -f "$STATE"; else : >"$STATE"; fi
    pkill -RTMIN+8 -x waybar ;;
# (legacy inline controls, unused now that the popup exists)
# controls: shown only while expanded (empty output hides a waybar module)
part)
    expanded || exit 0
    case "$2" in
        prev) echo '󰒮' ;;
        next) echo '󰒭' ;;
        play) "$0" icon ;;
        info) "$0" info ;;
    esac ;;
icon)
    case "$(playerctl status 2>/dev/null)" in
        Playing) echo '󰏤' ;;
        *)       echo '󰐊' ;;
    esac ;;
info)
    IFS=$SEP read -r st artist title album len pos pl <<<"$(query)"
    [ -z "$st" ] && exit 0
    out=$artist; [ -n "$album" ] && out="${out:+$out — }$album"
    [ -z "$out" ] && out=$pl
    [[ $len =~ ^[0-9]+$ && $len -gt 0 ]] && out="$out  $(fmt "${pos:-0}") / $(fmt "$len")"
    printf '%s\n' "$(esc "$out")" ;;
bar)
    # 24 precomputed frames of a travelling sine wave, 10 bars wide
    mapfile -t FRAMES < <(awk 'BEGIN{ split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █",c," "); for(f=0;f<24;f++){s="";
        for(i=0;i<10;i++){v=(sin(6.2832*(i/10 - f/24))+1)/2; v=v*(0.6+0.4*sin(i*1.3+1)); s=s c[int(v*7.99)+1]} print s}}')
    FLAT='▁▁▁▁▁▁▁▁▁▁'
    n=0; st=; title=; artist=; len=0; pos=0; pl=; t0=0
    PARENT=$PPID
    while kill -0 "$PARENT" 2>/dev/null; do     # exit when waybar goes away (no orphaned loops)
        if (( n % 8 == 0 )); then
            IFS=$SEP read -r st artist title album len pos pl <<<"$(query)"
            t0=${EPOCHREALTIME/./}
        fi
        n=$((n+1))
        if [ -z "$st" ]; then
            printf '{"text":"󰝚  nothing playing","class":["none"],"tooltip":false}\n'
        else
            [[ $len =~ ^[0-9]+$ ]] || len=0; [[ $pos =~ ^[0-9]+$ ]] || pos=0
            cur=$pos
            [ "$st" = Playing ] && cur=$(( pos + ${EPOCHREALTIME/./} - t0 ))
            pct=0; (( len > 0 )) && pct=$(( cur * 100 / len )); (( pct > 100 )) && pct=100
            pct=$(( pct / 2 * 2 ))
            name=${title:-$pl}; (( ${#name} > 30 )) && name="${name:0:29}…"
            if [ "$st" = Playing ]; then
                wave=${FRAMES[$(( ${EPOCHREALTIME/./} / 120000 % 24 ))]}; ico='󰎇'; cls=playing
            else
                wave=$FLAT; ico='󰏤'; cls=paused
            fi
            tip=$(esc "${title:-$pl}"); [ -n "$artist$album" ] && tip="$tip\\n$(esc "$artist${album:+ — $album}")"
            printf '{"text":"%s %s  %s","class":["%s","p%d"],"tooltip":"%s"}\n' "$ico" "$wave" "$(esc "$name")" "$cls" "$pct" "$tip"
        fi
        sleep 0.12
    done ;;
esac
