TARGET := iphone:clang:latest:15.0
ARCHS := arm64
INSTALL_TARGET_PROCESSES := Discord

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DiscordLiquidGlass
DiscordLiquidGlass_FILES = Tweak.x
DiscordLiquidGlass_CFLAGS = -fobjc-arc
DiscordLiquidGlass_FRAMEWORKS = UIKit Foundation QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
