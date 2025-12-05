#!/bin/bash

# ShadowLogger - Realtime Shell Monitor
logfile="./ShadowLog_$(date +%Y%m%d_%H%M%S).txt"
max_entries=10
interval=2

# Colors
RED=$(tput setaf 1)
YELLOW=$(tput setaf 3)
GREEN=$(tput setaf 2)
BLUE=$(tput setaf 6)
RESET=$(tput sgr0)

print_header() {
    clear
    echo -e "${BLUE}ShadowLogger - Realtime Shell Monitor (${logfile})${RESET}"
    echo
}

# ----------------------------- FILELESS EXECUTION -----------------------------

detect_fileless_exec() {
    section_header="=== Fileless Execution (memfd & deleted) ==="
    echo "$section_header"
    echo "$section_header" >> "$logfile"

    echo -e "[PID]\tUser\tType\tTimestamp\t\tCommand"
    echo -e "[PID]\tUser\tType\tTimestamp\t\tCommand" >> "$logfile"

    count=0

    for pid in $(ls /proc | grep -E '^[0-9]+$'); do
        maps_file="/proc/$pid/maps"
        cmdline_file="/proc/$pid/cmdline"

        [[ ! -r "$maps_file" ]] && continue
        [[ ! -r "$cmdline_file" ]] && continue

        if grep -qE 'memfd:|deleted' "$maps_file"; then
            user=$(ps -o user= -p "$pid" 2>/dev/null | tail -n1 | xargs)
            cmd=$(tr '\0' ' ' < "$cmdline_file" | xargs)
            ts=$(date '+%Y-%m-%d %H:%M:%S')

            [[ -z "$cmd" ]] && cmd="N/A"

            echo -e "${RED}${pid}\t${user}\tmemfd/deleted\t${ts}\t${cmd}${RESET}"
            echo "[${ts}] [Fileless] [HIGH] $pid $user memfd/deleted $cmd" >> "$logfile"

            count=$((count + 1))
            [[ "$count" -ge "$max_entries" ]] && break
        fi
    done

    echo
    echo >> "$logfile"
}

# --------------------------- BASH HISTORY VIOLATIONS --------------------------

detect_hist_violations() {
    section_header="=== Bash History Violations ==="
    echo "$section_header"
    echo "$section_header" >> "$logfile"

    echo -e "[PID]\tUser\tType\tTimestamp\t\tCommand"
    echo -e "[PID]\tUser\tType\tTimestamp\t\tCommand" >> "$logfile"

    ps -eo pid,user,etime,cmd --no-headers | grep bash | head -n 100 | \
    while read -r pid user etime cmd; do
        [[ -d "/proc/$pid" ]] || continue
        
        if grep -q "HISTFILE" /proc/$pid/environ 2>/dev/null; then
            continue
        fi

        ts=$(date '+%Y-%m-%d %H:%M:%S')
        echo -e "${YELLOW}${pid}\t${user}\tunset HISTFILE\t${ts}\tN/A${RESET}"
        echo "[${ts}] [BashHistory] [MED] $pid $user unset HISTFILE" >> "$logfile"

    done | head -n "$max_entries"
    echo
    echo >> "$logfile"
}

# ---------------------- SUBSHELL / FORKBOMB DETECTION ------------------------

detect_subshell_spawns() {
    section_header="=== Subshell/Script Fork Bomb Detection ==="
    echo "$section_header"
    echo "$section_header" >> "$logfile"

    echo -e "[PID]\tUser\tType\tTimestamp\t\tCommand"
    echo -e "[PID]\tUser\tType\tTimestamp\t\tCommand" >> "$logfile"

    ps -eo pid,user,ppid,cmd --no-headers | grep -v grep | grep -E 'bash|sh|\./' \
        | head -n 200 | while read -r pid user ppid cmd; do

        [[ -d "/proc/$pid" ]] || continue

        child_count=$(pgrep -P "$pid" | wc -l)

        if (( child_count > 10 )); then
            ts=$(date '+%Y-%m-%d %H:%M:%S')
            echo -e "${RED}${pid}\t${user}\tForkstorm\t${ts}\t${cmd}${RESET}"
            echo "[${ts}] [Forkstorm] [HIGH] $pid $user $cmd" >> "$logfile"
        fi

    done | head -n "$max_entries"
    echo
    echo >> "$logfile"
}

# ---------------------------------- MAIN LOOP --------------------------------

while true; do
    print_header
    detect_fileless_exec
    detect_hist_violations
    detect_subshell_spawns
    sleep "$interval"
done
