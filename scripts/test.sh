#!/usr/bin/env bash
THIS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$THIS_DIR/base.sh"

install_deps() {
  if command -v gzip >/dev/null 2>&1; then
    echo "gzip is already installed."
    return 0
  fi
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y gzip
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y gzip
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add --no-cache gzip
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm gzip
  else
    echo "Please install gzip manually." >&2
    exit 1
  fi
}

if [ "${1:-}" = "--deps-only" ]; then
  install_deps
  exit 0
fi

install_deps

# Ensure libjalali.a is built
"$ROOT_DIR/scripts/build.sh"

LIB_A="$LIB_DIR/libjalali.a"
mkdir -p "$TEST_DIR"

# Build jalali test binaries
for src in tests/jalali/*.c; do
  name="$(basename "$src" .c)"
  if [ "$name" = "icu_compare" ]; then
    $CC $CFLAGS -Ilibjalali -DICU_DATES_CSV="\"$ICU_CSV\"" \
      "$src" "$LIB_A" $LDFLAGS -o "$TEST_DIR/$name"
  else
    $CC $CFLAGS -Ilibjalali "$src" "$LIB_A" $LDFLAGS -o "$TEST_DIR/$name"
  fi
done

# Build jtime test binaries (using vendored readline for jstrptime)
for src in tests/jtime/*.c; do
  name="$(basename "$src" .c)"
  if [ "$name" = "jstrptime" ]; then
    $CC $CFLAGS -Ilibjalali -Ivendor/readline \
      "$src" vendor/readline/readline.c "$LIB_A" $LDFLAGS -o "$TEST_DIR/$name"
  else
    $CC $CFLAGS -Ilibjalali "$src" "$LIB_A" $LDFLAGS -o "$TEST_DIR/$name"
  fi
done

# Run tests
"$TEST_DIR/locale_test"
"$TEST_DIR/icu_compare" "$ICU_CSV"
