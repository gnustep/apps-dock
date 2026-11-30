include $(GNUSTEP_MAKEFILES)/common.make

APP_NAME = DockWM

DockWM_OBJC_FILES = \
Source/main.m \
Source/AppController.m \
Source/AppController+Applications.m \
Source/AppController+DockViewDelegate.m \
Source/AppController+Icons.m \
Source/AppController+Launching.m \
Source/AppController+Layout.m \
Source/AppController+Preferences.m \
Source/AppController+Recycler.m \
Source/AppController+Scanning.m \
Source/AppController+Settings.m \
Source/AppController+X11Delegate.m \
Source/SettingsController+Panel.m \
Source/SettingsController+Applications.m \
Source/SettingsController+Updates.m \
Source/SettingsController+Actions.m \
Source/SettingsController.m \
Source/DockPreferences.m \
Source/RunningApplicationScanner.m \
Source/RecyclerController.m \
Source/DockApplicationStore.m \
Source/ApplicationIconManager.m \
Source/DockView+IconWindows.m \
Source/DockView+Wiggle.m \
Source/DockView+Layout.m \
Source/DockView+Menus.m \
Source/DockView+Tooltip.m \
Source/DockView+Pasteboard.m \
Source/DockView+Drawing.m \
Source/DockView+Dragging.m \
Source/DockView+Mouse.m \
Source/DockView.m \
Source/DockItem+Icons.m \
Source/DockItem+Factory.m \
Source/DockItem.m \
Source/X11DockManager+Events.m \
Source/X11DockManager+Images.m \
Source/X11DockManager+WindowMetadata.m \
Source/X11DockManager+WindowFiltering.m \
Source/X11DockManager+DockApps.m \
Source/X11DockManager+IconManager.m \
Source/X11DockManager+Layout.m \
Source/X11DockManager+Activation.m \
Source/X11DockManager.m

DockWM_APPLICATION_ICON = DockWM.tiff

DockWM_RESOURCE_FILES = \
Resources/DockWM.tiff \
Resources/GNUstep.tiff \
Resources/Recycler.GNUstep.xpm \
Resources/gnustep_whale.png \
Resources/GNUstep_circle.png

ADDITIONAL_OBJCFLAGS += $(shell pkg-config --cflags x11 xext 2>/dev/null)
DockWM_TOOL_LIBS += $(shell pkg-config --libs x11 xext 2>/dev/null)

include $(GNUSTEP_MAKEFILES)/application.make
