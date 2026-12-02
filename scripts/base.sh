#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

VERSION="${VERSION:-$(tr -d '[:space:]' < "$ROOT_DIR/VERSION")}"
VERSION="${VERSION#v}"

CC="${CC:-cc}"
AR="${AR:-ar}"
STRIP_BIN="${STRIP:-strip}"
CFLAGS="${CFLAGS:--O2 -Wall -D_REENTRANT -D_FILE_OFFSET_BITS=64 -D_LARGEFILE_SOURCE}"
LDFLAGS="${LDFLAGS:-}"

BUILD_DIR="build"
OBJ_DIR="$BUILD_DIR/obj"
BIN_DIR="$BUILD_DIR/bin"
LIB_DIR="$BUILD_DIR/lib"
TEST_DIR="$BUILD_DIR/test"

LIB_SO_VER="libjalali.so.0.0.5"
LIB_SO_MAJ="libjalali.so.0"
LIB_SO="libjalali.so"

ICU_CSV="$ROOT_DIR/tests/icu-dates-1876-2124.csv.gz"
