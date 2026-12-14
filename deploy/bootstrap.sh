#!/usr/bin/env bash
# bootstrap.sh — reproduce the personal cloud on a fresh Ubuntu 24.04 Droplet.
# Run as root from the repository checkout:
#   sudo ./deploy/bootstrap.sh
set -euo pipefail

DEPLOY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR=/opt/personal-cloud

if [[ $EUID -ne 0 ]]; then
  echo "Run as root" >&2
  exit 1
fi

# --- Docker ---
if ! command -v docker >/dev/null; then
  apt-get update -qq
  apt-get install -y -qq ca-certificates curl gnupg
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  chmod a+r /etc/apt/keyrings/docker.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list
  apt-get update -qq
  apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  systemctl enable --now docker >/dev/null
fi

# Cap container logs so a small disk doesn't fill.
cat > /etc/docker/daemon.json <<'EOF'
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "10m", "max-file": "3" }
}
EOF
systemctl restart docker

# --- Caddy ---
if ! command -v caddy >/dev/null; then
  apt-get install -y -qq debian-keyring debian-archive-keyring apt-transport-https
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg 2>/dev/null || true
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' > /etc/apt/sources.list.d/caddy-stable.list
  apt-get update -qq
  apt-get install -y -qq caddy
fi

# --- Tailscale ---
if ! command -v tailscale >/dev/null; then
  curl -fsSL https://tailscale.com/install.sh | sh >/dev/null
  systemctl enable --now tailscaled >/dev/null
fi

# --- App configs ---
mkdir -p "$APP_DIR"
rsync -a --delete \
  --exclude='.env' \
  --exclude='caddy/' \
  "$DEPLOY_DIR/" "$APP_DIR/"

if [[ ! -f "$APP_DIR/.env" ]]; then
  cp "$APP_DIR/.env.example" "$APP_DIR/.env"
  chmod 600 "$APP_DIR/.env"
  echo "Created $APP_DIR/.env — set GRAFANA_ADMIN_PASSWORD and NTFY_TOPIC before starting."
  echo "Then run: docker compose -f $APP_DIR/compose.yaml up -d"
  exit 0
fi
chmod 600 "$APP_DIR/.env"

docker compose -f "$APP_DIR/compose.yaml" pull -q
docker compose -f "$APP_DIR/compose.yaml" up -d

# --- Caddy (private Tailscale endpoint only; Apache owns public 80/443) ---
cp "$APP_DIR/caddy/Caddyfile" /etc/caddy/Caddyfile
systemctl enable --now caddy
systemctl reload caddy || systemctl restart caddy

# --- Apache reverse proxy for the public status page ---
a2enmod proxy proxy_http proxy_wstunnel rewrite headers ssl >/dev/null
cp "$APP_DIR/apache/status.paulbenoit36.me.conf" /etc/apache2/sites-available/
if [[ -f /etc/letsencrypt/live/status.paulbenoit36.me/fullchain.pem ]]; then
  a2ensite status.paulbenoit36.me >/dev/null
  apache2ctl configtest
  systemctl reload apache2
else
  echo "Issue the status certificate first:"
  echo "  certbot --apache -d status.paulbenoit36.me"
fi

echo
echo "Done. Next steps:"
echo "  1. tailscale up --ssh  (authenticate in browser)"
echo "  2. Point status.<domain> A record at this Droplet"
echo "  3. Configure Uptime Kuma at http://<tailscale-ip>:3001"