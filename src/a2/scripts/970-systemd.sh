#! /usr/bin/env bash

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

for E in ${ENABLE[@]}; do
 systemcl enable $S
done

for D in "${DISABLE[@]}"; do
  systemctl disable "$D"
done
