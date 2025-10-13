#!/bin/bash

# Simple ping script for testing webhook connectivity
# This script just returns a pong response to verify the webhook is working

echo "=== Ping Script ==="
echo "Timestamp: $(date)"
echo "Pong! The webhook is working correctly."
echo "=== End of Script ==="

# You can also write to a log file if needed
echo "$(date): Ping received and pong sent" >> /opt/scripts/webhook.log