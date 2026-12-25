TARGET := iphone:clang:latest:14.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BlackScreen
BlackScreen_FILES = Tweak.xm
BlackScreen_CFLAGS = -fobjc-arc
BlackScreen_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk
