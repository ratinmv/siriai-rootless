#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// 27setin: iOS 27-inspired visual treatment for the existing Settings app.
// This first compatibility layer deliberately keeps Apple's native preference
// controllers and rows, so existing Settings navigation and system actions remain intact.

static NSString *const kSetin27TintDefaultsKey = @"com.ratin.27setin.tintEnabled";
static NSString *const kSetin27GlassDefaultsKey = @"com.ratin.27setin.glassEnabled";

static BOOL Setin27Enabled(NSString *key, BOOL fallback) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    id value = [defaults objectForKey:key];
    return value ? [defaults boolForKey:key] : fallback;
}

static UIColor *Setin27TintColor(void) {
    // Native system indigo is available on iOS 15 and adapts to appearance.
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        return traits.userInterfaceStyle == UIUserInterfaceStyleDark
            ? [UIColor colorWithRed:0.48 green:0.57 blue:1.0 alpha:1.0]
            : [UIColor colorWithRed:0.12 green:0.38 blue:0.88 alpha:1.0];
    }];
}

static void Setin27ApplyToViewController(UIViewController *controller) {
    if (!controller.isViewLoaded || !controller.view) return;

    UIView *root = controller.view;
    if (Setin27Enabled(kSetin27TintDefaultsKey, YES)) {
        root.tintColor = Setin27TintColor();
    }

    if (!Setin27Enabled(kSetin27GlassDefaultsKey, YES)) return;

    // Insert one translucent material behind the native Settings table. This
    // uses UIKit material effects available on iOS 13+, including iOS 15.8.
    BOOL alreadyInstalled = [root viewWithTag:270027] != nil;
    if (!alreadyInstalled) {
        UIVisualEffect *effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial];
        UIVisualEffectView *glass = [[UIVisualEffectView alloc] initWithEffect:effect];
        glass.tag = 270027;
        glass.frame = root.bounds;
        glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [root insertSubview:glass atIndex:0];
    }

    for (UIView *subview in root.subviews) {
        if ([subview isKindOfClass:UITableView.class]) {
            UITableView *table = (UITableView *)subview;
            table.backgroundColor = UIColor.clearColor;
            table.backgroundView = nil;
            for (UITableViewCell *cell in table.visibleCells) {
                cell.backgroundColor = UIColor.clearColor;
                cell.contentView.backgroundColor = UIColor.clearColor;
            }
        }
    }
}

%group Setin27Preferences
%hook PSListController
- (void)viewDidLoad {
    %orig;
    Setin27ApplyToViewController(self);
}
- (void)viewDidLayoutSubviews {
    %orig;
    Setin27ApplyToViewController(self);
}
%end

%hook PSViewController
- (void)viewDidLoad {
    %orig;
    Setin27ApplyToViewController(self);
}
%end
%end

%ctor {
    @autoreleasepool {
        NSString *bundleID = NSBundle.mainBundle.bundleIdentifier;
        if ([bundleID isEqualToString:@"com.apple.Preferences"]) {
            %init(Setin27Preferences);
        }
    }
}
