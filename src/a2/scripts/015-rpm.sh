#! /usr/bin/env bash
set -euxo pipefail

# version bumps, add/remove packages

RELEASE_URL="https://github.com/carbonwarp/12/releases/download"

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

# Distro packages to install (@KARCH@ and @EFI@ are filled in per arch)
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

  grub2-efi-@EFI@-cdboot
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
  gnome-shell-extension-places-menu
  gnome-shell-extension-launch-new-instance
  gnome-shell-extension-apps-menu
  gnome-shell-extension-background-logo
  gnome-shell-extension-window-list
)

#  LOGIC 

KARCH=""
EFI=""
INSTALL=()   # final list handed to dnf

detect_arch() {
  # RPM packages use kernel naming conventions
  case "$1" in
    amd64|x86_64)  KARCH=x86_64 ; EFI=x64  ;;
    arm64|aarch64) KARCH=aarch64; EFI=aa64 ;;
    *) echo "Unsupported arch: $1" >&2; exit 1 ;;
  esac
}

build_install_list() {
  local name pkg

  # Distro packages, with placeholders resolved
  for pkg in "${ADD[@]}"; do
    pkg=${pkg//@KARCH@/$KARCH}
    pkg=${pkg//@EFI@/$EFI}
    INSTALL+=("$pkg")
  done

  # Our packages (sorted for deterministic order)
  for name in $(printf '%s\n' "${!PKGS[@]}" | sort); do
    INSTALL+=("$RELEASE_URL/${name}-${PKGS[$name]}/${name}.rpm")
  done

  # Our arch-specific packages
  for name in $(printf '%s\n' "${!PKGS_ARCH[@]}" | sort); do
    INSTALL+=("$RELEASE_URL/${name}-${PKGS_ARCH[$name]}/${name}-${KARCH}.rpm")
  done
}

remove_packages() {
  local r to_remove=()
  for r in "${REMOVE[@]}"; do
    echo "Checking $r"
    if rpm -q "$r" >/dev/null 2>&1; then
      to_remove+=("$r")
    fi
  done
  if ((${#to_remove[@]})); then
    dnf remove -y "${to_remove[@]}"
  fi
}

install_packages() {
  dnf install -y "${INSTALL[@]}"
}

main() {
  local targetarch=${1:?usage: $0 <arch>}
  detect_arch "$targetarch"
  build_install_list
  remove_packages
  install_packages
  dnf clean all
}

main "$@"
