#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

// Appearance layer for the existing Apple Settings app.
static NSString *const kPrefsPath = @"/var/mobile/Library/Preferences/com.ratin.27setin.plist";

static NSDictionary *Setin27ReadPreferences(void) {
    return [NSDictionary dictionaryWithContentsOfFile:kPrefsPath] ?: @{};
}

static BOOL Setin27Enabled(NSString *key, BOOL fallback) {
    id value = Setin27ReadPreferences()[key];
    return value ? [value boolValue] : fallback;
}

static UIColor *Setin27TintColor(void) {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        return traits.userInterfaceStyle == UIUserInterfaceStyleDark
            ? [UIColor colorWithRed:0.58 green:0.65 blue:1.0 alpha:1.0]
            : [UIColor colorWithRed:0.12 green:0.38 blue:0.88 alpha:1.0];
    }];
}

// Accept id because Preferences' private controller classes are not declared
// as UIViewController subclasses in the public SDK headers.
static void Setin27Apply(id controller) {
    if (![controller isViewLoaded]) return;
    UIView *root = [controller view];
    if (!root) return;

    BOOL dark = Setin27Enabled(@"darkAppearance", NO);
    if (@available(iOS 13.0, *)) {
        root.overrideUserInterfaceStyle = dark ? UIUserInterfaceStyleDark : UIUserInterfaceStyleUnspecified;
    }
    root.tintColor = Setin27Enabled(@"tintEnabled", YES) ? Setin27TintColor() : nil;

    UIVisualEffectView *glass = (UIVisualEffectView *)[root viewWithTag:270027];
    BOOL glassEnabled = Setin27Enabled(@"glassEnabled", YES);
    if (glassEnabled && !glass) {
        UIBlurEffect *effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial];
        glass = [[UIVisualEffectView alloc] initWithEffect:effect];
        glass.tag = 270027;
        glass.frame = root.bounds;
        glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        glass.userInteractionEnabled = NO;
        [root insertSubview:glass atIndex:0];
    } else if (!glassEnabled && glass) {
        [glass removeFromSuperview];
    }

    for (UIView *view in root.subviews) {
        if (![view isKindOfClass:UITableView.class]) continue;
        UITableView *table = (UITableView *)view;
        table.backgroundColor = UIColor.clearColor;
        table.backgroundView = nil;
        for (UITableViewCell *cell in table.visibleCells) {
            cell.backgroundColor = UIColor.clearColor;
            cell.contentView.backgroundColor = UIColor.clearColor;
        }
    }
}

%group Setin27Preferences
%hook PSListController
- (void)viewDidLoad { %orig; Setin27Apply(self); }
- (void)viewDidLayoutSubviews { %orig; Setin27Apply(self); }
%end
%hook PSViewController
- (void)viewDidLoad { %orig; Setin27Apply(self); }
%end
%end

%ctor {
    @autoreleasepool {
        if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.Preferences"]) {
            %init(Setin27Preferences);
        }
    }
}
