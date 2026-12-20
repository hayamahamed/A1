#! /usr/bin/env bash
set -euo pipefail

ENABLE=(
  # Live Media
  livesys.service
  livesys-late.service

  # Security
  seza.service
)

DISABLE=(
  rpm-ostreed-automatic.timer
  flatpak-add-fedora-repos.service
)

for E in "${ENABLE[@]}"; do
  systemctl enable "$E"
done

for D in "${DISABLE[@]}"; do
  # Unit may not exist in this base image; still removes dangling symlinks
  systemctl disable "$D" || true
done
