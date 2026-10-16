#!/usr/bin/env bash
# iface|type|connection|ip|ping_ms|ssid_signal
ifc=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
if [ -z "$ifc" ]; then echo "||offline||"; exit; fi
ip4=$(ip -4 -o addr show dev "$ifc" scope global | awk '{print $4}' | cut -d/ -f1 | head -1)
type=$(nmcli -t -f DEVICE,TYPE device 2>/dev/null | awk -F: -v d="$ifc" '$1==d{print $2}')
conn=$(nmcli -t -f DEVICE,CONNECTION device 2>/dev/null | awk -F: -v d="$ifc" '$1==d{print $2}')
sig=
[ "$type" = wifi ] && sig=$(nmcli -t -f IN-USE,SIGNAL device wifi 2>/dev/null | awk -F: '$1=="*"{print $2}')
ms=$(ping -c1 -W1 1.1.1.1 2>/dev/null | sed -n 's/.*time=\([0-9.]*\).*/\1/p')
echo "$ifc|$type|$conn|$ip4|${ms%.*}|$sig"
