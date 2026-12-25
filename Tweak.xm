#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <notify.h>

static CGFloat gSavedBrightness = -1.0;
static BOOL gBlackScreenEnabled = NO;
static NSUInteger gSession = 0;

static void BSDisable(void);

static void BSEnable(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (gBlackScreenEnabled) return;

        UIScreen *screen = [UIScreen mainScreen];
        gSavedBrightness = screen.brightness;
        if (gSavedBrightness <= 0.001f) gSavedBrightness = 0.5f;

        UIApplication *app = [UIApplication sharedApplication];
        app.idleTimerDisabled = YES;

        gBlackScreenEnabled = YES;
        NSUInteger session = ++gSession;

        // Public UIKit API only. This dims the display to minimum brightness;
        // it does not claim to switch off the physical backlight.
        screen.brightness = 0.0f;
        NSLog(@"[BlackScreen] minimum brightness enabled; 15s failsafe armed");

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(15 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            if (gBlackScreenEnabled && gSession == session) {
                NSLog(@"[BlackScreen] failsafe restoring display");
                BSDisable();
            }
        });
    });
}

static void BSDisable(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!gBlackScreenEnabled) return;

        CGFloat restore = (gSavedBrightness > 0.001f && gSavedBrightness <= 1.0f)
                            ? gSavedBrightness : 0.5f;
        [UIScreen mainScreen].brightness = restore;
        [UIApplication sharedApplication].idleTimerDisabled = NO;
        gBlackScreenEnabled = NO;
        ++gSession;
        NSLog(@"[BlackScreen] display brightness restored");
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

        NSLog(@"[BlackScreen] safe UIKit mode loaded");
    }
}
