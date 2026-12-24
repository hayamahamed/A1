#!/usr/bin/env bash
# Print a PINS entry for an extension.
#   ./ext-hash.sh <id|uuid> [version]
# Without a version, uses the release listed for GNOME $GNOME_VERSION.
set -euo pipefail

GNOME_VERSION="${GNOME_VERSION:-50}"
EGO="https://extensions.gnome.org"
die() { echo "!! $*" >&2; exit 1; }

[ $# -ge 1 ] && [ $# -le 2 ] || die "usage: $0 <id|uuid> [version]"
key="$1"
ver="${2:-}"

if [[ $key =~ ^[0-9]+$ ]]; then query="pk=$key"; else query="uuid=$key"; fi
info="$(curl -fsSL "$EGO/extension-info/?$query&shell_version=$GNOME_VERSION")" \
    || die "$key: lookup failed"
uuid="$(jq -er .uuid <<<"$info")" || die "$key: no uuid in response"

if [ -z "$ver" ]; then
    ver="$(jq -er --arg v "$GNOME_VERSION" '.shell_version_map[$v].version' <<<"$info")" \
        || die "$uuid: no release for GNOME $GNOME_VERSION"
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
curl -fsSL --retry 3 -o "$tmp" \
    "$EGO/extension-data/${uuid//@/}.v$ver.shell-extension.zip" \
    || die "$uuid: cannot download v$ver"

unzip -p "$tmp" metadata.json |
    jq -e --arg v "$GNOME_VERSION" '."shell-version" | index($v)' >/dev/null \
    || echo "!! warning: $uuid v$ver doesn't list GNOME $GNOME_VERSION" >&2

sha="$(sha256sum "$tmp" | cut -d' ' -f1)"
printf '    ["%s"]="%s %s"\n' "$uuid" "$ver" "$sha"
