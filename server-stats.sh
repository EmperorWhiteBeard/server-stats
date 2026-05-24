#!/bin/bash

# ─────────────────────────────────────────
#         SERVER PERFORMANCE STATS
# ─────────────────────────────────────────

DIVIDER="─────────────────────────────────────────"

print_section() {
    echo ""
    echo "$DIVIDER"
    echo "  $1"
    echo "$DIVIDER"
}

# ── OS & System Info (Stretch Goal) ──────
print_section "🖥  SYSTEM INFORMATION"
echo "  Hostname   : $(hostname)"
echo "  OS         : $(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '\"')"
echo "  Kernel     : $(uname -r)"
echo "  Uptime     : $(uptime -p)"
echo "  Last Boot  : $(who -b | awk '{print $3, $4}')"

# ── Load Average (Stretch Goal) ──────────
print_section "📊  LOAD AVERAGE"
load=$(cat /proc/loadavg)
echo "  1 min  : $(echo $load | awk '{print $1}')"
echo "  5 min  : $(echo $load | awk '{print $2}')"
echo "  15 min : $(echo $load | awk '{print $3}')"

# ── CPU Usage ────────────────────────────
print_section "⚙️  CPU USAGE"
cpu_idle=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | tr -d '%')
cpu_used=$(echo "100 - $cpu_idle" | bc)
echo "  CPU Used : ${cpu_used}%"
echo "  CPU Idle : ${cpu_idle}%"

# ── Memory Usage ─────────────────────────
print_section "🧠  MEMORY USAGE"
mem_total=$(free -m | awk '/Mem:/{print $2}')
mem_used=$(free -m | awk '/Mem:/{print $3}')
mem_free=$(free -m | awk '/Mem:/{print $4}')
mem_pct=$(awk "BEGIN {printf \"%.1f\", ($mem_used/$mem_total)*100}")
echo "  Total  : ${mem_total} MB"
echo "  Used   : ${mem_used} MB  (${mem_pct}%)"
echo "  Free   : ${mem_free} MB"

# ── Disk Usage ───────────────────────────
print_section "💾  DISK USAGE"
echo "  Filesystem         Size  Used  Avail  Use%  Mounted on"
df -h --output=source,size,used,avail,pcent,target | grep "^/dev" | while read line; do
    echo "  $line"
done

# ── Top 5 Processes by CPU ───────────────
print_section "🔥  TOP 5 PROCESSES BY CPU USAGE"
printf "  %-8s %-10s %-6s %s\n" "PID" "USER" "CPU%" "COMMAND"
ps aux --sort=-%cpu | awk 'NR>1 && NR<=6 {printf "  %-8s %-10s %-6s %s\n", $1, $2, $3, $11}'

# ── Top 5 Processes by Memory ────────────
print_section "💡  TOP 5 PROCESSES BY MEMORY USAGE"
printf "  %-8s %-10s %-6s %s\n" "PID" "USER" "MEM%" "COMMAND"
ps aux --sort=-%mem | awk 'NR>1 && NR<=6 {printf "  %-8s %-10s %-6s %s\n", $1, $2, $4, $11}'

# ── Logged In Users (Stretch Goal) ───────
print_section "👤  LOGGED IN USERS"
who | awk '{print "  " $1 " \t from " $5 " \t since " $3, $4}' || echo "  No users currently logged in."

# ── Failed Login Attempts (Stretch Goal) ─
print_section "🔐  FAILED LOGIN ATTEMPTS"
if [ -f /var/log/auth.log ]; then
    fail_count=$(grep -c "Failed password" /var/log/auth.log 2>/dev/null || echo "0")
    echo "  Total failed SSH attempts: $fail_count"
    echo ""
    echo "  Top offending IPs:"
    grep "Failed password" /var/log/auth.log 2>/dev/null \
        | awk '{print $(NF-3)}' \
        | sort | uniq -c | sort -rn \
        | head -5 \
        | awk '{printf "  %-6s attempts from %s\n", $1, $2}'
elif [ -f /var/log/secure ]; then
    fail_count=$(grep -c "Failed password" /var/log/secure 2>/dev/null || echo "0")
    echo "  Total failed SSH attempts: $fail_count"
else
    echo "  Log file not accessible (try running as root)"
fi

echo ""
echo "$DIVIDER"
echo "  ✅  Stats generated on: $(date)"
echo "$DIVIDER"
echo ""
