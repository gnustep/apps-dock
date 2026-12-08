/* Copyright (C) 2026 Gregory Casamento <greg.casamento@gmail.com>
 * Distributed under the GNU General Public License, version 3 or later.
 */
#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#import "AppControllerPrivate.h"
#import "SettingsControllerPrivate.h"

@interface NSUserDefaults (IsolatedDockIconTest)

- (id) initWithContentsOfFile: (NSString *)path;

@end

static NSUserDefaults *testDefaults;

static id isolatedDefaults(id receiver, SEL selector)
{
  return testDefaults;
}

@interface DockIconTestController : AppController

@end

@implementation DockIconTestController

- (id) init
{
  self = [super init];
  if (self)
    {
      _preferences = [[DockPreferences alloc] init];
      _items = [[NSMutableArray alloc] init];
      _dockView = [[DockView alloc] initWithFrame:NSMakeRect(0, 0, 64, 128)];
    }
  return self;
}

@end

int main(void)
{
  CREATE_AUTORELEASE_POOL(pool);
  NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:
    [[NSProcessInfo processInfo] globallyUniqueString]];
  NSFileManager *files = [NSFileManager defaultManager];
  Method method;
  IMP original;
  DockPreferences *preferences;
  DockIconTestController *controller;
  SettingsController *settings;
  NSPopUpButton *popup;
  DockView *view;
  NSUInteger i;

  [files createDirectoryAtPath:root withIntermediateDirectories:YES
                   attributes:nil error:NULL];
  testDefaults = [[NSUserDefaults alloc] initWithContentsOfFile:
    [root stringByAppendingPathComponent:@"defaults"]];
  [testDefaults setSearchList:[NSArray arrayWithObjects:
    [[NSProcessInfo processInfo] processName], NSGlobalDomain,
    NSRegistrationDomain, nil]];
  method = class_getClassMethod([NSUserDefaults class],
    @selector(standardUserDefaults));
  original = method_setImplementation(method, (IMP)isolatedDefaults);
  [NSApplication sharedApplication];
  preferences = [[DockPreferences alloc] init];
  NSCAssert([[preferences savedDockIconName] isEqual:@"GNUstep_circle.png"],
    @"Preserve the existing default icon");
  [testDefaults setObject:@"missing.png" forKey:@"DockIconName"];
  NSCAssert([[preferences savedDockIconName] isEqual:@"GNUstep_circle.png"],
    @"Unknown preferences fall back to the existing icon");
  controller = [[DockIconTestController alloc] init];
  view = [controller valueForKey:@"dockView"];
  settings = [[SettingsController alloc] initWithDelegate:controller];
  [settings showWindow:nil];
  {
    NSButton *refresh = [settings valueForKey:@"refreshWindowPreviewsButton"];
    NSCAssert([refresh state] == NSOnState,
              @"Preview refresh is enabled by default");
    [refresh setState:NSOffState];
    [settings refreshWindowPreviewsChanged:refresh];
    NSCAssert(![preferences savedRefreshesWindowPreviews],
              @"Disabling preview refresh saves the preference");
    [settings closePanel:nil];
    [settings showWindow:nil];
    NSCAssert([refresh state] == NSOffState,
              @"Reopening settings preserves static previews");
    [refresh setState:NSOnState];
    [settings refreshWindowPreviewsChanged:refresh];
    NSCAssert([preferences savedRefreshesWindowPreviews],
              @"Preview refresh can be enabled again");
  }
  popup = [settings valueForKey:@"dockIconPopup"];
  NSCAssert([popup numberOfItems] == 7, @"All resources plus both cubes");
  for (i = 0; i < [[DockPreferences dockIconNames] count]; i++)
    {
      NSString *name = [[DockPreferences dockIconNames] objectAtIndex:i];
      NSImage *image = [DockPreferences imageForDockIcon:name];
      NSImage *previous = RETAIN([view valueForKey:@"gnustepIcon"]);
      DockView *restarted;

      NSCAssert([image isValid], @"Every choice must be drawable");
      NSCAssert([[[popup itemAtIndex:i] image] isValid],
        @"Every choice has a preview");
      if (![name isEqual:@"IsometricCube"]
          && ![name isEqual:@"BlackIsometricCube"])
        {
          NSCAssert([[NSBundle mainBundle]
            pathForResource:[name stringByDeletingPathExtension]
            ofType:[name pathExtension]] != nil, @"Resource is bundled");
        }
      [popup selectItemAtIndex:i];
      [settings dockIconChanged:popup];
      NSCAssert([[preferences savedDockIconName] isEqual:name],
        @"Selection is saved");
      NSCAssert([view valueForKey:@"gnustepIcon"] != previous,
        @"The existing DockWM tile changes immediately");
      RELEASE(previous);
      [settings closePanel:nil];
      [settings showWindow:nil];
      NSCAssert([popup indexOfSelectedItem] == i,
        @"Reopening settings preserves selection");
      restarted = [[DockView alloc] initWithFrame:NSMakeRect(0, 0, 64, 128)];
      NSCAssert([[[restarted valueForKey:@"gnustepIcon"] TIFFRepresentation]
        isEqual:[[view valueForKey:@"gnustepIcon"] TIFFRepresentation]],
        @"A new dock view loads the persisted icon");
      RELEASE(restarted);
    }
  {
    NSUserDefaults *reloaded;

    [testDefaults synchronize];
    reloaded = [[NSUserDefaults alloc] initWithContentsOfFile:
      [root stringByAppendingPathComponent:@"defaults"]];
    [reloaded setSearchList:[testDefaults searchList]];
    [reloaded synchronize];
    NSCAssert([[reloaded objectForKey:@"DockIconName"]
      isEqual:@"BlackIsometricCube"], @"Selection survives reloading from disk");
    RELEASE(reloaded);
  }
  [settings closePanel:nil];
  RELEASE(settings);
  RELEASE(controller);
  RELEASE(preferences);
  method_setImplementation(method, original);
  DESTROY(testDefaults);
  [files removeItemAtPath:root error:NULL];
  NSLog(@"Dock icon selection tests passed");
  RELEASE(pool);
  return 0;
}

