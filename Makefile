THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:16.5:14.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SiriAI
$(TWEAK_NAME)_FILES = Tweak.x
$(TWEAK_NAME)_CFLAGS = -fobjc-arc
$(TWEAK_NAME)_FRAMEWORKS = UIKit Foundation

APPLICATION_NAME = SiriAICompanion
$(APPLICATION_NAME)_FILES = CompanionApp.m
$(APPLICATION_NAME)_CFLAGS = -fobjc-arc
$(APPLICATION_NAME)_FRAMEWORKS = UIKit Foundation Speech AVFoundation Security
$(APPLICATION_NAME)_RESOURCE_DIRS = Resources
$(APPLICATION_NAME)_INSTALL_PATH = /Applications

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/application.mk

SUBPROJECTS += Prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
