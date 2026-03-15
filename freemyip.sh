#!/bin/sh
# Usage: ./freemyip.sh <token> <hostname>
# Example: ./freemyip.sh abc123 myproxy.freemyip.com
TOKEN=$1
HOSTNAME=$2

if [ -z "$TOKEN" ] || [ -z "$HOSTNAME" ]; then
  echo "Usage: $0 <token> <hostname>"
  echo "Example: $0 abc123token myproxy.freemyip.com"
  exit 1
fi

IP=$(curl -s https://api4.my-ip.io/ip)
curl -s "https://freemyip.com/update?token=${TOKEN}&domain=${HOSTNAME}&myip=${IP}"
echo ""
echo "Updated ${HOSTNAME} -> ${IP}"
