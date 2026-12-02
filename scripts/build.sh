#!/usr/bin/env bash
THIS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$THIS_DIR/base.sh"

STATIC="${STATIC:-0}"
DO_STRIP="${DO_STRIP:-0}"

for arg in "$@"; do
  case "$arg" in
    --static) STATIC=1 ;;
    --strip)  DO_STRIP=1 ;;
    --clean)  rm -rf "$BUILD_DIR"; exit 0 ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: $0 [--static] [--strip] [--clean]" >&2
      exit 1
      ;;
  esac
done

mkdir -p "$OBJ_DIR" "$BIN_DIR" "$LIB_DIR"

VER_DEFS="-DLIBJALALI_VERSION=\"$VERSION\" -DJCAL_VERSION=\"$VERSION\" -DJDATE_VERSION=\"$VERSION\""

# Compile libjalali objects
$CC $CFLAGS $VER_DEFS -Ilibjalali -fPIC -c libjalali/jalali.c -o "$OBJ_DIR/jalali.o"
$CC $CFLAGS $VER_DEFS -Ilibjalali -fPIC -c libjalali/jtime.c  -o "$OBJ_DIR/jtime.o"

# Build static and shared libraries
$AR rcs "$LIB_DIR/libjalali.a" "$OBJ_DIR/jalali.o" "$OBJ_DIR/jtime.o"
$CC -shared -Wl,-soname,"$LIB_SO_MAJ" -o "$LIB_DIR/$LIB_SO_VER" \
  "$OBJ_DIR/jalali.o" "$OBJ_DIR/jtime.o" $LDFLAGS
ln -sf "$LIB_SO_VER" "$LIB_DIR/$LIB_SO_MAJ"
ln -sf "$LIB_SO_MAJ" "$LIB_DIR/$LIB_SO"

# Link jcal and jdate
if [ "$STATIC" = "1" ]; then
  LINK_ARGS=("$LIB_DIR/libjalali.a")
else
  LINK_ARGS=("-L$LIB_DIR" "-ljalali")
fi

$CC $CFLAGS $VER_DEFS -Ilibjalali -fno-inline src/jcal.c  "${LINK_ARGS[@]}" $LDFLAGS -o "$BIN_DIR/jcal"
$CC $CFLAGS $VER_DEFS -Ilibjalali -fno-inline src/jdate.c "${LINK_ARGS[@]}" $LDFLAGS -o "$BIN_DIR/jdate"

if [ "$DO_STRIP" = "1" ]; then
  $STRIP_BIN "$BIN_DIR/jcal" "$BIN_DIR/jdate"
  $STRIP_BIN --strip-unneeded "$LIB_DIR/$LIB_SO_VER"
fi

echo "Built $BIN_DIR/jcal, $BIN_DIR/jdate, and $LIB_DIR/libjalali.{a,so}"
