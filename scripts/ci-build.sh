#!/usr/bin/env bash
THIS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$THIS_DIR/base.sh"

DEB_ARCH="${DEB_ARCH:-amd64}"
CROSS_PKG="${CROSS_PKG:-}"
RAW_VERSION="${1:-${VERSION:-}}"

if [ -z "$RAW_VERSION" ]; then
  RAW_VERSION="$(sed -n 's/^#define LIBJALALI_VERSION "\([^"]*\)"/\1/p' libjalali/jalali.h)"
fi

VERSION="${RAW_VERSION#v}"
TAG="v${VERSION}"

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "version=${VERSION}" >> "$GITHUB_OUTPUT"
  echo "tag=${TAG}" >> "$GITHUB_OUTPUT"
fi

# Install CI build/packaging dependencies
sudo apt-get update
PKGS="dpkg-dev gzip"
if [ -n "$CROSS_PKG" ]; then
  PKGS="$PKGS $CROSS_PKG"
fi
sudo apt-get install -y $PKGS

# Run tests on native builds
if [ -z "$CROSS_PKG" ]; then
  "$ROOT_DIR/scripts/test.sh"
fi

# Build standalone static binary archive
rm -rf dist staging
mkdir -p dist staging
"$ROOT_DIR/scripts/build.sh" --clean
"$ROOT_DIR/scripts/build.sh" --static --strip
cp "$BIN_DIR/jcal" "$BIN_DIR/jdate" README.md staging/
tar -czf "dist/jcal-${VERSION}-linux-${DEB_ARCH}.tar.gz" -C staging jcal jdate README.md
rm -rf staging

# Build .deb package
VERSION="$VERSION" DEB_ARCH="$DEB_ARCH" "$ROOT_DIR/scripts/deb.sh"
