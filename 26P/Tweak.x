#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

// 26P uses live UIKit blur and composited layers. It does not ship screenshots
// or static UI images. iOS 26's private system implementation is not available
// on iOS 15, so this is a compatibility material, not Apple's native API.

static const void *P26MaterialKey = &P26MaterialKey;

static BOOL P26EnabledForBundle(void) {
    NSString *bundle = NSBundle.mainBundle.bundleIdentifier ?: @"";
    static NSSet *allowed;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        allowed = [NSSet setWithArray:@[
            @"com.apple.springboard",
            @"com.apple.Preferences",
            @"com.apple.mobilesafari",
            @"com.apple.MobileSMS",
            @"com.apple.mobilephone",
            @"com.apple.mobileslideshow",
            @"com.apple.Music"
        ]];
    });
    return [allowed containsObject:bundle];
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
    rim.frame = material.bounds;
    CAShapeLayer *mask = (CAShapeLayer *)rim.mask;
    mask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(material.bounds, 0.5, 0.5)
                                           cornerRadius:radius].CGPath;
    [bar sendSubviewToBack:material];
}

%group P26UIKitBars
%hook UINavigationBar
- (void)layoutSubviews {
    %orig;
    P26ApplyMaterial(self, 18.0);
}
%end

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    P26ApplyMaterial(self, 22.0);
}
%end
%end

%ctor {
    @autoreleasepool {
        if (P26EnabledForBundle()) %init(P26UIKitBars);
    }
}
