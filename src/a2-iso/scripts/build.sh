#!/usr/bin/env bash
set -euxo pipefail

# Create the directory that /root is symlinked to
mkdir -p "$(realpath /root)"

# bwrap tries to write /proc/sys/user/max_user_namespaces which is mounted as ro
# so we need to remount it as rw
mount -o remount,rw /proc/sys

:

systemctl enable livesys.service livesys-late.service

# Set the timezone to UTC
rm -f /etc/localtime
systemd-firstboot --timezone UTC



