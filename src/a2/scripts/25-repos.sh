#! /usr/bin/env bash
set -euxo pipefail

# Add RPM Fusion
VER=$(. /etc/os-release && echo "$VERSION_ID")
dnf install -y \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${VER}.noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${VER}.noarch.rpm"
  
# Rebrand RPM Repos : name, ID, and file name
shopt -s nullglob
for repo in /etc/yum.repos.d/fedora*.repo; do
    sed -iE \
        -e '/^name=/{' \
        -e '  s/ ?\$releasever//g' \
        -e '  s/ ?(- )?\$basearch//g' \
        -e '  s/^name=Fedora/name=Carbonwarp/' \
        -e '}' \
        -e 's/^\[fedora/[carbonwarp/' \
        "$repo"

    file="${repo##*/}"
    mv -f "$repo" "/etc/yum.repos.d/carbonwarp${file#fedora}"
done
shopt -u nullglob

# Add Flathub Repo
rm -f /usr/lib/systemd/system/flatpak-add-fedora-repos.service
rm -f /usr/lib/systemd/system/*.wants/flatpak-add-fedora-repos.service
rm -f /usr/share/flatpak/remotes.d/fedora*.flatpakrepo
rm -f /etc/flatpak/remotes.d/fedora*.flatpakrepo

mkdir -p /etc/flatpak/remotes.d
curl --retry 3 -fsSL -o /etc/flatpak/remotes.d/flathub.flatpakrepo \
  https://dl.flathub.org/repo/flathub.flatpakrepo
