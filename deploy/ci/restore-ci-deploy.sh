#!/usr/bin/env bash
# Lệnh duy nhất mà khóa SSH của GitHub Actions (.github/workflows/deploy.yml) được chạy trên server.
# Khóa bị ép chạy file này qua command= trong authorized_keys, nên lộ khóa cũng không mở được shell.
#
#   backend [--migrate]   kéo main, build backend + admin-web, (chạy migration), khởi động lại backend
#   web                   nhận bản build Flutter web dạng .tar.gz từ stdin, thay /var/www/restore/web
#
# Cài trên server (chạy bằng root, file phải thuộc root để user deploy không sửa được):
#   install -o root -g root -m 755 deploy/ci/restore-ci-deploy.sh /usr/local/sbin/restore-ci-deploy
#   useradd --system --create-home --shell /bin/bash ci-deploy
#   echo 'ci-deploy ALL=(root) NOPASSWD: /usr/local/sbin/restore-ci-deploy' > /etc/sudoers.d/ci-deploy
#   chmod 440 /etc/sudoers.d/ci-deploy
#   # ~ci-deploy/.ssh/authorized_keys, một dòng:
#   # command="sudo -n /usr/local/sbin/restore-ci-deploy \"$SSH_ORIGINAL_COMMAND\"",restrict ssh-ed25519 AAAA... github-actions-deploy
set -euo pipefail

if [[ $EUID -ne 0 ]]; then echo "Run with sudo"; exit 1; fi

read -r -a args <<< "${1:-}"

case "${args[0]:-}" in
  backend)
    case "${args[1]:-}" in
      "") exec bash /opt/restore/deploy.sh ;;
      --migrate) exec bash /opt/restore/deploy.sh --migrate ;;
      *) echo "Unknown option: ${args[1]}"; exit 2 ;;
    esac
    ;;

  web)
    tmp="$(mktemp -d /var/tmp/restore-web.XXXXXX)"
    trap 'rm -rf "$tmp"' EXIT
    tar -xzf - -C "$tmp" --no-same-owner --no-same-permissions
    # Bản build thiếu file chính thì giữ nguyên bản đang chạy
    if [[ ! -f $tmp/index.html || ! -f $tmp/main.dart.js ]]; then
      echo "Build is missing index.html or main.dart.js, keeping the current site"; exit 1
    fi
    rsync -a --delete "$tmp/" /var/www/restore/web/
    chmod 755 /var/www/restore/web
    chown -R ubuntu:ubuntu /var/www/restore/web
    echo "Web updated: $(du -sh /var/www/restore/web | cut -f1)"
    ;;

  *)
    echo "Usage: backend [--migrate] | web < build.tar.gz"; exit 2
    ;;
esac
