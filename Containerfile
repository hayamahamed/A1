FROM ghcr.io/hayamahamed/a2:latest  
RUN set -eux; \
    dnf install -y dracut-live livesys-scripts grub2-pc-modules; \
    case "$(uname -m)" in \
      x86_64)  efi=x64 ;; \
      aarch64) efi=aa64 ;; \
    esac; \
    dnf install -y "grub2-efi-$efi-cdboot"; \
    mkdir -p "$(realpath /root)"; \

    cp -a /usr/lib/efi/*/*/EFI /boot/efi/; \
    cp /boot/efi/EFI/fedora/grub$efi.efi /boot/efi/EFI/BOOT/fb$efi.efi; \
    systemctl enable livesys.service livesys-late.service

