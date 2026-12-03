#!/bin/bash
# Warn when /data/ usage passes a threshold.
set -euo pipefail

MOUNT="/data"
THRESHOLD=80

USAGE=$(df --output=pcent "$MOUNT" | tail -1 | tr -dc '0-9')

if (( USAGE >= THRESHOLD )); then
	logger -t data-usage -p user.warning "WARNING: $MOUNT at ${USAGE}%
(threshold ${THRESHOLD}%)"
	exit 1
else
	logger -t data-usage -p user.info "OK: $MOUNT at ${USAGE}%"
fi

