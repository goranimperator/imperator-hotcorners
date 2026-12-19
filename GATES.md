# Gates: Imperator HotCorners v1

OWNS: Package.swift, Makefile, .gitignore, LICENSE, README.md, CLAUDE.md, SPEC.md, GATES.md, Resources/**, Sources/**, Tests/**, scripts/**

Scope: a signed, Apple silicon only menu bar app that reads the four hot corners from the Dock, writes them the way System Settings does, and turns them all off and back on from a Disable HotCorners switch under the four pop-ups, built to the Imperator brandbook (SPEC.md).

Runnable gates run from the repo root with /bin/sh. Tools needed: Xcode 27 command line tools (swift, otool, lipo, codesign, plutil, strings), node, and the Imperator Dev signing identity in the login keychain. G5 to G8 run the built binary; G5 reads the live Dock and writes nothing.

- [x] G1: Apple silicon only release bundle builds and is signed with Imperator Dev
  CHECK: make build >/dev/null 2>&1 && B="build/Imperator HotCorners.app" && test "$(lipo -archs "$B/Contents/MacOS/ImperatorHotCorners")" = arm64 && codesign --verify --strict "$B" && codesign -dvv "$B" 2>&1 | grep -q "Authority=Imperator Dev" && echo G1_BUILD_SIGN_OK
  EXPECT: G1_BUILD_SIGN_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=9f89701e4a893f897ddad22171befda4dc363c1409bb157ece4b55c1dd605602; exit=0; EXPECT=matched; output-sha256=87ec664b2b6bfb86de9e5ff4965bf242f284627b8e07331be2d0b5ab77ca6a35; output-bytes=17; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G2: every unit test passes
  CHECK: mkdir -p build && swift test > build/swift-test.log 2>&1 && echo G2_TESTS_OK || { tail -40 build/swift-test.log; exit 1; }
  EXPECT: G2_TESTS_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=9cf544a5aef3ec48e7de18f1fcfabfeab36e052c41ee5dd7c2a0f53ad9bc6c30; exit=0; EXPECT=matched; output-sha256=2be0fa2c56235be6eb096484e9e0530befbb4af75a05c5bce92b3178f6250ee2; output-bytes=12; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G3: binary stamped minos 27.3 and sdk 27.3 (brandbook Toolchain and SDK)
  CHECK: V=$(otool -arch arm64 -l "build/Imperator HotCorners.app/Contents/MacOS/ImperatorHotCorners" | grep -A5 LC_BUILD_VERSION) && echo "$V" | grep -q "minos 27.3" && echo "$V" | grep -q "sdk 27.3" && echo G3_STAMP_OK
  EXPECT: G3_STAMP_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=44c914a3123d598612d4214ed8a51c159c9071179e5521faecbbb9afb0a1ce4f; exit=0; EXPECT=matched; output-sha256=c278a72ab5b289c3956e09b73be93776d0e15e2ea7d58de21b4e06f78ba330fa; output-bytes=12; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G4: bundle identity, menu bar app type, minimum macOS and copyright
  CHECK: P="build/Imperator HotCorners.app/Contents/Info.plist" && test "$(plutil -extract CFBundleIdentifier raw "$P")" = com.goranimperator.ImperatorHotCorners && test "$(plutil -extract CFBundleName raw "$P")" = "Imperator HotCorners" && test "$(plutil -extract LSUIElement raw "$P")" = true && test "$(plutil -extract LSMinimumSystemVersion raw "$P")" = 27.3 && plutil -extract NSHumanReadableCopyright raw "$P" | grep -q "Goran Imperator. MIT License." && echo G4_PLIST_OK
  EXPECT: G4_PLIST_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=0a37405a976975df506d70001ffaa8866c0da826cbcf82117f79794a9d8d656c; exit=0; EXPECT=matched; output-sha256=541bc01f7389ae11db65220d5126021524cbcc7480e61650099836b19cdc56b7; output-bytes=12; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G5: the app reads the same four corners the Dock preferences hold (read only)
  CHECK: "build/Imperator HotCorners.app/Contents/MacOS/ImperatorHotCorners" --dock-check
  EXPECT: DOCK_CHECK_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=f1139abc9709dac6c83920d4bde6f848121d43be27f0a78033f7424fba7b2fe4; exit=0; EXPECT=matched; output-sha256=650dade8d8ddcebb5813a9a54a5efeb54bff7a571b26ee6a55460d737de8bc56; output-bytes=147; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G6: menu bar glyph matches the geometry in SPEC.md: WidgetClock's frame, dots where the spec puts them, symmetric
  CHECK: "build/Imperator HotCorners.app/Contents/MacOS/ImperatorHotCorners" --icon-check
  EXPECT: ICON_CHECK_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=5bf5995f7b5ca10c3858b1c8984d57a0c07f2208bb716387fe33559d78e72f0d; exit=0; EXPECT=matched; output-sha256=3c7b0c3ad314bb350293347ed7c8cd38dd181cd25418c4db12b05f80053ae9f9; output-bytes=256; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G7: About panel fits brandbook section 10 and reads version and copyright from the bundle
  CHECK: "build/Imperator HotCorners.app/Contents/MacOS/ImperatorHotCorners" --about-check
  EXPECT: ABOUT_PANEL_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=d5ae6a139db240e94d9adc341a41ef9d396f22f43bae42cc964c07bcc27e484f; exit=0; EXPECT=matched; output-sha256=98d83250dba6a79cc0b5548471a843aa7b794d5f70c2224692ba2c58ac9b0e46; output-bytes=162; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G8: every panel state renders and every plain action title fits its 178 pt column in the real control
  CHECK: "build/Imperator HotCorners.app/Contents/MacOS/ImperatorHotCorners" --render-preview build/preview
  EXPECT: PREVIEW_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=7032391821e5591d98715dcd0e65fa0f1a8e78c082dd3b24b16e1bd5ee65ad42; exit=0; EXPECT=matched; output-sha256=ac22e996464e2239f3c18beb40da8bdf33f928317a986d0f379c92416a07cf19; output-bytes=94; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G9: no em dash or en dash in shipped text (scanner proves itself on a fixture first)
  CHECK: node scripts/check-dashes.mjs
  EXPECT: DASHES_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=0b9e6c5f82875bf4047e704fd5165dde99ae90489a28261a62c5472a49a94ba4; exit=0; EXPECT=matched; output-sha256=0a8745f473876dd6942086e80bf59198dc174bb25754e8962cc9228698d478f5; output-bytes=27; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G10: brand rules hold in source: no bare accentColor, no NSPopover, no pointing hand on a switch, accent override set
  CHECK: node scripts/check-brand.mjs
  EXPECT: BRAND_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=ace2f764fa0d82e66870c47f9401e1db23fc605e29f6d5dead9e08b9057c0c26; exit=0; EXPECT=matched; output-sha256=4cab5ec53d2d5412a6d7b8948501beb1a685507ebd525d3907d3098e722e7384; output-bytes=9; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G11: the DEBUG fake Dock is in debug builds and absent from the release binary
  CHECK: swift build >/dev/null 2>&1 && strings -a .build/debug/ImperatorHotCorners | grep -q IMPERATOR_HOTCORNERS_FAKE && ! strings -a "build/Imperator HotCorners.app/Contents/MacOS/ImperatorHotCorners" | grep -q IMPERATOR_HOTCORNERS_FAKE && echo G11_NO_DEBUG_OK
  EXPECT: G11_NO_DEBUG_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=66e14a4cdbebf18813964dae9bd89e6008e7899160614e8e18f03c2af1e65c26; exit=0; EXPECT=matched; output-sha256=4812a85f72efa059033ab8e8ceb4beeda7b9d1efeecc90871251ad374e97dedc; output-bytes=16; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G13: the panel opens at the pop-up menu level, a click on the switch lands and turns the corners off and on, a click inside keeps it open, Escape closes it, it reopens, it grows for a notice, and nothing closes it on the click itself: neither a click in the menu bar nor the app losing activation takes it down under the pointer, so the second click after a pause still closes it
  CHECK: "build/Imperator HotCorners.app/Contents/MacOS/ImperatorHotCorners" --panel-check
  EXPECT: PANEL_CHECK_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=0c85320ec1a4a700ba1a6e5705d16a438fe2bc4e1bae58a9da81be9bab0fcc7f; exit=0; EXPECT=matched; output-sha256=e8202a6b839c20ff4a014dc03deb3391f7e0cd34d47864fdafcf592e053b8a9e; output-bytes=15; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] G12: the bundle carries the real app icon
  CHECK: test -f Resources/AppIcon.png && test -f "build/Imperator HotCorners.app/Contents/Resources/AppIcon.icns" && echo G12_ICON_OK
  EXPECT: G12_ICON_OK
  EVIDENCE: automatic-evidence=v1; definition-sha256=a2f01f1f738b857e32d9eaba5825bdbe857b8cb7a731f22a6ee1d5039bde1e3e; exit=0; EXPECT=matched; output-sha256=9eca030de71ef41ef359a7444bbcdca2ff70b74140c261c0133fa711374c5996; output-bytes=12; shell=/bin/sh; cwd=/Users/goran/Code/imperator/imperator-hot-corners; path=693a388e39bb/33 entries

- [x] M1: Goran ran `swift scripts/calibrate-dock.swift --run`; the output shows ORDER, CORNER_CODES, STATE_RESTORED and CALIBRATION_OK, and those codes are pinned in CoreDockBackend and its test (build plan Task 3)
  EVIDENCE: Goran's run 2026-10-31: ORDER action,corner,modifiers; CORNER_CODES tl=0 tr=1 bl=2 br=3; STATE_RESTORED; CALIBRATION_OK. Codes pinned in CoreDockBackend.cornerCode and test cornerCodesMatchTheCalibration.

- [ ] M2: Goran's live click-through on the installed app (make install). Each of the 11 actions set from the app shows the same title in System Settings > Desktop & Dock > Hot Corners. A change made in Settings shows in the app the next time it opens. Switch off: Settings shows "-" for all four; switch on: the old corners come back, modifiers included. While off, choosing an item changes nothing in Settings until the switch goes on. Every control clicked twice, the drawing follows both times. Escape, a click outside and the status item each close the panel
  EVIDENCE: pending

- [ ] M3: the app's pop-up menu matches the Settings pop-up: same titles, same order, same separators (compare build/preview/menu.txt), and holding command shows the same modifier titles in both
  EVIDENCE: pending

- [ ] M4: visual review against the brandbook: glyph 16 pt and name in the header, the Disable HotCorners label and switch on their own row under the grid (on means all four are off), footer order, 16.75 pt continuous corners, no animation, grid dimmed when off, notices readable, no blue anywhere including the open pop-up menu's highlight
  EVIDENCE: pending

- [ ] M5: Goran picked the corner mark (dot or stroke) from build/preview/glyph-*.png and the other variant is deleted
  EVIDENCE: pending

- [x] M6: Goran supplied Resources/AppIcon.png (1024 by 1024, the sigil in his chosen colour) and make icon built Resources/AppIcon.icns
  EVIDENCE: 2026-10-31 Goran supplied hotCorners-iOS-Default-1024@1x.icns (all 10 sizes, ink 96 to 927 px, the same dock fit as WidgetClock). Copied as Resources/AppIcon.icns; make icon extracts its 256 px slice as Resources/AppIcon.png for the README.

- [ ] M7: the antislop Delivery Gate report in .notes/ANTISLOP-GATE.md is PASS on every line, with evidence
  EVIDENCE: pending
