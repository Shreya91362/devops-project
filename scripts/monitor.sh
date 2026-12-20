
#!/bin/bash

# Server Health Monitoring Script

export LC_ALL=C

# Configuration
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
RAM_THRESHOLD="${RAM_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-85}"

HEALTH_URL="http://127.0.0.1/health"
LOG_FILE="/var/log/webapp/monitor.log"

# Function to display and save log messages
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Function to check warning thresholds
check_threshold() {
    local resource="$1"
    local usage="$2"
    local threshold="$3"

    if [ "$usage" -ge "$threshold" ]; then
        log_message "WARNING: $resource usage is high: ${usage}%"
    else
        log_message "OK: $resource usage is ${usage}%"
    fi
}

# Check log file permissions
if [ ! -w "$LOG_FILE" ]; then
    echo "ERROR: Cannot write to $LOG_FILE"
    exit 1
fi

log_message "========== Monitoring Started =========="

# CPU utilization
CPU_USAGE=$(mpstat 1 1 | awk '/^Average:/ && $2=="all" {printf "%.0f", 100-$NF}')

# RAM utilization
RAM_USAGE=$(free | awk '/^Mem:/ {printf "%.0f", ($2-$7)/$2*100}')

# Disk utilization
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')

# Check resource utilization
check_threshold "CPU" "$CPU_USAGE" "$CPU_THRESHOLD"
check_threshold "RAM" "$RAM_USAGE" "$RAM_THRESHOLD"
check_threshold "Disk" "$DISK_USAGE" "$DISK_THRESHOLD"

# Check application health
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    --connect-timeout 5 --max-time 10 "$HEALTH_URL")

if [ "$HTTP_STATUS" = "200" ]; then
    log_message "OK: Application is healthy (HTTP 200)"
else
    log_message "WARNING: Application unavailable (HTTP $HTTP_STATUS)"
fi

# Check Nginx service
if systemctl is-active --quiet nginx; then
    log_message "OK: Nginx service is running"
else
    log_message "WARNING: Nginx service is not running"
fi

# Check Gunicorn application service
if systemctl is-active --quiet webapp; then
    log_message "OK: Webapp service is running"
else
    log_message "WARNING: Webapp service is not running"
fi

log_message "========== Monitoring Completed =========="
