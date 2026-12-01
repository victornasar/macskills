---
name: add-keychain
description: >-
  Adds a small Keychain read/write/delete helper to a macskills SwiftUI app and
  documents that secrets must never live in UserDefaults or source.
disable-model-invocation: true
---

# add-keychain

Secrets in the login Keychain only. Thin helper — not a full credentials product.

Part of [macskills](../README.md). Template: [`scripts/KeychainStore.swift.template`](scripts/KeychainStore.swift.template).

## Steps

1. **Resolve target** — workspace root or user path. Completion: absolute path.

2. **Self-hit guard** — abort if skill package or `macskills/` kit root.

3. **Project guard**
   - Require `Package.swift` and `App/`.
   - If `KeychainStore.swift` (or equivalent) already exists under `App/`, report present and stop successfully.
   - Completion: ready to add or already present.

4. **Service name**
   - Default Keychain service string: the app’s `CFBundleIdentifier` from `App/Info.plist`, else `local.<basename>.app`.
   - Do not invent per-environment suffixes unless the user asked.
   - Completion: service string chosen.

5. **Add helper**
   - Copy the template into `App/KeychainStore.swift` (adjust only if the module already has a conflicting type name).
   - Do not log secrets. Do not write secrets to UserDefaults, files, or gitignored dotenv files.
   - Append to `AGENTS.md` (create a short note if missing): Stripe/API keys and tokens live only in Keychain; never in source, config, logs, UserDefaults, fixtures, or git.
   - Completion: file written; AGENTS note present.

6. **Smoke check**
   - `MACSKILLS_SKIP_INSTALL=1 ./scripts/build-app.sh release` (or SDK-pinned `swift build -c release`).
   - Completion: build exits 0.

7. **Report and stop**
   - Report: path to helper; Keychain service string; AGENTS updated.
   - Do not wire UI for adding keys unless the user asked in the same turn.
   - Completion: minimal report; stop.

## Must not

- Put example live secrets in source or fixtures.
- Use `kSecAttrAccessibleAlways` or disable Keychain access control casually.
- Require a paid Apple Developer account.
