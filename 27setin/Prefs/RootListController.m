#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <UIKit/UIKit.h>

@interface RootListController : PSListController
@end

@implementation RootListController
- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSArray *names = @[
        @"Apple Account", @"Airplane Mode", @"Wi-Fi", @"Bluetooth", @"Cellular",
        @"Personal Hotspot", @"Battery", @"VPN", @"General", @"Accessibility",
        @"Action Button", @"Appearance", @"Apple Intelligence & Siri", @"Camera",
        @"Control Center", @"Display & Brightness", @"Face ID & Passcode",
        @"Home Screen & App Library", @"Multitasking / StandBy", @"Search",
        @"Wallpaper", @"Notifications", @"Sounds & Haptics", @"Focus", @"Screen Time",
        @"Privacy & Security", @"Emergency SOS", @"Game Center", @"Wallet & Apple Pay",
        @"Apps", @"Developer"
    ];
    NSMutableArray *items = [NSMutableArray array];
    PSSpecifier *intro = [PSSpecifier preferenceSpecifierNamed:@"27setin"
        target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [intro setProperty:@"iOS 27-inspired Settings experience inside Apple's Settings app. Existing Apple settings remain available." forKey:@"footerText"];
    [items addObject:intro];

    for (NSString *name in names) {
        PSSpecifier *row = [PSSpecifier preferenceSpecifierNamed:name
            target:nil set:nil get:nil detail:@"CategoryListController" cell:PSLinkCell edit:nil];
        [row setProperty:name forKey:@"category"];
        [row setProperty:@"Setin27Prefs" forKey:@"bundle"];
        [items addObject:row];
    }

    PSSpecifier *compat = [PSSpecifier preferenceSpecifierNamed:@"Compatibility & Device Info"
        target:nil set:nil get:nil detail:@"CompatibilityController" cell:PSLinkCell edit:nil];
    [compat setProperty:@"Setin27Prefs" forKey:@"bundle"];
    [items addObject:compat];

    _specifiers = [items copy];
    return _specifiers;
}
@end
