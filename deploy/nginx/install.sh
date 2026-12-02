#!/usr/bin/env bash
# Cài nginx và chứng chỉ Let's Encrypt cho RoundStore. Server đang chạy Caddy thì tắt Caddy và chuyển sang nginx.
# Chạy lại an toàn: chứng chỉ còn hạn thì giữ nguyên, cấu hình được ghi đè bằng bản trong repo.
#
#   sudo bash deploy/nginx/install.sh [domain] [email]
#   sudo bash deploy/nginx/install.sh roundstore.app admin@example.com
#
# DNS của mọi tên miền con phải trỏ về server và cổng 80 phải mở trước khi chạy.
set -euo pipefail

DOMAIN="${1:-roundstore.app}"
EMAIL="${2:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOSTS=("$DOMAIN" "www.$DOMAIN" "app.$DOMAIN" "admin.$DOMAIN" "api.$DOMAIN" "auth.$DOMAIN")

if [[ $EUID -ne 0 ]]; then echo "Run with sudo"; exit 1; fi

# Cấu hình trong repo viết cho roundstore.app; cài cho domain khác thì đổi tên khi chép
render() { sed "s/roundstore\.app/$DOMAIN/g" "$HERE/$1" > "$2"; }

echo ">> nginx + certbot"
apt-get install -y nginx certbot

echo ">> Stop Caddy if present (it holds ports 80/443)"
systemctl disable --now caddy 2>/dev/null || true

mkdir -p /var/www/letsencrypt /var/www/restore/web /var/www/restore/admin

echo ">> HTTP only first, so Let's Encrypt can verify the domains"
render roundstore-common.conf /etc/nginx/snippets/roundstore-common.conf
cp "$HERE/roundstore-proxy.conf" /etc/nginx/snippets/roundstore-proxy.conf
render roundstore-http.conf /etc/nginx/sites-available/roundstore-http.conf
render roundstore.conf /etc/nginx/sites-available/roundstore.conf
rm -f /etc/nginx/sites-enabled/default /etc/nginx/sites-enabled/roundstore.conf
ln -sf /etc/nginx/sites-available/roundstore-http.conf /etc/nginx/sites-enabled/roundstore-http.conf
nginx -t
systemctl enable nginx
systemctl reload-or-restart nginx

echo ">> Certificate for: ${HOSTS[*]}"
certbot_args=(certonly --webroot -w /var/www/letsencrypt --cert-name roundstore
  --non-interactive --agree-tos --keep-until-expiring --expand)
if [[ -n $EMAIL ]]; then certbot_args+=(--email "$EMAIL"); else certbot_args+=(--register-unsafely-without-email); fi
for host in "${HOSTS[@]}"; do certbot_args+=(-d "$host"); done
certbot "${certbot_args[@]}"

# certbot.timer tự gia hạn 2 lần mỗi ngày; gia hạn xong thì nạp lại nginx để dùng chứng chỉ mới
mkdir -p /etc/letsencrypt/renewal-hooks/deploy
cat > /etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh <<'EOF'
#!/bin/sh
systemctl reload nginx
EOF
chmod 755 /etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh

echo ">> HTTPS"
ln -sf /etc/nginx/sites-available/roundstore.conf /etc/nginx/sites-enabled/roundstore.conf
nginx -t
systemctl reload nginx

echo "nginx ready: https://$DOMAIN  https://admin.$DOMAIN  https://api.$DOMAIN"
