#!/usr/bin/env bash
# Usage: ./bios-iso.sh input.iso output.iso
set -euo pipefail
in=$1 out=$2
work=$(mktemp -d -p "$PWD")
trap 'rm -rf "$work"' EXIT

# Keep the label: the kernel finds the live image by CDLABEL
label=$(blkid -s LABEL -o value "$in")

# Unpack the ISO and pull out its EFI boot image
xorriso -osirrox on -indev "$in" -extract / "$work/tree"
chmod -R u+w "$work/tree"
xorriso -osirrox on -indev "$in" -extract_boot_images "$work/boot/"
efi=$(echo "$work"/boot/eltorito_img*_uefi.img)

# Add GRUB for BIOS
mkdir -p "$work/tree/boot/grub2"
cp -a /usr/lib/grub/i386-pc "$work/tree/boot/grub2/"
grub2-mkimage -O i386-pc-eltorito -p /boot/grub2 \
  -o "$work/tree/boot/grub2/i386-pc/eltorito.img" biosdisk iso9660

# Rebuild as a hybrid BIOS + UEFI ISO
xorriso -as mkisofs -iso-level 3 -R -J -joliet-long -V "$label" \
  -b boot/grub2/i386-pc/eltorito.img \
  -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
  --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
  -eltorito-alt-boot -e --interval:appended_partition_2:all:: -no-emul-boot \
  -append_partition 2 0xef "$efi" -appended_part_as_gpt \
  -o "$out" "$work/tree"
