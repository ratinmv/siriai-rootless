#import <UIKit/UIKit.h>
#import <Security/Security.h>
#import <PhotosUI/PhotosUI.h>
#import <AVFoundation/AVFoundation.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SUICOrbView : UIView
@end

@interface SiriUIBackgroundBlurViewController : UIViewController
@end

static NSString * const SRKeychainService = @"com.ratin.sirireplica";
static const void *SROverlayAssociationKey = &SROverlayAssociationKey;

static NSString *SRReadGeminiKey(void) {
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: SRKeychainService,
        (__bridge id)kSecAttrAccount: @"gemini-api-key",
        (__bridge id)kSecReturnData: @YES,
        (__bridge id)kSecMatchLimit: (__bridge id)kSecMatchLimitOne
    };
    CFTypeRef result = NULL;
    OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &result);
    if (status != errSecSuccess || result == NULL) return nil;
    NSData *data = CFBridgingRelease(result);
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
}

static BOOL SRSaveGeminiKey(NSString *key, OSStatus *outStatus) {
    NSData *data = [key dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: SRKeychainService,
        (__bridge id)kSecAttrAccount: @"gemini-api-key"
    };
    SecItemDelete((__bridge CFDictionaryRef)query);
    NSMutableDictionary *item = [query mutableCopy];
    item[(__bridge id)kSecValueData] = data;
    item[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly;
    OSStatus status = SecItemAdd((__bridge CFDictionaryRef)item, NULL);
    if (outStatus) *outStatus = status;
    return status == errSecSuccess;
}

static NSString *SRString(id value) {
    return [value isKindOfClass:[NSString class]] ? value : @"";
}

@interface SiriReplicaOverlay : UIView <UITextFieldDelegate, PHPickerViewControllerDelegate>
- (instancetype)initWithHostController:(UIViewController *)controller;
@property(nonatomic, weak) UIViewController *hostController;
@property(nonatomic, strong) UIVisualEffectView *card;
@property(nonatomic, strong) CAGradientLayer *edgeGradient;
@property(nonatomic, strong) UITextView *responseView;
@property(nonatomic, strong) UITextField *promptField;
@property(nonatomic, strong) UILabel *statusLabel;
@property(nonatomic, strong) AVSpeechSynthesizer *speechSynthesizer;
@property(nonatomic, strong) NSLayoutConstraint *cardBottomConstraint;
@property(nonatomic, copy) NSString *lastResponse;
@property(nonatomic, strong) UIImage *selectedImage;
@end

@implementation SiriReplicaOverlay

- (instancetype)initWithHostController:(UIViewController *)controller {
    self = [super initWithFrame:controller.view.bounds];
    if (!self) return nil;
    self.hostController = controller;
    self.backgroundColor = UIColor.clearColor;
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.speechSynthesizer = [[AVSpeechSynthesizer alloc] init];
    [self buildInterface];
    [self installKeyboardObservers];
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)buildInterface {
    UIView *shade = [[UIView alloc] initWithFrame:self.bounds];
    shade.translatesAutoresizingMaskIntoConstraints = NO;
    shade.backgroundColor = [UIColor colorWithWhite:0 alpha:0.10];
    shade.userInteractionEnabled = NO;
    [self addSubview:shade];
    [NSLayoutConstraint activateConstraints:@[
        [shade.topAnchor constraintEqualToAnchor:self.topAnchor],
        [shade.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        [shade.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [shade.trailingAnchor constraintEqualToAnchor:self.trailingAnchor]
    ]];

    self.edgeGradient = [CAGradientLayer layer];
    self.edgeGradient.colors = @[
        (id)[UIColor colorWithRed:0.20 green:0.85 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.58 green:0.30 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.40 blue:0.76 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.23 green:0.58 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.20 green:0.85 blue:1.00 alpha:1.0].CGColor
    ];
    self.edgeGradient.startPoint = CGPointMake(0, 0);
    self.edgeGradient.endPoint = CGPointMake(1, 1);
    CAShapeLayer *borderMask = [CAShapeLayer layer];
    borderMask.fillColor = UIColor.clearColor.CGColor;
    borderMask.strokeColor = UIColor.whiteColor.CGColor;
    borderMask.lineWidth = 5.0;
    borderMask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(self.bounds, 5, 5) cornerRadius:34].CGPath;
    self.edgeGradient.mask = borderMask;
    self.edgeGradient.shadowOpacity = 0.8;
    self.edgeGradient.shadowRadius = 12;
    self.edgeGradient.shadowColor = [UIColor colorWithRed:0.38 green:0.45 blue:1 alpha:1].CGColor;
    [self.layer addSublayer:self.edgeGradient];
    CABasicAnimation *colorShift = [CABasicAnimation animationWithKeyPath:@"colors"];
    colorShift.fromValue = self.edgeGradient.colors;
    colorShift.toValue = @[
        (id)[UIColor colorWithRed:1.00 green:0.38 blue:0.70 alpha:1].CGColor,
        (id)[UIColor colorWithRed:0.20 green:0.83 blue:1.00 alpha:1].CGColor,
        (id)[UIColor colorWithRed:0.56 green:0.31 blue:1.00 alpha:1].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.55 blue:0.35 alpha:1].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.38 blue:0.70 alpha:1].CGColor
    ];
    colorShift.duration = 5.5;
    colorShift.autoreverses = YES;
    colorShift.repeatCount = HUGE_VALF;
    [self.edgeGradient addAnimation:colorShift forKey:@"sr.edge.colors"];

    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterialDark];
    self.card = [[UIVisualEffectView alloc] initWithEffect:blur];
    self.card.translatesAutoresizingMaskIntoConstraints = NO;
    self.card.layer.cornerRadius = 28;
    self.card.layer.borderWidth = 1;
    self.card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.20].CGColor;
    self.card.clipsToBounds = YES;
    [self addSubview:self.card];

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"SiriReplica";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont systemFontOfSize:22 weight:UIFontWeightSemibold];
    [self.card.contentView addSubview:title];

    UIButton *speakButton = [self buttonWithTitle:@"Speak" action:@selector(speakResponse)];
    [self.card.contentView addSubview:speakButton];
    UIButton *settingsButton = [self buttonWithTitle:@"Settings" action:@selector(showSettings)];
    [self.card.contentView addSubview:settingsButton];
    UIButton *closeButton = [self buttonWithTitle:@"Done" action:@selector(closeOverlay)];
    [self.card.contentView addSubview:closeButton];

    self.responseView = [[UITextView alloc] init];
    self.responseView.translatesAutoresizingMaskIntoConstraints = NO;
    self.responseView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.14];
    self.responseView.textColor = [UIColor colorWithWhite:0.96 alpha:1];
    self.responseView.font = [UIFont systemFontOfSize:16];
    self.responseView.editable = NO;
    self.responseView.selectable = YES;
    self.responseView.layer.cornerRadius = 16;
    self.responseView.text = @"Ready. Ask a question, dictate with the keyboard microphone, or attach a picture for visual analysis.";
    [self.card.contentView addSubview:self.responseView];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.text = @"Gemini assistant · Private API key stored in Keychain";
    self.statusLabel.textColor = [UIColor colorWithWhite:0.72 alpha:1];
    self.statusLabel.font = [UIFont systemFontOfSize:11];
    self.statusLabel.numberOfLines = 1;
    [self.card.contentView addSubview:self.statusLabel];

    UIView *inputRow = [[UIView alloc] init];
    inputRow.translatesAutoresizingMaskIntoConstraints = NO;
    [self.card.contentView addSubview:inputRow];

    self.promptField = [[UITextField alloc] init];
    self.promptField.translatesAutoresizingMaskIntoConstraints = NO;
    self.promptField.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
    self.promptField.textColor = UIColor.whiteColor;
    self.promptField.tintColor = [UIColor colorWithRed:0.48 green:0.72 blue:1 alpha:1];
    self.promptField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Ask SiriReplica…" attributes:@{NSForegroundColorAttributeName:[UIColor colorWithWhite:0.75 alpha:1]}];
    self.promptField.returnKeyType = UIReturnKeySend;
    self.promptField.autocorrectionType = UITextAutocorrectionTypeDefault;
    self.promptField.autocapitalizationType = UITextAutocapitalizationTypeSentences;
    self.promptField.delegate = self;
    self.promptField.layer.cornerRadius = 14;
    self.promptField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 1)];
    self.promptField.leftViewMode = UITextFieldViewModeAlways;
    [inputRow addSubview:self.promptField];

    UIButton *photoButton = [self buttonWithTitle:@"Photo" action:@selector(choosePhoto)];
    [inputRow addSubview:photoButton];
    UIButton *sendButton = [self buttonWithTitle:@"Send" action:@selector(sendPrompt)];
    [inputRow addSubview:sendButton];

    self.cardBottomConstraint = [self.card.bottomAnchor constraintEqualToAnchor:self.safeAreaLayoutGuide.bottomAnchor constant:-12];
    [NSLayoutConstraint activateConstraints:@[
        [self.card.leadingAnchor constraintEqualToAnchor:self.safeAreaLayoutGuide.leadingAnchor constant:14],
        [self.card.trailingAnchor constraintEqualToAnchor:self.safeAreaLayoutGuide.trailingAnchor constant:-14],
        self.cardBottomConstraint,
        [self.card.heightAnchor constraintGreaterThanOrEqualToConstant:300],
        [self.card.heightAnchor constraintLessThanOrEqualToConstant:430],

        [title.topAnchor constraintEqualToAnchor:self.card.contentView.topAnchor constant:17],
        [title.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor constant:18],
        [speakButton.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
        [speakButton.trailingAnchor constraintEqualToAnchor:settingsButton.leadingAnchor constant:-6],
        [settingsButton.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
        [settingsButton.trailingAnchor constraintEqualToAnchor:closeButton.leadingAnchor constant:-6],
        [closeButton.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
        [closeButton.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor constant:-12],

        [self.responseView.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:14],
        [self.responseView.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor constant:14],
        [self.responseView.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor constant:-14],
        [self.responseView.bottomAnchor constraintEqualToAnchor:self.statusLabel.topAnchor constant:-8],

        [self.statusLabel.leadingAnchor constraintEqualToAnchor:self.responseView.leadingAnchor],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:self.responseView.trailingAnchor],
        [self.statusLabel.bottomAnchor constraintEqualToAnchor:inputRow.topAnchor constant:-8],

        [inputRow.leadingAnchor constraintEqualToAnchor:self.card.contentView.leadingAnchor constant:14],
        [inputRow.trailingAnchor constraintEqualToAnchor:self.card.contentView.trailingAnchor constant:-14],
        [inputRow.bottomAnchor constraintEqualToAnchor:self.card.contentView.bottomAnchor constant:-14],
        [inputRow.heightAnchor constraintEqualToConstant:46],
        [self.promptField.leadingAnchor constraintEqualToAnchor:inputRow.leadingAnchor],
        [self.promptField.topAnchor constraintEqualToAnchor:inputRow.topAnchor],
        [self.promptField.bottomAnchor constraintEqualToAnchor:inputRow.bottomAnchor],
        [photoButton.leadingAnchor constraintEqualToAnchor:self.promptField.trailingAnchor constant:7],
        [photoButton.centerYAnchor constraintEqualToAnchor:inputRow.centerYAnchor],
        [sendButton.leadingAnchor constraintEqualToAnchor:photoButton.trailingAnchor constant:6],
        [sendButton.trailingAnchor constraintEqualToAnchor:inputRow.trailingAnchor],
        [sendButton.centerYAnchor constraintEqualToAnchor:inputRow.centerYAnchor],
        [photoButton.widthAnchor constraintEqualToConstant:48],
        [sendButton.widthAnchor constraintEqualToConstant:54],
        [self.promptField.widthAnchor constraintGreaterThanOrEqualToConstant:60]
    ]];
}

- (UIButton *)buttonWithTitle:(NSString *)title action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.14];
    button.layer.cornerRadius = 12;
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.edgeGradient.frame = self.bounds;
    CAShapeLayer *mask = (CAShapeLayer *)self.edgeGradient.mask;
    mask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(self.bounds, 5, 5) cornerRadius:34].CGPath;
}

- (void)installKeyboardObservers {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillChange:) name:UIKeyboardWillChangeFrameNotification object:nil];
}

- (void)keyboardWillChange:(NSNotification *)notification {
    NSDictionary *info = notification.userInfo;
    CGRect endFrame = [info[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGRect localFrame = [self convertRect:endFrame fromView:nil];
    CGFloat overlap = MAX(0, CGRectGetMaxY(self.bounds) - CGRectGetMinY(localFrame));
    NSTimeInterval duration = [info[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    self.cardBottomConstraint.constant = -12 - overlap;
    [UIView animateWithDuration:duration animations:^{ [self layoutIfNeeded]; }];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self sendPrompt];
    return YES;
}

- (void)sendPrompt {
    NSString *prompt = [self.promptField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (prompt.length == 0) prompt = self.selectedImage ? @"Describe this image and answer any visible-context questions." : @"Hello";
    self.promptField.text = @"";
    UIImage *image = self.selectedImage;
    self.selectedImage = nil;
    [self.promptField resignFirstResponder];
    [self requestGeminiWithPrompt:prompt image:image];
}

- (void)speakResponse {
    if (self.lastResponse.length == 0) {
        self.statusLabel.text = @"There is no response to read aloud yet.";
        return;
    }
    AVSpeechUtterance *utterance = [AVSpeechUtterance speechUtteranceWithString:self.lastResponse];
    utterance.rate = AVSpeechUtteranceDefaultSpeechRate;
    [self.speechSynthesizer speakUtterance:utterance];
}

- (void)showSettings {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"SiriReplica settings" message:@"Paste a Gemini API key. It is stored in the iOS Keychain and is not shown again." preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        field.placeholder = SRReadGeminiKey().length ? @"Saved key exists · enter a replacement" : @"Gemini API key";
        field.secureTextEntry = YES;
        field.autocapitalizationType = UITextAutocapitalizationTypeNone;
        field.autocorrectionType = UITextAutocorrectionTypeNo;
        field.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"Save key" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSString *key = [alert.textFields.firstObject.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        if (key.length == 0) return;
        OSStatus status = errSecSuccess;
        if (SRSaveGeminiKey(key, &status)) {
            weakSelf.statusLabel.text = @"Gemini key saved securely.";
        } else {
            weakSelf.statusLabel.text = [NSString stringWithFormat:@"Keychain save failed (%d).", (int)status];
        }
    }]];
    if (!self.hostController.presentedViewController) [self.hostController presentViewController:alert animated:YES completion:nil];
}

- (void)choosePhoto {
    if (![PHPickerViewController class]) {
        self.statusLabel.text = @"Photo selection requires iOS 14 or later.";
        return;
    }
    PHPickerConfiguration *configuration = [[PHPickerConfiguration alloc] init];
    configuration.filter = PHPickerFilter.imagesFilter;
    configuration.selectionLimit = 1;
    configuration.preferredAssetRepresentationMode = PHPickerConfigurationAssetRepresentationModeCurrent;
    PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:configuration];
    picker.delegate = self;
    if (!self.hostController.presentedViewController) [self.hostController presentViewController:picker animated:YES completion:nil];
}

- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [picker dismissViewControllerAnimated:YES completion:nil];
    PHPickerResult *result = results.firstObject;
    if (!result) return;
    if (![result.itemProvider canLoadObjectOfClass:[UIImage class]]) {
        self.statusLabel.text = @"That image could not be loaded.";
        return;
    }
    __weak typeof(self) weakSelf = self;
    [result.itemProvider loadObjectOfClass:[UIImage class] completionHandler:^(id<NSItemProviderReading> object, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error || ![object isKindOfClass:[UIImage class]]) {
                weakSelf.statusLabel.text = @"Image loading failed.";
                return;
            }
            weakSelf.selectedImage = (UIImage *)object;
            weakSelf.statusLabel.text = @"Image attached. It will be sent to Gemini when you press Send.";
            if (weakSelf.promptField.text.length == 0) weakSelf.promptField.text = @"What is in this picture?";
        });
    }];
}

- (void)requestGeminiWithPrompt:(NSString *)prompt image:(UIImage *)image {
    NSString *apiKey = SRReadGeminiKey();
    if (apiKey.length == 0) {
        self.responseView.text = @"Add your Gemini API key in Settings to start.";
        [self showSettings];
        return;
    }
    self.statusLabel.text = @"Thinking…";
    self.responseView.text = @"";

    NSString *systemPrompt = @"You are SiriReplica, an iPhone assistant. Return exactly one JSON object with keys action and text, plus optional query, url, to, subject, body. Allowed action values: answer, search_youtube, open_url, draft_email. Use answer for normal requests. Use search_youtube for requests to find current YouTube videos; query must be a useful YouTube search phrase and include the requested year when relevant. Use open_url only for a relevant HTTPS web page. Use draft_email to prepare an email draft; never claim it was sent. Never invent that a real-world action succeeded. If details are missing, ask a question in text and use answer. Do not output executable code, shell commands, scripts, or instructions to execute arbitrary code. All external actions require the user to confirm on-device.";
    NSString *fullPrompt = [NSString stringWithFormat:@"%@\n\nUser request: %@", systemPrompt, prompt];
    NSMutableArray *parts = [NSMutableArray arrayWithObject:@{@"text": fullPrompt}];
    if (image) {
        NSData *jpeg = UIImageJPEGRepresentation(image, 0.82);
        if (jpeg.length > 0) {
            [parts addObject:@{@"inline_data": @{@"mime_type": @"image/jpeg", @"data": [jpeg base64EncodedStringWithOptions:0]}}];
        }
    }

    NSDictionary *schema = @{
        @"type": @"OBJECT",
        @"properties": @{
            @"action": @{@"type": @"STRING", @"enum": @[@"answer", @"search_youtube", @"open_url", @"draft_email"]},
            @"text": @{@"type": @"STRING"},
            @"query": @{@"type": @"STRING"},
            @"url": @{@"type": @"STRING"},
            @"to": @{@"type": @"STRING"},
            @"subject": @{@"type": @"STRING"},
            @"body": @{@"type": @"STRING"}
        },
        @"required": @[@"action", @"text"]
    };
    NSDictionary *body = @{
        @"contents": @[@{@"role": @"user", @"parts": parts}],
        @"generationConfig": @{
            @"temperature": @0.35,
            @"responseMimeType": @"application/json",
            @"responseSchema": schema
        }
    };

    NSURL *url = [NSURL URLWithString:@"https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent"];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:45];
    request.HTTPMethod = @"POST";
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:apiKey forHTTPHeaderField:@"x-goog-api-key"];
    NSError *serializationError = nil;
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:&serializationError];
    if (serializationError || !request.HTTPBody) {
        self.statusLabel.text = @"Could not prepare the Gemini request.";
        return;
    }

    __weak typeof(self) weakSelf = self;
    [[[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                weakSelf.statusLabel.text = @"Network error. Check the connection and API key.";
                weakSelf.responseView.text = error.localizedDescription ?: @"The Gemini request failed.";
                return;
            }
            NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
            NSDictionary *payload = data.length ? [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil] : nil;
            if (http.statusCode < 200 || http.statusCode >= 300) {
                NSDictionary *apiError = [payload[@"error"] isKindOfClass:[NSDictionary class]] ? payload[@"error"] : nil;
                weakSelf.statusLabel.text = [NSString stringWithFormat:@"Gemini returned HTTP %ld.", (long)http.statusCode];
                weakSelf.responseView.text = SRString(apiError[@"message"]).length ? SRString(apiError[@"message"]) : @"Check the API key, model availability, and API quota.";
                return;
            }
            NSArray *candidates = [payload[@"candidates"] isKindOfClass:[NSArray class]] ? payload[@"candidates"] : nil;
            NSDictionary *candidate = candidates.firstObject;
            NSDictionary *content = [candidate[@"content"] isKindOfClass:[NSDictionary class]] ? candidate[@"content"] : nil;
            NSArray *responseParts = [content[@"parts"] isKindOfClass:[NSArray class]] ? content[@"parts"] : nil;
            NSString *jsonText = SRString(responseParts.firstObject[@"text"]);
            if (jsonText.length == 0) {
                weakSelf.statusLabel.text = @"Gemini returned an empty response.";
                weakSelf.responseView.text = @"Try again with a shorter request.";
                return;
            }
            [weakSelf handleStructuredResponse:jsonText];
        });
    }] resume];
}

- (void)handleStructuredResponse:(NSString *)jsonText {
    NSData *jsonData = [jsonText dataUsingEncoding:NSUTF8StringEncoding];
    NSError *parseError = nil;
    id object = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingFragmentsAllowed error:&parseError];
    if (![object isKindOfClass:[NSDictionary class]]) {
        self.lastResponse = jsonText;
        self.responseView.text = jsonText;
        self.statusLabel.text = @"Response received.";
        return;
    }
    NSDictionary *action = (NSDictionary *)object;
    NSString *kind = SRString(action[@"action"]);
    NSString *text = SRString(action[@"text"]);
    self.lastResponse = text;
    self.responseView.text = text.length ? text : @"Done.";
    self.statusLabel.text = @"Response received · Actions require confirmation";

    if ([kind isEqualToString:@"search_youtube"]) {
        NSString *query = SRString(action[@"query"]);
        if (query.length) [self confirmAndOpenURL:[self youtubeURLForQuery:query] title:@"Search YouTube?"];
    } else if ([kind isEqualToString:@"open_url"]) {
        NSURLComponents *components = [NSURLComponents componentsWithString:SRString(action[@"url"])];
        if ([components.scheme.lowercaseString isEqualToString:@"https"] && components.host.length) {
            [self confirmAndOpenURL:components.URL title:@"Open this website?"];
        } else {
            self.statusLabel.text = @"Blocked a non-HTTPS or invalid link.";
        }
    } else if ([kind isEqualToString:@"draft_email"]) {
        [self confirmAndOpenEmailTo:SRString(action[@"to"]) subject:SRString(action[@"subject"]) body:SRString(action[@"body"])];
    } else if (![kind isEqualToString:@"answer"]) {
        self.statusLabel.text = @"Unknown action. No action was performed.";
    }
}

- (NSURL *)youtubeURLForQuery:(NSString *)query {
    NSURLComponents *components = [NSURLComponents componentsWithString:@"https://www.youtube.com/results"];
    components.queryItems = @[[NSURLQueryItem queryItemWithName:@"search_query" value:query]];
    return components.URL;
}

- (void)confirmAndOpenURL:(NSURL *)url title:(NSString *)title {
    if (!url || !self.hostController || self.hostController.presentedViewController) return;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:url.absoluteString preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Open" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL success) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.statusLabel.text = success ? @"Opened." : @"iOS could not open that link.";
            });
        }];
    }]];
    [self.hostController presentViewController:alert animated:YES completion:nil];
}

- (void)confirmAndOpenEmailTo:(NSString *)to subject:(NSString *)subject body:(NSString *)body {
    NSURLComponents *components = [NSURLComponents componentsWithString:@"mailto:"];
    components.path = to ?: @"";
    NSMutableArray *items = [NSMutableArray array];
    if (subject.length) [items addObject:[NSURLQueryItem queryItemWithName:@"subject" value:subject]];
    if (body.length) [items addObject:[NSURLQueryItem queryItemWithName:@"body" value:body]];
    components.queryItems = items;
    NSURL *mailtoURL = components.URL;
    if (!mailtoURL || !self.hostController || self.hostController.presentedViewController) return;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Create an email draft?" message:@"SiriReplica will open your mail app with a prepared draft. It will not send the email." preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Open draft" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [[UIApplication sharedApplication] openURL:mailtoURL options:@{} completionHandler:^(BOOL success) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.statusLabel.text = success ? @"Mail draft opened. Review it before sending." : @"No mail app handled the draft.";
            });
        }];
    }]];
    [self.hostController presentViewController:alert animated:YES completion:nil];
}

- (void)closeOverlay {
    [self.promptField resignFirstResponder];
    [self removeFromSuperview];
    if (self.hostController) objc_setAssociatedObject(self.hostController, SROverlayAssociationKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end

static void SRAttachOverlay(UIViewController *controller) {
    if (!controller || !controller.isViewLoaded || !controller.view) return;
    if (objc_getAssociatedObject(controller, SROverlayAssociationKey)) return;
    SiriReplicaOverlay *overlay = [[SiriReplicaOverlay alloc] initWithHostController:controller];
    objc_setAssociatedObject(controller, SROverlayAssociationKey, overlay, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [controller.view addSubview:overlay];
}

%group SROrbHooks
%hook SUICOrbView
- (id)initWithFrame:(CGRect)frame {
    id result = %orig(frame);
    if ([result isKindOfClass:[UIView class]]) ((UIView *)result).alpha = 0.0;
    return result;
}
%end
%end

%group SRSiriViewHooks
%hook SiriUIBackgroundBlurViewController
- (void)viewDidAppear:(BOOL)animated {
    %orig(animated);
    dispatch_async(dispatch_get_main_queue(), ^{
        SRAttachOverlay(self);
    });
}
%end
%end

%ctor {
    @autoreleasepool {
        NSString *bundleID = NSBundle.mainBundle.bundleIdentifier ?: @"";
        BOOL siriHost = [bundleID isEqualToString:@"com.apple.SiriViewService"] ||
                        [bundleID isEqualToString:@"com.apple.siri.SystemUI"] ||
                        [bundleID isEqualToString:@"com.apple.SiriUI"];
        if (siriHost && NSClassFromString(@"SiriUIBackgroundBlurViewController")) {
            %init(SRSiriViewHooks);
        }
        if (siriHost && NSClassFromString(@"SUICOrbView")) {
            %init(SROrbHooks);
        }
    }
}
