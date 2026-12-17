#!/usr/bin/env bash

set -euo pipefail

DOMAIN="twinestories2026.skolajasmina.cz"
REPOSITORY="skola-jasmina-twine-stories-2026"
REPOSITORY_DIR="/srv/www/${REPOSITORY}"
SITE="${DOMAIN}.conf"
SOURCE_CONFIG="${REPOSITORY_DIR}/apache/${SITE}"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Spusťte tento skript jako uživatel root." >&2
  exit 1
fi

if [[ ! -d "${REPOSITORY_DIR}" || ! -f "${SOURCE_CONFIG}" ]]; then
  echo "Repozitář musí být checkoutnutý v ${REPOSITORY_DIR}." >&2
  exit 1
fi

if [[ "${SKIP_CERTBOT:-0}" != "1" && -z "${CERTBOT_EMAIL:-}" ]]; then
  echo "Nastavte CERTBOT_EMAIL, nebo použijte SKIP_CERTBOT=1." >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "Skript vyžaduje systém založený na Debianu nebo Ubuntu." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y apache2 certbot

a2enmod rewrite headers expires ssl
install -o root -g root -m 0644 "${SOURCE_CONFIG}" "/etc/apache2/sites-available/${SITE}"
a2ensite "${SITE}"

chown -R root:www-data "${REPOSITORY_DIR}"
find "${REPOSITORY_DIR}" -type d -exec chmod 0755 {} +
find "${REPOSITORY_DIR}" -type f -exec chmod 0644 {} +
chmod 0755 "${REPOSITORY_DIR}/deploy.sh"

apache2ctl configtest
systemctl reload apache2

if [[ "${SKIP_CERTBOT:-0}" != "1" ]]; then
  certbot certonly --webroot \
    --non-interactive \
    --agree-tos \
    --keep-until-expiring \
    --email "${CERTBOT_EMAIL}" \
    --webroot-path "${REPOSITORY_DIR}" \
    --deploy-hook "systemctl reload apache2" \
    -d "${DOMAIN}" \
    -d "www.${DOMAIN}"

  apache2ctl configtest
  systemctl reload apache2

  if command -v systemctl >/dev/null 2>&1; then
    systemctl enable --now certbot.timer
  fi
fi

echo "Nasazení je hotové: https://${DOMAIN}/"
