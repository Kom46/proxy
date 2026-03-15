# Proxy Stack

A production-ready, Docker-based proxy stack providing HTTP/HTTPS, SOCKS5, MTProto (Telegram), and WireGuard VPN — deployable on any VPS with a single command.

## Services

| Service | Image | Default Port | Protocol |
|---------|-------|-------------|----------|
| Squid | custom (ubuntu/squid) | 3128, 3129 | HTTP / HTTPS CONNECT |
| SOCKS5 | serjs/go-socks5-proxy | 3130 | SOCKS5 |
| MTProto | 9seconds/mtg:2 | 8443 | MTProto (Telegram) |
| WireGuard | linuxserver/wireguard | 51820/UDP | WireGuard VPN |
| Xray | custom (teddysun/xray) | 443 | VLESS + Reality |

---

## Prerequisites

- Docker 20.10+ and Docker Compose v2 (`docker compose`)
- A VPS with a public IP address
- Ports 3128, 3129, 3130, 443, 8443, 51820/UDP open in your firewall

---

## Quick Start

```bash
# 1. Clone / copy the stack to your VPS
cp .env.example .env

# 2. Edit .env — fill in PROXY_USER, PROXY_PASSWORD, and MTPROTO_SECRET at minimum
nano .env

# 3. Start all services
docker compose up -d

# 4. Check service status
docker compose ps
docker compose logs -f
```

---

## Configuration

### `.env` Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PROXY_USER` | Username for Squid and SOCKS5 auth | `proxyuser` |
| `PROXY_PASSWORD` | Password for Squid and SOCKS5 auth | `changeme` |
| `SQUID_HTTP_PORT` | Squid plain HTTP proxy port | `3128` |
| `SQUID_HTTPS_PORT` | Squid HTTPS CONNECT proxy port | `3129` |
| `SOCKS5_PORT` | SOCKS5 proxy port | `3130` |
| `MTPROTO_PORT` | MTProto Telegram proxy port | `8443` |
| `MTPROTO_SECRET` | 32-hex-char secret (see below) | — |
| `MTPROTO_TAG` | MTProto promo tag (optional) | — |
| `WG_PORT` | WireGuard UDP port | `51820` |
| `WG_PEERS` | Number of WireGuard client configs to generate | `5` |
| `WG_SUBNET` | WireGuard internal subnet | `10.8.0.0/24` |
| `FREEMYIP_TOKEN` | freemyip.com API token (optional) | — |
| `FREEMYIP_HOST` | freemyip.com hostname (optional) | — |

---

## MTProto (Telegram Proxy)

### Generating a Secret

```bash
# Basic secret (32 hex chars)
openssl rand -hex 16

# Recommended: "fake TLS" mode — prefix with dd
echo "dd$(openssl rand -hex 16)"
```

Paste the result into `MTPROTO_SECRET` in `.env`. Fake TLS mode (prefix `dd`) disguises Telegram traffic as HTTPS and is strongly recommended.

### Getting a Promo Tag (Optional)

Register your proxy at [@MTProxybot](https://t.me/MTProxybot) on Telegram to receive a `TAG` for monetization. Paste it into `MTPROTO_TAG`.

### Connecting Telegram

1. Open Telegram → **Settings** → **Data and Storage** → **Proxy**
2. Tap **Add Proxy** → select **MTProto**
3. Enter:
   - **Server**: your VPS IP or hostname
   - **Port**: value of `MTPROTO_PORT` (default `443`)
   - **Secret**: your `MTPROTO_SECRET` value

---

## WireGuard VPN

Client configuration files are auto-generated at container start:

```
wireguard/config/peer_1/peer_1.conf
wireguard/config/peer_2/peer_2.conf
...
```

Import any `.conf` file into the [WireGuard app](https://www.wireguard.com/install/) on your device. The server's public IP is auto-detected at startup (check `docker compose logs wireguard`).

To add more peers, increase `WG_PEERS` in `.env` and restart:

```bash
docker compose up -d --force-recreate wireguard
```

---

## Squid Proxy

### HTTP Proxy

```bash
curl -x http://USER:PASS@VPS_IP:3128 http://example.com
```

### HTTPS via CONNECT

```bash
curl -x http://USER:PASS@VPS_IP:3129 https://example.com
```

### Blocklist

The container downloads a domain blocklist from [antifilter.download](https://antifilter.download) at startup. Failure is non-fatal — the proxy continues with the existing list (or an empty one on first run).

To refresh manually:

```bash
docker compose exec squid update-blocklist.sh
docker compose exec squid squid -k reconfigure
```

---

## SOCKS5 Proxy

```bash
curl --socks5 USER:PASS@VPS_IP:3130 http://example.com

# With proxychains or other tools
# socks5 VPS_IP 3130 USER PASS
```

---

## Free DNS via freemyip.com

Instead of using a raw IP, you can register a free subdomain that always points to your VPS.

### Setup

1. Register at [freemyip.com](https://freemyip.com) and claim a subdomain (e.g. `myproxy.freemyip.com`)
2. Copy your token from the dashboard
3. Run the update script:

```bash
chmod +x freemyip.sh
./freemyip.sh YOUR_TOKEN myproxy.freemyip.com
```

4. Set up auto-renewal via cron (updates every 5 minutes):

```bash
crontab -e
# Add:
*/5 * * * * /opt/proxy/freemyip.sh YOUR_TOKEN myproxy.freemyip.com >> /var/log/freemyip.log 2>&1
```

5. Use the hostname in WireGuard `Endpoint` and as the MTProto server address instead of the raw IP.

You can also store the token and hostname in `.env`:

```
FREEMYIP_TOKEN=your_token_here
FREEMYIP_HOST=myproxy.freemyip.com
```

Then call:

```bash
./freemyip.sh "$FREEMYIP_TOKEN" "$FREEMYIP_HOST"
```

---

## Maintenance

```bash
# View logs for all services
docker compose logs -f

# Restart a single service
docker compose restart squid

# Pull updated images
docker compose pull && docker compose up -d

# Stop everything
docker compose down

# Stop and remove volumes (destructive — removes WireGuard configs and Squid cache)
docker compose down -v
```

---

## VLESS + Reality (DPI-Resistant Proxy)

Reality is the most effective approach for bypassing deep packet inspection (DPI) used by Russian ISPs. Unlike VMESS over WebSocket (which requires a domain and TLS certificate) or packet fragmentation tools (which can be fingerprinted), Reality "borrows" the TLS certificate and fingerprint of a real non-blocked site such as `www.google.com`. The DPI sees a legitimate TLS 1.3 handshake to Google — it cannot block this without blocking Google entirely.

| Approach | Domain/cert needed | DPI sees | Detectable |
|---|---|---|---|
| nfqws (fragmentation) | No | Fragmented TLS | Sometimes |
| VMESS WSS | Yes + Let's Encrypt | HTTPS WebSocket | Rarely |
| **VLESS + Reality** | **No** | **Real TLS to google.com** | **Almost never** |

Unauthenticated visitors are transparently proxied to the real `www.google.com` — the server is indistinguishable from a CDN node. Only clients with the correct UUID and public key can open a VLESS tunnel.

### First-run workflow

```bash
# 1. Generate a UUID and set it in .env
uuidgen   # paste result into XRAY_UUID

# 2. Start Xray — it auto-generates a Reality keypair on first run
docker compose up -d xray
docker compose logs xray
# Look for lines like:
#   XRAY_REALITY_PRIVATE_KEY=<key>
#   XRAY_REALITY_PUBLIC_KEY=<key>

# 3. Copy both keys into .env, then restart
docker compose restart xray
```

### Xray variables

| Variable | Description | Default |
|----------|-------------|---------|
| `XRAY_PORT` | Port Xray listens on | `443` |
| `XRAY_UUID` | Client UUID — generate with `uuidgen` | — |
| `XRAY_REALITY_SNI` | SNI shown to DPI (must be TLS 1.3 + not blocked) | `www.google.com` |
| `XRAY_REALITY_DEST` | Where unauthenticated traffic is forwarded | `www.google.com:443` |
| `XRAY_REALITY_PRIVATE_KEY` | Reality private key (auto-generated on first run) | — |
| `XRAY_REALITY_PUBLIC_KEY` | Reality public key (auto-generated on first run) | — |
| `XRAY_REALITY_SHORT_ID` | Short ID for the connection (auto-generated if blank) | — |

Good `XRAY_REALITY_SNI` choices (TLS 1.3 + H2, not blocked in Russia):
- `www.google.com` (default)
- `www.microsoft.com`
- `addons.mozilla.org`

### Client configuration

Use any of: **Nekoray** (Linux/Windows), **V2RayN** (Windows), **Shadowrocket** (iOS), **Hiddify** (Android).

After the first run, `docker compose logs xray` prints a full summary. Enter these values in your client:

| Field | Value |
|-------|-------|
| Protocol | VLESS |
| Address | your VPS IP |
| Port | `443` (or `XRAY_PORT`) |
| UUID | value of `XRAY_UUID` |
| Flow | `xtls-rprx-vision` |
| Security | `reality` |
| SNI | value of `XRAY_REALITY_SNI` |
| Public Key | value of `XRAY_REALITY_PUBLIC_KEY` |
| Short ID | value of `XRAY_REALITY_SHORT_ID` |
| Fingerprint | `chrome` |

> Cloudflare fronting is not needed — Reality hides the server's identity more effectively than CF fronting.

---

## Security Notes

- Change `PROXY_USER` and `PROXY_PASSWORD` from the defaults before deploying.
- Use fake TLS mode for MTProto (`dd`-prefixed secret) to reduce fingerprinting.
- WireGuard configs in `wireguard/config/` contain private keys — keep them secure and out of version control (`.gitignore` covers this).
- `.env` is also excluded from git — never commit it.
