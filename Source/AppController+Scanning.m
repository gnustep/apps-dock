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

#import "AppControllerPrivate.h"

@implementation AppController (Scanning)

/* Keep window entries separate from application persistence and native dockapps.
 * A single tree walk covers both GNUstep clients and ordinary X11 clients. */
- (BOOL) updateMinimizedItems
{
  NSMutableArray *items = [NSMutableArray array];
  NSMutableDictionary *sources = [NSMutableDictionary dictionary];
  for (NSDictionary *info in [_x11 minimizedWindows])
    {
      unsigned long window = [[info objectForKey:@"window"] unsignedLongValue];
      NSNumber *key = [NSNumber numberWithUnsignedLong:window];
      NSImage *preview = [_x11 previewForWindow:window];
      DockItem *entry = nil;

      if (preview) [sources setObject:preview forKey:key];
      for (DockItem *old in _minimizedItems)
        if ([old xWindow] == window &&
            [[old title] isEqual:[info objectForKey:@"title"]] &&
            [_minimizedPreviewSources objectForKey:key] == preview)
          { entry = old; break; }
      if (!entry)
        {
          DockItem *owner = [self applicationItemMatchingProcessIdentifier:
            [info objectForKey:@"pid"]];
          NSImage *icon = preview;
          NSImage *appIcon = [owner icon];
          if (!appIcon) appIcon = [_x11 iconForWindow:window];
          if (icon && appIcon)
            {
              NSImage *badged = AUTORELEASE([[NSImage alloc]
                initWithSize:NSMakeSize(48, 48)]);
              [badged lockFocus];
              [icon drawInRect:NSMakeRect(0, 0, 48, 48)
                     fromRect:NSZeroRect operation:NSCompositeSourceOver
                     fraction:1.0];
              [appIcon drawInRect:NSMakeRect(32, 0, 16, 16)
                        fromRect:NSZeroRect operation:NSCompositeSourceOver
                        fraction:1.0];
              [badged unlockFocus];
              icon = badged;
            }
          if (!icon) icon = appIcon;
          entry = [DockItem x11ItemWithTitle:[info objectForKey:@"title"]
                                     window:window icon:icon hidden:YES];
        }
      [items addObject:entry];
    }
  /* Compare the source snapshot, not the badged image. A new snapshot must
   * replace an existing entry even when its window and title are unchanged. */
  ASSIGNCOPY(_minimizedPreviewSources, sources);
  if ([_minimizedItems isEqualToArray:items]) return NO;
  ASSIGNCOPY(_minimizedItems, items);
  return YES;
}


- (void) performInitialApplicationScans
{
  [self scanRunningApplications];
  if (_x11)
    {
      [_x11 scanForDockApps];
      if (!_x11EventTimer)
	{
	  _x11EventTimer = [NSTimer scheduledTimerWithTimeInterval:0.5
							    target:_x11
							  selector:@selector(processPendingEvents)
							  userInfo:nil
							   repeats:YES];
          /* Alerts run a separate loop. Keep native stacking repairs alive
           * while the modal panel is open, as well as during menu tracking. */
          [[NSRunLoop currentRunLoop] addTimer:_x11EventTimer
                                      forMode:NSModalPanelRunLoopMode];
          [[NSRunLoop currentRunLoop] addTimer:_x11EventTimer
                                      forMode:NSEventTrackingRunLoopMode];
	}
      if (!_scanTimer)
	{
	  _scanTimer = [NSTimer scheduledTimerWithTimeInterval:30.0
							target:_x11
						      selector:@selector(scanForDockApps)
						      userInfo:nil
						       repeats:YES];
	}
    }
  if (!_processScanTimer)
    {
      _processScanTimer = [NSTimer scheduledTimerWithTimeInterval:15.0
							   target:self
							 selector:@selector(scanRunningApplications)
							 userInfo:nil
							  repeats:YES];
    }
  if (!_applicationExitTimer)
    {
      _applicationExitTimer = [NSTimer scheduledTimerWithTimeInterval:0.5
                               target:self
                               selector:@selector(scanForExitedApplications)
                               userInfo:nil repeats:YES];
    }
  [self launchOpenAtLoginApplications];
}

/* Check exits independently of discovery, missing-file checks and recycler
 * maintenance. Window closure alone does not mean the application has quit. */
- (void) scanForExitedApplications
{
  NSArray *processPaths = nil;
  BOOL changed = NO;
  NSUInteger i;

  for (i = [_items count]; i > 0; i--)
    {
      DockItem *item = [_items objectAtIndex:i - 1];

      if ([item kind] == DockItemApplication &&
          [item state] != DockItemNotRunning)
        {
          if (!processPaths)
            {
              processPaths = [self runningProcessExecutablePaths];
            }
          if ([self applicationItemHasRunningProcess:item paths:processPaths] ||
              ([item xWindow] && [_x11 windowExists:[item xWindow]]))
            {
              continue;
            }
          [self restoreApplicationItemAfterExit:item];
          if (![item isPinned])
            {
              [_items removeObjectAtIndex:i - 1];
            }
          changed = YES;
        }
      else if ([item kind] == DockItemX11Window && [item xWindow] &&
               ![_x11 windowExists:[item xWindow]])
        {
          [item setXWindow:0];
          [item setState:DockItemNotRunning];
          if (![item isPinned])
            {
              [_items removeObjectAtIndex:i - 1];
            }
          changed = YES;
        }
    }

  changed = [self updateMinimizedItems] || changed;
  if (changed)
    {
      [self pruneApplicationIconUpdatesForExitedProcesses];
      [self refreshDock];
    }
}

- (void) scanRunningApplications
{
  NSArray *processPaths = [self runningProcessExecutablePaths];
  BOOL changed = NO;
  NSUInteger i;

  [self pruneApplicationIconUpdatesForExitedProcesses];

  for (i = 0; i < [_items count]; i++)
    {
      DockItem *item = [_items objectAtIndex:i];
      BOOL running;
      DockItemState newState;

      if ([item kind] != DockItemApplication)
	{
	  continue;
	}

      if ([item refreshMissingState])
        {
          changed = YES;
        }

      running = [self applicationItemHasRunningProcess:item paths:processPaths];
      if (!running && [item xWindow])
	{
	  if ([_x11 windowExists:[item xWindow]])
	    {
	      continue;
	    }
	}

      newState = running ? DockItemRunning : DockItemNotRunning;
      if (!running)
	{
	  if ([item state] != DockItemNotRunning ||
	      [item xWindow] ||
	      [[item badgeLabel] length])
	    {
	      [self restoreApplicationItemAfterExit:item];
	      changed = YES;
	    }
	}
      else if ([item state] != newState)
	{
	  [item setState:newState];
	  changed = YES;
	}
      if (running)
        {
          changed = [self applyStoredApplicationIconUpdateForItem:item] || changed;
        }
    }

  for (i = 0; i < [processPaths count]; i++)
    {
      NSString *processPath = [processPaths objectAtIndex:i];
      NSString *bundlePath = [DockItem applicationBundlePathForPath:processPath];
      DockItem *item;

      if (![bundlePath length] ||
          ![self applicationPathIsKeptInDock:bundlePath] ||
	  [self applicationBundlePathIsDockWM:bundlePath] ||
	  [self dockHasApplicationPath:bundlePath] ||
	  [self transientApplicationItemMatchingBundlePath:bundlePath])
	{
	  continue;
	}

      item = [DockItem applicationItemWithPath:bundlePath];
      [item setPinned:NO];
      [item setState:DockItemRunning];
      [self applyStoredApplicationIconUpdateForItem:item];
      [_items addObject:item];
      changed = YES;
    }

  for (i = [_items count]; i > 0; i--)
    {
      DockItem *item = [_items objectAtIndex:i - 1];

      if ([item kind] == DockItemApplication && [item isPinned] &&
          [item isMissing] && ![_preferences savedKeepsMissingApplications])
        {
          [_items removeObjectAtIndex:i - 1];
          changed = YES;
        }
      else if ([item kind] == DockItemApplication &&
	  ![item isPinned] &&
	  ![self applicationItemHasRunningProcess:item paths:processPaths])
	{
	  [_items removeObjectAtIndex:i - 1];
	  changed = YES;
	}
      else if ([item kind] == DockItemX11Window &&
	       ![item isPinned] &&
	       [item xWindow] &&
	       ![_x11 windowExists:[item xWindow]])
	{
	  [_items removeObjectAtIndex:i - 1];
	  changed = YES;
	}
    }

  if (changed)
    {
      [self refreshDock];
    }

  [self updateRecyclerState];
}

@end
