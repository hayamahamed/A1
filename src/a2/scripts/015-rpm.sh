#! /usr/bin/env bash
set -euxo pipefail

RELEASE_URL="https://github.com/carbonwarp/12/releases/download"

case $(uname -m) in
        amd64|x64_86) KARCH=x64_86 EFI=x64 ;;
        arm64|aarch64) KARCH=aarch64 EFI=aa64 ;;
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

  gnome-shell-extension-caffeine

  grub2-efi-$KARCH-cdboot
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


INSTALL=()
install_package_name() {
  # Our packages (sorted for deterministic order)
  for name in $(printf '%s\n' "${!PKGS[@]}" | sort); do
    INSTALL+=("$RELEASE_URL/${name}-${PKGS[$name]}/${name}.rpm")
  done

  # Our arch-specific packages
  for name in $(printf '%s\n' "${!PKGS_ARCH[@]}" | sort); do
    INSTALL+=("$RELEASE_URL/${name}-${PKGS_ARCH[$name]}/${name}-${KARCH}.rpm")
  done
}

packages() {
  for PACKAGES in ${ADD[@]}; do
     dnf install -y ${PACKAGES}
  done
  
  install_package_name 
  for CWPACKAGES in ${INSTALL[@]}; do
     dnf install -y ${CWPACKAGES}
  done
  
  for R_PACKAGES in ${REMOVE[@]}; do
     dnf remove -y ${R_PACKAGES}
  done
}

dnf clean all
