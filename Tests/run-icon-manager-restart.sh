#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
make
build_dir=$(mktemp -d /tmp/dock-icon-restart-tests.XXXXXX)
trap 'rm -rf "$build_dir"' EXIT
clang $(gnustep-config --objc-flags) -ISource Tests/IconManagerRestart.m \
  obj/DockWM.obj/Source/ApplicationIconManager.m.o \
  obj/DockWM.obj/Source/RunningApplicationScanner.m.o \
  obj/DockWM.obj/Source/DockItem*.o \
  -o "$build_dir/icon-tests" $(gnustep-config --gui-libs)
"$build_dir/icon-tests"
