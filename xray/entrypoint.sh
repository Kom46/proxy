#!/bin/sh
set -e

UUID="${XRAY_UUID:?XRAY_UUID is required}"
PRIVATE_KEY="${XRAY_REALITY_PRIVATE_KEY}"
SHORT_ID="${XRAY_REALITY_SHORT_ID:-$(openssl rand -hex 8)}"
SNI="${XRAY_REALITY_SNI:-www.google.com}"
DEST="${XRAY_REALITY_DEST:-www.google.com:443}"
PORT="${XRAY_PORT:-443}"

# Auto-generate keypair if not provided
if [ -z "$PRIVATE_KEY" ]; then
    echo "[xray] No XRAY_REALITY_PRIVATE_KEY set — generating keypair..."
    KEYPAIR=$(xray x25519)
    PRIVATE_KEY=$(echo "$KEYPAIR" | grep "Private key:" | awk '{print $3}')
    PUBLIC_KEY=$(echo "$KEYPAIR"  | grep "Public key:"  | awk '{print $3}')
    echo "[xray] Save these to your .env:"
    echo "  XRAY_REALITY_PRIVATE_KEY=$PRIVATE_KEY"
    echo "  XRAY_REALITY_PUBLIC_KEY=$PUBLIC_KEY"
else
    PUBLIC_KEY="${XRAY_REALITY_PUBLIC_KEY}"
fi

cat > /etc/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [{
    "listen": "0.0.0.0",
    "port": $PORT,
    "protocol": "vless",
    "settings": {
      "clients": [{ "id": "$UUID", "flow": "xtls-rprx-vision" }],
      "decryption": "none"
    },
    "streamSettings": {
      "network": "tcp",
      "security": "reality",
      "realitySettings": {
        "show": false,
        "dest": "$DEST",
        "xver": 0,
        "serverNames": ["$SNI"],
        "privateKey": "$PRIVATE_KEY",
        "shortIds": ["$SHORT_ID"]
      }
    },
    "sniffing": { "enabled": true, "destOverride": ["http","tls"] }
  }],
  "outbounds": [
    { "protocol": "freedom", "tag": "direct" },
    { "protocol": "blackhole", "tag": "blocked" }
  ]
}
EOF

echo "[xray] Client config for Nekoray / V2RayN / Hiddify:"
echo "  Protocol: VLESS"
echo "  Address:  $(curl -s https://api4.my-ip.io/ip 2>/dev/null || echo '<VPS_IP>')"
echo "  Port:     $PORT"
echo "  UUID:     $UUID"
echo "  Flow:     xtls-rprx-vision"
echo "  Security: reality"
echo "  SNI:      $SNI"
echo "  PublicKey: $PUBLIC_KEY"
echo "  ShortId:  $SHORT_ID"
echo "  Fingerprint: chrome"

exec xray run -c /etc/xray/config.json
