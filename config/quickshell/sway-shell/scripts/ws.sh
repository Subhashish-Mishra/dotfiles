#!/usr/bin/env bash
# Streams per-monitor workspace + window-title state as JSON (one line per sway event).
emit() {
  jq -nc --argjson ws "$(swaymsg -t get_workspaces -r)" --argjson tree "$(swaymsg -t get_tree -r)" '
    def leaf: . as $n | if ($n.focus|length) > 0
        then (($n.nodes + $n.floating_nodes) | map(select(.id == $n.focus[0])) | .[0] | leaf) else $n end;
    ([$tree | .. | objects | select(.type? == "workspace")
       | select((.nodes|length) + (.floating_nodes|length) > 0) | .name]) as $occ
    | def mon($out; $from):
        { ws: [range($from; $from + 10) | . as $n | ($n|tostring) as $name
              | ($ws | map(select(.name == $name)) | .[0]) as $w
              | { n: $n, label: (($n - 1) % 10 + 1 | tostring),
                  cls: ([ (if $w.focused then "focused" elif $w.visible then "visible" else "idle" end),
                          (if ($occ | index($name)) then "occ" else "empty" end),
                          (if $w.urgent then "urgent" else empty end) ] | join(" ")) }],
          title: ( ($ws | map(select(.output == $out and .visible)) | .[0].name) as $cur
                   | if $cur == null then "" else
                       ([$tree | .. | objects | select(.type? == "workspace" and .name == $cur)] | .[0] | leaf
                        | if (.pid != null) then .name else "" end) end ) };
      { "DP-1": mon("DP-1"; 1), "DP-2": mon("DP-2"; 11), "HDMI-A-1": mon("HDMI-A-1"; 21) }'
}
PARENT=$PPID
emit
# stop when quickshell goes away (otherwise orphaned copies pile up and each re-queries sway on every event)
swaymsg -t subscribe -m '["workspace","window"]' | while read -r _; do kill -0 "$PARENT" 2>/dev/null || exit 0; emit; done
