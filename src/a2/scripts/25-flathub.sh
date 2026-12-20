#! /usr/bin/env bash
set -euxo pipefail

rm -f /usr/lib/systemd/system/flatpak-add-fedora-repos.service
rm -f /usr/lib/systemd/system/*.wants/flatpak-add-fedora-repos.service
rm -f /usr/share/flatpak/remotes.d/fedora*.flatpakrepo
rm -f /etc/flatpak/remotes.d/fedora*.flatpakrepo

# Add Flathub system-wide
mkdir -p /etc/flatpak/remotes.d
curl --retry 3 -fsSL -o /etc/flatpak/remotes.d/flathub.flatpakrepo \
  https://dl.flathub.org/repo/flathub.flatpakrepo
