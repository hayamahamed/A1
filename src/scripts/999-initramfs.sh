#!/usr/bin/env bash
set -euxo pipefail

# Prepare a Fedora atomic image for live boot + install (not for UKI-based images)

case "$(uname -m)" in
  x86_64)  efi=x64 ;;
  aarch64) efi=aa64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

dnf install -y dracut-live livesys-scripts grub2-pc-modules "grub2-efi-${efi}-cdboot"

# /root is a symlink on atomic systems, so make sure its target exists
mkdir -p "$(realpath /root)"

for kernel_path in /usr/lib/modules/*/; do
  kver="$(basename "$kernel_path")"
  image="/usr/lib/modules/${kver}/initramfs.img"

  DRACUT_NO_XATTR=1 dracut --force --zstd --no-hostonly --reproducible \
    --add 'ostree bootc dmsquash-live dmsquash-live-autooverlay' \
    --kver "$kver" "$image"
  chmod 0600 "$image"
done

# EFI files for the live media
mkdir -p /boot/efi
cp -a /usr/lib/efi/*/*/EFI /boot/efi/
# Intentionally replace the fallback loader with GRUB
cp "/boot/efi/EFI/fedora/grub${efi}.efi" "/boot/efi/EFI/BOOT/fb${efi}.efi"

systemctl enable livesys.service livesys-late.service
