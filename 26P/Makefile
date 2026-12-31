ARCHS = arm64
TARGET := iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TwentySixPort
TwentySixPort_FILES = Tweak.x
TwentySixPort_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
TwentySixPort_FRAMEWORKS = UIKit Foundation QuartzCore

BUNDLE_NAME = TwentySixPortPrefs
TwentySixPortPrefs_FILES = P26Prefs.m
TwentySixPortPrefs_RESOURCE_FILES = Root.plist
TwentySixPortPrefs_INFOPLIST = PrefsInfo.plist
TwentySixPortPrefs_CFLAGS = -fobjc-arc
TwentySixPortPrefs_FRAMEWORKS = UIKit Foundation
TwentySixPortPrefs_PRIVATE_FRAMEWORKS = Preferences
TwentySixPortPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
