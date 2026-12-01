# AGENTS

This repository is a **skill kit**, not an application. Host agents load the packages under this tree and follow their `SKILL.md` process.

## Read first

| Doc | When |
| --- | --- |
| [README.md](README.md) | Overview, philosophy, install, pipeline |
| [conventions/swiftpm-app.md](conventions/swiftpm-app.md) | Preferred Mac app layout after init |

## Skills (run explicitly)

| Skill | Path | Job |
| --- | --- | --- |
| `init-swiftui-app` | [init-swiftui-app/SKILL.md](init-swiftui-app/SKILL.md) | Greenfield SwiftPM SwiftUI macOS app (no Xcode) |
| `add-menubar` | [add-menubar/SKILL.md](add-menubar/SKILL.md) | MenuBarExtra + background lifetime on an existing app |
| `add-keychain` | [add-keychain/SKILL.md](add-keychain/SKILL.md) | Keychain helper for secrets |
| `add-swift-testing` | [add-swift-testing/SKILL.md](add-swift-testing/SKILL.md) | CLT-friendly `swift test` for a Core package |
| `init-mac-readme` | [init-mac-readme/SKILL.md](init-mac-readme/SKILL.md) | Minimal project README + light AGENTS.md Project blurb |

Each skill is **explicit-invoked** (`disable-model-invocation: true`). Do not auto-run them. Flag sources of truth live in each skill’s `scripts/` when present — do not invent flags.

## Kit rules

- Do not scaffold apps into this kit directory (self-hit guards in each skill).
- Do not merge these skills into one mega-process unless the human asks.
- Stack lock: **native SwiftUI + SwiftPM only** (no Tauri/Electron init in this kit).
- Failures: leave the target tree as-is; surface the error; stop.
- Success: minimal report, then stop — no unsolicited open/install/commit unless the skill’s smoke step requires it.
