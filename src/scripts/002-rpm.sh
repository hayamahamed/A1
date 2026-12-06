#! /usr/bin/env bash
set -euxo pipefail

TARGETARCH=$1 # RPM PACKAGES USE KERNEL NAMING CONVENTIONS
case "$TARGETARCH" in
  amd64|x86_64)  KARCH=x86_64  ;;
  arm64|aarch64) KARCH=aarch64 ;;
  *) echo "Unsupported arch: $TARGETARCH" >&2; exit 1 ;;
esac

ADD=(
 dnf-plugins-core
 
 plymouth-graphics-libs
 plymouth-plugin-script
 plymouth-plugin-two-step
 plymouth-plugin-label
 plymouth-scripts
  
 gnome-shell-extension-caffeine  
 
 https://github.com/carbonwarp/12/releases/download/cw-software-latest/cw-software.rpm
 https://github.com/carbonwarp/12/releases/download/carbonwarp-backgrounds-latest/carbonwarp-backgrounds.rpm
 https://github.com/carbonwarp/12/releases/download/clearui-latest/clearui.rpm
 https://github.com/carbonwarp/12/releases/download/browsing-exp-latest/browsing-exp.rpm
 https://github.com/carbonwarp/12/releases/download/carbonwarp-logos-latest/carbonwarp-logos.rpm
 
 # Architecture specific
 https://github.com/carbonwarp/12/releases/download/filee-latest/filee-${KARCH}.rpm

)

REMOVE=(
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


ls -ld /opt /opt/brave.com /usr/lib/opt/brave.com 2>&1 || true
readlink -f /opt/brave.com || true
dnf config-manager addrepo \
  --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo

dnf install -y brave-origin
rm -f /etc/yum.repos.d/brave-browser.repo
ls -ld /opt /opt/brave.com /usr/lib/opt/brave.com 2>&1 || true
readlink -f /opt/brave.com || true

