#!/bin/bash

# Script to fetch alerts from Prometheus API and log them locally

PROMETHEUS_URL="http://localhost:9090"
ALERTS_ENDPOINT="/api/v1/alerts"
LOG_FILE="alerts.log"

# Fetch alerts
response=$(curl -s "${PROMETHEUS_URL}${ALERTS_ENDPOINT}")

# Check if response is valid JSON
if echo "$response" | jq . >/dev/null 2>&1; then
    # Parse active alerts
    active_alerts=$(echo "$response" | jq -r '.data.alerts[] | select(.state == "firing") | "\(.labels.alertname): \(.annotations.summary)"')

    if [ -n "$active_alerts" ]; then
        echo "$(date): Active Alerts:" >> "$LOG_FILE"
        echo "$active_alerts" >> "$LOG_FILE"
        echo "" >> "$LOG_FILE"
    else
        echo "$(date): No active alerts." >> "$LOG_FILE"
    fi
else
    echo "$(date): Failed to fetch alerts from Prometheus." >> "$LOG_FILE"
fi