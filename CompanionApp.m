#import <UIKit/UIKit.h>
#import <Speech/Speech.h>
#import <AVFoundation/AVFoundation.h>
#import <Security/Security.h>

static NSString * const kKeychainService = @"com.ratin.siriai.companion";
static NSString * const kProviderPreference = @"SiriAIProvider";
static NSString * const kModelPreference = @"SiriAIModel";
static NSString * const kSharedDomain = @"com.ratin.siriai.shared";

static NSUserDefaults *SharedPrefs(void) {
    return [[NSUserDefaults alloc] initWithSuiteName:kSharedDomain];
}

static NSString *ReadAPIKey(NSString *account) {
    NSString *prefKey = [account isEqualToString:@"groq"] ? @"GroqAPIKey" : @"OpenRouterAPIKey";
    NSString *stored = [SharedPrefs() stringForKey:prefKey];
    if (stored.length) return stored;
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: kKeychainService,
        (__bridge id)kSecAttrAccount: account,
        (__bridge id)kSecReturnData: @YES,
        (__bridge id)kSecMatchLimit: (__bridge id)kSecMatchLimitOne
    };
    CFTypeRef result = NULL;
    OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &result);
    if (status != errSecSuccess || !result) return nil;
    NSData *data = CFBridgingRelease(result);
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
}

static BOOL SaveAPIKey(NSString *key, NSString *account) {
    NSData *data = [key dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: kKeychainService,
        (__bridge id)kSecAttrAccount: account
    };
    OSStatus status = SecItemUpdate((__bridge CFDictionaryRef)query,
                                    (__bridge CFDictionaryRef)@{(__bridge id)kSecValueData: data});
    if (status == errSecItemNotFound) {
        NSMutableDictionary *item = [query mutableCopy];
        item[(__bridge id)kSecValueData] = data;
        item[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleWhenUnlockedThisDeviceOnly;
        status = SecItemAdd((__bridge CFDictionaryRef)item, NULL);
    }
    return status == errSecSuccess;
}

@interface SiriAIVoiceViewController : UIViewController <AVSpeechSynthesizerDelegate, UITextFieldDelegate>
@property(nonatomic,strong) UIView *orb;
@property(nonatomic,strong) UILabel *statusLabel;
@property(nonatomic,strong) UIButton *talkButton;
@property(nonatomic,strong) UIView *settingsPanel;
@property(nonatomic,strong) UISegmentedControl *providerControl;
@property(nonatomic,strong) UITextField *modelField;
@property(nonatomic,strong) UITextField *keyField;
@property(nonatomic,strong) AVAudioEngine *audioEngine;
@property(nonatomic,strong) SFSpeechRecognizer *speechRecognizer;
@property(nonatomic,strong) SFSpeechAudioBufferRecognitionRequest *recognitionRequest;
@property(nonatomic,strong) SFSpeechRecognitionTask *recognitionTask;
@property(nonatomic,strong) AVSpeechSynthesizer *speechSynthesizer;
@property(nonatomic,copy) NSString *lastTranscript;
@property(nonatomic,copy) NSString *provider;
@property(nonatomic,copy) NSString *model;
@property(nonatomic) BOOL isListening;
@property(nonatomic) BOOL didSendTranscript;
@property(nonatomic) BOOL autoListenRequested;
@end

@implementation SiriAIVoiceViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.035 green:0.035 blue:0.055 alpha:1.0];
    NSUserDefaults *shared = SharedPrefs();
    self.provider = [shared stringForKey:@"Provider"] ?: @"openrouter";
    self.model = [shared stringForKey:[self.provider isEqualToString:@"groq"] ? @"GroqModel" : @"OpenRouterModel"]
        ?: ([self.provider isEqualToString:@"groq"] ? @"llama-3.3-70b-versatile" : @"openai/gpt-4o-mini");
    self.speechSynthesizer = [[AVSpeechSynthesizer alloc] init];
    self.speechSynthesizer.delegate = self;
    [self buildMainInterface];
    [self buildSettingsInterface];
    [self refreshConfigurationState];
}

- (void)buildMainInterface {
    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"SiriAI";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:30];
    title.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:title];

    self.orb = [[UIView alloc] init];
    self.orb.translatesAutoresizingMaskIntoConstraints = NO;
    self.orb.backgroundColor = [UIColor colorWithRed:0.20 green:0.10 blue:0.38 alpha:1.0];
    self.orb.layer.cornerRadius = 66;
    self.orb.layer.borderWidth = 2;
    self.orb.layer.borderColor = [UIColor colorWithRed:0.72 green:0.45 blue:1.0 alpha:1.0].CGColor;
    self.orb.layer.shadowColor = [UIColor colorWithRed:0.55 green:0.25 blue:1.0 alpha:1.0].CGColor;
    self.orb.layer.shadowRadius = 22;
    self.orb.layer.shadowOpacity = 0.85;
    [self.view addSubview:self.orb];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.text = @"Ready";
    self.statusLabel.textColor = [UIColor colorWithWhite:0.86 alpha:1.0];
    self.statusLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.statusLabel];

    self.talkButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.talkButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.talkButton.backgroundColor = [UIColor colorWithRed:0.48 green:0.28 blue:0.88 alpha:1.0];
    self.talkButton.layer.cornerRadius = 16;
    [self.talkButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.talkButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [self.talkButton setTitle:@"Start speaking" forState:UIControlStateNormal];
    [self.talkButton addTarget:self action:@selector(talkButtonPressed) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.talkButton];

    UIButton *settings = [UIButton buttonWithType:UIButtonTypeSystem];
    settings.translatesAutoresizingMaskIntoConstraints = NO;
    [settings setTitle:@"Settings" forState:UIControlStateNormal];
    [settings setTitleColor:[UIColor colorWithWhite:0.75 alpha:1.0] forState:UIControlStateNormal];
    [settings addTarget:self action:@selector(showSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:settings];

    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:24],
        [title.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.orb.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.orb.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:48],
        [self.orb.widthAnchor constraintEqualToConstant:132],
        [self.orb.heightAnchor constraintEqualToConstant:132],
        [self.statusLabel.topAnchor constraintEqualToAnchor:self.orb.bottomAnchor constant:28],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [self.talkButton.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:34],
        [self.talkButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.talkButton.widthAnchor constraintEqualToConstant:230],
        [self.talkButton.heightAnchor constraintEqualToConstant:54],
        [settings.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [settings.topAnchor constraintEqualToAnchor:self.talkButton.bottomAnchor constant:18]
    ]];
}

- (void)buildSettingsInterface {
    self.settingsPanel = [[UIView alloc] initWithFrame:CGRectZero];
    self.settingsPanel.translatesAutoresizingMaskIntoConstraints = NO;
    self.settingsPanel.backgroundColor = [UIColor colorWithRed:0.055 green:0.055 blue:0.085 alpha:1.0];
    self.settingsPanel.hidden = YES;
    [self.view addSubview:self.settingsPanel];
    [NSLayoutConstraint activateConstraints:@[
        [self.settingsPanel.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.settingsPanel.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.settingsPanel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.settingsPanel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];

    UILabel *heading = [[UILabel alloc] init];
    heading.translatesAutoresizingMaskIntoConstraints = NO;
    heading.text = @"Voice setup";
    heading.textColor = UIColor.whiteColor;
    heading.font = [UIFont boldSystemFontOfSize:25];
    [self.settingsPanel addSubview:heading];

    UILabel *providerLabel = [self settingsLabel:@"AI provider"];
    self.providerControl = [[UISegmentedControl alloc] initWithItems:@[@"OpenRouter", @"Groq"]];
    self.providerControl.translatesAutoresizingMaskIntoConstraints = NO;
    self.providerControl.selectedSegmentIndex = [self.provider isEqualToString:@"groq"] ? 1 : 0;
    [self.providerControl addTarget:self action:@selector(providerChanged) forControlEvents:UIControlEventValueChanged];
    [self.settingsPanel addSubview:self.providerControl];

    UILabel *modelLabel = [self settingsLabel:@"Model"];
    self.modelField = [self settingsField:@"Model ID"];
    self.modelField.text = self.model;

    UILabel *keyLabel = [self settingsLabel:@"API key"];
    self.keyField = [self settingsField:@"Paste your API key"];
    self.keyField.secureTextEntry = YES;
    self.keyField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.keyField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.keyField.text = @"";

    UILabel *privacy = [[UILabel alloc] init];
    privacy.translatesAutoresizingMaskIntoConstraints = NO;
    privacy.text = @"Speech is transcribed by Apple Speech Recognition, then sent to the provider you select. Replies are spoken aloud; transcripts and replies are not shown.";
    privacy.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    privacy.font = [UIFont systemFontOfSize:12];
    privacy.numberOfLines = 0;
    [self.settingsPanel addSubview:privacy];

    UIButton *save = [UIButton buttonWithType:UIButtonTypeSystem];
    save.translatesAutoresizingMaskIntoConstraints = NO;
    save.backgroundColor = [UIColor colorWithRed:0.48 green:0.28 blue:0.88 alpha:1.0];
    save.layer.cornerRadius = 14;
    [save setTitle:@"Save settings" forState:UIControlStateNormal];
    [save setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    save.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [save addTarget:self action:@selector(saveSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.settingsPanel addSubview:save];

    UIButton *cancel = [UIButton buttonWithType:UIButtonTypeSystem];
    cancel.translatesAutoresizingMaskIntoConstraints = NO;
    [cancel setTitle:@"Back" forState:UIControlStateNormal];
    [cancel setTitleColor:[UIColor colorWithWhite:0.8 alpha:1.0] forState:UIControlStateNormal];
    [cancel addTarget:self action:@selector(hideSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.settingsPanel addSubview:cancel];

    [NSLayoutConstraint activateConstraints:@[
        [heading.topAnchor constraintEqualToAnchor:self.settingsPanel.safeAreaLayoutGuide.topAnchor constant:24],
        [heading.leadingAnchor constraintEqualToAnchor:self.settingsPanel.leadingAnchor constant:24],
        [providerLabel.topAnchor constraintEqualToAnchor:heading.bottomAnchor constant:28],
        [providerLabel.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [self.providerControl.topAnchor constraintEqualToAnchor:providerLabel.bottomAnchor constant:8],
        [self.providerControl.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [self.providerControl.trailingAnchor constraintEqualToAnchor:self.settingsPanel.trailingAnchor constant:-24],
        [modelLabel.topAnchor constraintEqualToAnchor:self.providerControl.bottomAnchor constant:22],
        [modelLabel.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [self.modelField.topAnchor constraintEqualToAnchor:modelLabel.bottomAnchor constant:8],
        [self.modelField.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [self.modelField.trailingAnchor constraintEqualToAnchor:self.settingsPanel.trailingAnchor constant:-24],
        [self.modelField.heightAnchor constraintEqualToConstant:44],
        [keyLabel.topAnchor constraintEqualToAnchor:self.modelField.bottomAnchor constant:20],
        [keyLabel.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [self.keyField.topAnchor constraintEqualToAnchor:keyLabel.bottomAnchor constant:8],
        [self.keyField.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [self.keyField.trailingAnchor constraintEqualToAnchor:self.settingsPanel.trailingAnchor constant:-24],
        [self.keyField.heightAnchor constraintEqualToConstant:44],
        [privacy.topAnchor constraintEqualToAnchor:self.keyField.bottomAnchor constant:16],
        [privacy.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [privacy.trailingAnchor constraintEqualToAnchor:self.settingsPanel.trailingAnchor constant:-24],
        [save.topAnchor constraintEqualToAnchor:privacy.bottomAnchor constant:22],
        [save.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor],
        [save.trailingAnchor constraintEqualToAnchor:self.settingsPanel.trailingAnchor constant:-24],
        [save.heightAnchor constraintEqualToConstant:48],
        [cancel.topAnchor constraintEqualToAnchor:save.bottomAnchor constant:8],
        [cancel.centerXAnchor constraintEqualToAnchor:self.settingsPanel.centerXAnchor]
    ]];
}

- (UILabel *)settingsLabel:(NSString *)text {
    UILabel *label = [[UILabel alloc] init];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = text;
    label.textColor = [UIColor colorWithWhite:0.88 alpha:1.0];
    label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [self.settingsPanel addSubview:label];
    return label;
}

- (UITextField *)settingsField:(NSString *)placeholder {
    UITextField *field = [[UITextField alloc] init];
    field.translatesAutoresizingMaskIntoConstraints = NO;
    field.placeholder = placeholder;
    field.textColor = UIColor.whiteColor;
    field.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.10];
    field.layer.cornerRadius = 10;
    field.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 40)];
    field.leftViewMode = UITextFieldViewModeAlways;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.delegate = self;
    [self.settingsPanel addSubview:field];
    return field;
}

- (void)refreshConfigurationState {
    NSString *account = self.provider ?: @"openrouter";
    if (ReadAPIKey(account).length == 0) {
        self.settingsPanel.hidden = NO;
        self.statusLabel.text = @"Add an API key to begin";
    }
}

- (void)providerChanged {
    self.modelField.text = self.providerControl.selectedSegmentIndex == 1
        ? @"llama-3.3-70b-versatile"
        : @"openai/gpt-4o-mini";
}

- (void)showSettings {
    [self.keyField resignFirstResponder];
    self.settingsPanel.hidden = NO;
    NSUserDefaults *shared = SharedPrefs();
    NSString *saved = [shared stringForKey:[self.provider isEqualToString:@"groq"] ? @"GroqModel" : @"OpenRouterModel"];
    if (saved.length) self.modelField.text = saved;
    self.providerControl.selectedSegmentIndex = [self.provider isEqualToString:@"groq"] ? 1 : 0;
}

- (void)hideSettings {
    [self.keyField resignFirstResponder];
    [self.modelField resignFirstResponder];
    self.settingsPanel.hidden = YES;
}

- (void)saveSettings {
    NSString *provider = self.providerControl.selectedSegmentIndex == 1 ? @"groq" : @"openrouter";
    NSString *model = [self.modelField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *key = [self.keyField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (model.length == 0) {
        self.statusLabel.text = @"Enter a model ID";
        return;
    }
    if (key.length == 0 && ReadAPIKey(provider).length == 0) {
        self.statusLabel.text = @"Enter your API key";
        return;
    }
    NSUserDefaults *shared = SharedPrefs();
    NSString *providerKey = [provider isEqualToString:@"groq"] ? @"GroqAPIKey" : @"OpenRouterAPIKey";
    if (key.length > 0) [shared setObject:key forKey:providerKey];
    self.provider = provider;
    self.model = model;
    [shared setObject:provider forKey:@"Provider"];
    [shared setObject:model forKey:[provider isEqualToString:@"groq"] ? @"GroqModel" : @"OpenRouterModel"];
    [shared synchronize];
    self.keyField.text = @"";
    [self hideSettings];
    self.statusLabel.text = @"Ready";
}

- (void)talkButtonPressed {
    if (self.speechSynthesizer.isSpeaking) {
        [self.speechSynthesizer stopSpeakingAtBoundary:AVSpeechBoundaryImmediate];
        [self setVoiceState:@"Ready" buttonTitle:@"Start speaking"];
        return;
    }
    if (self.isListening) {
        [self stopListening];
        return;
    }
    [self startListening];
}

- (void)startListening {
    if (self.settingsPanel.hidden == NO) return;
    if (ReadAPIKey(self.provider).length == 0) {
        [self showSettings];
        self.statusLabel.text = @"Add an API key to begin";
        return;
    }
    if (self.isListening) return;
    self.lastTranscript = @"";
    self.didSendTranscript = NO;
    [self setVoiceState:@"Requesting microphone access…" buttonTitle:@"Please wait"];

    [SFSpeechRecognizer requestAuthorization:^(SFSpeechRecognizerAuthorizationStatus status) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (status != SFSpeechRecognizerAuthorizationStatusAuthorized) {
                [self setVoiceState:@"Allow Speech Recognition in Settings" buttonTitle:@"Try again"];
                return;
            }
            [[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!granted) {
                        [self setVoiceState:@"Allow microphone access in Settings" buttonTitle:@"Try again"];
                        return;
                    }
                    [self beginAudioCapture];
                });
            }];
        });
    }];
}

- (void)beginAudioCapture {
    self.speechRecognizer = [[SFSpeechRecognizer alloc] initWithLocale:[NSLocale currentLocale]];
    if (!self.speechRecognizer || !self.speechRecognizer.isAvailable) {
        [self setVoiceState:@"Speech recognition is unavailable" buttonTitle:@"Try again"];
        return;
    }

    NSError *sessionError = nil;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayAndRecord
                    mode:AVAudioSessionModeVoiceChat
                 options:AVAudioSessionCategoryOptionDefaultToSpeaker | AVAudioSessionCategoryOptionAllowBluetooth
                   error:&sessionError];
    [session setActive:YES error:&sessionError];
    if (sessionError) {
        [self setVoiceState:@"Could not start audio" buttonTitle:@"Try again"];
        return;
    }

    self.audioEngine = [[AVAudioEngine alloc] init];
    self.recognitionRequest = [[SFSpeechAudioBufferRecognitionRequest alloc] init];
    self.recognitionRequest.shouldReportPartialResults = YES;
    self.recognitionRequest.taskHint = SFSpeechRecognitionTaskHintDictation;
    self.recognitionTask = [self.speechRecognizer recognitionTaskWithRequest:self.recognitionRequest
                                                               resultHandler:^(SFSpeechRecognitionResult *result, NSError *error) {
        if (result) {
            self.lastTranscript = result.bestTranscription.formattedString;
            if (result.isFinal) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self sendRecognizedSpeech];
                });
            }
        }
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (self.didSendTranscript) return;
                if (self.lastTranscript.length > 0) [self sendRecognizedSpeech];
                else [self setVoiceState:@"I didn't catch that. Try again." buttonTitle:@"Start speaking"];
            });
        }
    }];

    AVAudioInputNode *input = self.audioEngine.inputNode;
    AVAudioFormat *format = [input outputFormatForBus:0];
    __weak typeof(self) weakSelf = self;
    [input installTapOnBus:0 bufferSize:1024 format:format block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
        [weakSelf.recognitionRequest appendAudioPCMBuffer:buffer];
    }];

    [self.audioEngine prepare];
    NSError *startError = nil;
    if (![self.audioEngine startAndReturnError:&startError]) {
        [input removeTapOnBus:0];
        [self setVoiceState:@"Could not start microphone" buttonTitle:@"Try again"];
        return;
    }
    self.isListening = YES;
    [self setVoiceState:@"Listening… speak now" buttonTitle:@"Finish speaking"];
    [self animateOrb:YES];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (self.isListening) [self stopListening];
    });
}

- (void)stopListening {
    if (!self.isListening) return;
    self.isListening = NO;
    [self.audioEngine stop];
    [self.audioEngine.inputNode removeTapOnBus:0];
    [self.recognitionRequest endAudio];
    [self setVoiceState:@"Thinking…" buttonTitle:@"Please wait"];
    [self animateOrb:NO];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (!self.didSendTranscript && self.lastTranscript.length > 0) [self sendRecognizedSpeech];
        else if (!self.didSendTranscript && self.lastTranscript.length == 0) {
            [self setVoiceState:@"I didn't catch that. Try again." buttonTitle:@"Start speaking"];
        }
    });
}

- (void)sendRecognizedSpeech {
    if (self.didSendTranscript || self.lastTranscript.length == 0) return;
    self.didSendTranscript = YES;
    self.isListening = NO;
    if (self.audioEngine.isRunning) {
        [self.audioEngine stop];
        [self.audioEngine.inputNode removeTapOnBus:0];
    }
    [self.recognitionRequest endAudio];
    [self.recognitionTask cancel];
    [self animateOrb:NO];
    [self setVoiceState:@"Thinking…" buttonTitle:@"Please wait"];
    [self sendTranscriptToProvider:self.lastTranscript];
    self.lastTranscript = @"";
}

- (void)sendTranscriptToProvider:(NSString *)transcript {
    NSString *key = ReadAPIKey(self.provider);
    if (key.length == 0) {
        [self setVoiceState:@"API key missing. Open Settings." buttonTitle:@"Start speaking"];
        return;
    }
    NSString *endpoint = [self.provider isEqualToString:@"groq"]
        ? @"https://api.groq.com/openai/v1/chat/completions"
        : @"https://openrouter.ai/api/v1/chat/completions";
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:endpoint]];
    request.HTTPMethod = @"POST";
    request.timeoutInterval = 45;
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:[@"Bearer " stringByAppendingString:key] forHTTPHeaderField:@"Authorization"];

    NSDictionary *body = @{
        @"model": self.model ?: @"openai/gpt-4o-mini",
        @"messages": @[
            @{@"role": @"system", @"content": @"You are SiriAI, a concise voice assistant. Answer naturally in 1 to 3 short sentences. Do not use markdown, lists, symbols, or formatting because your answer will be spoken aloud."},
            @{@"role": @"user", @"content": transcript}
        ],
        @"temperature": @0.6,
        @"max_tokens": @180
    };
    NSError *jsonError = nil;
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:&jsonError];
    if (jsonError) {
        [self setVoiceState:@"Could not prepare the request" buttonTitle:@"Start speaking"];
        return;
    }

    [[[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error || !data) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self setVoiceState:@"Connection failed. Check your internet." buttonTitle:@"Start speaking"];
            });
            return;
        }
        NSError *parseError = nil;
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        NSArray *choices = [json isKindOfClass:NSDictionary.class] ? json[@"choices"] : nil;
        NSDictionary *message = choices.count ? choices[0][@"message"] : nil;
        id content = message[@"content"];
        NSString *answer = [content isKindOfClass:NSString.class] ? content : nil;
        if (answer.length == 0) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self setVoiceState:@"AI response unavailable. Check your key or model." buttonTitle:@"Start speaking"];
            });
            return;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self speakAnswer:answer];
        });
    }] resume];
}

- (void)speakAnswer:(NSString *)answer {
    [self setVoiceState:@"Speaking…" buttonTitle:@"Stop speaking"];
    [self animateOrb:YES];
    AVSpeechUtterance *utterance = [[AVSpeechUtterance alloc] initWithString:answer];
    utterance.rate = AVSpeechUtteranceDefaultSpeechRate;
    utterance.voice = [AVSpeechSynthesisVoice voiceWithLanguage:[NSLocale preferredLanguages].firstObject ?: @"en-US"];
    [self.speechSynthesizer speakUtterance:utterance];
}

- (void)speechSynthesizer:(AVSpeechSynthesizer *)synthesizer didFinishSpeechUtterance:(AVSpeechUtterance *)utterance {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self animateOrb:NO];
        [self setVoiceState:@"Ready" buttonTitle:@"Start speaking"];
    });
}

- (void)setVoiceState:(NSString *)status buttonTitle:(NSString *)title {
    self.statusLabel.text = status;
    [self.talkButton setTitle:title forState:UIControlStateNormal];
    self.talkButton.enabled = ![title isEqualToString:@"Please wait"];
    self.talkButton.alpha = self.talkButton.enabled ? 1.0 : 0.65;
}

- (void)animateOrb:(BOOL)active {
    [self.orb.layer removeAnimationForKey:@"voicePulse"];
    if (!active) {
        self.orb.transform = CGAffineTransformIdentity;
        return;
    }
    CABasicAnimation *pulse = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    pulse.fromValue = @1.0;
    pulse.toValue = @1.10;
    pulse.duration = 0.8;
    pulse.autoreverses = YES;
    pulse.repeatCount = HUGE_VALF;
    [self.orb.layer addAnimation:pulse forKey:@"voicePulse"];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void)openVoiceSession {
    if (ReadAPIKey(self.provider).length == 0) {
        [self showSettings];
        return;
    }
    self.settingsPanel.hidden = YES;
    [self startListening];
}

@end

@interface SiriAIAppDelegate : UIResponder <UIApplicationDelegate>
@property(nonatomic,strong) UIWindow *window;
@property(nonatomic,strong) SiriAIVoiceViewController *voiceController;
@end

@implementation SiriAIAppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.voiceController = [[SiriAIVoiceViewController alloc] init];
    self.window.rootViewController = self.voiceController;
    [self.window makeKeyAndVisible];
    NSURL *launchURL = launchOptions[UIApplicationLaunchOptionsURLKey];
    if ([launchURL.scheme isEqualToString:@"siriai"]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.voiceController openVoiceSession];
        });
    }
    return YES;
}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    if ([url.scheme isEqualToString:@"siriai"]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.voiceController openVoiceSession];
        });
        return YES;
    }
    return NO;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([SiriAIAppDelegate class]));
    }
}
