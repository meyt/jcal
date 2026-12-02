#!/usr/bin/env bash
THIS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$THIS_DIR/base.sh"

DEB_ARCH="${DEB_ARCH:-amd64}"
CROSS_PKG="${CROSS_PKG:-}"
if [ -n "${1:-}" ]; then
  VERSION="${1#v}"
fi
export VERSION
TAG="v${VERSION}"

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "version=${VERSION}" >> "$GITHUB_OUTPUT"
  echo "tag=${TAG}" >> "$GITHUB_OUTPUT"
fi

# Install missing CI build/packaging dependencies
PKGS=""
command -v dpkg-deb >/dev/null 2>&1 || PKGS="$PKGS dpkg-dev"
command -v gzip >/dev/null 2>&1 || PKGS="$PKGS gzip"
if [ -n "$CROSS_PKG" ] && ! command -v "$CC" >/dev/null 2>&1; then
  PKGS="$PKGS $CROSS_PKG"
fi

if [ -n "$PKGS" ]; then
  mkdir -p /tmp/apt-cache/partial
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends \
    -o Dir::Cache::archives=/tmp/apt-cache $PKGS
fi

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
