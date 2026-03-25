#!/bin/sh
set -e

# Generate TLS certificate for https_port if not already present
SSL_DIR=/etc/squid/ssl
if [ ! -f "${SSL_DIR}/squid.crt" ] || [ ! -f "${SSL_DIR}/squid.key" ]; then
    mkdir -p "${SSL_DIR}"
    CN="${SQUID_TLS_CN:-squid-proxy}"
    openssl req -new -newkey rsa:4096 -sha256 -days 3650 -nodes -x509 \
        -subj "/CN=${CN}" \
        -addext "subjectAltName=DNS:${CN},DNS:localhost,IP:127.0.0.1" \
        -keyout "${SSL_DIR}/squid.key" \
        -out    "${SSL_DIR}/squid.crt" 2>/dev/null
    chmod 600 "${SSL_DIR}/squid.key"
    echo "Generated TLS certificate for CN=${CN}"
fi

# Generate htpasswd from env vars
htpasswd -bc /etc/squid/htpasswd "${PROXY_USER}" "${PROXY_PASSWORD}"

# Update blocklist (non-fatal)
/usr/local/bin/update-blocklist.sh

# Initialize squid cache dirs if needed
squid -z --foreground 2>/dev/null || true

exec squid -N
