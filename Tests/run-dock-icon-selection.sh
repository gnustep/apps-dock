#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
make
build_dir=$(mktemp -d /tmp/dock-icon-selection.XXXXXX)
trap 'rm -rf "$build_dir"' EXIT
cp -R DockWM.app "$build_dir/DockWM.app"
objects=$(find obj/DockWM.obj/Source -name '*.o' ! -name main.m.o)
clang $(gnustep-config --objc-flags) -ISource \
  Tests/DockIconSelection.m $objects \
  -o "$build_dir/DockWM.app/DockWM" \
  $(gnustep-config --gui-libs) -lX11 -lXext
xvfb-run -a "$build_dir/DockWM.app/DockWM"
