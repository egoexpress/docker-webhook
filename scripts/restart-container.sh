#!/bin/bash

# Example script to restart a Docker container
# This script demonstrates how to use Docker commands from within the webhook container

echo "=== Container Restart Script ==="
echo "Timestamp: $(date)"
echo "Restarting container: webhook_app"

# Restart the webhook container itself (example)
# In a real scenario, you might restart a different container
docker restart webhook_app

echo "Container restart initiated"
echo "=== End of Script ==="