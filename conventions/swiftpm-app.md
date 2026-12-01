# SwiftPM macOS app layout

Single source of truth for apps scaffolded by macskills. Apply after `init-swiftui-app`; do not invent a parallel tree.

```text
<app>/
  Package.swift              # executable product + optional local packages
  App/                       # SwiftUI / AppKit UI (@main lives here)
    Info.plist               # copied into the .app by build-app.sh
    <Name>.entitlements      # ad-hoc hardened runtime (often empty dict)
    Resources/               # SVGs, icns — installed to Contents/Resources
  <Name>Core/                # optional Swift package: pure logic, no UI
    Package.swift
    Sources/
    Tests/
  scripts/
    build-app.sh             # swift build → .app → codesign → /Applications
    sdk.sh                   # pins SDKROOT to macOS 26 when CLT lacks SwiftUIMacros
  dist/                      # build output (gitignored)
```

## Rules

1. **No Xcode project for day-to-day builds.** `Package.swift` + `scripts/build-app.sh` are the pipeline. Legacy `.xcodeproj` / XcodeGen files are optional historical artifacts only.
2. **UI in `App/`, money/domain logic in a nested package** when it has tests. Keep Keychain and window controllers in `App/`.
3. **Brand images via `Bundle.main` + `Contents/Resources`.** Do not rely on `Bundle.module` inside a packaged `.app`. Do not require `actool` / asset catalogs to ship.
4. **Pin `SDKROOT` to a macOS 26 SDK** when building with Command Line Tools on hosts whose default SDK is 27+ (SwiftUI macros plugin is Xcode-only there). `scripts/sdk.sh` owns this.
5. **Ad-hoc sign** (`codesign --sign -`) with hardened runtime for local installs. No paid Apple account required to run on your Mac.
6. **Executable product name** is PascalCase without spaces (`BandAlerts`). Display name and `.app` folder may contain spaces (`Band Alerts.app`).
