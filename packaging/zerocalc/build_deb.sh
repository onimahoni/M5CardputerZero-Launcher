#!/bin/bash
set -e

PKG="applaunch-zerocalc"
VER="0.1-1"
ARCH="arm64"

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$BASE_DIR/../.." && pwd)"
ROOT="$BASE_DIR/debroot"
OUT="$BASE_DIR/${PKG}_${VER}_${ARCH}.deb"

APP_SRC="$REPO_DIR/projects/APPLaunch/dist/M5CardputerZero-APPLaunch"
ASSET_SRC="$REPO_DIR/projects/APPLaunch/dist/APPLaunch/share"

rm -rf "$ROOT"

mkdir -p "$ROOT/DEBIAN"
mkdir -p "$ROOT/usr/share/APPLaunch/bin"
mkdir -p "$ROOT/usr/share/APPLaunch/share"
mkdir -p "$ROOT/usr/local/bin"
mkdir -p "$ROOT/etc/udev/rules.d"

if [ ! -f "$APP_SRC" ]; then
    echo "Missing binary:"
    echo "$APP_SRC"
    echo "Build APPLaunch first."
    exit 1
fi

if [ ! -d "$ASSET_SRC" ]; then
    echo "Missing assets:"
    echo "$ASSET_SRC"
    exit 1
fi

cp "$APP_SRC" "$ROOT/usr/share/APPLaunch/bin/M5CardputerZero-APPLaunch"
cp -r "$ASSET_SRC"/* "$ROOT/usr/share/APPLaunch/share/"

cp "$BASE_DIR/applaunch" "$ROOT/usr/local/bin/applaunch"
cp "$BASE_DIR/99-zerocalc-picocalc-kbd.rules" "$ROOT/etc/udev/rules.d/99-zerocalc-picocalc-kbd.rules"

chmod 755 "$ROOT/usr/local/bin/applaunch"
chmod 755 "$ROOT/usr/share/APPLaunch/bin/M5CardputerZero-APPLaunch"
chmod 644 "$ROOT/etc/udev/rules.d/99-zerocalc-picocalc-kbd.rules"

cat > "$ROOT/DEBIAN/control" <<CONTROL
Package: $PKG
Version: $VER
Section: utils
Priority: optional
Architecture: $ARCH
Maintainer: ZeroCalc/PicoCalc User
Depends: libc6, libinput10, libxkbcommon0, libfreetype6, libjpeg62-turbo, libcamera0.7, libudev1
Conflicts: applaunch
Replaces: applaunch
Description: APPLaunch adapted for PicoCalc / ZeroCalc
 M5CardputerZero APPLaunch rebuilt and adapted for the PicoCalc / ZeroCalc framebuffer.
CONTROL

cat > "$ROOT/DEBIAN/postinst" <<'POSTINST'
#!/bin/bash
set -e

TARGET_USER="${SUDO_USER:-}"

if [ -n "$TARGET_USER" ] && id "$TARGET_USER" >/dev/null 2>&1; then
    usermod -aG video,input "$TARGET_USER" || true
fi

udevadm control --reload-rules || true
udevadm trigger --subsystem-match=input || true

exit 0
POSTINST

chmod 755 "$ROOT/DEBIAN/postinst"

cat > "$ROOT/DEBIAN/postrm" <<'POSTRM'
#!/bin/bash
set -e

udevadm control --reload-rules || true
udevadm trigger --subsystem-match=input || true

exit 0
POSTRM

chmod 755 "$ROOT/DEBIAN/postrm"

dpkg-deb --root-owner-group --build "$ROOT" "$OUT"

echo
echo "Created:"
echo "$OUT"
