/*
 * DockWM
 *
 * Copyright (C) 2026 Gregory Casamento <greg.casamento@gmail.com>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */

#import "DockPreferences.h"

static CGFloat DockCell = 64.0;
static CGFloat DockGap = 2.0;
static CGFloat DockCompactGap = 1.0;
static CGFloat DockPad = 10.0;
static CGFloat DockCompactPad = 0.0;
static NSString *DockBackgroundColorDefaultsKey = @"DockBackgroundColor";
static NSString *DockWindowAlphaDefaultsKey = @"DockWindowAlpha";
static NSString *DockShowBorderDefaultsKey = @"DockShowBorder";
static NSString *DockCellSizeModeDefaultsKey = @"DockCellSizeMode";
static NSString *DockUseCellTileBackgroundDefaultsKey = @"DockUseCellTileBackground";
static NSString *DockRunningIndicatorModeDefaultsKey = @"DockRunningIndicatorMode";
static NSString *DockMagnifiesHoveredIconsDefaultsKey = @"DockMagnifiesHoveredIcons";
static NSString *DockHoverIconScaleDefaultsKey = @"DockHoverIconScale";
static NSString *DockWigglesOnLaunchDefaultsKey = @"DockWigglesOnLaunch";
static NSString *DockWigglesOnActivationDefaultsKey = @"DockWigglesOnActivation";
static NSString *DockWigglesOnAttentionRequestDefaultsKey = @"DockWigglesOnAttentionRequest";
static NSString *DockPlaysSoundOnRemoveDefaultsKey = @"DockPlaysSoundOnRemove";
static NSString *DockSingleClickLaunchesApplicationsDefaultsKey = @"DockSingleClickLaunchesApplications";
static NSString *DockHidesMiniwindowsDefaultsKey = @"DockHidesMiniwindows";
static NSString *DockScaleDefaultsKey = @"DockScale";

@implementation DockPreferences

+ (NSArray *) dockIconNames
{
  return [NSArray arrayWithObjects:@"GNUstep_circle.png", @"DockWM.tiff",
    @"GNUstep.tiff", @"gnustep_whale.png", @"Recycler.GNUstep.xpm",
    @"IsometricCube", @"BlackIsometricCube", nil];
}

+ (NSString *) titleForDockIcon: (NSString *)name
{
  NSArray *titles = [NSArray arrayWithObjects:@"GNUstep Circle", @"DockWM",
    @"GNUstep", @"GNUstep Whale", @"Recycler", @"Isometric Cube",
    @"Black Isometric Cube", nil];
  NSUInteger index = [[self dockIconNames] indexOfObject:name];

  return index == NSNotFound ? @"GNUstep Circle" : [titles objectAtIndex:index];
}

+ (NSImage *) imageForDockIcon: (NSString *)name
{
  NSImage *image;
  NSString *path;

  if ([name isEqual:@"IsometricCube"] || [name isEqual:@"BlackIsometricCube"])
    {
      /* Three rhombi form an isometric cube, drawn at double tile size. */
      NSPoint vertices[3][4] = {
        {{64, 120}, {112, 92}, {64, 64}, {16, 92}},
        {{16, 92}, {64, 64}, {64, 8}, {16, 36}},
        {{64, 64}, {112, 92}, {112, 36}, {64, 8}}
      };
      CGFloat shades[3][3] = {
        {0.78, 0.88, 0.98}, {0.32, 0.55, 0.78}, {0.18, 0.36, 0.58}
      };
      CGFloat blackShades[3] = {0.22, 0.10, 0.03};
      BOOL blackCube = [name isEqual:@"BlackIsometricCube"];
      NSUInteger face, corner;

      image = AUTORELEASE([[NSImage alloc] initWithSize:NSMakeSize(128, 128)]);
      [image lockFocus];
      for (face = 0; face < 3; face++)
        {
          NSBezierPath *shape = [NSBezierPath bezierPath];

          [shape moveToPoint:vertices[face][0]];
          for (corner = 1; corner < 4; corner++)
            {
              [shape lineToPoint:vertices[face][corner]];
            }
          [shape closePath];
          if (blackCube)
            {
              [[NSColor colorWithCalibratedWhite:blackShades[face]
                alpha:1.0] set];
            }
          else
            {
              [[NSColor colorWithCalibratedRed:shades[face][0]
                green:shades[face][1] blue:shades[face][2] alpha:1.0] set];
            }
          [shape fill];
          [[NSColor colorWithCalibratedWhite:(blackCube ? 0.0 : 0.12)
            alpha:1.0] set];
          [shape setLineWidth:2.0];
          [shape stroke];
        }
      [image unlockFocus];
      return image;
    }
  if (![[self dockIconNames] containsObject:name])
    {
      name = @"GNUstep_circle.png";
    }
  path = [[NSBundle mainBundle]
    pathForResource:[name stringByDeletingPathExtension]
             ofType:[name pathExtension]];
  image = path ? AUTORELEASE([[NSImage alloc]
    initWithContentsOfFile:path]) : nil;
  if (!image && ![name isEqual:@"GNUstep_circle.png"])
    {
      return [self imageForDockIcon:@"GNUstep_circle.png"];
    }
  return image;
}

- (NSString *) savedDockIconName
{
  id name = [[NSUserDefaults standardUserDefaults] objectForKey:@"DockIconName"];

  return [[DockPreferences dockIconNames] containsObject:name]
    ? name : @"GNUstep_circle.png";
}

- (void) saveDockIconName: (NSString *)name
{
  if ([[DockPreferences dockIconNames] containsObject:name])
    {
      [[NSUserDefaults standardUserDefaults] setObject:name
                                               forKey:@"DockIconName"];
    }
}

+ (CGFloat) dockCellSize
{
  return DockCell;
}

+ (CGFloat) padForCellSizeMode: (NSInteger)mode
{
  return mode == DockCellSizeMode64 ? DockCompactPad : DockPad;
}

+ (CGFloat) gapForCellSizeMode: (NSInteger)mode
{
  return mode == DockCellSizeMode64 ? DockCompactGap : DockGap;
}

+ (CGFloat) windowWidthForCellSizeMode: (NSInteger)mode
{
  return DockCell + [self padForCellSizeMode:mode] * 2.0;
}

+ (NSString *) largerCellSizeTitle
{
  CGFloat tileSize = DockCell + DockPad * 2.0;

  return [NSString stringWithFormat:@"%.0f x %.0f", tileSize, tileSize];
}

+ (BOOL) placementIsHorizontal: (DockPlacement)placement
{
  return placement == DockPlacementTopCenter || placement == DockPlacementBottomCenter;
}

+ (NSColor *) calibratedBackgroundColor: (NSColor *)color
{
  NSColor *rgbColor = nil;
  CGFloat red = 0.0;
  CGFloat green = 0.0;
  CGFloat blue = 0.0;
  CGFloat alpha = 1.0;

  if (!color)
    {
      return [NSColor blackColor];
    }

  NS_DURING
    rgbColor = [color colorUsingColorSpaceName:NSCalibratedRGBColorSpace];
  if (!rgbColor)
    {
      rgbColor = [color colorUsingColorSpaceName:NSDeviceRGBColorSpace];
    }
  if (rgbColor)
    {
      [rgbColor getRed:&red green:&green blue:&blue alpha:&alpha];
    }
  NS_HANDLER
    rgbColor = nil;
  NS_ENDHANDLER

    if (!rgbColor)
      {
	return [NSColor blackColor];
      }

  return [NSColor colorWithCalibratedRed:red
                                   green:green
                                    blue:blue
                                   alpha:alpha];
}

- (DockPlacement) savedDockPlacement
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  id savedPlacement = [defaults objectForKey:@"DockPlacement"];

  if (savedPlacement)
    {
      NSInteger placement = [defaults integerForKey:@"DockPlacement"];
      if (placement >= DockPlacementLeftTop && placement <= DockPlacementBottomCenter)
	{
	  return (DockPlacement)placement;
	}
    }

  if ([defaults boolForKey:@"DockOnRight"])
    {
      return [defaults boolForKey:@"DockCentered"] ? DockPlacementRightCenter : DockPlacementRightTop;
    }

  return [defaults boolForKey:@"DockCentered"] ? DockPlacementLeftCenter : DockPlacementLeftTop;
}

- (NSColor *) savedBackgroundColor
{
  id savedColor = [[NSUserDefaults standardUserDefaults]
		    objectForKey:DockBackgroundColorDefaultsKey];
  NSColor *color = nil;

  if ([savedColor isKindOfClass:[NSDictionary class]])
    {
      NSNumber *red = [savedColor objectForKey:@"Red"];
      NSNumber *green = [savedColor objectForKey:@"Green"];
      NSNumber *blue = [savedColor objectForKey:@"Blue"];
      NSNumber *alpha = [savedColor objectForKey:@"Alpha"];

      if (red && green && blue)
        {
          color = [NSColor colorWithCalibratedRed:[red doubleValue]
                                            green:[green doubleValue]
                                             blue:[blue doubleValue]
                                            alpha:alpha ? [alpha doubleValue] : 1.0];
        }
    }
  else if ([savedColor isKindOfClass:[NSData class]])
    {
      NS_DURING
        color = [NSUnarchiver unarchiveObjectWithData:savedColor];
      NS_HANDLER
        color = nil;
      NS_ENDHANDLER
	}

  return [DockPreferences calibratedBackgroundColor:color];
}

- (void) saveBackgroundColor: (NSColor *)backgroundColor
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSColor *color = [DockPreferences calibratedBackgroundColor:backgroundColor];
  NSMutableDictionary *components = [NSMutableDictionary dictionary];
  CGFloat red = 0.0;
  CGFloat green = 0.0;
  CGFloat blue = 0.0;
  CGFloat alpha = 1.0;

  [color getRed:&red green:&green blue:&blue alpha:&alpha];
  [components setObject:[NSNumber numberWithDouble:red] forKey:@"Red"];
  [components setObject:[NSNumber numberWithDouble:green] forKey:@"Green"];
  [components setObject:[NSNumber numberWithDouble:blue] forKey:@"Blue"];
  [components setObject:[NSNumber numberWithDouble:alpha] forKey:@"Alpha"];
  [defaults setObject:components forKey:DockBackgroundColorDefaultsKey];
}

- (CGFloat) savedWindowAlpha
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  id savedAlpha = [defaults objectForKey:DockWindowAlphaDefaultsKey];
  CGFloat alpha;

  if (!savedAlpha)
    {
      return 1.0;
    }

  alpha = [defaults floatForKey:DockWindowAlphaDefaultsKey];
  if (alpha < 0.0)
    {
      alpha = 0.0;
    }
  else if (alpha > 1.0)
    {
      alpha = 1.0;
    }

  return alpha;
}

- (void) saveWindowAlpha: (CGFloat)alpha
{
  [[NSUserDefaults standardUserDefaults] setFloat:alpha
					   forKey:DockWindowAlphaDefaultsKey];
}

- (BOOL) savedShowDockBorder
{
  return [[NSUserDefaults standardUserDefaults]
	   boolForKey:DockShowBorderDefaultsKey];
}

- (void) saveShowDockBorder: (BOOL)showDockBorder
{
  [[NSUserDefaults standardUserDefaults] setBool:showDockBorder
					  forKey:DockShowBorderDefaultsKey];
}

- (NSInteger) savedDockCellSizeMode
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  id savedMode = [defaults objectForKey:DockCellSizeModeDefaultsKey];

  if (savedMode)
    {
      NSInteger mode = [defaults integerForKey:DockCellSizeModeDefaultsKey];
      if (mode == DockCellSizeModeCurrent || mode == DockCellSizeMode64)
	{
	  return mode;
	}
    }

  return DockCellSizeMode64;
}

- (void) saveDockCellSizeMode: (NSInteger)mode
{
  [[NSUserDefaults standardUserDefaults] setInteger:mode
					     forKey:DockCellSizeModeDefaultsKey];
}

- (DockRunningIndicatorMode) savedRunningIndicatorMode
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  id savedMode = [defaults objectForKey:DockRunningIndicatorModeDefaultsKey];

  if (savedMode)
    {
      NSInteger mode = [defaults integerForKey:DockRunningIndicatorModeDefaultsKey];
      if (mode == DockRunningIndicatorModeNotRunningDots)
	{
	  return DockRunningIndicatorModeNotRunningDots;
	}
    }

  return DockRunningIndicatorModeRunningDot;
}

- (void) saveRunningIndicatorMode: (DockRunningIndicatorMode)mode
{
  [[NSUserDefaults standardUserDefaults] setInteger:mode
					     forKey:DockRunningIndicatorModeDefaultsKey];
}

- (BOOL) savedUseCellTileBackground
{
  return [[NSUserDefaults standardUserDefaults]
	   boolForKey:DockUseCellTileBackgroundDefaultsKey];
}

- (void) saveUseCellTileBackground: (BOOL)useCellTileBackground
{
  [[NSUserDefaults standardUserDefaults] setBool:useCellTileBackground
					  forKey:DockUseCellTileBackgroundDefaultsKey];
}

- (BOOL) savedMagnifiesHoveredIcons
{
  return [[NSUserDefaults standardUserDefaults]
	   boolForKey:DockMagnifiesHoveredIconsDefaultsKey];
}

- (void) saveMagnifiesHoveredIcons: (BOOL)magnifiesHoveredIcons
{
  [[NSUserDefaults standardUserDefaults] setBool:magnifiesHoveredIcons
					  forKey:DockMagnifiesHoveredIconsDefaultsKey];
}

- (NSTimeInterval) savedTooltipDelay
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  if (![defaults objectForKey:@"DockTooltipDelay"])
    {
      return 0.25;
    }
  return MIN(2.0, MAX(0.0, [defaults doubleForKey:@"DockTooltipDelay"]));
}

- (void) saveTooltipDelay: (NSTimeInterval)delay
{
  [[NSUserDefaults standardUserDefaults] setDouble:MIN(2.0, MAX(0.0, delay))
                                           forKey:@"DockTooltipDelay"];
}

- (CGFloat) savedHoverIconScale
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  id savedScale = [defaults objectForKey:DockHoverIconScaleDefaultsKey];
  CGFloat scale;

  if (!savedScale)
    {
      return 1.2;
    }

  scale = [defaults floatForKey:DockHoverIconScaleDefaultsKey];
  if (scale < 1.0)
    {
      scale = 1.0;
    }
  else if (scale > 1.5)
    {
      scale = 1.5;
    }

  return scale;
}

- (void) saveHoverIconScale: (CGFloat)scale
{
  if (scale < 1.0)
    {
      scale = 1.0;
    }
  else if (scale > 1.5)
    {
      scale = 1.5;
    }

  [[NSUserDefaults standardUserDefaults] setFloat:scale
					   forKey:DockHoverIconScaleDefaultsKey];
}

- (BOOL) savedWigglesOnLaunch
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

  if (![defaults objectForKey:DockWigglesOnLaunchDefaultsKey])
    {
      return YES;
    }

  return [defaults boolForKey:DockWigglesOnLaunchDefaultsKey];
}

- (void) saveWigglesOnLaunch: (BOOL)wiggles
{
  [[NSUserDefaults standardUserDefaults] setBool:wiggles
					  forKey:DockWigglesOnLaunchDefaultsKey];
}

- (BOOL) savedWigglesOnActivation
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

  if (![defaults objectForKey:DockWigglesOnActivationDefaultsKey])
    {
      return YES;
    }

  return [defaults boolForKey:DockWigglesOnActivationDefaultsKey];
}

- (void) saveWigglesOnActivation: (BOOL)wiggles
{
  [[NSUserDefaults standardUserDefaults] setBool:wiggles
					  forKey:DockWigglesOnActivationDefaultsKey];
}

- (BOOL) savedWigglesOnAttentionRequest
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

  if (![defaults objectForKey:DockWigglesOnAttentionRequestDefaultsKey])
    {
      return YES;
    }

  return [defaults boolForKey:DockWigglesOnAttentionRequestDefaultsKey];
}

- (void) saveWigglesOnAttentionRequest: (BOOL)wiggles
{
  [[NSUserDefaults standardUserDefaults] setBool:wiggles
					  forKey:DockWigglesOnAttentionRequestDefaultsKey];
}

- (BOOL) savedPlaysSoundOnRemove
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

  if (![defaults objectForKey:DockPlaysSoundOnRemoveDefaultsKey])
    {
      return YES;
    }

  return [defaults boolForKey:DockPlaysSoundOnRemoveDefaultsKey];
}

- (void) savePlaysSoundOnRemove: (BOOL)playsSound
{
  [[NSUserDefaults standardUserDefaults] setBool:playsSound
					  forKey:DockPlaysSoundOnRemoveDefaultsKey];
}

- (BOOL) savedSingleClickLaunchesApplications
{
  return [[NSUserDefaults standardUserDefaults]
	   boolForKey:DockSingleClickLaunchesApplicationsDefaultsKey];
}

- (void) saveSingleClickLaunchesApplications: (BOOL)singleClickLaunches
{
  [[NSUserDefaults standardUserDefaults] setBool:singleClickLaunches
					  forKey:DockSingleClickLaunchesApplicationsDefaultsKey];
}

- (void) applyIconManagerPreference
{
  [self saveUsesIconManager:[self savedUsesIconManager]];
}

- (BOOL) savedUsesIconManager
{
  NSDictionary *domain = [[NSUserDefaults standardUserDefaults]
    persistentDomainForName:NSGlobalDomain];
  id value = [domain objectForKey:@"GSUseIconManager"];

  return value == nil || [value boolValue];
}

- (void) saveUsesIconManager: (BOOL)useIconManager
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSDictionary *existing = [defaults persistentDomainForName:NSGlobalDomain];
  NSMutableDictionary *domain = existing
    ? [NSMutableDictionary dictionaryWithDictionary:existing]
    : [NSMutableDictionary dictionary];

  [domain setObject:[NSNumber numberWithBool:useIconManager]
            forKey:@"GSUseIconManager"];
  [defaults setPersistentDomain:domain forName:NSGlobalDomain];
  [defaults synchronize];
}

- (NSNumber *) iconManagerOverrideForDomain: (NSString *)domain
{
  if (![domain length])
    {
      return nil;
    }
  return [[[NSUserDefaults standardUserDefaults] persistentDomainForName:domain]
    objectForKey:@"GSUseIconManager"];
}

- (void) setIconManagerOverride: (NSNumber *)value forDomain: (NSString *)domain
{
  NSUserDefaults *defaults;
  NSDictionary *existing;
  NSMutableDictionary *values;

  if (![domain length] || [domain isEqual:NSGlobalDomain])
    {
      return;
    }
  defaults = [NSUserDefaults standardUserDefaults];
  [defaults synchronize];
  existing = [defaults persistentDomainForName:domain];
  values = existing ? [NSMutableDictionary dictionaryWithDictionary:existing]
    : [NSMutableDictionary dictionary];
  if (value != nil)
    {
      [values setObject:value forKey:@"GSUseIconManager"];
    }
  else
    {
      [values removeObjectForKey:@"GSUseIconManager"];
    }
  [defaults setPersistentDomain:values forName:domain];
  [defaults synchronize];
}

- (NSTimeInterval) savedWindowPreviewInterval
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSTimeInterval interval;

  if (![defaults objectForKey:@"DockWindowPreviewInterval"]) return 10.0;
  interval = [defaults doubleForKey:@"DockWindowPreviewInterval"];
  if (!(interval >= 1.0)) return 1.0;
  return MIN(interval, 60.0);
}

- (void) saveWindowPreviewInterval: (NSTimeInterval)interval
{
  if (!(interval >= 1.0)) interval = 1.0;
  [[NSUserDefaults standardUserDefaults] setDouble:MIN(interval, 60.0)
                                          forKey:@"DockWindowPreviewInterval"];
}

- (BOOL) savedRefreshesWindowPreviews
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  return [defaults objectForKey:@"DockRefreshesWindowPreviews"] == nil ||
    [defaults boolForKey:@"DockRefreshesWindowPreviews"];
}

- (void) saveRefreshesWindowPreviews: (BOOL)refreshes
{
  [[NSUserDefaults standardUserDefaults] setBool:refreshes
                                    forKey:@"DockRefreshesWindowPreviews"];
}

- (BOOL) savedHidesMiniwindows
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

  if (![defaults objectForKey:DockHidesMiniwindowsDefaultsKey])
    {
      return YES;
    }

  return [defaults boolForKey:DockHidesMiniwindowsDefaultsKey];
}

- (void) saveHidesMiniwindows: (BOOL)hidesMiniwindows
{
  [[NSUserDefaults standardUserDefaults] setBool:hidesMiniwindows
					  forKey:DockHidesMiniwindowsDefaultsKey];
}

- (CGFloat) savedDockScale
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  CGFloat scale;

  if (![defaults objectForKey:DockScaleDefaultsKey])
    {
      return 1.0;
    }

  scale = [defaults floatForKey:DockScaleDefaultsKey];
  return MIN(1.5, MAX(0.5, scale));
}

- (void) saveDockScale: (CGFloat)scale
{
  [[NSUserDefaults standardUserDefaults] setFloat:MIN(1.5, MAX(0.5, scale))
					   forKey:DockScaleDefaultsKey];
}

- (BOOL) savedKeepsMissingApplications
{
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  return [defaults objectForKey:@"DockKeepsMissingApplications"] == nil ||
    [defaults boolForKey:@"DockKeepsMissingApplications"];
}

- (void) saveKeepsMissingApplications: (BOOL)keep
{
  [[NSUserDefaults standardUserDefaults] setBool:keep
                                        forKey:@"DockKeepsMissingApplications"];
}

- (BOOL) savedAllowsGaps
{
  return [[NSUserDefaults standardUserDefaults] boolForKey:@"DockAllowsGaps"];
}

- (void) saveAllowsGaps: (BOOL)allows
{
  [[NSUserDefaults standardUserDefaults] setBool:allows forKey:@"DockAllowsGaps"];
  [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
