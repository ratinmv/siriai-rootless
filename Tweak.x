#import <UIKit/UIKit.h>
#import <objc/message.h>

@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (BOOL)openApplicationWithBundleID:(NSString *)bundleID;
@end

static void openSiriAICompanion(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        Class workspaceClass = NSClassFromString(@"LSApplicationWorkspace");
        SEL defaultSelector = NSSelectorFromString(@"defaultWorkspace");
        SEL openSelector = NSSelectorFromString(@"openApplicationWithBundleID:");
        if (workspaceClass && [workspaceClass respondsToSelector:defaultSelector]) {
            id workspace = ((id (*)(id, SEL))objc_msgSend)(workspaceClass, defaultSelector);
            if ([workspace respondsToSelector:openSelector]) {
                ((BOOL (*)(id, SEL, id))objc_msgSend)(workspace, openSelector, @"com.ratin.siriai.companion");
            }
        }
    });
}

/*
 * iOS private API: the long-press action selector varies by OS build.
 * This hook is intentionally isolated. Verify on the target iOS 15.8.8
 * device before treating it as a complete Siri replacement.
 */
%hook SBHomeHardwareButtonActions
- (void)performLongPressActions {
    openSiriAICompanion();
}
%end
