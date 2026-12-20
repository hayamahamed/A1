#! /usr/bin/env bash
set -euxo pipefail

TARGETARCH=$1 # RPM PACKAGES USE KERNEL NAMING CONVENTIONS
RELEASE_URL="https://github.com/carbonwarp/12/releases/download"

case "$TARGETARCH" in
  amd64|x86_64)  KARCH=x86_64 ; EFI=x64  ;;
  arm64|aarch64) KARCH=aarch64; EFI=aa64 ;;
  *) echo "Unsupported arch: $TARGETARCH" >&2; exit 1 ;;
esac


ADD=(
 linux-firmware
 mesa-dri-drivers
 mesa-vulkan-drivers
 nvidia-gpu-firmware

 dnf-plugins-core

 plymouth-graphics-libs
 plymouth-plugin-script
 plymouth-plugin-two-step
 plymouth-plugin-label
 plymouth-scripts

 dracut-live
 livesys-scripts
 grub2-pc-modules
 xorriso
 isomd5sum

 gnome-shell-extension-caffeine
 $RELEASE_URL/core-config-latest/core-config.rpm
 $RELEASE_URL/software-latest/software.rpm
 $RELEASE_URL/carbonwarp-backgrounds-latest/carbonwarp-backgrounds.rpm
 $RELEASE_URL/clearui-latest/clearui.rpm
 $RELEASE_URL/browsing-exp-latest/browsing-exp.rpm
 $RELEASE_URL/carbonwarp-logos-latest/carbonwarp-logos.rpm

 # Architecture specific
 $RELEASE_URL/filinux-latest/filinux-${KARCH}.rpm
 grub2-efi-${EFI}-cdboot

)


REMOVE=(
 fedora-flathub-remote
 gnome-software
 gnome-tour
 yelp
 malcontent-control
 firefox
 firefox-langpacks
 toolbox
 gnome-backgrounds
 f44-backgrounds-gnome
 f44-backgrounds-base
 fedora-workstation-backgrounds
 fedora-logos
 fedora-logos-httpd
 fedora-logos-classic
 gnome-shell-extension-places-menu
 gnome-shell-extension-launch-new-instance
 gnome-shell-extension-apps-menu
 gnome-shell-extension-background-logo
 gnome-shell-extension-window-list
)

for R in ${REMOVE[@]}; do
   echo "Removing $R"
   if rpm -q "$R" >/dev/null 2>&1; then
     sudo dnf remove -y "$R"
  fi
done

for A in ${ADD[@]}; do
   echo "Adding $A"
   dnf install -y $A
done

dnf clean all
