# Minecraft Launcher — iPad shell build Makefile
#
# Product:   MinecraftLauncher
# Bundle ID: com.mclauncher.ipad (override with BUNDLE_ID)
#
# Build host required for native linking: macOS with Xcode command line tools
# (xcrun, iphoneos SDK, arm64 clang). This Linux host has no iOS SDK; the
# `native` target fails here on purpose rather than producing a fake Mach-O.
#
# Targets: all, configure, native, assets, payload, package, verify, clean.

PRODUCT             := MinecraftLauncher
BUNDLE_ID           ?= com.mclauncher.ipad
RUN_NUMBER          ?= ci
DEPLOYMENT_TARGET   := 15.0

SDKPATH := $(shell xcrun --sdk iphoneos --show-sdk-path 2>/dev/null)
CC      := xcrun --sdk iphoneos clang
ARCH    := arm64

CFLAGS  := -fobjc-arc -target $(ARCH)-apple-ios$(DEPLOYMENT_TARGET) -fmodules -O2 -Wall
ifneq ($(SDKPATH),)
CFLAGS  += -isysroot $(SDKPATH)
endif
LDFLAGS := -framework UIKit -framework Foundation -framework CoreGraphics -framework QuartzCore

BUILD      := build
APP_DIR    := artifacts/Payload
APP        := $(APP_DIR)/$(PRODUCT).app
IPA        := artifacts/$(PRODUCT)-IPA-unsigned-unverified-$(RUN_NUMBER).ipa

SOURCES := $(shell find App -name '*.m')
OBJECTS := $(patsubst App/%.m,$(BUILD)/obj/%.o,$(SOURCES))
STORYBOARD_SOURCE := Resources/Base.lproj/LaunchScreen.storyboard

.PHONY: all configure native assets payload package verify clean

all: configure native assets payload package

configure:
	@echo "[configure] product=$(PRODUCT) bundle=$(BUNDLE_ID) deployment=$(DEPLOYMENT_TARGET) sdk=$(SDKPATH)"

native: $(BUILD)/$(PRODUCT)

$(BUILD)/$(PRODUCT): $(OBJECTS)
	@mkdir -p $(BUILD)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)

$(BUILD)/obj/%.o: App/%.m
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

assets:
	@mkdir -p $(APP)/Base.lproj $(APP)/zh-Hans.lproj $(APP)/en.lproj $(APP)/icon
	python3 scripts/gen_icon.py
	cp Info.plist $(APP)/Info.plist
	cp Resources/Base.lproj/LaunchScreen.storyboard $(APP)/Base.lproj/LaunchScreen.storyboard
	if command -v ibtool >/dev/null 2>&1; then \
		ibtool --compile $(APP)/Base.lproj/LaunchScreen.storyboardc $(STORYBOARD_SOURCE); \
	else \
		xcrun --sdk iphoneos ibtool --compile $(APP)/Base.lproj/LaunchScreen.storyboardc $(STORYBOARD_SOURCE); \
	fi
	cp Resources/zh-Hans.lproj/Localizable.strings $(APP)/zh-Hans.lproj/Localizable.strings
	cp Resources/en.lproj/Localizable.strings $(APP)/en.lproj/Localizable.strings
	cp Resources/icon/AppIcon-1024.png $(APP)/icon/AppIcon-1024.png
	cp Resources/icon/Contents.json $(APP)/icon/Contents.json
	cp entitlements.plist $(APP)/entitlements.placeholder.plist
	@chmod 755 $(APP)

payload: assets
	@mkdir -p $(APP_DIR)
	cp $(BUILD)/$(PRODUCT) $(APP)/$(PRODUCT)
	@chmod 755 $(APP)/$(PRODUCT)

package: payload
	@mkdir -p artifacts
	cd artifacts && zip -r -X ../$(IPA) Payload
	@echo "[package] $(IPA)"

verify:
	python3 scripts/verify_ipa.py \
		--ipa $(IPA) \
		--app-name $(PRODUCT) \
		--expected-bundle-id $(BUNDLE_ID)

clean:
	rm -rf build artifacts
