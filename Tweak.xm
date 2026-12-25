#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <notify.h>
#import <dlfcn.h>

@interface SBBacklightController : NSObject
+ (instancetype)sharedInstance;
- (void)setIdleTimerDisabled:(BOOL)disabled forReason:(NSString *)reason;
@end

typedef void (*BKSHIDSetBacklightFactorFn)(float factor, int duration);

static float gSavedBacklight = -1.0f;
static BOOL gBlackScreenEnabled = NO;
static BKSHIDSetBacklightFactorFn gSetBacklightFactor = NULL;

static void BSSetBacklight(float factor) {
    if (!gSetBacklightFactor) {
        void *handle = dlopen("/System/Library/PrivateFrameworks/BackBoardServices.framework/BackBoardServices", RTLD_LAZY);
        if (handle) {
            gSetBacklightFactor = (BKSHIDSetBacklightFactorFn)dlsym(handle, "BKSHIDServicesSetBacklightFactorWithFadeDuration");
        }
    }

    if (gSetBacklightFactor) {
        gSetBacklightFactor(factor, 0);
    } else {
        NSLog(@"[BlackScreen] BKSHIDServicesSetBacklightFactorWithFadeDuration unavailable");
    }
}

static void BSEnable(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (gBlackScreenEnabled) return;

        gSavedBacklight = [UIScreen mainScreen].brightness;
        if (gSavedBacklight <= 0.001f) gSavedBacklight = 0.5f;

        [[%c(SBBacklightController) sharedInstance] setIdleTimerDisabled:YES forReason:@"com.jam338836.blackscreen"];
        gBlackScreenEnabled = YES;
        BSSetBacklight(0.0f);
        NSLog(@"[BlackScreen] backlight set to zero");
    });
}

static void BSDisable(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!gBlackScreenEnabled) return;

        float restore = (gSavedBacklight > 0.001f && gSavedBacklight <= 1.0f) ? gSavedBacklight : 0.5f;
        BSSetBacklight(restore);
        [[%c(SBBacklightController) sharedInstance] setIdleTimerDisabled:NO forReason:@"com.jam338836.blackscreen"];
        gBlackScreenEnabled = NO;
        NSLog(@"[BlackScreen] backlight restored");
    });
}

%ctor {
    @autoreleasepool {
        if (![[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) return;

        int token = 0;
        notify_register_dispatch("com.jam338836.blackscreen/on", &token, dispatch_get_main_queue(), ^(int t) {
            BSEnable();
        });

        token = 0;
        notify_register_dispatch("com.jam338836.blackscreen/off", &token, dispatch_get_main_queue(), ^(int t) {
            BSDisable();
        });

        NSLog(@"[BlackScreen] loaded. Send Darwin notifications to toggle.");
    }
}
