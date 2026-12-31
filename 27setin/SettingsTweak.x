#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

// 27setin system-wide appearance layer.
// This runs in UIKit processes loaded by the jailbreak tweak loader.
static NSString *const kPrefsPath = @"/var/mobile/Library/Preferences/com.ratin.27setin.plist";
static NSString *const kChanged = @"com.ratin.27setin/preferences-changed";

static NSDictionary *Setin27ReadPreferences(void) {
    return [NSDictionary dictionaryWithContentsOfFile:kPrefsPath] ?: @{};
}

static id Setin27Value(NSString *key) {
    return Setin27ReadPreferences()[key];
}

static BOOL Setin27Bool(NSString *key, BOOL fallback) {
    id value = Setin27Value(key);
    return value ? [value boolValue] : fallback;
}

static CGFloat Setin27GlassIntensity(void) {
    id value = Setin27Value(@"glassIntensity");
    CGFloat intensity = value ? [value floatValue] : 65.0;
    return MIN(100.0, MAX(0.0, intensity));
}

static UIColor *Setin27TintColor(void) {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        return traits.userInterfaceStyle == UIUserInterfaceStyleDark
            ? [UIColor colorWithRed:0.68 green:0.62 blue:1.0 alpha:1.0]
            : [UIColor colorWithRed:0.31 green:0.22 blue:0.78 alpha:1.0];
    }];
}

static void Setin27ApplyWindow(UIWindow *window) {
    if (!window || !Setin27Bool(@"systemWideEnabled", YES)) return;
    if (@available(iOS 13.0, *)) {
        BOOL dark = Setin27Bool(@"darkAppearance", NO);
        window.overrideUserInterfaceStyle = dark ? UIUserInterfaceStyleDark : UIUserInterfaceStyleUnspecified;
    }
    window.tintColor = Setin27Bool(@"tintEnabled", YES) ? Setin27TintColor() : nil;
}

%group Setin27SystemWide
%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    Setin27ApplyWindow(self);
}
- (void)setTintColor:(UIColor *)color {
    if (Setin27Bool(@"systemWideEnabled", YES) && Setin27Bool(@"tintEnabled", YES)) {
        %orig(Setin27TintColor());
    } else {
        %orig(color);
    }
}
%end

%hook UIViewController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    Setin27ApplyWindow(self.view.window);
}
%end

%hook UIBlurEffect
+ (instancetype)effectWithStyle:(UIBlurEffectStyle)style {
    if (!Setin27Bool(@"systemWideEnabled", YES) || !Setin27Bool(@"glassEnabled", YES)) {
        return %orig(style);
    }
    if (@available(iOS 13.0, *)) {
        // Map blur requests to a shared material thickness. This affects UIKit
        // blur effects created by apps; it does not rewrite private SpringBoard
        // materials or guarantee identical Liquid Glass rendering everywhere.
        CGFloat intensity = Setin27GlassIntensity();
        UIBlurEffectStyle mapped = intensity >= 67.0
            ? UIBlurEffectStyleSystemUltraThinMaterial
            : (intensity >= 34.0
                ? UIBlurEffectStyleSystemMaterial
                : UIBlurEffectStyleSystemThickMaterial);
        return %orig(mapped);
    }
    return %orig(style);
}
%end
%end

%ctor {
    @autoreleasepool {
        %init(Setin27SystemWide);
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
            NULL,
            ^(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    for (UIWindow *window in UIApplication.sharedApplication.windows) {
                        Setin27ApplyWindow(window);
                    }
                });
            },
            (__bridge CFStringRef)kChanged,
            NULL,
            CFNotificationSuspensionBehaviorCoalesce);
        dispatch_async(dispatch_get_main_queue(), ^{
            for (UIWindow *window in UIApplication.sharedApplication.windows) {
                Setin27ApplyWindow(window);
            }
        });
    }
}
