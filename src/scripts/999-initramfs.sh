#!/usr/bin/env bash
set -euxo pipefail

# Prepare a Fedora atomic image for live boot + install (not for UKI-based images)


# /root is a symlink on atomic systems, so make sure its target exists
mkdir -p "$(realpath /root)"

set -euo pipefail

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

# EFI files for the live media
mkdir -p /boot/efi
cp -a /usr/lib/efi/*/*/EFI /boot/efi/
# Intentionally replace the fallback loader with GRUB
cp "/boot/efi/EFI/fedora/grub${efi}.efi" "/boot/efi/EFI/BOOT/fb${efi}.efi"

systemctl enable livesys.service livesys-late.service
