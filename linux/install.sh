#!/usr/bin/env bash
#
# AnonymousService - Linux installer
# Auto-detects distribution family and CPU architecture, then installs
# ByeDPI (a cross-platform DPI circumvention proxy) as a systemd service.
#
# Usage: sudo bash install.sh
#

set -euo pipefail

APP_NAME="AnonymousService"
INSTALL_DIR="/opt/anonymousservice"
BYEDPI_VERSION="0.17.3"
# Asset filenames use the version without the leading zero (e.g. 17.3)
BYEDPI_ASSET_VERSION="${BYEDPI_VERSION#0.}"
BYEDPI_REPO="hufrea/byedpi"
SERVICE_NAME="anonymousservice"
CONFIG_FILE="${INSTALL_DIR}/anonymousservice.conf"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"

# ---------- helpers ----------
log() { echo "[${APP_NAME}] $*"; }
die() { echo "[${APP_NAME}] ERROR: $*" >&2; exit 1; }

require_root() {
    if [ "$(id -u)" -ne 0 ]; then
        die "This installer must be run as root (use: sudo bash install.sh)."
    fi
}

detect_distro() {
    if [ ! -f /etc/os-release ]; then
        die "/etc/os-release not found; unsupported distribution."
    fi
    # shellcheck disable=SC1091
    . /etc/os-release
    DISTRO_ID="${ID:-unknown}"
    DISTRO_LIKE="${ID_LIKE:-}"
    case "${DISTRO_ID} ${DISTRO_LIKE}" in
        *debian*|*ubuntu*|*linuxmint*|*pop*|*kali*|*raspbian*)
            PKG_MGR="apt" ;;
        *fedora*|*rhel*|*centos*|*rocky*|*almalinux*|*amzn*)
            if command -v dnf >/dev/null 2>&1; then PKG_MGR="dnf"; else PKG_MGR="yum"; fi ;;
        *arch*|*manjaro*|*endeavouros*)
            PKG_MGR="pacman" ;;
        *opensuse*|*suse*)
            PKG_MGR="zypper" ;;
        *alpine*)
            PKG_MGR="apk" ;;
        *gentoo*)
            PKG_MGR="emerge" ;;
        *)
            die "Unsupported distribution: ${DISTRO_ID} (${DISTRO_LIKE})." ;;
    esac
    log "Detected distribution: ${DISTRO_ID} (package manager: ${PKG_MGR})"
}

install_deps() {
    log "Installing dependencies..."
    case "${PKG_MGR}" in
        apt)
            apt-get update -y
            DEBIAN_FRONTEND=noninteractive apt-get install -y curl tar ca-certificates
            ;;
        dnf)
            dnf install -y curl tar ca-certificates
            ;;
        yum)
            yum install -y curl tar ca-certificates
            ;;
        pacman)
            pacman -Sy --noconfirm curl tar ca-certificates
            ;;
        zypper)
            zypper --non-interactive install curl tar ca-certificates
            ;;
        apk)
            apk add --no-cache curl tar ca-certificates
            ;;
        emerge)
            emerge -q net-misc/curl app-arch/tar
            ;;
        *)
            die "Unknown package manager: ${PKG_MGR}" ;;
    esac
}

detect_arch() {
    local machine
    machine="$(uname -m)"
    case "${machine}" in
        x86_64|amd64) ARCH="x86_64" ;;
        i386|i486|i586|i686) ARCH="i686" ;;
        aarch64|arm64) ARCH="aarch64" ;;
        armv7l|armv7) ARCH="armv7l" ;;
        armv6l|armv6) ARCH="armv6" ;;
        mips) ARCH="mips" ;;
        mipsel) ARCH="mipsel" ;;
        powerpc|ppc) ARCH="powerpc" ;;
        *)
            die "Unsupported CPU architecture: ${machine}" ;;
    esac
    log "Detected architecture: ${machine} -> ${ARCH}"
}

download_byedpi() {
    local script_dir
    script_dir="$(cd "$(dirname "$0")" && pwd)"
    local bundled="${script_dir}/bin/${ARCH}/ciadpi"
    mkdir -p "${INSTALL_DIR}"
    if [ -f "${bundled}" ]; then
        log "Using bundled ByeDPI binary for ${ARCH} (offline install)."
        install -m 0755 "${bundled}" "${INSTALL_DIR}/byedpi"
    else
        local ver_num="${BYEDPI_VERSION#v}"
        local asset="byedpi-${BYEDPI_ASSET_VERSION}-${ARCH}.tar.gz"
        local url="https://github.com/${BYEDPI_REPO}/releases/download/v${ver_num}/${asset}"
        local tmpdir
        tmpdir="$(mktemp -d)"
        log "No bundled binary found; downloading ByeDPI ${BYEDPI_VERSION} for ${ARCH}..."
        log "URL: ${url}"
        if ! curl -fL --progress-bar -o "${tmpdir}/${asset}" "${url}"; then
            die "Download failed. Check your internet connection or architecture support."
        fi
        log "Extracting..."
        tar -xzf "${tmpdir}/${asset}" -C "${tmpdir}"
        local bin
        bin="$(find "${tmpdir}" -type f ! -name '*.tar.gz' | head -n1)"
        if [ -z "${bin}" ]; then
            die "byedpi binary not found in archive."
        fi
        install -m 0755 "${bin}" "${INSTALL_DIR}/byedpi"
        rm -rf "${tmpdir}"
        log "Installed binary to ${INSTALL_DIR}/byedpi"
    fi
    # keep a copy of the blacklist for reference
    if [ -f "${script_dir}/b.txt" ]; then
        cp "${script_dir}/b.txt" "${INSTALL_DIR}/b.txt"
    fi
}

write_config() {
    cat > "${CONFIG_FILE}" <<'EOF'
# AnonymousService (Linux) configuration
# Arguments passed to ciadpi (ByeDPI). Edit and restart the service.
# Default: local SOCKS5 proxy on 127.0.0.1:1080, applying DPI bypass
# to the domains listed in b.txt (same blacklist idea as Windows build).
ANONYMOUS_ARGS="--ip 127.0.0.1 --port 1080 --hosts /opt/anonymousservice/b.txt"
EOF
    log "Wrote config: ${CONFIG_FILE}"
}

write_wrapper() {
    cat > "${INSTALL_DIR}/start.sh" <<'EOF'
#!/bin/sh
# Load user configuration
. /opt/anonymousservice/anonymousservice.conf
exec /opt/anonymousservice/byedpi $ANONYMOUS_ARGS
EOF
    chmod 0755 "${INSTALL_DIR}/start.sh"
    log "Wrote wrapper: ${INSTALL_DIR}/start.sh"
}

setup_dns() {
    local resolv="/etc/resolv.conf"
    local backup="/etc/resolv.conf.anonymousservice.bak"
    if [ ! -f "${backup}" ]; then
        if [ -f "${resolv}" ]; then
            cp -a "${resolv}" "${backup}"
            log "Backed up ${resolv} to ${backup}"
        fi
    fi
    # Use Yandex DNS (same family as the Windows build) while installed.
    cat > "${resolv}" <<'EOF'
# Managed by AnonymousService
nameserver 77.88.8.8
nameserver 77.88.8.1
nameserver 2a02:6b8::feed:0ff
EOF
    log "Configured Yandex DNS in ${resolv}"
}

write_service() {
    cat > "${SERVICE_FILE}" <<EOF
[Unit]
Description=AnonymousService (ByeDPI) DPI circumvention proxy
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=${INSTALL_DIR}/start.sh
Restart=on-failure
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    systemctl enable "${SERVICE_NAME}.service"
    log "Created and enabled systemd service: ${SERVICE_NAME}"
}

start_service() {
    systemctl restart "${SERVICE_NAME}.service" || systemctl start "${SERVICE_NAME}.service"
    log "Service started. Status:"
    systemctl --no-pager --full status "${SERVICE_NAME}.service" | head -n 12
}

main() {
    require_root
    detect_distro
    install_deps
    detect_arch
    download_byedpi
    write_config
    write_wrapper
    setup_dns
    write_service
    start_service
    log "Installation complete."
    log "SOCKS5 proxy: 127.0.0.1:1080"
    log "Edit ${CONFIG_FILE} then: systemctl restart ${SERVICE_NAME}"
    log "Uninstall: sudo bash $(dirname "$0")/remove.sh"
}

main "$@"
