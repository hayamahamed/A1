#!/usr/bin/env bash
set -euxo pipefail

case "$TARGETARCH" in
  amd64|x86_64)  KARCH=x86_64 ; EFI=x64  ;;
  arm64|aarch64) KARCH=aarch64; EFI=aa64 ;;
  *) echo "Unsupported arch: $TARGETARCH" >&2; exit 1 ;;
esac

# /root is a symlink on atomic systems, so make sure its target exists
mkdir -p "$(realpath /root)"

# Disable syslog logging during the build
mkdir -p /etc/dracut.conf.d
echo 'sysloglvl=0' > /etc/dracut.conf.d/99-no-syslog.conf

for kernel_path in /usr/lib/modules/*/; do
  [[ -f "${kernel_path}vmlinuz" ]] || continue
  kver="$(basename "$kernel_path")"
  image="/usr/lib/modules/${kver}/initramfs.img"

  DRACUT_NO_XATTR=1 dracut --force --zstd --no-hostonly --reproducible \
    --add 'ostree bootc dmsquash-live dmsquash-live-autooverlay' \
    --kver "$kver" "$image"
  chmod 0600 "$image"
done
rm /etc/dracut.conf.d/99-no-syslog.conf


