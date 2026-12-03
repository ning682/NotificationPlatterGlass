THEOS ?= $(HOME)/theos
ARCHS ?= arm64e
TARGET = iphone:clang:16.5:16.0
export ARCHS TARGET
THEOS_LAYOUT_DIR = layout
INSTALL_TARGET_PROCESSES = SpringBoard backboardd
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = NotificationPlatterGlass
NotificationPlatterGlass_FILES = Tweak.xm NPGGlassPlatterView.m NPGLiquidBackdropView.m NPGActionGlass.m
NotificationPlatterGlass_CFLAGS = -fobjc-arc -I$(THEOS_PROJECT_DIR) -Wall -Wextra -Werror
NotificationPlatterGlass_FRAMEWORKS = UIKit QuartzCore CoreFoundation
NotificationPlatterGlass_LIBRARIES = substrate

BUNDLE_NAME = NotificationPlatterGlassPrefs
NotificationPlatterGlassPrefs_FILES = Prefs/NPGRootListController.m
NotificationPlatterGlassPrefs_CFLAGS = -fobjc-arc -I$(THEOS_PROJECT_DIR)/Prefs -Wall -Wextra -Werror
NotificationPlatterGlassPrefs_FRAMEWORKS = UIKit CoreFoundation
NotificationPlatterGlassPrefs_PRIVATE_FRAMEWORKS = Preferences
NotificationPlatterGlassPrefs_INSTALL_PATH = /Library/PreferenceBundles
NotificationPlatterGlassPrefs_RESOURCE_FILES = Prefs/Info.plist Prefs/Root.plist

SUBPROJECTS += NPGBackboardd

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
include $(THEOS_MAKE_PATH)/aggregate.mk
