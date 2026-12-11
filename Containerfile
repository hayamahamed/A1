FROM ghcr.io/hayamahamed/a2:latest  
RUN set -eux; \
    dnf install -y dracut-live livesys-scripts grub2-pc-modules; \
    case "$(uname -m)" in \
      x86_64)  efi=x64 ;; \
      aarch64) efi=aa64 ;; \
    esac; \
    dnf install -y "grub2-efi-$efi-cdboot"; \
    mkdir -p "$(realpath /root)"; \
    kver=$(ls /usr/lib/modules | head -n1); \
    DRACUT_NO_XATTR=1 dracut --force --zstd --no-hostonly \
      --add "dmsquash-live dmsquash-live-autooverlay" \
      "/usr/lib/modules/$kver/initramfs.img" "$kver"; \
    mkdir -p /boot/efi; \
    cp -a /usr/lib/efi/*/*/EFI /boot/efi/; \
    cp /boot/efi/EFI/fedora/grub$efi.efi /boot/efi/EFI/BOOT/fb$efi.efi; \
    systemctl enable livesys.service livesys-late.service

COPY iso.yaml /usr/lib/bootc-image-builder/iso.yaml
