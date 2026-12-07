# DockWM regression checks

Run the shell scripts from the repository root. They build the application
and compile focused test programs against its objects. Read the selected
runner for its exact tool requirements and invocation options.

Most runners require `clang`, `gnustep-config`, an installed GUI backend,
Xvfb, and `xvfb-run`. Desktop integration runners additionally use Window
Maker, `wmctrl`, `xprop`, `xwininfo`, or `xdotool`. Icon-window tests require
the XTest development library. Use the runners' isolated displays and
temporary data rather than exercising destructive actions on your desktop.

## Application behavior

- `sh Tests/run-missing-applications.sh`: placeholders and missing paths.
- `sh Tests/run-application-exits.sh`: process exit tracking.
- `sh Tests/run-keep-in-dock.sh`: saved visibility and rediscovery.
- `sh Tests/run-restore-menu.sh`: application and window restoration.
- `sh Tests/run-chrome-restore.sh`: real Chrome restoration; additionally
  requires `google-chrome` and uses a temporary Chrome profile.

## Icons and presentation

- `sh Tests/run-icon-processing.sh`: application icon processing.
- `sh Tests/run-x11-icon-persistence.sh`: cached X11 application images.
- `sh Tests/run-icon-manager-preferences.sh`: global and per-app defaults.
- `sh Tests/run-icon-manager-restart.sh`: restored and stale cached state.
- `sh Tests/run-icon-windows.sh`: native windows, input, animation,
  restacking, modal-loop recovery, and cleanup.
- `sh Tests/run-all-workspaces.sh`: visibility across three workspaces;
  requires Xvfb, Window Maker, `wmctrl`, `xprop`, and `xwininfo`.

## Discovery and suppression

- `sh Tests/run-window-scan.sh`: batched discovery with 128 clients,
  responsiveness, destruction during scans, and duplicate classification.
- `sh Tests/run-x11-efficiency.sh`: X11 processing efficiency.
- `sh Tests/run-miniwindow-suppression.sh`: GNUstep icon filtering.
- `sh Tests/run-overlay-preservation.sh`: unrelated overlay preservation.
- `sh Tests/run-windowmaker-icons.sh /path/to/gs-wmaker/src/wmaker`:
  explicit Window Maker icon markers and legacy fallback. Requires the
  companion Window Maker implementation and `xdotool`.

## Dragging and recycling

```sh
sh Tests/run-recycler-drag.sh
sh Tests/run-recycler-drag.sh --application
```

These exercise folder recycling and application pinning across native icon
windows, including repeated drag entry and exit with autorelease-pool
turnover. They use a temporary folder and trash directory on an isolated
display and require Xvfb, Window Maker, `wmctrl`, and `xdotool`.

## Documentation checks

From `Documentation`, convert the manual directly so Texinfo errors cause
the command to fail:

```sh
makeinfo --output=DockWM.info DockWM.texi
makeinfo --html --output=DockWM DockWM.texi
```

Check relative Markdown links and ensure any referenced test scripts still
exist. No application regression run is needed for prose-only edits.

## DockWM icon selection

Run `sh Tests/run-dock-icon-selection.sh` to check all bundled icon choices
and both isometric cubes under Xvfb. It checks previews, immediate tile updates,
settings reopening, saved defaults, and loading the selected icon into a new
view. The test uses an isolated defaults database and a temporary app bundle.
