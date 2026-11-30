# DockWM architecture

DockWM combines an AppKit application dock with X11 integration. The root
`GNUmakefile` builds `DockWM.app` from the implementation and header files
in `Source/`. Regression sources and runners live in `Tests/`. UI
construction is implemented in Objective-C rather than loaded from a Gorm
interface file. Source filenames below are relative to `Source/`.

## Startup and coordination

`main.m` configures application-icon suppression and starts AppKit.
`AppController.m` creates preferences, application storage, scanning, icon
management, and Recycler services. It loads saved applications, creates
the dock window and view, starts `X11DockManager`, and schedules initial
application scans. On termination it saves application records and defaults.

The `AppController` categories divide the work:

- `Applications` and `Launching`: application lifecycle and launch commands.
- `Scanning`: discovery, exit checks, and missing-application refreshes.
- `DockViewDelegate`: user actions from the dock view.
- `X11Delegate`: X11 discovery and icon-manager callbacks.
- `Icons`, `Layout`, `Preferences`, `Recycler`, and `Settings`: coordination
  of their corresponding services and UI.

Private declarations shared by categories live in `AppControllerPrivate.h`.
The view, settings controller, dock item, and X11 manager follow the same
public-header/private-header/category organization.

## Model and persistence

`DockItem` represents dock entries. Its `Factory` category constructs items
and its `Icons` category handles image lookup and caching.
`DockApplicationStore` loads and saves pinned records, launch arguments,
per-item settings, and open-at-login paths through GNUstep defaults.
`DockPreferences` owns appearance and behavior preferences, including global
and per-application icon-manager settings.

`RunningApplicationScanner` identifies running processes and application
paths. `ApplicationIconManager` associates icons with applications and
persists X11 images and icon-manager state. Restored icon-manager state is
validated against process identity, including start time and boot ID.

Changes to visibility (`GSDockKeepInDock`), launch-time icon suppression
(`GSSuppressAppIcon`), and icon-manager participation (`GSUseIconManager`)
also involve application or global defaults domains. They are distinct
from the pinned application list.

## Presentation and interaction

`DockView` owns layout and user interaction. Its categories implement
drawing, icon windows, menus, dragging, pasteboards, mouse handling,
tooltips, and bounce animation. An invisible layout window reserves space;
icons and overlays use separate shaped native windows. Decorative overlays
pass pointer input through, while icon windows receive interaction.

`SettingsController` constructs and updates the settings panel. Its
`Actions`, `Applications`, `Panel`, and `Updates` categories connect user
choices to the application controller and preferences.
`RecyclerController` handles trash paths and recycling operations.

## X11 integration

`X11DockManager` owns the X display connection and dockapp host. Categories
separate event processing, window filtering, metadata, image handling,
dockapp embedding, activation, layout, and icon-manager requests.

Discovery combines X events with batched sweeps. A batch handles at most
eight windows and checks an 8 ms budget between windows; a blocking server
reply can exceed that budget. Process exits are checked every half second,
independently of slower discovery and missing-path scans.

Filtering distinguishes ordinary clients, GNUstep application icons,
miniwindows, and Window Maker tiles. Explicit dockapp metadata controls
embedding. Minimized-window entries restore individual windows; application
entries can restore all known minimized windows for an application.
Preview images are cached while windows are visible.

Native event handling also runs during modal alerts and menu tracking so
restacking repairs remain responsive. Changes to this path should be
checked for repeated configure-event loops and unwanted suppression of
unrelated windows.

## Working on the code

Follow existing manual memory management and GNUstep conventions. Keep
AppKit UI operations on the application run loop. Review delegate lifetimes,
timer teardown, native window cleanup, and ownership across drag events.

Add source files to the root `GNUmakefile`. Select the focused regression
runner from [Testing.md](Testing.md) for behavior changes. The user manual
is [DockWM.texi](DockWM.texi); generated manuals are not source files.
