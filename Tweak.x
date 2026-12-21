#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// Default endpoint: Pollinations (no API key needed)
// To use your local PC with Ollama, change to:
// @"http://YOUR_PC_IP:11434/v1/chat/completions" and model @"llama3.2"
static NSString *const kAIEndpoint = @"https://text.pollinations.ai/openai/v1/chat/completions";
static NSString *const kAIModel = @"openai";

static UIWindow *glowWindow = nil;
static CAGradientLayer *glowLayer = nil;
static UIWindow *panelWindow = nil;
static UITextField *promptField = nil;
static UITextView *responseView = nil;
static UIActivityIndicatorView *spinner = nil;
static BOOL isPanelVisible = NO;

static void sendPromptToAI(NSString *prompt) {
    if (prompt.length == 0) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        [spinner startAnimating];
        responseView.text = @"Thinking...";
    });

    NSURL *url = [NSURL URLWithString:kAIEndpoint];
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url];
    req.HTTPMethod = @"POST";
    req.timeoutInterval = 30.0;
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    NSDictionary *body = @{
        @"model": kAIModel,
        @"messages": @[
            @{@"role": @"system", @"content": @"You are Siri AI on an iPod touch 7. Reply concisely in 1-3 sentences."},
            @{@"role": @"user", @"content": prompt}
        ]
    };

    NSError *jsonErr = nil;
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:&jsonErr];
    if (jsonErr) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [spinner stopAnimating];
            responseView.text = @"Error building request.";
        });
        return;
    }

    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [spinner stopAnimating];
            if (error || !data) {
                responseView.text = [NSString stringWithFormat:@"Network error: %@", error.localizedDescription ?: @"No data"];
                return;
            }
            NSError *parseErr = nil;
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseErr];
            if (parseErr || ![json isKindOfClass:[NSDictionary class]]) {
                NSString *raw = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
                responseView.text = raw.length > 0 ? raw : @"Could not parse AI response.";
                return;
            }
            NSArray *choices = json[@"choices"];
            if ([choices isKindOfClass:[NSArray class]] && choices.count > 0) {
                NSDictionary *msg = choices[0][@"message"];
                NSString *content = msg[@"content"];
                responseView.text = content ?: @"(Empty response)";
            } else {
                responseView.text = @"Unexpected response format.";
            }
        });
    }];
    [task resume];
}

@interface SiriAIPanelController : UIViewController <UITextFieldDelegate>
@end

@implementation SiriAIPanelController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.35];

    UITapGestureRecognizer *dismissTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissPanel)];
    dismissTap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:dismissTap];

    CGFloat w = self.view.bounds.size.width - 24;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(12, 54, w, 210)];
    card.backgroundColor = [UIColor colorWithRed:0.09 green:0.09 blue:0.12 alpha:0.94];
    card.layer.cornerRadius = 18;
    card.layer.borderWidth = 1.2;
    card.layer.borderColor = [UIColor colorWithRed:0.75 green:0.42 blue:1.0 alpha:0.75].CGColor;
    [self.view addSubview:card];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(14, 10, w - 54, 22)];
    title.text = @"Siri AI (No API Key)";
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont boldSystemFontOfSize:14];
    [card addSubview:title];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(w - 40, 6, 32, 30);
    [closeBtn setTitle:@"✕" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
    [closeBtn addTarget:self action:@selector(dismissPanel) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:closeBtn];

    promptField = [[UITextField alloc] initWithFrame:CGRectMake(12, 38, w - 24, 34)];
    promptField.placeholder = @"Ask anything...";
    promptField.textColor = [UIColor whiteColor];
    promptField.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.12];
    promptField.layer.cornerRadius = 10;
    promptField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 34)];
    promptField.leftViewMode = UITextFieldViewModeAlways;
    promptField.returnKeyType = UIReturnKeySend;
    promptField.delegate = self;
    [card addSubview:promptField];

    responseView = [[UITextView alloc] initWithFrame:CGRectMake(12, 80, w - 24, 118)];
    responseView.editable = NO;
    responseView.backgroundColor = [UIColor clearColor];
    responseView.textColor = [UIColor colorWithWhite:0.93 alpha:1.0];
    responseView.font = [UIFont systemFontOfSize:13];
    responseView.text = @"Type a question above and hit Send.\n(Edit kAIEndpoint in Tweak.x to use local Ollama on your PC.)";
    [card addSubview:responseView];

    spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    spinner.color = [UIColor systemPurpleColor];
    spinner.center = CGPointMake(w - 58, 21);
    spinner.hidesWhenStopped = YES;
    [card addSubview:spinner];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    NSString *q = [textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    [textField resignFirstResponder];
    sendPromptToAI(q);
    return YES;
}

- (void)dismissPanel {
    isPanelVisible = NO;
    panelWindow.hidden = YES;
    glowWindow.hidden = YES;
    [promptField resignFirstResponder];
}
@end

static void toggleSiriAI(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIScreen *screen = [UIScreen mainScreen];

        if (!glowWindow) {
            glowWindow = [[UIWindow alloc] initWithFrame:screen.bounds];
            glowWindow.windowLevel = UIWindowLevelAlert + 50;
            glowWindow.userInteractionEnabled = NO;
            glowWindow.backgroundColor = [UIColor clearColor];

            glowLayer = [CAGradientLayer layer];
            glowLayer.frame = glowWindow.bounds;
            glowLayer.colors = @[
                (id)[UIColor systemPinkColor].CGColor,
                (id)[UIColor systemPurpleColor].CGColor,
                (id)[UIColor systemCyanColor].CGColor,
                (id)[UIColor systemOrangeColor].CGColor
            ];
            glowLayer.startPoint = CGPointMake(0, 0);
            glowLayer.endPoint = CGPointMake(1, 1);

            CAShapeLayer *mask = [CAShapeLayer layer];
            mask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(glowWindow.bounds, 4, 4)
                                                  cornerRadius:18].CGPath;
            mask.fillColor = [UIColor clearColor].CGColor;
            mask.strokeColor = [UIColor blackColor].CGColor;
            mask.lineWidth = 10.0;
            glowLayer.mask = mask;
            [glowWindow.layer addSublayer:glowLayer];
        }

        if (!panelWindow) {
            panelWindow = [[UIWindow alloc] initWithFrame:screen.bounds];
            panelWindow.windowLevel = UIWindowLevelAlert + 60;
            panelWindow.backgroundColor = [UIColor clearColor];
            panelWindow.rootViewController = [[SiriAIPanelController alloc] init];
        }

        isPanelVisible = !isPanelVisible;
        glowWindow.hidden = !isPanelVisible;
        panelWindow.hidden = !isPanelVisible;

        if (isPanelVisible) {
            [panelWindow makeKeyAndVisible];
            [promptField becomeFirstResponder];
        } else {
            [promptField resignFirstResponder];
        }
    });
}

// Triple-press the Home button or post Darwin notification com.ratin.siriai.toggle
%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        (CFNotificationCallback)toggleSiriAI,
        CFSTR("com.ratin.siriai.toggle"),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
}
%end

%hook UIStatusBarWindow
- (void)layoutSubviews {
    %orig;
    static BOOL added = NO;
    if (!added) {
        added = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(siriai_statusBarDoubleTap)];
        tap.numberOfTapsRequired = 2;
        [self addGestureRecognizer:tap];
    }
}

%new
- (void)siriai_statusBarDoubleTap {
    toggleSiriAI();
}
%end
