#!/bin/bash

# ==========================================
# PROJECT: Linux Server Health Monitoring
# VERSION: 1.0
# PURPOSE: Collect Linux server health data
# ==========================================

set -o pipefail

# Project directories
PROJECT_DIR="$HOME/linux-monitoring"
REPORT_DIR="$PROJECT_DIR/reports"
LOG_DIR="$PROJECT_DIR/logs"

# Health monitoring thresholds
WARNING_THRESHOLD=80
CRITICAL_THRESHOLD=90

# Timestamp
TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')

# Output files
REPORT_FILE="$REPORT_DIR/server_health_$TIMESTAMP.txt"
LOG_FILE="$LOG_DIR/health_check.log"

# Create output directories if missing
mkdir -p "$REPORT_DIR" "$LOG_DIR"

# Send output to terminal, report and cumulative log
exec > >(tee -a "$REPORT_FILE" "$LOG_FILE") 2>&1

# ------------------------------------------
# Function 1: Display section heading
# ------------------------------------------

# ------------------------------------------
# Function: Check health thresholds
# ------------------------------------------
check_threshold() {
    local metric="$1"
    local usage="$2"

    if awk -v usage="$usage" -v critical="$CRITICAL_THRESHOLD" 'BEGIN { exit !(usage >= critical) }'; then
        echo "CRITICAL: $metric utilization is ${usage}%"
    elif awk -v usage="$usage" -v warning="$WARNING_THRESHOLD" 'BEGIN { exit !(usage >= warning) }'; then
        echo "WARNING: $metric utilization is ${usage}%"
    else
        echo "OK: $metric utilization is ${usage}%"
    fi
}


section() {
    echo
    echo "=========================================="
    echo "$1"
    echo "=========================================="
}

# ------------------------------------------
# Function 2: CPU utilization
# ------------------------------------------

check_cpu() {

    read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat

    TOTAL_BEFORE=$((user + nice + system + idle + iowait + irq + softirq + steal))
    IDLE_BEFORE=$((idle + iowait))

    sleep 1

    read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat

    TOTAL_AFTER=$((user + nice + system + idle + iowait + irq + softirq + steal))
    IDLE_AFTER=$((idle + iowait))

    TOTAL_DIFF=$((TOTAL_AFTER - TOTAL_BEFORE))
    IDLE_DIFF=$((IDLE_AFTER - IDLE_BEFORE))

    if [ "$TOTAL_DIFF" -gt 0 ]; then
        CPU_USAGE=$(awk -v total="$TOTAL_DIFF" \
                         -v idle="$IDLE_DIFF" \
                         'BEGIN { printf "%.2f", (total-idle)*100/total }')

        check_threshold "CPU" "$CPU_USAGE"
    else
        echo "CPU Utilization: Unable to calculate"
    fi
}

# ------------------------------------------
# Function 3: Memory utilization
# ------------------------------------------

check_memory() {

    awk '
    /^MemTotal:/     { total=$2 }
    /^MemAvailable:/ { available=$2 }
    /^SwapTotal:/    { swap_total=$2 }
    /^SwapFree:/     { swap_free=$2 }

    END {
        used=total-available

        if (total > 0) {
            printf "Total Memory: %.2f GiB\n", total/1048576
            printf "Used Memory: %.2f GiB\n", used/1048576
            printf "Available Memory: %.2f GiB\n", available/1048576
            printf "Memory Utilization: %.2f%%\n", used*100/total
        }

        if (swap_total > 0) {
            printf "Swap Used: %.2f MiB\n", (swap_total-swap_free)/1024
        } else {
            print "Swap: Not configured"
        }
    }
    ' /proc/meminfo
}

# ------------------------------------------
# Function 4: Disk utilization
# ------------------------------------------

check_disk() {

    echo "Filesystem usage:"
    df -hP

}

# ------------------------------------------
# Function 5: Inode utilization
# ------------------------------------------

check_inode() {

    echo "Inode usage:"
    df -iP

}

# ------------------------------------------
# Function 6: System information
# ------------------------------------------

check_system() {

    echo "Hostname: $(hostname)"
    echo "Operating System: $(grep '^PRETTY_NAME=' /etc/os-release | cut -d '"' -f2)"
    echo "Kernel: $(uname -r)"
    echo "Uptime: $(uptime -p)"
    echo "Load Average: $(awk '{print $1, $2, $3}' /proc/loadavg)"
    echo "Total Process Count: $(ps -e --no-headers | wc -l)"

}

# ==========================================
# MAIN PROGRAM
# ==========================================

section "LINUX SERVER HEALTH REPORT"

echo "Report Generated: $(date)"
echo "Server: $(hostname)"
echo "User: $(whoami)"

section "SYSTEM INFORMATION"
check_system

section "CPU MONITORING"
check_cpu

section "MEMORY MONITORING"
check_memory

section "DISK MONITORING"
check_disk

section "INODE MONITORING"
check_inode

section "REPORT SUMMARY"
echo "Report File: $REPORT_FILE"
echo "Execution Log: $LOG_FILE"

echo
echo "Health monitoring completed successfully."
