#!/usr/bin/env bash
# "<read B/s> <write B/s>" summed over physical disks (nvme*/sd*/vd*), measured over 1 s
snap() { awk '$3 ~ /^(nvme[0-9]+n[0-9]+|sd[a-z]+|vd[a-z]+)$/ {r+=$6; w+=$10} END{print r*512, w*512}' /proc/diskstats; }
read -r r1 w1 < <(snap); sleep 1; read -r r2 w2 < <(snap)
echo "$((r2-r1)) $((w2-w1))"
