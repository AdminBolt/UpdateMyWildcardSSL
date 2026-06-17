#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="/etc/ssl/bolt"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="${SCRIPT_DIR}/ssl/myboltip.com"

FILES=(ca.pem cert.pem fullchain.pem privkey.pem)
SERVICES=(bolt-nginx vsftpd dovecot postfix rspamd)

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

if [[ ! -d "${SOURCE_DIR}" ]]; then
  echo "Source directory not found: ${SOURCE_DIR}" >&2
  exit 1
fi

for file in "${FILES[@]}"; do
  if [[ ! -f "${SOURCE_DIR}/${file}" ]]; then
    echo "Missing source file: ${SOURCE_DIR}/${file}" >&2
    exit 1
  fi
done

install -d -m 755 "${TARGET_DIR}"

for file in "${FILES[@]}"; do
  install -m 644 "${SOURCE_DIR}/${file}" "${TARGET_DIR}/${file}"
done

chmod 600 "${TARGET_DIR}/privkey.pem"

echo "Updated SSL files in ${TARGET_DIR}:"
ls -l "${TARGET_DIR}"

echo "Reloading services..."
for service in "${SERVICES[@]}"; do
  echo "  systemctl reload ${service}"
  systemctl reload "${service}"
done

echo "Done."
