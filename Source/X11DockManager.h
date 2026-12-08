/*
 * DockWM
 *
 * Copyright (C) 2026 Gregory Casamento <greg.casamento@gmail.com>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

#import <AppKit/AppKit.h>

@class DockView;
@class DockItem;

typedef enum
  {
    DockPlacementLeftTop = 0,
    DockPlacementLeftCenter,
    DockPlacementRightTop,
    DockPlacementRightCenter,
    DockPlacementTopCenter,
    DockPlacementBottomCenter
  } DockPlacement;

@protocol X11DockManagerDelegate
- (void) x11DockManagerDidDiscoverWindowWithTitle: (NSString *)title
                                           window: (unsigned long)xWindow
                                           hidden: (BOOL)hidden
                                             icon: (NSImage *)icon
                                             path: (NSString *)path
                                          dockApp: (BOOL)dockApp;
- (void) x11DockManagerDidUpdateWindow: (unsigned long)xWindow
                                hidden: (BOOL)hidden
                                  icon: (NSImage *)icon;
- (void) x11DockManagerDidUpdateApplicationIcon: (NSImage *)icon
                              processIdentifier: (int)processIdentifier
                                          title: (NSString *)title;
- (void) x11DockManagerDidUpdateApplicationIcon: (NSImage *)icon
                                     badgeLabel: (NSString *)badgeLabel
                              processIdentifier: (int)processIdentifier;
- (void) x11DockManagerDidRequestUserAttentionForProcessIdentifier: (int)processIdentifier
						       requestType: (NSInteger)requestType;
- (void) x11DockManagerDidCancelUserAttentionRequest: (NSInteger)request
				forProcessIdentifier: (int)processIdentifier;
@end

@interface X11DockManager : NSObject
{
  id _delegate;
  DockView *_dockView;
  void *_display;
  NSRunLoop *_eventRunLoop;
  unsigned long _hostWindow;
  NSRect _hostWindowFrame;
  NSMutableSet *_knownWindows;
  NSMutableDictionary *_windowPreviews;
  NSTimeInterval _lastPreviewTime;
  NSTimeInterval _windowPreviewInterval;
  NSConnection *_iconConnection;
  NSMutableDictionary *_iconWindowsByProcessID;
  NSMutableDictionary *_iconImageDataByProcessID;
  NSMutableDictionary *_dockedWindowFrames;
  NSMutableSet *_dockAppWindows;
  BOOL _refreshesWindowPreviews;
  BOOL _hidesMiniwindows;
  NSArray *_scanWindows;
  NSUInteger _scanWindowIndex;
  NSUInteger _scanIconWindowCount;
  BOOL _scanDiscoveringIcons;
  BOOL _scanPending;
  NSTimeInterval _lastEventScanTime;
}

- (id) initWithDockView: (DockView *)view;
- (void) setDelegate: (id)delegate;
- (BOOL) start;
- (void) setDockPlacement: (DockPlacement)placement;
- (void) setWindowPreviewInterval: (NSTimeInterval)interval;
- (void) setRefreshesWindowPreviews: (BOOL)refreshes;
- (void) setHidesMiniwindows: (BOOL)hidesMiniwindows;
- (void) makeWindowSticky: (unsigned long)xWindow;

@end

@interface X11DockManager (Events)
- (void) processPendingEvents;
- (void) drainTransientIconEvents;
@end

@interface X11DockManager (DockApps)
- (void) scanForDockApps;
@end

@interface X11DockManager (Layout)
- (void) dockWindow: (unsigned long)xWindow atIndex: (NSUInteger)index;
- (void) hideDockedWindow: (unsigned long)xWindow;
- (void) moveDockedWindow: (unsigned long)xWindow toIndex: (NSUInteger)index;
@end

@interface X11DockManager (WindowFiltering)
- (BOOL) windowExists: (unsigned long)xWindow;
@end

@interface X11DockManager (Activation)
- (void) activateWindow: (unsigned long)xWindow;
- (BOOL) activateApplicationWithProcessIdentifiers: (NSArray *)processIdentifiers;
/* Entries contain window (NSNumber) and title (NSString). */
- (NSArray *) minimizedWindows;
- (NSArray *) minimizedWindowsForProcessIdentifiers: (NSArray *)processIdentifiers
                                            window: (unsigned long)xWindow;
- (void) restoreWindow: (unsigned long)xWindow;
- (void) closeWindow: (unsigned long)xWindow;
@end

@interface X11DockManager (Images)

- (NSImage *) previewForWindow: (unsigned long)window;
- (NSImage *) iconForWindow: (unsigned long)window;
@end
