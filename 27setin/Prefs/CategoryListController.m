#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <UIKit/UIKit.h>

static NSString *const kDomain = @"com.ratin.27setin";
static NSString *const kChanged = @"com.ratin.27setin/preferences-changed";

static NSDictionary *Setin27Pages(void) {
    static NSDictionary *pages;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        pages = @{
          @"Apple Account": @[@"Personal Information", @"Sign-In & Security", @"Payment & Shipping", @"Subscriptions", @"iCloud", @"  Saved to iCloud — Drive, Photos, Mail, Messages, Passwords", @"  iCloud Backup", @"  iCloud+ — Private Relay, Hide My Email, Custom Email Domain, HomeKit Secure Video", @"Media & Purchases", @"Family", @"  Child Accounts — Age Range, Ask to Browse, Communication Limits, Screen Time", @"Find My", @"Devices List"],
          @"Airplane Mode": @[@"Airplane Mode switch — native iOS control"],
          @"Wi-Fi": @[@"Wi-Fi networks — native iOS control", @"Ask to Join Networks", @"Auto-Join Hotspot"],
          @"Bluetooth": @[@"Bluetooth devices — native iOS control"],
          @"Cellular": @[@"Cellular Data", @"Cellular Data Options — Roaming, Voice & Data, Data Mode", @"Personal Hotspot", @"eSIMs / SIMs", @"Wi-Fi Calling", @"Network Selection", @"Cellular Usage"],
          @"Personal Hotspot": @[@"Allow Others to Join", @"Wi-Fi Password", @"Maximize Compatibility"],
          @"Battery": @[@"Battery Health & Charging", @"Charging — Charge Limit, Optimized Battery Charging", @"Power Mode — Low Power Mode, Adaptive Power, Adaptive Power Notifications", @"Battery Usage by App"],
          @"VPN": @[@"VPN configurations — native iOS control"],
          @"General": @[@"About — Coverage / AppleCare+, Model, Serial Number, Carrier, Modem", @"Software Update — Automatic Updates, Beta Updates", @"AirDrop", @"AirPlay & Continuity", @"Picture in Picture", @"CarPlay", @"iPhone Storage", @"Background App Refresh", @"AutoFill & Passwords", @"Date & Time", @"Dictionary", @"Fonts", @"Keyboard — Keyboards, Auto-Correction, Predictive Text, Dictation", @"Language & Region", @"Screen Capture", @"VPN & Device Management", @"Legal & Regulatory", @"Transfer or Reset iPhone — Prepare for New iPhone, Reset, Erase All Content and Settings", @"Shut Down"],
          @"Accessibility": @[@"Vision — VoiceOver, Zoom, Hover Text", @"Display & Text Size — Bold Text, Larger Text, Button Shapes, On/Off Labels, Reduce Transparency, Increase Contrast, Differentiate Without Color, Smart Invert / Classic Invert, Color Filters, Reduce White Point, Auto-Brightness", @"Motion — Reduce Motion, Prefer Cross-Fade Transitions, Dim Flashing Lights, Limit Frame Rate", @"Spoken Content, Audio Descriptions", @"Physical and Motor — Touch, AssistiveTouch, Reachability, Haptic Touch, Touch Accommodations, Back Tap, Shake to Undo, Prevent Lock to End Call", @"Face ID & Attention, Switch Control, Voice Control, Eye Tracking", @"Side Button / Action Button, Keyboards & Typing, Apple TV Remote", @"Hearing — Hearing Devices, Sound Recognition", @"Audio & Visual — Headphone Accommodations, Background Sounds, Mono Audio, Balance, Always Show Volume Control, LED Flash for Alerts", @"Subtitles & Captioning — Closed Captions + SDH, Style, Automatic Subtitles", @"Live Captions, Music Haptics", @"Speech — Live Speech, Personal Voice, Vocal Shortcuts", @"General — Guided Access, Siri, Accessibility Shortcut, Per-App Settings"],
          @"Action Button": @[@"Silent Mode", @"Focus", @"Camera", @"Visual Intelligence — requires supported hardware and OS", @"Flashlight", @"Voice Memo", @"Recognize Music", @"Translate", @"Magnifier", @"Controls", @"Shortcut", @"Accessibility", @"No Action"],
          @"Appearance": @[@"Light / Dark Mode", @"Automatic", @"Liquid Glass", @"Tinted appearance"],
          @"Apple Intelligence & Siri": @[@"Talk to Siri — Siri / Hey Siri / Off", @"Type to Siri / Write with Siri", @"Language", @"Siri Voice", @"Siri Responses", @"Keep Conversations — 30 Days / 1 Year / Forever", @"Opens To — A New Conversation / Recent Conversations", @"Announce Calls", @"Announce Notifications", @"App Actions & Suggestions", @"Siri & Dictation History"],
          @"Camera": @[@"Formats — High Efficiency / Most Compatible, ProRAW / ProRes", @"Record Video", @"Record Slo-mo", @"Record Cinematic", @"Record Sound — Spatial Audio, Stereo, Mono", @"Camera Control — supported models", @"Preserve Settings", @"Composition — Grid, Level, Mirror Front Camera, View Outside the Frame", @"Photographic Styles", @"Macro Control"],
          @"Control Center": @[@"Access Within Apps", @"Customize in Control Center edit mode"],
          @"Display & Brightness": @[@"Appearance — Light / Dark / Automatic", @"Brightness", @"True Tone", @"Night Shift", @"Auto-Lock", @"Raise to Wake", @"Always On Display — supported models", @"Text Size & Bold Text", @"Display Zoom"],
          @"Face ID & Passcode": @[@"Unlock iPhone, iTunes & App Store, Wallet & Apple Pay, Password AutoFill", @"Face ID with a Mask", @"Alternate Appearance", @"Attention Aware Features", @"Turn Passcode Off / Change Passcode", @"Require Passcode", @"Allow Access When Locked", @"Stolen Device Protection", @"Erase Data"],
          @"Home Screen & App Library": @[@"Newly Downloaded Apps", @"Notification Badges", @"Search — Show on Home Screen"],
          @"Multitasking / StandBy": @[@"StandBy", @"Display", @"Night Mode", @"Show Notifications"],
          @"Search": @[@"Show Related Content", @"Show Recent Searches", @"Show App Suggestions", @"Per-App Search Settings"],
          @"Wallpaper": @[@"Add New Wallpaper — Lock Screen & Home Screen, Image Playground, Compact Clock"],
          @"Notifications": @[@"Display As — Count, Stack, List", @"Scheduled Summary", @"Show Previews", @"Screen Sharing", @"Summarize Notifications", @"Announce Notifications", @"Per-App Notification Settings"],
          @"Sounds & Haptics": @[@"Ringtone & Alerts Volume", @"Change with Buttons", @"Alarm Volume", @"Haptics — Always Play, Play in Silent Mode", @"Ringtone, Text Tone, New Voicemail, New Mail, Sent Mail, Calendar Alerts, Reminder Alerts, Default Alerts", @"Keyboard Feedback", @"Lock Sound", @"System Haptics", @"Headphone Safety — Headphone Notifications, Reduce Loud Audio"],
          @"Focus": @[@"Do Not Disturb", @"Personal", @"Work", @"Sleep", @"Driving", @"Reduce Interruptions", @"Share Across Devices", @"Focus Status"],
          @"Screen Time": @[@"App & Website Activity", @"Downtime", @"App Limits", @"Always Allowed", @"Screen Distance", @"Communication Limits", @"Communication Safety", @"Content & Privacy Restrictions", @"Ask to Browse — child accounts", @"Lock Screen Time Settings"],
          @"Privacy & Security": @[@"Location Services", @"Tracking — Allow Apps to Request to Track", @"Impersonation Risk Detection — newer OS feature", @"Contacts", @"Calendars", @"Reminders", @"Photos", @"Bluetooth", @"Local Network", @"Nearby Interactions", @"Microphone", @"Speech Recognition", @"Camera", @"Health", @"HomeKit", @"Media & Apple Music", @"Files and Folders", @"Motion & Fitness", @"Focus", @"Wallet", @"Passkeys Access for Web Browsers", @"Safety Check", @"Sensitive Content Warning", @"Analytics & Improvements", @"Apple Advertising", @"Lockdown Mode", @"Accessory Security — Wired Accessories", @"Journal Suggestions"],
          @"Emergency SOS": @[@"Call with Hold and Release", @"Call with 5 Button Presses", @"Call Quietly", @"Call After Severe Crash", @"Emergency Contacts"],
          @"Game Center": @[@"Profile", @"Friends", @"Achievements", @"Privacy"],
          @"Wallet & Apple Pay": @[@"Apple Card / Payment Cards", @"Express Transit Card", @"Double-Click Side Button", @"Order Tracking — Apple Intelligence", @"Transaction Defaults"],
          @"Apps": @[@"Default Apps — Email, Messaging, Calling, Call Filtering, Browser, Translation, Passwords & Codes, Contactless App", @"App Store", @"Books", @"Calendar", @"Contacts", @"FaceTime", @"Files", @"Fitness", @"Freeform", @"Health", @"Home", @"Journal", @"Mail", @"Maps", @"Messages", @"Music", @"News", @"Notes", @"Passwords", @"Phone", @"Photos", @"Podcasts", @"Reminders", @"Safari", @"Shortcuts", @"Translate", @"TV", @"Voice Memos", @"Weather", @"All Installed Third-Party Apps"],
          @"Developer": @[@"Developer settings are shown only when Developer Mode / Xcode tools are enabled by iOS.", @"View", @"Network Conditioner", @"Logging"]
        };
    });
    return pages;
}

@interface CategoryListController : PSListController
@property(nonatomic, copy) NSString *category;
@end

@implementation CategoryListController
- (void)setSpecifier:(PSSpecifier *)specifier {
    [super setSpecifier:specifier];
    self.category = [specifier propertyForKey:@"category"];
    self.title = self.category ?: @"27setin";
}
- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *rows = [NSMutableArray array];
    NSString *category = self.category ?: @"";
    NSArray *entries = Setin27Pages()[category] ?: @[@"No compatibility information is available for this section."];
    PSSpecifier *group = [PSSpecifier preferenceSpecifierNamed:category target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [group setProperty:@"This page mirrors the requested iOS 27 menu structure. iOS 15-native controls remain managed by Apple; future-only features are listed for reference and are not simulated as working services." forKey:@"footerText"];
    [rows addObject:group];

    if ([category isEqualToString:@"Appearance"]) {
        PSSpecifier *systemWide = [PSSpecifier preferenceSpecifierNamed:@"Apply appearance system-wide" target:self set:@selector(setSwitch:specifier:) get:@selector(readSwitch:) detail:nil cell:PSSwitchCell edit:nil];
        [systemWide setProperty:@"systemWideEnabled" forKey:@"key"];
        [systemWide setProperty:@YES forKey:@"default"];
        [rows addObject:systemWide];

        PSSpecifier *glass = [PSSpecifier preferenceSpecifierNamed:@"Liquid Glass effect" target:self set:@selector(setSwitch:specifier:) get:@selector(readSwitch:) detail:nil cell:PSSwitchCell edit:nil];
        [glass setProperty:@"glassEnabled" forKey:@"key"];
        [glass setProperty:@YES forKey:@"default"];
        [rows addObject:glass];

        PSSpecifier *tint = [PSSpecifier preferenceSpecifierNamed:@"Tinted Settings" target:self set:@selector(setSwitch:specifier:) get:@selector(readSwitch:) detail:nil cell:PSSwitchCell edit:nil];
        [tint setProperty:@"tintEnabled" forKey:@"key"];
        [tint setProperty:@YES forKey:@"default"];
        [rows addObject:tint];

        PSSpecifier *dark = [PSSpecifier preferenceSpecifierNamed:@"Prefer Dark Appearance" target:self set:@selector(setSwitch:specifier:) get:@selector(readSwitch:) detail:nil cell:PSSwitchCell edit:nil];
        [dark setProperty:@"darkAppearance" forKey:@"key"];
        [dark setProperty:@NO forKey:@"default"];
        [rows addObject:dark];

        PSSpecifier *intensity = [PSSpecifier preferenceSpecifierNamed:@"Liquid Glass intensity" target:self set:@selector(setSlider:specifier:) get:@selector(readSlider:) detail:nil cell:PSSliderCell edit:nil];
        [intensity setProperty:@"glassIntensity" forKey:@"key"];
        [intensity setProperty:@65.0 forKey:@"default"];
        [intensity setProperty:@0.0 forKey:@"min"];
        [intensity setProperty:@100.0 forKey:@"max"];
        [intensity setProperty:@"Controls UIKit blur material thickness in apps that use UIBlurEffect. This is not Apple's native Liquid Glass engine." forKey:@"footerText"];
        [rows addObject:intensity];
    }

    for (NSString *entry in entries) {
        PSSpecifier *row = [PSSpecifier preferenceSpecifierNamed:entry target:nil set:nil get:nil detail:nil cell:PSStaticTextCell edit:nil];
        [rows addObject:row];
    }
    _specifiers = [rows copy];
    return _specifiers;
}

- (id)readSwitch:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.ratin.27setin.plist"];
    id value = prefs[key];
    return value ?: [specifier propertyForKey:@"default"] ?: @NO;
}

- (void)setSwitch:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    NSString *path = @"/var/mobile/Library/Preferences/com.ratin.27setin.plist";
    NSMutableDictionary *prefs = [NSMutableDictionary dictionaryWithContentsOfFile:path] ?: [NSMutableDictionary dictionary];
    prefs[key] = @([value boolValue]);
    [prefs writeToFile:path atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge CFStringRef)kChanged, NULL, NULL, YES);
}

- (id)readSlider:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.ratin.27setin.plist"];
    id value = prefs[key];
    return value ?: [specifier propertyForKey:@"default"] ?: @65.0;
}

- (void)setSlider:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    NSString *path = @"/var/mobile/Library/Preferences/com.ratin.27setin.plist";
    NSMutableDictionary *prefs = [NSMutableDictionary dictionaryWithContentsOfFile:path] ?: [NSMutableDictionary dictionary];
    prefs[key] = @([value floatValue]);
    [prefs writeToFile:path atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge CFStringRef)kChanged, NULL, NULL, YES);
}
@end
