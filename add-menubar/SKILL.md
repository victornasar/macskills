---
name: add-menubar
description: >-
  Adds a SwiftUI MenuBarExtra, keeps the app alive after the last window closes,
  and restores the main window on Dock reopen for an existing macskills app.
disable-model-invocation: true
---

# add-menubar

Layer a menu-bar presence onto an existing SwiftPM SwiftUI Mac app. Thin pattern only — not a widget desk framework.

Part of [macskills](../README.md). Layout: [`../conventions/swiftpm-app.md`](../conventions/swiftpm-app.md).

## Steps

1. **Resolve target**
   - Default: current workspace root (or path the user named).
   - Completion: absolute target path.

2. **Self-hit guard**
   - Abort if target is this skill package or the `macskills/` kit root.
   - Completion: safe target.

3. **Project guard**
   - Require `Package.swift` and `App/` with an `@main` App type.
   - Abort if `MenuBarExtra` already appears under `App/` (idempotent skip: report already present, stop successfully).
   - Completion: app found; menubar not already added (or already present → stop).

4. **Implement**
   - Add a `MenuBarExtra` scene alongside existing `WindowGroup` / windows (do not remove the main window unless the user asked for menu-bar-only).
   - Provide a small menu content: at least **Show Window** (or equivalent) and rely on system Quit.
   - In the existing `NSApplicationDelegate` (create one with `@NSApplicationDelegateAdaptor` if missing):
     - `applicationShouldTerminateAfterLastWindowClosed` → `false` (menu bar keeps the process alive).
     - `applicationShouldHandleReopen` → show/order-front the main window when there are no visible windows.
   - Prefer SF Symbols for the menu bar label unless brand assets already exist in `App/Resources/`.
   - Completion: code compiles conceptually; files saved under `App/`.

5. **Smoke check**
   - From target: `MACSKILLS_SKIP_INSTALL=1 ./scripts/build-app.sh release` (or `source scripts/sdk.sh && swift build -c release` if `build-app.sh` is missing — then report that init-swiftui-app was incomplete).
   - On failure: leave tree, surface error, stop.
   - Completion: build exits 0.

6. **Report and stop**
   - Report: files touched; that the app stays running after window close; how to rebuild.
   - Do not open/install/commit unless asked.
   - Completion: minimal report; stop.

## Must not

- Replace the whole app with a menu-bar-only agent without being asked.
- Add Sparkle, preferences windows, or custom `NSStatusItem` drawing unless requested.
- Require Xcode.app or `actool`.
