#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="/etc/ssl/bolt"
SOURCE_BASE_URL="https://raw.githubusercontent.com/AdminBolt/UpdateMyWildcardSSL/refs/heads/main/ssl/myboltip.com"

FILES=(ca.pem cert.pem fullchain.pem privkey.pem)
SERVICES_RELOAD=(bolt-nginx dovecot postfix rspamd)
SERVICES_RESTART=(vsftpd)

if [[ -t 1 ]]; then
  RED='\033[0;31m'
  GREEN='\033[0;32m'
  YELLOW='\033[1;33m'
  BLUE='\033[0;34m'
  CYAN='\033[0;36m'
  BOLD='\033[1m'
  RESET='\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' CYAN='' BOLD='' RESET=''
fi

info() { echo -e "${BLUE}▸${RESET} $*"; }
success() { echo -e "${GREEN}✓${RESET} $*"; }
warn() { echo -e "${YELLOW}⚠${RESET} $*" >&2; }
error() { echo -e "${RED}✗${RESET} $*" >&2; }
step() { echo -e "\n${BOLD}${CYAN}$*${RESET}"; }

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  error "Run as root: sudo $0"
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  error "curl is required"
  exit 1
fi

if ! command -v bolt-cli >/dev/null 2>&1; then
  error "bolt-cli is required"
  exit 1
fi

step "Checking panel domain"
admin_url="$(bolt-cli admin-url)"
info "Admin URL: ${BOLD}${admin_url}${RESET}"

if [[ "${admin_url}" != *myboltip.com* ]]; then
  warn "This panel uses a custom domain — the wildcard certificate is for *.myboltip.com only."
  warn "Skipping SSL update."
  exit 0
fi

success "Panel uses *.myboltip.com — proceeding"

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

step "Installing SSL certificates"
install -d -m 755 "${TARGET_DIR}"

for file in "${FILES[@]}"; do
  url="${SOURCE_BASE_URL}/${file}"
  info "Downloading ${file}..."
  curl -fsSL "${url}" -o "${tmpdir}/${file}"
  install -m 644 "${tmpdir}/${file}" "${TARGET_DIR}/${file}"
  success "Installed ${file}"
done

chmod 600 "${TARGET_DIR}/privkey.pem"

info "Files in ${TARGET_DIR}:"
ls -l "${TARGET_DIR}"

step "Reloading services"
for service in "${SERVICES_RELOAD[@]}"; do
  info "systemctl reload ${service}"
  systemctl reload "${service}"
  success "Reloaded ${service}"
done

step "Restarting services"
for service in "${SERVICES_RESTART[@]}"; do
  info "systemctl restart ${service}"
  systemctl restart "${service}"
  success "Restarted ${service}"
done

echo ""
success "Done."
