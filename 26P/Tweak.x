#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <CoreFoundation/CoreFoundation.h>

static const void *P26MaterialKey = &P26MaterialKey;
static const void *P26RimKey = &P26RimKey;
static NSString * const P26PrefsDomain = @"com.ratin.ios26port";

static BOOL P26Pref(NSString *key, BOOL fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)P26PrefsDomain);
    if (!value) return fallback;
    BOOL result = CFGetTypeID(value) == CFBooleanGetTypeID() ? CFBooleanGetValue((CFBooleanRef)value) : [(__bridge id)value boolValue];
    CFRelease(value);
    return result;
}
static BOOL P26Enabled(void) { return P26Pref(@"Enabled", YES); }
static BOOL P26BundleEnabled(void) {
    NSString *bundle = NSBundle.mainBundle.bundleIdentifier ?: @"";
    if (!P26Enabled()) return NO;
    if ([bundle isEqualToString:@"com.apple.springboard"]) return P26Pref(@"SpringBoard", YES);
    if ([bundle isEqualToString:@"com.apple.Preferences"]) return P26Pref(@"Settings", YES);
    if ([bundle isEqualToString:@"com.apple.mobilesafari"]) return P26Pref(@"Safari", YES);
    if ([bundle isEqualToString:@"com.apple.MobileSMS"]) return P26Pref(@"Messages", YES);
    if ([bundle isEqualToString:@"com.apple.mobilephone"]) return P26Pref(@"Phone", YES);
    if ([bundle isEqualToString:@"com.apple.mobileslideshow"]) return P26Pref(@"Photos", YES);
    if ([bundle isEqualToString:@"com.apple.Music"]) return P26Pref(@"Music", YES);
    return NO;
}
static void P26ApplyGlass(UIView *view, CGFloat radius, BOOL clearBackground) {
    if (!view || !P26BundleEnabled()) return;
    UIVisualEffectView *glass = objc_getAssociatedObject(view, P26MaterialKey);
    if (!glass) {
        UIBlurEffectStyle style;
        if (@available(iOS 13.0, *)) style = UIBlurEffectStyleSystemChromeMaterial;
        else style = UIBlurEffectStyleDark;
        glass = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:style]];
        glass.userInteractionEnabled = NO;
        glass.translatesAutoresizingMaskIntoConstraints = NO;
        glass.layer.cornerCurve = kCACornerCurveContinuous;
        glass.clipsToBounds = YES;
        objc_setAssociatedObject(view, P26MaterialKey, glass, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [view insertSubview:glass atIndex:0];
        [NSLayoutConstraint activateConstraints:@[
            [glass.leadingAnchor constraintEqualToAnchor:view.leadingAnchor],
            [glass.trailingAnchor constraintEqualToAnchor:view.trailingAnchor],
            [glass.topAnchor constraintEqualToAnchor:view.topAnchor],
            [glass.bottomAnchor constraintEqualToAnchor:view.bottomAnchor]
        ]];
        CAGradientLayer *rim = [CAGradientLayer layer];
        rim.name = @"26P.glass-rim";
        rim.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.42].CGColor,
                       (id)[UIColor colorWithWhite:1 alpha:0.05].CGColor,
                       (id)[UIColor colorWithWhite:1 alpha:0.24].CGColor];
        rim.startPoint = CGPointMake(0, 0); rim.endPoint = CGPointMake(1, 1);
        CAShapeLayer *mask = [CAShapeLayer layer];
        mask.fillColor = UIColor.clearColor.CGColor; mask.strokeColor = UIColor.whiteColor.CGColor; mask.lineWidth = 0.9;
        rim.mask = mask;
        [glass.contentView.layer addSublayer:rim];
        objc_setAssociatedObject(glass, P26RimKey, rim, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    glass.layer.cornerRadius = radius;
    glass.frame = view.bounds;
    CAGradientLayer *rim = objc_getAssociatedObject(glass, P26RimKey);
    rim.frame = glass.bounds;
    ((CAShapeLayer *)rim.mask).path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(glass.bounds, 0.5, 0.5) cornerRadius:radius].CGPath;
    rim.hidden = !P26Pref(@"EdgeHighlight", YES);
    if (clearBackground) view.backgroundColor = UIColor.clearColor;
    [view sendSubviewToBack:glass];
}
static void P26RefreshNotification(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIWindow *window in UIApplication.sharedApplication.windows) [window setNeedsLayout];
    });
}

%group P26UIKitFeatures
%hook UINavigationBar
- (void)layoutSubviews {
    %orig;
    if (P26Pref(@"GlassBars", YES)) {
        if (@available(iOS 13.0, *)) {
            UINavigationBarAppearance *appearance = self.standardAppearance ?: [UINavigationBarAppearance new];
            [appearance configureWithTransparentBackground];
            appearance.backgroundEffect = nil;
            appearance.backgroundColor = UIColor.clearColor;
            self.standardAppearance = appearance;
            self.scrollEdgeAppearance = appearance;
            self.compactAppearance = appearance;
        }
        [self setBackgroundImage:[UIImage new] forBarMetrics:UIBarMetricsDefault];
        self.shadowImage = [UIImage new];
        P26ApplyGlass(self, 17.0, YES);
    }
}
%end
%hook UITabBar
- (void)layoutSubviews {
    %orig;
    if (P26Pref(@"GlassBars", YES)) {
        if (@available(iOS 13.0, *)) {
            UITabBarAppearance *appearance = self.standardAppearance ?: [UITabBarAppearance new];
            [appearance configureWithTransparentBackground];
            appearance.backgroundEffect = nil;
            appearance.backgroundColor = UIColor.clearColor;
            self.standardAppearance = appearance;
        }
        P26ApplyGlass(self, 21.0, YES);
    }
}
%end
%hook UIToolbar
- (void)layoutSubviews {
    %orig;
    if (P26Pref(@"GlassBars", YES)) {
        self.backgroundColor = UIColor.clearColor;
        self.clipsToBounds = NO;
        P26ApplyGlass(self, 16.0, YES);
    }
}
%end
%hook UISearchBar
- (void)layoutSubviews {
    %orig;
    if (P26Pref(@"SearchFields", YES)) {
        self.backgroundImage = [UIImage new];
        self.searchTextField.backgroundColor = [UIColor colorWithWhite:0.5 alpha:0.12];
        self.searchTextField.layer.cornerRadius = 13.0;
        self.searchTextField.clipsToBounds = YES;
    }
}
%end
%end

%group P26SpringBoardFeatures
%hook SBIconView
- (void)layoutSubviews {
    %orig;
    if (P26BundleEnabled() && P26Pref(@"HomeIconPolish", YES)) {
        ((UIView *)self).layer.shadowColor = [UIColor colorWithWhite:0 alpha:0.22].CGColor;
        ((UIView *)self).layer.shadowOpacity = 0.22;
        ((UIView *)self).layer.shadowRadius = 5.0;
        ((UIView *)self).layer.shadowOffset = CGSizeMake(0, 2);
    } else {
        ((UIView *)self).layer.shadowOpacity = 0;
    }
}
%end
%end

%ctor {
    @autoreleasepool {
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, P26RefreshNotification,
            CFSTR("com.ratin.ios26port/preferences.changed"), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
        if (P26BundleEnabled()) %init(P26UIKitFeatures);
        if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) %init(P26SpringBoardFeatures);
    }
}
