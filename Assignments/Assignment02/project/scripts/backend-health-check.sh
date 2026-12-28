#!/bin/bash

BACKENDS=(
    "10.0.10.226"
    "10.0.10.92"
    "10.0.10.252"
)

LOG_FILE="$HOME/backend-health.log"

while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    for IP in "${BACKENDS[@]}"; do

        STATUS=$(curl -sS -o /dev/null \
            -w "%{http_code}" \
            --connect-timeout 3 \
            --max-time 5 \
            "http://$IP/" 2>/dev/null)

        if [[ "$STATUS" =~ ^2[0-9][0-9]$ ]]; then
            echo "$TIMESTAMP HEALTHY Backend $IP HTTP $STATUS" | tee -a "$LOG_FILE"
        else
            echo "$TIMESTAMP FAILURE Backend $IP HTTP ${STATUS:-000} ALERT" | tee -a "$LOG_FILE"
        fi

    done

    sleep 30
done
