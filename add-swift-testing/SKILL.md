---
name: add-swift-testing
description: >-
  Adds a nested Core Swift package with Swift Testing and a CLT-friendly
  test script (SDK 26 pin + TestingMacros plugin path).
disable-model-invocation: true
---

# add-swift-testing

Give the app a tested logic package without Xcode. UI stays in `App/`; pure logic + tests live in `<Product>Core/`.

Part of [macskills](../README.md). Layout: [`../conventions/swiftpm-app.md`](../conventions/swiftpm-app.md). Runner: [`scripts/test.sh`](scripts/test.sh).

## Steps

1. **Resolve target** — app root (has root `Package.swift` + `App/`). Completion: absolute path.

2. **Self-hit guard** — abort on skill/kit directory.

3. **Project guard**
   - Require root `Package.swift` and `App/`.
   - If a `*Core/Package.swift` already exists, skip scaffold; still ensure `scripts/test-core.sh` (or documented command) works, then smoke test.
   - Completion: Core path decided.

4. **Scaffold Core (when missing)**
   - Create `<Product>Core/` where `<Product>` is the executable product name from the root package (fallback: PascalCase basename + `Core`).
   - Minimal `Package.swift`: library + `testTarget` using Swift Testing (`import Testing`), platform macOS 26.
   - One sample test that `#expect(true)` or tests a tiny pure function you add (e.g. `Greeter`).
   - Wire the root app package to depend on `.package(path: "<Product>Core")` and the library product; import it from App only if needed for the smoke (linking is enough).
   - Completion: nested package exists; root depends on it.

5. **CLT test runner**
   - Install `scripts/test-core.sh` in the **app** repo by copying this skill’s [`scripts/test.sh`](scripts/test.sh) and pointing it at the Core package path (or wrap: `exec "$(dirname "$0")/../…"` — simplest: write a one-liner that calls absolute logic with the Core path).
   - Prefer: copy `test.sh` to `scripts/test-core.sh` and hardcode/pass the Core directory.
   - Completion: `scripts/test-core.sh` executable.

6. **Smoke check**
   - Run `./scripts/test-core.sh` from the app root (script must `cd` to Core).
   - On failure: leave tree, surface error (especially TestingMacros / SDK), stop.
   - Completion: tests exit 0.

7. **Report and stop**
   - Report: Core path; how to run `./scripts/test-core.sh`; note SDK 26 pin.
   - Completion: minimal report; stop.

## Must not

- Add XCTest targets or require Xcode.app.
- Put UI or Keychain code inside Core.
- Claim tests passed if a previous stale `.build` masked a plugin failure — always run the script fresh after scaffold.
