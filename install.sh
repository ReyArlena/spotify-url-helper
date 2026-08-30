#!/bin/sh
# Installs (or removes) spotify-url-helper for the current user.
#
#   curl -fsSL https://raw.githubusercontent.com/ReyArlena/spotify-url-helper/main/install.sh | sh
#   sh install.sh              # from a local clone
#   sh install.sh --uninstall
set -e

REPO_RAW="https://raw.githubusercontent.com/ReyArlena/spotify-url-helper/main"
BIN_DIR="$HOME/.local/bin"
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"

if [ "$1" = "--uninstall" ]; then
    rm -f "$BIN_DIR/spotify-url-helper" "$APP_DIR/spotify-url-helper.desktop"
    update-desktop-database "$APP_DIR" 2>/dev/null || true
    echo "Removed spotify-url-helper"
    exit 0
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "curl is required" >&2
    exit 1
fi

# Prefer local files when run from a clone, otherwise download from GitHub
src_dir=$(cd "$(dirname "$0")" 2>/dev/null && pwd || echo "")
fetch() {
    if [ -n "$src_dir" ] && [ -f "$src_dir/$1" ]; then
        cat "$src_dir/$1"
    else
        curl -fsSL "$REPO_RAW/$1"
    fi
}

# Pick an icon that exists on this system
icon="spotify-client"
if ! command -v spotify >/dev/null 2>&1 && command -v flatpak >/dev/null 2>&1 \
    && flatpak info com.spotify.Client >/dev/null 2>&1; then
    icon="com.spotify.Client"
fi

mkdir -p "$BIN_DIR" "$APP_DIR"

# Download to temp files first, then move into place, so a failed download
# never leaves a truncated script or desktop entry behind
tmp_bin=$(mktemp "$BIN_DIR/.spotify-url-helper.XXXXXX")
tmp_app=$(mktemp "$APP_DIR/.spotify-url-helper.desktop.XXXXXX")
trap 'rm -f "$tmp_bin" "$tmp_app"' EXIT

fetch spotify-url-helper > "$tmp_bin"
chmod 755 "$tmp_bin"

fetch spotify-url-helper.desktop \
    | sed -e "s|@BIN@|$BIN_DIR|" -e "s|@ICON@|$icon|" \
    > "$tmp_app"
chmod 644 "$tmp_app"

mv -f "$tmp_bin" "$BIN_DIR/spotify-url-helper"
mv -f "$tmp_app" "$APP_DIR/spotify-url-helper.desktop"
trap - EXIT

update-desktop-database "$APP_DIR" 2>/dev/null || true

echo "Installed:"
echo "  $BIN_DIR/spotify-url-helper"
echo "  $APP_DIR/spotify-url-helper.desktop"
echo
echo "Spotify Helper will now appear in link choosers (Junction, DMS, etc.)."

if ! command -v spotify >/dev/null 2>&1 && [ "$icon" = "spotify-client" ]; then
    echo
    echo "Warning: Spotify desktop app not found. Install it, or the helper will fail to launch." >&2
fi
