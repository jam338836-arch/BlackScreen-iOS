#import <Foundation/Foundation.h>
#import <notify.h>
#include <stdio.h>
#include <string.h>

int main(int argc, char *argv[]) {
    @autoreleasepool {
        if (argc != 2) {
            fprintf(stderr, "Usage: blackscreenctl on|off\n");
            return 2;
        }

        const char *command = argv[1];
        const char *name = NULL;

        if (strcmp(command, "on") == 0) {
            name = "com.jam338836.blackscreen/on";
        } else if (strcmp(command, "off") == 0) {
            name = "com.jam338836.blackscreen/off";
        } else {
            fprintf(stderr, "Usage: blackscreenctl on|off\n");
            return 2;
        }

        uint32_t status = notify_post(name);
        if (status != NOTIFY_STATUS_OK) {
            fprintf(stderr, "BlackScreen: notification failed (%u)\n", status);
            return 1;
        }

        printf("BlackScreen: %s command sent.\n", command);
        return 0;
    }
}
