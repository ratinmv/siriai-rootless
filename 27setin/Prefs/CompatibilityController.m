#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <UIKit/UIKit.h>
#import <sys/utsname.h>

@interface CompatibilityController : PSListController
@end

@implementation CompatibilityController
- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;

    NSString *version = UIDevice.currentDevice.systemVersion ?: @"Unknown";
    NSString *device = UIDevice.currentDevice.model ?: @"Unknown";
    struct utsname systemInfo;
    NSString *machine = @"Unknown";
    if (uname(&systemInfo) == 0) {
        machine = [NSString stringWithUTF8String:systemInfo.machine] ?: @"Unknown";
    }

    NSOperatingSystemVersion minimum = { .majorVersion = 15, .minorVersion = 8, .patchVersion = 0 };
    BOOL osSupported = [NSProcessInfo.processInfo isOperatingSystemAtLeastVersion:minimum];
    BOOL arm64 = sizeof(void *) == 8;

    NSMutableArray *items = [NSMutableArray array];
    PSSpecifier *group = [PSSpecifier preferenceSpecifierNamed:@"Device compatibility"
        target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [group setProperty:@"Runtime information from this device. A passing baseline check does not guarantee every Apple feature is available; hardware and Apple service availability still apply." forKey:@"footerText"];
    [items addObject:group];

    NSArray *rows = @[
        [NSString stringWithFormat:@"Installed iOS: %@", version],
        [NSString stringWithFormat:@"Device family: %@", device],
        [NSString stringWithFormat:@"Hardware identifier: %@", machine],
        [NSString stringWithFormat:@"64-bit process: %@", arm64 ? @"Yes" : @"No"],
        [NSString stringWithFormat:@"iOS 15.8+ baseline: %@", osSupported ? @"Pass" : @"Not supported"]
    ];
    for (NSString *label in rows) {
        PSSpecifier *row = [PSSpecifier preferenceSpecifierNamed:label
            target:nil set:nil get:nil detail:nil cell:PSStaticTextCell edit:nil];
        [items addObject:row];
    }

    PSSpecifier *limits = [PSSpecifier preferenceSpecifierNamed:@"Feature availability"
        target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [limits setProperty:@"27setin's custom appearance preferences work independently. Native iOS settings use Apple's existing controls. Future-only features such as Apple Intelligence additions, Visual Intelligence, and newer hardware controls cannot be enabled on iOS 15 by this tweak." forKey:@"footerText"];
    [items addObject:limits];

    _specifiers = [items copy];
    return _specifiers;
}
@end
