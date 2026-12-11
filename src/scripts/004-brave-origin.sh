#!/usr/bin/bash
set -euo pipefail

DESKTOP="brave-origin.desktop"

# 1. repo + key
curl -fL --retry 3 -o /etc/yum.repos.d/brave-browser.repo \
    https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc

# 2. install (dnf may exit nonzero from Brave's scriptlet, so rpm -q decides)
mkdir -p /var/opt
dnf install -y --refresh brave-origin || true
rpm -q brave-origin >/dev/null

# 3. move the /opt payload into the image, like rpm-ostree does
mkdir -p /usr/lib/opt /usr/lib/tmpfiles.d
mv /var/opt/brave.com /usr/lib/opt/brave.com
cat > /usr/lib/tmpfiles.d/pkg-brave.com.conf <<'EOF'
d /var/opt 0755 root root -
L+ /var/opt/brave.com - - - - ../../usr/lib/opt/brave.com
EOF
chmod 4755 /usr/lib/opt/brave.com/brave-origin/chrome-sandbox

# 4. remove the updater cron and the repo files
rm -f /etc/cron.daily/brave-origin /etc/yum.repos.d/brave-*.repo

# 5. default browser
[[ -f /usr/share/applications/$DESKTOP ]] || { echo "missing $DESKTOP"; exit 1; }
cat > /usr/share/applications/mimeapps.list <<EOF
[Default Applications]
text/html=$DESKTOP
application/xhtml+xml=$DESKTOP
x-scheme-handler/http=$DESKTOP
x-scheme-handler/https=$DESKTOP
x-scheme-handler/about=$DESKTOP
x-scheme-handler/unknown=$DESKTOP
EOF
cp /usr/share/applications/mimeapps.list /etc/xdg/mimeapps.list

dnf clean all
