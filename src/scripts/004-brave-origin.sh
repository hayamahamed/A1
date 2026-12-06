#!/usr/bin/bash
set -euo pipefail

REPO_URL="https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo"
KEY_URL="https://brave-browser-rpm-release.s3.brave.com/brave-core.asc"
PKG="brave-origin"

# 1. repo + key
curl -fL --retry 3 -o /etc/yum.repos.d/brave-browser.repo "$REPO_URL"
rpm --import "$KEY_URL"

# 2. /opt is a symlink to /var/opt on ostree, and /var/opt may not exist at build time
mkdir -p /var/opt

# 3. install with retry + cache refresh
#    dnf can exit nonzero because of Brave's scriptlet exit code, so success = rpm -q
installed=0
for attempt in 1 2 3; do
    dnf install -y "$PKG" || true
    if rpm -q "$PKG" >/dev/null 2>&1; then
        installed=1
        break
    fi
    echo "brave-origin install attempt $attempt failed, refreshing metadata"
    dnf clean all
    dnf makecache --refresh || true
    sleep 5
done
[[ $installed -eq 1 ]] || { echo "brave-origin failed to install"; exit 1; }

# 4. make the /opt payload part of the immutable image
if [[ -d /var/opt/brave.com ]]; then
    mv /var/opt/brave.com /usr/lib/brave.com
    cat > /usr/lib/tmpfiles.d/brave-origin.conf <<'EOF'
L+ /var/opt/brave.com - - - - /usr/lib/brave.com
EOF
fi

# 5. replay the useful scriptlet bits (alternatives)
BIN=/usr/bin/brave-origin
[[ -e "$BIN" || -L "$BIN" ]] || BIN=$(rpm -ql "$PKG" | grep -m1 '/bin/brave' || true)
if [[ -n "$BIN" ]]; then
    alternatives --install /usr/bin/x-www-browser x-www-browser "$BIN" 200 || true
    alternatives --install /usr/bin/gnome-www-browser gnome-www-browser "$BIN" 200 || true
fi

# 6. default browser, using the real desktop file name
DESKTOP=$(basename "$(rpm -ql "$PKG" | grep -m1 '/usr/share/applications/.*\.desktop$')")
echo "Using desktop file: $DESKTOP"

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

# 7. cleanup
dnf clean all
rm -f /etc/yum.repos.d/brave-browser.repo   # optional: remove if you don't want the repo on the final system
