---
name: init-swiftui-app
description: >-
  Greenfield SwiftPM SwiftUI macOS app without Xcode.app: Package.swift, App/,
  build-app.sh (SDK 26 pin, ad-hoc sign), smoke build.
disable-model-invocation: true
---

# init-swiftui-app

Greenfield-only. Deterministic SwiftUI + SwiftPM baseline for Mac. No menu bar extras, Keychain, or Core package — those are later skills.

Part of the [macskills](../README.md) kit. Layout for later work: [`../conventions/swiftpm-app.md`](../conventions/swiftpm-app.md).

Flag / scaffold source of truth: [`scripts/init.sh`](scripts/init.sh). SDK pin: [`scripts/sdk.sh`](scripts/sdk.sh).

## Steps

1. **Resolve target**
   - Default: current workspace root.
   - If the user named another path, use that.
   - If that path is a new child that does not exist: parent must exist; create the child; then treat it as the target.
   - Basename must match `^[a-z][a-z0-9-]*$` (lowercase npm-style).
   - Optional display name: if the user gave a human title (e.g. "Band Alerts"), pass it as the second arg to `init.sh`; else the script title-cases the basename.
   - Completion: absolute target path chosen.

2. **Self-hit guard**
   - Abort if the target is this skill package (`SKILL.md` with `name: init-swiftui-app`) or the `macskills/` kit root.
   - Completion: target is not the skill/kit.

3. **Emptiness / greenfield guard**
   - Abort if `Package.swift` or `App/` exists.
   - Abort if any entry exists outside: `.git`, `.gitignore`, `.DS_Store`, `.cursor`.
   - Completion: target is allowlist-only (or fully empty).

4. **Toolchain guard**
   - Abort if `swift` is missing or `xcode-select -p` fails.
   - Do **not** require `/Applications/Xcode.app`.
   - Completion: Command Line Tools usable.

5. **Scaffold**
   - Run this skill’s `scripts/init.sh` with the absolute target path (and optional display name).
   - Completion: script exits 0; `Package.swift`, `App/`, `scripts/build-app.sh`, `scripts/sdk.sh` exist.

6. **Smoke check**
   - From the target: `MACSKILLS_SKIP_INSTALL=1 ./scripts/build-app.sh release`
   - On failure: leave the tree as-is, surface the error, stop. No rollback.
   - Completion: script exits 0; `dist/<Display Name>.app` exists and `codesign --verify` would pass (script already verifies).

7. **Report and stop**
   - Report only: absolute target path; product name; display name; smoke passed; how to run `./scripts/build-app.sh` and `open` the app.
   - Do not install to `/Applications`, open the app, commit, or run other macskills unless the user asks in the same turn.
   - Completion: minimal report delivered; no unsolicited follow-on.

## Ask only when blocked

Ask for a different path only when emptiness/self-hit fails, or for a display name only if the user clearly wants spaces/branding and did not provide it.
