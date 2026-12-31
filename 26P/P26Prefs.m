#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <spawn.h>
#import <signal.h>
#import <CoreFoundation/CoreFoundation.h>

extern char **environ;
static CFStringRef const P26Domain = CFSTR("com.ratin.ios26port");
static CFStringRef const P26Changed = CFSTR("com.ratin.ios26port/preferences.changed");

@interface P26RootListController : PSListController
@end

@implementation P26RootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *loaded = [self loadSpecifiersFromPlistName:@"Root" target:self];
        if (!loaded || loaded.count == 0) {
            PSSpecifier *group = [PSSpecifier groupSpecifierWithName:@"26P"];
            [group setProperty:@"The settings list could not be loaded. Reinstall the package if this message persists." forKey:@"footerText"];
            _specifiers = [NSMutableArray arrayWithObject:group];
        } else {
            _specifiers = [loaded mutableCopy];
        }
    }
    return _specifiers;
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (![key isKindOfClass:[NSString class]] || key.length == 0) return @NO;
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, P26Domain);
    if (value) return CFBridgingRelease(value);
    id fallback = [specifier propertyForKey:@"default"];
    return fallback ?: @NO;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (![key isKindOfClass:[NSString class]] || key.length == 0 || !value) return;
    CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, P26Domain);
    CFPreferencesAppSynchronize(P26Domain);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), P26Changed, NULL, NULL, YES);
}

- (void)showTutorial:(PSSpecifier *)specifier {
    NSString *guide = @"1. Install 26P using your rootless package manager.\n\n2. Open Settings → 26P.\n\n3. Enable 26P and select the visual effects you want.\n\n4. Choose which supported apps can use the effects.\n\n5. Tap Respring to reload SpringBoard.\n\n6. Check the navigation and tab bars in supported apps. If an app displays incorrectly, turn off its app switch or disable Glass Bars.";
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"26P Setup Tutorial" message:guide preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Got it" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)respring:(PSSpecifier *)specifier {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Respring" message:@"Restart SpringBoard to apply the visual changes?" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Respring" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
        pid_t pid = 0;
        char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
        int result = posix_spawn(&pid, "/usr/bin/killall", NULL, NULL, args, environ);
        if (result != 0) posix_spawn(&pid, "/var/jb/usr/bin/killall", NULL, NULL, args, environ);
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}
@end
