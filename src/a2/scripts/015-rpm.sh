#! /usr/bin/env bash
set -euxo pipefail

RELEASE_URL="https://github.com/carbonwarp/12/releases/download"


case $(uname -m) in
        amd64|x86_64) KARCH=x86_64 EFI=x64    ;;
        arm64|aarch64) KARCH=aarch64 EFI=aa64 ;;
        *) echo "Unsupported Arch" && exit 1  ;;
esac

# Our packages: name -> version
# URL = $RELEASE_URL/<name>-<version>/<name>.rpm
declare -A PKGS=(
  [seza]=v2.0.0
  [software]=latest
  [carbonwarp-backgrounds]=latest
  [clearui]=latest
  [browsing-exp]=latest
  [carbonwarp-logos]=latest
  [luna]=latest
)

# Our arch-specific packages: name -> version
# URL = $RELEASE_URL/<name>-<version>/<name>-<KARCH>.rpm
declare -A PKGS_ARCH=(
  [filinux]=latest
)

ADD=(
  anaconda-live
  libblockdev-{btrfs,lvm,dm}
  udisks2-btrfs
  yq
  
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

  gnome-shell-extension-dash-to-dock
  gnome-shell-extension-caffeine
  gnome-shell-extension-places-menu
  gnome-shell-extension-apps-menu
  
  grub2-efi-$EFI-cdboot
)

# Packages to remove (skipped if not installed)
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
  gnome-shell-extension-launch-new-instance
  gnome-shell-extension-background-logo
  gnome-shell-extension-window-list
)


packages() {

        for package in "${ADD[@]}"; do
          dnf install -y "$package"
        done

        for package in "${!PKGS[@]}"; do
          version="${PKGS[$package]}"
          dnf install -y "$RELEASE_URL/$package-$version/$package.rpm"
        done

        for package in "${!PKGS_ARCH[@]}"; do
          version="${PKGS_ARCH[$package]}"
          dnf install -y "$RELEASE_URL/$package-$version/$package-$KARCH.rpm"
        done
        
        for package in "${REMOVE[@]}"; do
                if rpm -q "$package" >/dev/null 2>&1; then
                  dnf remove -y "$package"
                fi
        done


}

packages
dnf clean all
