---
name: init-mac-readme
description: >-
  Writes a short high-signal README.md for a macskills SwiftUI Mac app and
  lightly updates AGENTS.md with a Project blurb when present.
disable-model-invocation: true
---

# init-mac-readme

Post-init project brief for native Mac apps. Minimal README + light AGENTS.md Project section. No badges, no emoji unless asked.

## Layout

Document [`../conventions/swiftpm-app.md`](../conventions/swiftpm-app.md). Do not scaffold empty folders unless asked.

## Steps

1. **Resolve target** — workspace root or named path. Completion: absolute path.

2. **Self-hit guard** — abort if this skill package or `macskills/` kit root.

3. **Project guard**
   - Abort if root `Package.swift` is missing.
   - Completion: SwiftPM app present.

4. **Collect inputs**
   - **Name**: user-provided, else `CFBundleDisplayName` / `CFBundleName` from `App/Info.plist`, else title-cased folder basename.
   - **One-sentence description**: required. Ask if missing.
   - **Extra tech** (optional): only what the user stated (e.g. “Stripe restricted keys”).
   - Detect from tree (do not ask): SwiftUI + SwiftPM; MenuBarExtra if present under `App/`; Keychain helper if `KeychainStore` exists; Core package if `*Core/Package.swift` exists.
   - Completion: name + description in hand.

5. **README overwrite policy**
   - Missing → write.
   - Stock/macskills scaffold stub → replace.
   - Custom/detailed → ask before overwriting; abort if declined.
   - Completion: permission to write.

6. **Write `README.md`**
   - Only:
     1. `# <name>`
     2. One-sentence description.
     3. `## Stack` — SwiftUI, SwiftPM, Command Line Tools (no Xcode.app); plus detected extras.
     4. `## Getting started` — `./scripts/build-app.sh`, `open "/Applications/<name>.app"` (note `MACSKILLS_SKIP_INSTALL=1` for dist-only); Core tests via `./scripts/test-core.sh` if present.
     5. `## Project structure` — brief tree from conventions: `App/`, optional `*Core/`, `scripts/`.
   - Nothing else unless requested.
   - Completion: README written.

7. **Update `AGENTS.md` (if present)**
   - Add or replace a short `## Project` section with the one-sentence description.
   - If missing, skip (do not create here unless the user asked).
   - Completion: updated or skipped.

8. **Report and stop**
   - Report: target; README written; whether AGENTS updated.
   - Completion: stop.

## Ask only when needed

Ask for description if missing; overwrite confirmation for custom README; path clarification when blocked.
