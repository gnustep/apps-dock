#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
make
clang $(gnustep-config --objc-flags) -ISource Tests/MissingApplications.m \
  obj/DockWM.obj/Source/DockApplicationStore.m.o \
  obj/DockWM.obj/Source/DockItem.m.o \
  obj/DockWM.obj/Source/DockItem+Factory.m.o \
  obj/DockWM.obj/Source/DockItem+Icons.m.o \
  obj/DockWM.obj/Source/DockPreferences.m.o \
  obj/DockWM.obj/Source/RunningApplicationScanner.m.o \
  -o /tmp/dock-missing-tests $(gnustep-config --gui-libs)
xvfb-run -a /tmp/dock-missing-tests
