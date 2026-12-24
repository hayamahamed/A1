#! /usr/bin/env bash
set -euxo pipefail

mkdir -p /usr/{lib,etc}

printf "carbonwarp" > /etc/hostname             && cat /etc/hostname
printf "carbonwarp" > /usr/etc/hostname         && cat /usr/etc/hostname
echo "127.0.0.1 carbonwarp" >> /usr/etc/hosts   && cat /usr/etc/hosts



# REPO 
sed -i -E \
    -e '/^name=/{' \
    -e '  s/ ?\$releasever//g' \
    -e '  s/ ?- \$basearch//g' \
    -e '  s/ ?\$basearch//g' \
    -e "  s/^name=Fedora/name=Carbonwarp/" \
    -e '}' \
    /etc/yum.repos.d/fedora*.repo
