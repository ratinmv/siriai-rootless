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
        PSSpecifier *intro = [PSSpecifier groupSpecifierWithName:@"26P — iOS 26-style interface"];
        [intro setProperty:@"A live UIKit-based visual port for supported iOS 15+ apps. Enable features below, then respring." forKey:@"footerText"];
        [items addObject:intro];
        [items addObject:[self switchNamed:@"Enable 26P" key:@"Enabled" defaultValue:YES]];
        [items addObject:[PSSpecifier groupSpecifierWithName:@"Glass Interface"]];
        [items addObject:[self switchNamed:@"Glass Navigation, Tab & Tool Bars" key:@"GlassBars" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Glass Edge Highlights" key:@"EdgeHighlight" defaultValue:YES]];
        [items addObject:[self switchNamed:@"Rounded Search Fields" key:@"SearchFields" defaultValue:YES]];
        [items addObject:[PSSpecifier groupSpecifierWithName:@"Home Screen"]];
        [items addObject:[self switchNamed:@"Icon Shadow Polish" key:@"HomeIconPolish" defaultValue:YES]];
        [items addObject:[PSSpecifier groupSpecifierWithName:@"Supported Apps"]];
        for (NSArray *entry in @[@[@"SpringBoard",@"SpringBoard"],@[@"Settings",@"Settings"],@[@"Safari",@"Safari"],@[@"Messages",@"Messages"],@[@"Phone",@"Phone"],@[@"Photos",@"Photos"],@[@"Music",@"Music"]]) {
            [items addObject:[self switchNamed:entry[0] key:entry[1] defaultValue:YES]];
        }
        [items addObject:[PSSpecifier groupSpecifierWithName:@"Help & Actions"]];
        PSSpecifier *tutorial = [PSSpecifier preferenceSpecifierNamed:@"Setup Tutorial" target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
        [tutorial setProperty:@"showTutorial:" forKey:@"action"]; [items addObject:tutorial];
        PSSpecifier *respring = [PSSpecifier preferenceSpecifierNamed:@"Respring" target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
        [respring setProperty:@"respring:" forKey:@"action"]; [items addObject:respring];
        PSSpecifier *compat = [PSSpecifier groupSpecifierWithName:@"Compatibility"];
        [compat setProperty:@"26P recreates selected visual behaviours with APIs available on iOS 15+. It cannot install Apple's native iOS 26 frameworks or reproduce every system feature." forKey:@"footerText"];
        [items addObject:compat];
        _specifiers = items;
    }
    return _specifiers;
}
- (PSSpecifier *)switchNamed:(NSString *)name key:(NSString *)key defaultValue:(BOOL)value {
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:) detail:nil cell:PSSwitchCell edit:nil];
    [s setProperty:key forKey:@"key"]; [s setProperty:@"com.ratin.ios26port" forKey:@"defaults"]; [s setProperty:@(value) forKey:@"default"];
    return s;
}
- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.ratin.ios26port.plist"];
    return d[specifier.properties[@"key"]] ?: specifier.properties[@"default"] ?: @NO;
}
- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *path = @"/var/mobile/Library/Preferences/com.ratin.ios26port.plist";
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithContentsOfFile:path] ?: [NSMutableDictionary dictionary];
    d[specifier.properties[@"key"]] = value;
    [d writeToFile:path atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), CFSTR("com.ratin.ios26port/preferences.changed"), NULL, NULL, YES);
}
- (void)showTutorial:(PSSpecifier *)specifier {
    NSString *guide = @"1. Install the 26P package with your rootless package manager.\n\n2. Open Settings → 26P.\n\n3. Keep Enable 26P and the visual options switched on.\n\n4. Choose which supported apps may use the effects.\n\n5. Tap Respring to reload SpringBoard.\n\n6. Open Safari, Settings, Messages or another supported app and inspect its navigation/tab bars.\n\nIf an app looks incorrect, disable its app switch or turn off Glass Bars, then respring.";
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"26P Setup Tutorial" message:guide preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Got it" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}
- (void)respring:(PSSpecifier *)specifier {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Respring" message:@"Restart SpringBoard to apply all visual changes?" preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Respring" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
        pid_t pid = 0; const char *path = "/usr/bin/killall";
        char *const args[] = {(char *)"killall",(char *)"SpringBoard",NULL};
        int status = posix_spawn(&pid,path,NULL,NULL,args,environ);
        if (status != 0) { path = "/var/jb/usr/bin/killall"; posix_spawn(&pid,path,NULL,NULL,args,environ); }
    }]];
    [self presentViewController:a animated:YES completion:nil];
}
@end
