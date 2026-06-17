#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="/etc/ssl/bolt"
SOURCE_BASE_URL="https://raw.githubusercontent.com/AdminBolt/UpdateMyWildcardSSL/refs/heads/main/ssl/myboltip.com"

FILES=(ca.pem cert.pem fullchain.pem privkey.pem)
SERVICES_RELOAD=(bolt-nginx dovecot postfix rspamd)
SERVICES_RESTART=(vsftpd)

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required" >&2
  exit 1
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

install -d -m 755 "${TARGET_DIR}"

for file in "${FILES[@]}"; do
  url="${SOURCE_BASE_URL}/${file}"
  echo "Downloading ${file}..."
  curl -fsSL "${url}" -o "${tmpdir}/${file}"
  install -m 644 "${tmpdir}/${file}" "${TARGET_DIR}/${file}"
done

chmod 600 "${TARGET_DIR}/privkey.pem"

echo "Updated SSL files in ${TARGET_DIR}:"
ls -l "${TARGET_DIR}"

echo "Reloading services..."
for service in "${SERVICES_RELOAD[@]}"; do
  echo "  systemctl reload ${service}"
  systemctl reload "${service}"
done

echo "Restarting services..."
for service in "${SERVICES_RESTART[@]}"; do
  echo "  systemctl restart ${service}"
  systemctl restart "${service}"
done

echo "Done."
