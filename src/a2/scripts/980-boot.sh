#! /usr/bin/env bash

case "$TARGETARCH" in
  amd64|x86_64)  KARCH=x86_64 ; EFI=x64  ;;
  arm64|aarch64) KARCH=aarch64; EFI=aa64 ;;
  *) echo "Unsupported arch: $TARGETARCH" >&2; exit 1 ;;
esac

mkdir -p /boot/efi
cp -a /usr/lib/efi/*/*/EFI /boot/efi/
cp /boot/efi/EFI/fedora/grub$EFI.efi /boot/efi/EFI/BOOT/fb$EFI.efi


