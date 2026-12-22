APP_NAME     = Imperator HotCorners
BINARY_NAME  = ImperatorHotCorners
BUNDLE       = build/$(APP_NAME).app
DIST         = dist
ZIP          = $(DIST)/Imperator-HotCorners-$(VERSION).zip
ARCHS        = --arch arm64
# Brandbook, Toolchain and SDK: stamp the newest installed SDK, not the minimum.
# With only `platforms:` SwiftPM stamps the minimum as the sdk. MIN_MACOS stays in
# step with `platforms:` in Package.swift. SDK_VERSION can be set to test an older stamp.
MIN_MACOS    = 27.3
SDK_VERSION ?= $(shell xcrun --sdk macosx --show-sdk-version)
PLATFORM_VERSION = -Xlinker -platform_version -Xlinker macos -Xlinker $(MIN_MACOS) -Xlinker $(SDK_VERSION)
ICONSET      = build/AppIcon.iconset
# Self-signed, not ad-hoc: the login item registration is keyed to the
# designated requirement, and an ad-hoc cdhash changes on every build.
CODESIGN_IDENTITY ?= Imperator Dev

NOTES ?= The menu bar panel now closes when another app comes to the front, for example after \
Command-Tab, as the menu bar panels of macOS do. Before, it only hid. The copyright line in About \
is easier to read. How hot corners work has not changed.
GATEKEEPER = Signed with a self-signed certificate and not notarized, so \
Gatekeeper blocks the first launch. To open the app, run \
\`xattr -dr com.apple.quarantine \"/Applications/$(APP_NAME).app\"\`. Or open it once, \
choose Done, and then choose Open Anyway in System Settings > Privacy & Security.
# check-version, release and the build numbers come from imperator.mk, the release
# part every Imperator app shares (copied from the brandbook).
RELEASE_NOTES = $(NOTES) $(GATEKEEPER)

.PHONY: all build test icon install run clean dist readme-screenshot

all: build

build:
	swift build -c release $(ARCHS) $(PLATFORM_VERSION)
	@rm -rf "$(BUNDLE)"
	@mkdir -p "$(BUNDLE)/Contents/MacOS" "$(BUNDLE)/Contents/Resources"
	cp "$$(swift build -c release $(ARCHS) --show-bin-path)/$(BINARY_NAME)" "$(BUNDLE)/Contents/MacOS/$(BINARY_NAME)"
	cp Resources/Info.plist "$(BUNDLE)/Contents/Info.plist"
	@if [ -f Resources/AppIcon.icns ]; then cp Resources/AppIcon.icns "$(BUNDLE)/Contents/Resources/AppIcon.icns"; \
		else echo "warning: Resources/AppIcon.icns is missing, the bundle shows the generic icon (gate M6)"; fi
	codesign --force --sign "$(CODESIGN_IDENTITY)" "$(BUNDLE)"
	@echo "Built: $(BUNDLE)"

test:
	swift test

# Resources/AppIcon.icns is the source. The README shows the 256 px slice of it at
# width 128, which renders at 256 physical pixels on a Retina Mac.
icon:
	@test -f Resources/AppIcon.icns || { echo "Resources/AppIcon.icns is missing"; exit 1; }
	@rm -rf "$(ICONSET)"
	iconutil -c iconset Resources/AppIcon.icns -o "$(ICONSET)"
	cp "$(ICONSET)/icon_256x256.png" Resources/AppIcon.png

install: build
	@pkill -x $(BINARY_NAME) 2>/dev/null || true
	@sleep 0.5
	rm -rf "/Applications/$(APP_NAME).app"
	cp -R "$(BUNDLE)" "/Applications/$(APP_NAME).app"
	open "/Applications/$(APP_NAME).app"

run: build
	open "$(BUNDLE)"

clean:
	rm -rf build dist

# Replace the README screenshot with the real panel, captured from its own window
# (material and corners included, not a render). The Dock is only read. The
# terminal that runs it needs Screen Recording, because screencapture -l does the capture.
readme-screenshot: build
	@"$(BUNDLE)/Contents/MacOS/$(BINARY_NAME)" --readme-screenshot > build/readme-shot.log & \
	pid=$$!; \
	for i in 1 2 3 4 5 6 7 8 9 10; do sleep 0.5; grep -q panel-window build/readme-shot.log && break; done; \
	win=$$(sed -n 's/^panel-window //p' build/readme-shot.log); \
	if [ -z "$$win" ]; then kill $$pid; echo "no panel window reported"; exit 1; fi; \
	screencapture -x -o -l $$win docs/screenshot.png; \
	kill $$pid; \
	echo "Saved: docs/screenshot.png (window $$win)"

# Build a distributable zip. Touches nothing in git, nothing on the remote.
dist: check-version build
	@mkdir -p $(DIST)
	rm -f "$(ZIP)"
	/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $(VERSION)" "$(BUNDLE)/Contents/Info.plist"
	/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $(BUILD_NUMBER)" "$(BUNDLE)/Contents/Info.plist"
	codesign --force --sign "$(CODESIGN_IDENTITY)" "$(BUNDLE)"
	ditto -c -k --sequesterRsrc --keepParent "$(BUNDLE)" "$(ZIP)"
	@echo "Packaged: $(ZIP)"

include imperator.mk
