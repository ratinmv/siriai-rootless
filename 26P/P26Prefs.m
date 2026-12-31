#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <spawn.h>
#import <signal.h>
#import <CoreFoundation/CoreFoundation.h>

extern char **environ;

@interface P26RootListController : PSListController
@end

@implementation P26RootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *items = [NSMutableArray array];
        PSSpecifier *intro = [PSSpecifier groupSpecifierWithName:@"26P"];
        [intro setProperty:@"Experimental iOS 26-inspired features for iOS 15+. Changes to injected UI require a respring." forKey:@"footerText"];
        [items addObject:intro];

        PSSpecifier *master = [PSSpecifier preferenceSpecifierNamed:@"Enable 26P"
            target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
            detail:nil cell:PSSwitchCell edit:nil];
        [master setProperty:@"Enabled" forKey:@"key"];
        [master setProperty:@"com.ratin.ios26port" forKey:@"defaults"];
        [master setProperty:@YES forKey:@"default"];
        [items addObject:master];

        PSSpecifier *visuals = [PSSpecifier groupSpecifierWithName:@"Interface"];
        [items addObject:visuals];
        [items addObject:[self switchNamed:@"Live Glass Bars" key:@"GlassBars" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Glass Edge Highlight" key:@"EdgeHighlight" defaultValue:YES]];

        PSSpecifier *apps = [PSSpecifier groupSpecifierWithName:@"App Support"];
        [items addObject:apps];
        [items addObject:[self switchNamed:@"SpringBoard" key:@"SpringBoard" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Settings" key:@"Settings" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Safari" key:@"Safari" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Messages" key:@"Messages" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Phone" key:@"Phone" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Photos" key:@"Photos" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Music" key:@"Music" defaultValue:YES]];

        PSSpecifier *actions = [PSSpecifier groupSpecifierWithName:@"Actions"];
        [items addObject:actions];
        PSSpecifier *respring = [PSSpecifier preferenceSpecifierNamed:@"Respring"
            target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
        [respring setProperty:@"respring:" forKey:@"action"];
        [items addObject:respring];

        PSSpecifier *about = [PSSpecifier groupSpecifierWithName:@"Compatibility"];
        [about setProperty:@"This is a compatibility port, not Apple's native iOS 26 system. Features vary by app and iOS version." forKey:@"footerText"];
        [items addObject:about];
        _specifiers = items;
    }
    return _specifiers;
}

- (PSSpecifier *)switchNamed:(NSString *)name key:(NSString *)key defaultValue:(BOOL)value {
    PSSpecifier *specifier = [PSSpecifier preferenceSpecifierNamed:name
        target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSSwitchCell edit:nil];
    [specifier setProperty:key forKey:@"key"];
    [specifier setProperty:@"com.ratin.ios26port" forKey:@"defaults"];
    [specifier setProperty:@(value) forKey:@"default"];
    return specifier;
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSDictionary *settings = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.ratin.ios26port.plist"];
    id value = settings[specifier.properties[@"key"]];
    return value ?: specifier.properties[@"default"] ?: @NO;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *path = @"/var/mobile/Library/Preferences/com.ratin.ios26port.plist";
    NSMutableDictionary *settings = [NSMutableDictionary dictionaryWithContentsOfFile:path] ?: [NSMutableDictionary dictionary];
    settings[specifier.properties[@"key"]] = value;
    [settings writeToFile:path atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
        CFSTR("com.ratin.ios26port/preferences.changed"), NULL, NULL, YES);
}

- (void)respring:(PSSpecifier *)specifier {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Respring"
        message:@"Restart the Home Screen interface to apply 26P changes?"
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Respring" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
        pid_t pid = 0;
        const char *path = "/usr/bin/killall";
        char *const args[] = {(char *)"killall", (char *)"SpringBoard", NULL};
        int status = posix_spawn(&pid, path, NULL, NULL, args, environ);
        if (status != 0) {
            path = "/var/jb/usr/bin/killall";
            status = posix_spawn(&pid, path, NULL, NULL, args, environ);
        }
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
