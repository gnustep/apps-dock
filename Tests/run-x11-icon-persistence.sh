#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
make
build_dir=$(mktemp -d /tmp/dock-x11-icon-tests.XXXXXX)
trap 'rm -rf "$build_dir"' EXIT
clang $(gnustep-config --objc-flags) -ISource Tests/X11IconPersistence.m \
  obj/DockWM.obj/Source/ApplicationIconManager.m.o \
  obj/DockWM.obj/Source/DockApplicationStore.m.o \
  obj/DockWM.obj/Source/DockPreferences.m.o \
  obj/DockWM.obj/Source/RunningApplicationScanner.m.o \
  obj/DockWM.obj/Source/DockItem*.o \
  -o "$build_dir/icon-tests" $(gnustep-config --gui-libs)
xvfb-run -a "$build_dir/icon-tests"
