#import <UIKit/UIKit.h>
#import <objc/message.h>

@interface SBHomeHardwareButton : NSObject
@end

@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (BOOL)openApplicationWithBundleID:(NSString *)bundleID;
@end

static void openSiriAICompanion(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSURL *url = [NSURL URLWithString:@"siriai://listen"];
        UIApplication *app = [UIApplication sharedApplication];
        [app openURL:url options:@{} completionHandler:^(BOOL success) {
            if (!success) {
                Class workspaceClass = NSClassFromString(@"LSApplicationWorkspace");
                SEL defaultSelector = NSSelectorFromString(@"defaultWorkspace");
                SEL openSelector = NSSelectorFromString(@"openApplicationWithBundleID:");
                if (workspaceClass && [workspaceClass respondsToSelector:defaultSelector]) {
                    id workspace = ((id (*)(id, SEL))objc_msgSend)(workspaceClass, defaultSelector);
                    if ([workspace respondsToSelector:openSelector]) {
                        ((BOOL (*)(id, SEL, id))objc_msgSend)(workspace, openSelector, @"com.ratin.siriai.companion");
                    }
                }
            }
        }];
    });
}

%hook SBHomeHardwareButton
- (void)doublePressUp:(id)arg1 {
    // Use the double-Home gesture for SiriAI. A normal single Home press is unchanged.
    openSiriAICompanion();
}
%end
