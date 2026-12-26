#!/usr/bin/env bash
set -euxo pipefail

RPM_EXT=(
  gnome-shell-extension-just-perfection
  gnome-shell-extension-dash-to-dock
  gnome-shell-extension-caffeine
  gnome-shell-extension-places-menu
  gnome-shell-extension-apps-menu
)

GNOME_VERSION=50
EXT_IDS=(
 3628    # arcmenu@arcmenu.com
 1708    # transparent-top-bar@zhanghai.me
 7065    # tilingshell@ferrarodomenico.com
 5263    # gtk4-ding@smedius.gitlab.com
 11599   # sticky-notes@johanan.in
 11414   # global-menu@unmade.space
)

for RPM_EXT in ${RPM_EXT[@]}; do
   dnf install -y "$RPM_EXT"
done

DEST=/usr/share/gnome-shell/extensions
EGO="https://extensions.gnome.org"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$DEST"
UUIDS=()

for id in "${EXT_IDS[@]}"; do
    echo ">> Extension $id (GNOME $GNOME_VERSION)"

    info="$(curl -fsSL "$EGO/extension-info/?pk=$id&shell_version=$GNOME_VERSION")"

    uuid="$(jq -er '.uuid' <<<"$info")" \
        || { echo "!! $id: no uuid in response" >&2; exit 1; }
    dl="$(jq -er '.download_url' <<<"$info")" \
        || { echo "!! $id ($uuid): no build for GNOME $GNOME_VERSION" >&2; exit 1; }

    curl -fsSL -o "$TMP/$uuid.zip" "$EGO$dl"

    rm -rf "${DEST:?}/$uuid"
    mkdir -p "$DEST/$uuid"
    unzip -q -o "$TMP/$uuid.zip" -d "$DEST/$uuid"

    # compile schemas if the zip shipped only the XML
    if compgen -G "$DEST/$uuid/schemas/*.gschema.xml" >/dev/null \
       && [ ! -f "$DEST/$uuid/schemas/gschemas.compiled" ]; then
        glib-compile-schemas "$DEST/$uuid/schemas"
    fi

    UUIDS+=("$uuid")
    echo "   installed $uuid"
done

chmod -R a+rX "$DEST"

# enable them by default for all users via dconf
mkdir -p /etc/dconf/db/local.d /etc/dconf/profile
list="$(printf "'%s'," "${UUIDS[@]}")"
cat > /etc/dconf/db/local.d/50-gnome-extensions <<EOF
[org/gnome/shell]
enabled-extensions=[${list%,}]
EOF

if [ ! -f /etc/dconf/profile/user ]; then
    printf 'user-db:user\nsystem-db:local\n' > /etc/dconf/profile/user
fi

dconf update
echo "Done: ${UUIDS[*]}"

patch_e(){
  sed -i 's/const welcome = existed ? null : welcomeNote(this._workAreas(), store.next_id, this._workspace());/const welcome = null;/' /usr/share/gnome-shell/extensions/sticky-notes@johanan.in/notes.js
}

patch_e
