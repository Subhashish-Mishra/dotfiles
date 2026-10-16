#!/usr/bin/env bash
ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -1)
[ -n "$ip" ] && echo "󰈀 $ip" || echo "󰖪 offline"
