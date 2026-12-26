#! /usr/bin/env bash
set -euxo pipefail

mkdir -p /usr/{lib,etc}

printf "carbonwarp" > /etc/hostname             && cat /etc/hostname
printf "carbonwarp" > /usr/etc/hostname         && cat /usr/etc/hostname
echo "127.0.0.1 carbonwarp" >> /usr/etc/hosts   && cat /usr/etc/hosts



