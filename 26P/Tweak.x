#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <CoreFoundation/CoreFoundation.h>

static const void *P26MaterialKey = &P26MaterialKey;
static NSString * const P26PrefsDomain = @"com.ratin.ios26port";

static BOOL P26Pref(NSString *key, BOOL fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)P26PrefsDomain);
    if (!value) return fallback;
    BOOL result = CFGetTypeID(value) == CFBooleanGetTypeID() ? CFBooleanGetValue((CFBooleanRef)value) : [(__bridge id)value boolValue];
    CFRelease(value);
    return result;
}

static BOOL P26EnabledForBundle(void) {
    NSString *bundle = NSBundle.mainBundle.bundleIdentifier ?: @"";
    if (!P26Pref(@"Enabled", YES)) return NO;
    if ([bundle isEqualToString:@"com.apple.springboard"]) return P26Pref(@"SpringBoard", YES);
    if ([bundle isEqualToString:@"com.apple.Preferences"]) return P26Pref(@"Settings", YES);
    if ([bundle isEqualToString:@"com.apple.mobilesafari"]) return P26Pref(@"Safari", YES);
    if ([bundle isEqualToString:@"com.apple.MobileSMS"]) return P26Pref(@"Messages", YES);
    if ([bundle isEqualToString:@"com.apple.mobilephone"]) return P26Pref(@"Phone", YES);
    if ([bundle isEqualToString:@"com.apple.mobileslideshow"]) return P26Pref(@"Photos", YES);
    if ([bundle isEqualToString:@"com.apple.Music"]) return P26Pref(@"Music", YES);
    return NO;
}

static void P26ApplyMaterial(UIView *bar, CGFloat radius) {
    if (!bar || !P26EnabledForBundle()) return;
    UIVisualEffectView *material = objc_getAssociatedObject(bar, P26MaterialKey);
    if (!material) {
        UIBlurEffectStyle style;
        if (@available(iOS 13.0, *)) style = UIBlurEffectStyleSystemChromeMaterial;
        else style = UIBlurEffectStyleDark;
        material = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:style]];
        material.userInteractionEnabled = NO;
        material.translatesAutoresizingMaskIntoConstraints = NO;
        material.layer.cornerRadius = radius;
        material.layer.cornerCurve = kCACornerCurveContinuous;
        material.clipsToBounds = YES;
        objc_setAssociatedObject(bar, P26MaterialKey, material, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [bar insertSubview:material atIndex:0];
        [NSLayoutConstraint activateConstraints:@[
            [material.leadingAnchor constraintEqualToAnchor:bar.leadingAnchor],
            [material.trailingAnchor constraintEqualToAnchor:bar.trailingAnchor],
            [material.topAnchor constraintEqualToAnchor:bar.topAnchor],
            [material.bottomAnchor constraintEqualToAnchor:bar.bottomAnchor]
        ]];

        CAGradientLayer *rim = [CAGradientLayer layer];
        rim.name = @"26P.live-glass-rim";
        rim.colors = @[
            (id)[UIColor colorWithWhite:1 alpha:0.34].CGColor,
            (id)[UIColor colorWithWhite:1 alpha:0.07].CGColor,
            (id)[UIColor colorWithWhite:1 alpha:0.20].CGColor
        ];
        rim.startPoint = CGPointMake(0, 0);
        rim.endPoint = CGPointMake(1, 1);
        CAShapeLayer *mask = [CAShapeLayer layer];
        mask.fillColor = UIColor.clearColor.CGColor;
        mask.strokeColor = UIColor.whiteColor.CGColor;
        mask.lineWidth = 0.8;
        rim.mask = mask;
        [material.contentView.layer addSublayer:rim];
        objc_setAssociatedObject(material, @selector(layoutSubviews), rim, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    material.layer.cornerRadius = radius;
    material.frame = bar.bounds;
    CAGradientLayer *rim = objc_getAssociatedObject(material, @selector(layoutSubviews));
    if (P26Pref(@"EdgeHighlight", YES)) {
        rim.hidden = NO;
        rim.frame = material.bounds;
        CAShapeLayer *mask = (CAShapeLayer *)rim.mask;
        mask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(material.bounds, 0.5, 0.5)
                                               cornerRadius:radius].CGPath;
    } else {
        rim.hidden = YES;
    }
    [bar sendSubviewToBack:material];
}

%group P26UIKitBars
%hook UINavigationBar
- (void)layoutSubviews {
    %orig;
    if (P26Pref(@"GlassBars", YES)) P26ApplyMaterial(self, 18.0);
}
%end

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    if (P26Pref(@"GlassBars", YES)) P26ApplyMaterial(self, 22.0);
}
%end
%end

%ctor {
    @autoreleasepool {
        if (P26EnabledForBundle()) %init(P26UIKitBars);
    }
}
