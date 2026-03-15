#!/bin/sh
set -e

# Generate htpasswd from env vars
htpasswd -bc /etc/squid/htpasswd "${PROXY_USER}" "${PROXY_PASSWORD}"

# Update blocklist (non-fatal)
/usr/local/bin/update-blocklist.sh

# Initialize squid cache dirs if needed
squid -z --foreground 2>/dev/null || true

exec squid -N
