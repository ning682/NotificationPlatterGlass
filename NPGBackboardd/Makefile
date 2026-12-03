include $(THEOS)/makefiles/common.mk

TWEAK_NAME = NPGBackboardd

NPGBackboardd_FILES = Tweak.mm NPGSymbolResolver.mm
NPGBackboardd_CFLAGS = -fobjc-arc -std=c++17 -fno-objc-arc-exceptions -I$(THEOS_PROJECT_DIR)/../Shared
NPGBackboardd_FRAMEWORKS = Metal QuartzCore CoreFoundation
NPGBackboardd_LDFLAGS = -lc++

ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
NPGBackboardd_CFLAGS += -DNPG_USE_ROOTHIDE=1
NPGBackboardd_LIBRARIES += roothide
endif

include $(THEOS_MAKE_PATH)/tweak.mk
