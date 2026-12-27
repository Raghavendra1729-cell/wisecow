#!/usr/bin/env bash
# Checks CPU, memory, disk and process count on a Linux system.
# Prints an alert and writes it to a log file if a limit is crossed.
# Usage: ./system_health.sh
# Limits can be changed, for example: CPU_LIMIT=50 ./system_health.sh

CPU_LIMIT=${CPU_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
PROC_LIMIT=${PROC_LIMIT:-300}
LOG_FILE=${LOG_FILE:-system_health.log}

alerts=0

# prints "total idle" from the first line of /proc/stat
cpu_times() {
    awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8+$9, $5+$6}' /proc/stat
}

check() {
    local name=$1 value=$2 limit=$3 unit=$4
    if [ "$value" -gt "$limit" ]; then
        echo "$(date '+%F %T') ALERT: $name is $value$unit (limit $limit$unit)" | tee -a "$LOG_FILE"
        alerts=$((alerts + 1))
    else
        echo "$(date '+%F %T') OK: $name is $value$unit"
    fi
}

# CPU usage is the difference between two readings taken 1 second apart
read -r total1 idle1 <<< "$(cpu_times)"
sleep 1
read -r total2 idle2 <<< "$(cpu_times)"
total=$((total2 - total1))
idle=$((idle2 - idle1))
cpu=$((100 * (total - idle) / total))

mem=$(awk '/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%d", (t-a)*100/t}' /proc/meminfo)
disk=$(df -P / | awk 'NR==2 {print $5}' | tr -d '%')
procs=$(ls -d /proc/[0-9]* | wc -l)

check "CPU usage" "$cpu" "$CPU_LIMIT" "%"
check "Memory usage" "$mem" "$MEM_LIMIT" "%"
check "Disk usage" "$disk" "$DISK_LIMIT" "%"
check "Running processes" "$procs" "$PROC_LIMIT" ""

[ "$alerts" -eq 0 ]
