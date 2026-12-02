#!/usr/bin/env bash
THIS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$THIS_DIR/base.sh"

VERSION="${VERSION:-$(sed -n 's/^#define LIBJALALI_VERSION "\([^"]*\)"/\1/p' libjalali/jalali.h)}"
VERSION="${VERSION#v}"

if [ -z "${DEB_ARCH:-}" ]; then
  if command -v dpkg >/dev/null 2>&1; then
    DEB_ARCH="$(dpkg --print-architecture)"
  else
    case "$(uname -m)" in
      x86_64)  DEB_ARCH="amd64" ;;
      aarch64) DEB_ARCH="arm64" ;;
      armv7l)  DEB_ARCH="armhf" ;;
      *)       DEB_ARCH="$(uname -m)" ;;
    esac
  fi
fi

if ! command -v dpkg-deb >/dev/null 2>&1; then
  echo "dpkg-deb is required to build a .deb package (install dpkg)." >&2
  exit 1
fi

rm -rf "$BUILD_DIR"
DO_STRIP=1 "$ROOT_DIR/scripts/build.sh"

PKG_DIR="$ROOT_DIR/$BUILD_DIR/deb-pkg"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/dist}"
mkdir -p "$PKG_DIR/DEBIAN" "$OUT_DIR"
chmod 0755 "$PKG_DIR" "$PKG_DIR/DEBIAN"

# Install binaries, libraries, headers, and man pages into PKG_DIR
install -d "$PKG_DIR/usr/bin"
install -m 0755 "$BIN_DIR/jcal" "$BIN_DIR/jdate" "$PKG_DIR/usr/bin/"

install -d "$PKG_DIR/usr/lib"
install -m 0644 "$LIB_DIR/libjalali.a" "$PKG_DIR/usr/lib/"
install -m 0755 "$LIB_DIR/$LIB_SO_VER" "$PKG_DIR/usr/lib/"
ln -sf "$LIB_SO_VER" "$PKG_DIR/usr/lib/$LIB_SO_MAJ"
ln -sf "$LIB_SO_MAJ" "$PKG_DIR/usr/lib/$LIB_SO"

install -d "$PKG_DIR/usr/include/jalali"
install -m 0644 libjalali/jalali.h libjalali/jtime.h libjalali/jconfig.h "$PKG_DIR/usr/include/jalali/"

install -d "$PKG_DIR/usr/share/man/man1" "$PKG_DIR/usr/share/man/man3"
install -m 0644 man/*.1 "$PKG_DIR/usr/share/man/man1/"
install -m 0644 man/*.3 "$PKG_DIR/usr/share/man/man3/"

cat <<EOF > "$PKG_DIR/DEBIAN/control"
Package: jcal
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: ${DEB_ARCH}
Maintainer: persiancal <https://github.com/persiancal/jcal>
Depends: libc6
Conflicts: libjalali0, libjalali-dev
Replaces: libjalali0, libjalali-dev
Description: Jalali calendar library and command-line utilities
 Jalali calendar is a small and portable free software library to
 manipulate date and time in the Jalali calendar system, along with
 the jcal and jdate command-line utilities.
EOF

cat <<'EOF' > "$PKG_DIR/DEBIAN/postinst"
#!/bin/sh
set -e
if [ "$1" = "configure" ]; then
    ldconfig
fi
EOF
chmod 0755 "$PKG_DIR/DEBIAN/postinst"

cat <<'EOF' > "$PKG_DIR/DEBIAN/postrm"
#!/bin/sh
set -e
if [ "$1" = "remove" ]; then
    ldconfig
fi
EOF
chmod 0755 "$PKG_DIR/DEBIAN/postrm"

DEB_FILE="$OUT_DIR/jcal_${VERSION}_${DEB_ARCH}.deb"
dpkg-deb --build --root-owner-group "$PKG_DIR" "$DEB_FILE"
echo "Created $DEB_FILE"
