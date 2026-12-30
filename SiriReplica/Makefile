ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard SiriViewService

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SiriReplica
SiriReplica_FILES = Tweak.x
SiriReplica_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
SiriReplica_FRAMEWORKS = UIKit Foundation Security QuartzCore PhotosUI AVFoundation

include $(THEOS_MAKE_PATH)/tweak.mk
