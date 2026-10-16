#!/usr/bin/env bash
# "<rx B/s> <tx B/s>" on the default-route interface, measured over 1 s
ifc=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
[ -z "$ifc" ] && { echo "0 0"; exit; }
rd() { echo "$(cat /sys/class/net/$ifc/statistics/rx_bytes) $(cat /sys/class/net/$ifc/statistics/tx_bytes)"; }
read -r a1 b1 < <(rd); sleep 1; read -r a2 b2 < <(rd)
echo "$((a2-a1)) $((b2-b1))"
