#!/usr/bin/env bash
set -euo pipefail

case "$OS_ARCH" in
    x86_64)
        dnf5 install -y https://github.com/carbonwarp/12/releases/download/filee-latest/filee-x86_64.rpm
        dnf5 install -y https://github.com/brave/brave-browser/releases/download/v1.99.57/brave-origin-1.99.57-1.x86_64.rpm
        ;;
    aarch64)
        dnf5 install -y https://github.com/carbonwarp/12/releases/download/filee-latest/filee-arm64.rpm
        dnf5 install -y https://github.com/brave/brave-browser/releases/download/v1.99.57/brave-origin-1.99.57-1.aarch64.rpm
        ;;
    *)
        echo "Unsupported architecture: $OS_ARCH" >&2
        exit 1
        ;;
esac

