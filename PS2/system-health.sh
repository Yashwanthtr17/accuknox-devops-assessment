#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

CPU_LIMIT=80
MEMORY_LIMIT=80
DISK_LIMIT=80
PROCESS_LIMIT=500
alert=0

check() {
    if (( $2 > $3 )); then
        echo "[ALERT] $1: $2$4 (limit: $3$4)"
        alert=1
    else
        echo "[OK] $1: $2$4"
    fi
}

# Measure CPU usage over one second, excluding idle and I/O wait.
cpu_sample() {
    awk '/^cpu / {for (i=2; i<=9; i++) total+=$i; printf "%.0f %.0f\n", total, $5+$6; exit}' /proc/stat
}
read -r total1 idle1 <<< "$(cpu_sample)"
sleep 1
read -r total2 idle2 <<< "$(cpu_sample)"
delta=$((total2 - total1))
if (( delta <= 0 || idle2 < idle1 || idle2-idle1 > delta )); then
    echo "Unable to measure CPU usage" >&2
    exit 2
fi
cpu=$((100 * (delta - idle2 + idle1) / delta))
memory=$(awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2; found=1} END {if (t>0 && found) printf "%d", 100*(t-a)/t; else exit 1}' /proc/meminfo)
processes=$(ps -e -o pid= | wc -l)

check "CPU" "$cpu" "$CPU_LIMIT" "%"
check "Memory" "$memory" "$MEMORY_LIMIT" "%"
disk_report=$(df -Pl -x tmpfs -x devtmpfs)
while read -r fs blocks used available usage mount; do
    [[ "$usage" =~ ^[0-9]+%$ ]] || continue
    check "Disk ($mount)" "${usage%\%}" "$DISK_LIMIT" "%"
done <<< "$disk_report"
check "Processes" "$processes" "$PROCESS_LIMIT" ""
exit "$alert"
