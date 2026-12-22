#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <Preferences/PSEditTextCell.h>
#import <UIKit/UIKit.h>

@interface SiriAISecureTextCell : PSEditTextCell
@end

@implementation SiriAISecureTextCell
- (void)layoutSubviews {
    [super layoutSubviews];
    for (UIView *view in self.subviews) {
        if ([view isKindOfClass:UITextField.class]) {
            ((UITextField *)view).secureTextEntry = YES;
            ((UITextField *)view).autocorrectionType = UITextAutocorrectionTypeNo;
            ((UITextField *)view).autocapitalizationType = UITextAutocapitalizationTypeNone;
        }
    }
}
@end

@interface RootListController : PSListController
@end

@implementation RootListController
- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *items = [NSMutableArray array];

    PSSpecifier *intro = [PSSpecifier preferenceSpecifierNamed:@"SiriAI"
        target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [intro setProperty:@"Configure the voice assistant. API keys are stored in the shared SiriAI preferences file so the companion app can read them. Do not share your keys." forKey:@"footerText"];
    [items addObject:intro];

    PSSpecifier *provider = [PSSpecifier preferenceSpecifierNamed:@"Active provider"
        target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSEditTextCell edit:nil];
    [provider setProperty:@"Provider" forKey:@"key"];
    [provider setProperty:@"com.ratin.siriai.shared" forKey:@"defaults"];
    [provider setProperty:@"openrouter" forKey:@"default"];
    [provider setProperty:@"Use openrouter or groq" forKey:@"placeholder"];
    [items addObject:provider];

    PSSpecifier *orGroup = [PSSpecifier preferenceSpecifierNamed:@"OpenRouter"
        target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [items addObject:orGroup];

    PSSpecifier *orKey = [PSSpecifier preferenceSpecifierNamed:@"API key"
        target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSEditTextCell edit:nil];
    [orKey setProperty:@"OpenRouterAPIKey" forKey:@"key"];
    [orKey setProperty:@"com.ratin.siriai.shared" forKey:@"defaults"];
    [orKey setProperty:@"" forKey:@"default"];
    [orKey setProperty:@"SiriAISecureTextCell" forKey:@"cellClass"];
    [items addObject:orKey];

    PSSpecifier *orModel = [PSSpecifier preferenceSpecifierNamed:@"Model ID"
        target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSEditTextCell edit:nil];
    [orModel setProperty:@"OpenRouterModel" forKey:@"key"];
    [orModel setProperty:@"com.ratin.siriai.shared" forKey:@"defaults"];
    [orModel setProperty:@"openai/gpt-4o-mini" forKey:@"default"];
    [items addObject:orModel];

    PSSpecifier *groqGroup = [PSSpecifier preferenceSpecifierNamed:@"Groq"
        target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [items addObject:groqGroup];

    PSSpecifier *groqKey = [PSSpecifier preferenceSpecifierNamed:@"API key"
        target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSEditTextCell edit:nil];
    [groqKey setProperty:@"GroqAPIKey" forKey:@"key"];
    [groqKey setProperty:@"com.ratin.siriai.shared" forKey:@"defaults"];
    [groqKey setProperty:@"" forKey:@"default"];
    [groqKey setProperty:@"SiriAISecureTextCell" forKey:@"cellClass"];
    [items addObject:groqKey];

    PSSpecifier *groqModel = [PSSpecifier preferenceSpecifierNamed:@"Model ID"
        target:self set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSEditTextCell edit:nil];
    [groqModel setProperty:@"GroqModel" forKey:@"key"];
    [groqModel setProperty:@"com.ratin.siriai.shared" forKey:@"defaults"];
    [groqModel setProperty:@"llama-3.3-70b-versatile" forKey:@"default"];
    [items addObject:groqModel];

    PSSpecifier *privacy = [PSSpecifier preferenceSpecifierNamed:@"Privacy"
        target:nil set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
    [privacy setProperty:@"Speech is transcribed on-device where supported and the recognized text is sent to the selected AI provider. API keys are stored in the shared preferences domain; this is not equivalent to Keychain protection." forKey:@"footerText"];
    [items addObject:privacy];

    _specifiers = [items copy];
    return _specifiers;
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *domain = [specifier propertyForKey:@"defaults"];
    NSString *key = [specifier propertyForKey:@"key"];
    NSDictionary *values = [NSDictionary dictionaryWithContentsOfFile:
        [@"/var/mobile/Library/Preferences/" stringByAppendingFormat:@"%@.plist", domain]];
    id value = values[key];
    return value ?: [specifier propertyForKey:@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *domain = [specifier propertyForKey:@"defaults"];
    NSString *key = [specifier propertyForKey:@"key"];
    NSString *path = [@"/var/mobile/Library/Preferences/" stringByAppendingFormat:@"%@.plist", domain];
    NSMutableDictionary *values = [NSMutableDictionary dictionaryWithContentsOfFile:path] ?: [NSMutableDictionary dictionary];
    if (value) values[key] = value;
    else [values removeObjectForKey:key];
    [values writeToFile:path atomically:YES];
    chmod(path.fileSystemRepresentation, 0600);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
        CFSTR("com.ratin.siriai/preferences-changed"), NULL, NULL, YES);
}
@end
