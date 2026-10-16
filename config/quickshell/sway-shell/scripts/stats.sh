#!/usr/bin/env bash
# prints "<cpu%> <mem%>"
cpu() { awk '/^cpu /{print $2+$3+$4+$5+$6+$7+$8, $5+$6}' /proc/stat; }
read -r t1 i1 < <(cpu); sleep 0.5; read -r t2 i2 < <(cpu)
c=$(( 100 * ((t2-t1) - (i2-i1)) / (t2-t1 > 0 ? t2-t1 : 1) ))
m=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d",100*(t-a)/t}' /proc/meminfo)
echo "$c $m"
