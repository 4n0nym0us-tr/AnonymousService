#!/usr/bin/env bash
#
# AnonymousService - Linux uninstaller
# Usage: sudo bash remove.sh
#

set -euo pipefail

APP_NAME="AnonymousService"
INSTALL_DIR="/opt/anonymousservice"
SERVICE_NAME="anonymousservice"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"

log() { echo "[${APP_NAME}] $*"; }
die() { echo "[${APP_NAME}] ERROR: $*" >&2; exit 1; }

if [ "$(id -u)" -ne 0 ]; then
    die "This uninstaller must be run as root (use: sudo bash remove.sh)."
fi

if systemctl is-active --quiet "${SERVICE_NAME}.service" 2>/dev/null; then
    systemctl stop "${SERVICE_NAME}.service"
fi
if systemctl is-enabled --quiet "${SERVICE_NAME}.service" 2>/dev/null; then
    systemctl disable "${SERVICE_NAME}.service"
fi
rm -f "${SERVICE_FILE}"
systemctl daemon-reload
# Restore DNS if we backed it up
if [ -f /etc/resolv.conf.anonymousservice.bak ]; then
    mv -f /etc/resolv.conf.anonymousservice.bak /etc/resolv.conf
    log "Restored original /etc/resolv.conf"
fi
rm -rf "${INSTALL_DIR}"
log "AnonymousService removed."
