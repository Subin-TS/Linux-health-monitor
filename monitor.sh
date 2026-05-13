#!/bin/bash

# ==========================================================
# Linux Health Monitoring Script
# Author  : Subin
# Purpose : Monitor system health and send email alerts
# ==========================================================

# ==========================================================
# LOAD CONFIGURATION & variables from the file
# ==========================================================

CONFIG_FILE="/home/subin/Linux-health-monitor/config.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found: $CONFIG_FILE"
    exit 1
fi

source "$CONFIG_FILE"

# ==========================================================
# TERMINAL COLORS
# ==========================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# ==========================================================
# HELP MESSAGE
# ==========================================================

show_help() {

    echo "Usage: ./monitor.sh"
    echo
    echo "Linux system health monitoring script"
    echo
    echo "Checks:"
    echo "  - CPU Usage"
    echo "  - Memory Usage"
    echo "  - Disk Usage"
    echo "  - Network Connectivity"
    echo "  - System Services"
    echo
    echo "Configuration file:"
    echo "  config.conf"
}

# Show help if user passes --help
if [[ "${1:-}" == "--help" ]]; then
    show_help
    exit 0
fi

# ==========================================================
# UTILITY FUNCTIONS
# ==========================================================

# Generate timestamp for logs
get_timestamp() {

    date +"%Y-%m-%d %H:%M:%S"
}

# Write logs to both console and log file
log_message() {

    local message=$1

    echo "[$(get_timestamp)] $message" | tee -a "$LOG_FILE"
}

# ==========================================================
# EMAIL ALERT FUNCTION
# ==========================================================

# Send alert email to administrator
send_email_alert() {

    local subject="Linux Monitoring Alert"
    local message=$1

    echo "$message" | mail -s "$subject" "$ADMIN_EMAIL"
}

# ==========================================================
# CPU USAGE CHECK
# ==========================================================

check_cpu_usage() {

    local cpu_usage
    local warning_message

    # Calculate CPU usage using top command
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')

    log_message "CPU Usage: ${cpu_usage}%"

    if (( $(echo "$cpu_usage > $CPU_THRESHOLD" | bc -l) )); then

        warning_message="WARNING: High CPU Usage Detected - ${cpu_usage}%"

        echo -e "${YELLOW}${warning_message}${NC}"

        log_message "$warning_message"

        send_email_alert "$warning_message"

    else

        echo -e "${GREEN}CPU Usage Normal${NC}"
    fi
}

# ==========================================================
# MEMORY USAGE CHECK
# ==========================================================

check_memory_usage() {

    local memory_usage
    local warning_message

    # Calculate memory usage percentage
    memory_usage=$(free | awk '/Mem:/ {printf("%.2f"), $3/$2 * 100}')

    log_message "Memory Usage: ${memory_usage}%"

    if (( $(echo "$memory_usage > $MEMORY_THRESHOLD" | bc -l) )); then

        warning_message="WARNING: High Memory Usage Detected - ${memory_usage}%"

        echo -e "${YELLOW}${warning_message}${NC}"

        log_message "$warning_message"

        send_email_alert "$warning_message"

    else

        echo -e "${GREEN}Memory Usage Normal${NC}"
    fi
}

# ==========================================================
# DISK USAGE CHECK
# ==========================================================

check_disk_usage() {

    local disk_usage
    local warning_message

    # Extract root partition disk usage percentage
    disk_usage=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')

    log_message "Disk Usage: ${disk_usage}%"

    if [[ "$disk_usage" -gt "$DISK_THRESHOLD" ]]; then

        warning_message="WARNING: High Disk Usage Detected - ${disk_usage}%"

        echo -e "${YELLOW}${warning_message}${NC}"

        log_message "$warning_message"

        send_email_alert "$warning_message"

    else

        echo -e "${GREEN}Disk Usage Normal${NC}"
    fi
}

# ==========================================================
# NETWORK CONNECTIVITY CHECK
# ==========================================================

check_network_status() {

    local warning_message

    # Ping Google DNS to validate internet connectivity
    if ping -c 2 google.com >/dev/null 2>&1; then

        log_message "Network Status: Connected"

        echo -e "${GREEN}Network Connectivity Normal${NC}"

    else

        warning_message="WARNING: Network Connectivity Issue Detected"

        echo -e "${RED}${warning_message}${NC}"

        log_message "$warning_message"

        send_email_alert "$warning_message"
    fi
}

# ==========================================================
# SERVICE STATUS CHECK
# ==========================================================

check_service_status() {

    local warning_message

    # Check each service listed in config.conf
    for service in "${SERVICES[@]}"
    do
        if systemctl is-active --quiet "$service"; then

            log_message "Service '$service' is running"

            echo -e "${GREEN}Service '$service' is running${NC}"

        else

            warning_message="WARNING: Service '$service' is NOT running"

            echo -e "${RED}${warning_message}${NC}"

            log_message "$warning_message"

            send_email_alert "$warning_message"
        fi
    done
}

#==========================================================
# MAIN EXECUTION BLOCK
# ==========================================================

main() {

    log_message "========== SYSTEM HEALTH CHECK STARTED =========="

    # Run all monitoring checks
    check_cpu_usage
    check_memory_usage
    check_disk_usage
    check_network_status
    check_service_status

    log_message "========== SYSTEM HEALTH CHECK COMPLETED =========="
}

# Run main function
main

exit 0
