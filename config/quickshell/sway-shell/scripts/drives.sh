#!/usr/bin/env bash
# One line per mounted real drive: mount|device|fstype|size_bytes|used_bytes|removable|label|avail_bytes
df -B1 --output=source,target,fstype,size,used,avail 2>/dev/null | tail -n +2 | while read -r src tgt fs size used avail; do
    case "$src" in /dev/*) ;; *) continue ;; esac
    case "$src" in /dev/loop*|/dev/zram*) continue ;; esac
    case "$tgt" in /boot*|/snap/*|/var/lib/docker*|/tmp/.mount*|/run/*) continue ;; esac
    parent=$(lsblk -no pkname "$src" 2>/dev/null | head -1)
    rm=$(lsblk -dno RM "/dev/${parent:-${src#/dev/}}" 2>/dev/null | tr -d ' ')
    label=$(lsblk -no LABEL "$src" 2>/dev/null | head -1)
    echo "$tgt|$src|$fs|$size|$used|${rm:-0}|$label|$avail"
done
