# macskills

Agent skills for building native **macOS** apps with **SwiftUI + SwiftPM** and **no Xcode.app** — Command Line Tools only.

Host-agnostic: any coding agent that loads `SKILL.md` can run these packages. This repo is process + thin scripts, not a template monorepo.

Grounded in the Band Alerts no-Xcode pipeline: SwiftPM executable → hand-assembled `.app` → ad-hoc codesign → `/Applications`.

## What you get

| Skill | Does | Does not |
| --- | --- | --- |
| [`init-swiftui-app`](init-swiftui-app/) | Greenfield SwiftPM `@main` SwiftUI app + `Info.plist` + entitlements + `Resources/` + `scripts/build-app.sh` (SDK 26 pin) + smoke build | Menu bar extras, Keychain helpers, design systems, Sparkle, notarization |
| [`add-menubar`](add-menubar/) | MenuBarExtra + keep-running-after-close + Dock reopen on an existing macskills app | Full desk/widget frameworks, status-item drawing beyond a simple label |
| [`add-keychain`](add-keychain/) | Small Keychain read/write/delete helper + AGENTS note (secrets never in UserDefaults/disk) | Syncing Keychain across devices, iCloud Keychain policy, encrypting non-Keychain files |
| [`add-swift-testing`](add-swift-testing/) | Nested `*Core` test target (or root tests) wired for CLT: SDK 26 pin + TestingMacros plugin path + `swift test` smoke | XCTest migration, UI tests, snapshot tests |
| [`init-mac-readme`](init-mac-readme/) | Short high-signal `README.md` + optional `AGENTS.md` Project blurb | Badges, emoji essays, inventing product copy |

Typical pipeline (run only what you need, in order):

```text
init-swiftui-app  →  add-menubar  →  add-keychain  →  add-swift-testing  →  init-mac-readme
```

## Philosophy

1. **Deterministic where it matters** — `swift build`, `codesign`, and `sdk.sh` own flags; skills own process and completion criteria.
2. **Thin opinions** — locked layout in [`conventions/swiftpm-app.md`](conventions/swiftpm-app.md); no fat starters.
3. **Explicit invocation** — skills do not auto-fire.
4. **Fail fast, leave the tree** — clear aborts; on smoke failure, no automatic rollback.
5. **Report and stop** — minimal success output; no unsolicited follow-ons.
6. **No Xcode.app required** — CLT + macOS 26 SDK pin when SwiftUIMacros is missing from SDK 27+.

## Repository layout

```text
macskills/
  README.md
  AGENTS.md
  conventions/
    swiftpm-app.md
  init-swiftui-app/
  add-menubar/
  add-keychain/
  add-swift-testing/
  init-mac-readme/
```

## Install (any host)

Skills are directories that contain `SKILL.md`. Install each package as a **top-level** skill (names must stay as below):

```bash
cd ~/Documents/skills/macskills

for s in init-swiftui-app add-menubar add-keychain add-swift-testing init-mac-readme; do
  ln -sfn "$(pwd)/$s" ~/.cursor/skills/$s
  ln -sfn "$(pwd)/$s" ~/.claude/skills/$s
done
```

Or copy instead of symlinking. Nested under `macskills/` is kit source; hosts expect sibling folders at the skills root.

**Smoke test after install:** run `init-swiftui-app` against an empty lowercase temp dir (e.g. `/tmp/macskills-smoke`) and confirm `./scripts/build-app.sh` with `MACSKILLS_SKIP_INSTALL=1` exits 0.

## Prerequisites

| Tool | Used by |
| --- | --- |
| Xcode Command Line Tools | all skills (`swift`, `codesign`, macOS SDK) |
| macOS 26+ SDK under CLT | builds (script pins 26 when 27+ lacks SwiftUIMacros) |
| Network | not required for core scaffold |

## How agents should run a skill

1. Open the skill’s `SKILL.md`.
2. Follow steps in order; honor each completion criterion.
3. Treat `scripts/*.sh` as the source of truth for flags.
4. Never scaffold into this kit directory.
5. On success: short report, stop. On failure: leave target as-is, report error, stop.

## Extending the kit

Add a sibling folder with `SKILL.md` (and optional `scripts/`). Keep it thin, explicit-invocation, and point at [`conventions/swiftpm-app.md`](conventions/swiftpm-app.md). Update `AGENTS.md` and this README’s table.
