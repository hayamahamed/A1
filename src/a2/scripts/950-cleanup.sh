#!/usr/bin/bash
# Final cleanup before 999-initramfs.sh. Leaves only what belongs in a bootc image.
set -euo pipefail


# 1. 
cp -an /usr/etc/. /etc/ || true
rm -rf /usr/etc

# 2. package manager state and caches
rm -rf /var/lib/dnf /var/lib/rpm-state /var/cache/* /var/tmp/*

# 3. logs written during the build
find /var/log -mindepth 1 -delete 2>/dev/null || true

# 4. flatpak data (ship the remote via /etc/flatpak/remotes.d instead)
rm -rf /var/lib/flatpak

# 5. build-time /var/opt symlinks; tmpfiles.d recreates them at boot
find /var/opt -mindepth 1 -maxdepth 1 -type l -delete 2>/dev/null || true

# 6. temp files, but keep /tmp/scripts: the build loop is still running from it
find /tmp -mindepth 1 -maxdepth 1 ! -name scripts -exec rm -rf {} + 2>/dev/null || true

# 7. sanity checks
[[ -d /usr/lib/opt/brave.com ]] || { echo "cleanup: brave payload missing"; exit 1; }
grep -rqs 'brave.com' /usr/lib/tmpfiles.d/ || { echo "cleanup: brave tmpfiles entry missing"; exit 1; }

# iscsi: declare the dirs in tmpfiles.d, then drop them from /var
if [[ -d /var/lib/iscsi ]]; then
    find /var/lib/iscsi -type d -printf 'd %p %#m %u %g - -\n' \
        > /usr/lib/tmpfiles.d/zz-local-iscsi.conf
    rm -rf /var/lib/iscsi
fi

# Livesys
echo 'd /var/lib/livesys 0755 root root - -' > /usr/lib/tmpfiles.d/zz-local-livesys.conf
rm -rf /var/lib/livesys


echo "cleanup done; remaining /var content:"
find /var -mindepth 1 -maxdepth 3 2>/dev/null | head -20 || true


