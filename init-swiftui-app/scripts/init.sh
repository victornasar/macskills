#!/usr/bin/env bash
# Source of truth for greenfield SwiftPM macOS SwiftUI scaffold (no Xcode).
# usage: init.sh <absolute-target-directory> [Display Name]
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "usage: init.sh <absolute-target-directory> [Display Name]" >&2
  exit 2
fi

TARGET="$1"
if [[ "$TARGET" != /* ]]; then
  echo "init-swiftui-app: target must be an absolute path (got: $TARGET)" >&2
  exit 2
fi
if [[ ! -d "$TARGET" ]]; then
  echo "init-swiftui-app: target directory does not exist: $TARGET" >&2
  exit 1
fi

BASENAME="$(basename "$TARGET")"
if [[ ! "$BASENAME" =~ ^[a-z][a-z0-9-]*$ ]]; then
  echo "init-swiftui-app: basename must be lowercase letters/digits/hyphens, starting with a letter (got: $BASENAME)" >&2
  exit 1
fi

# PascalCase product/module from kebab-case basename: my-app → MyApp
PRODUCT="$(python3 - <<PY
import re, sys
s = "$BASENAME"
print("".join(p.capitalize() for p in re.split(r"[-_]+", s) if p))
PY
)"

if [[ $# -eq 2 ]]; then
  DISPLAY="$2"
else
  DISPLAY="$(python3 - <<PY
import re
s = "$BASENAME"
print(" ".join(p.capitalize() for p in re.split(r"[-_]+", s) if p))
PY
)"
fi

BUNDLE_ID="local.${BASENAME//-/.}.app"
ENTITLEMENTS_NAME="${PRODUCT}.entitlements"

if ! command -v swift >/dev/null 2>&1; then
  echo "init-swiftui-app: swift not found (install Xcode Command Line Tools)" >&2
  exit 1
fi
if ! xcode-select -p >/dev/null 2>&1; then
  echo "init-swiftui-app: xcode-select has no developer directory" >&2
  exit 1
fi

# Emptiness: allow only these
ALLOW='^(\.git|\.gitignore|\.DS_Store|\.cursor)$'
while IFS= read -r -d '' entry; do
  base="$(basename "$entry")"
  if [[ ! "$base" =~ $ALLOW ]]; then
    echo "init-swiftui-app: target is not empty (found: $base). Aborting." >&2
    exit 1
  fi
done < <(find "$TARGET" -mindepth 1 -maxdepth 1 -print0)

mkdir -p "$TARGET/App/Resources" "$TARGET/scripts"

# --- Package.swift ---
cat > "$TARGET/Package.swift" <<EOF
// swift-tools-version: 6.0
import PackageDescription

/// Built without Xcode.app: \`./scripts/build-app.sh\`
/// Pin SDKROOT via scripts/sdk.sh when CLT's default SDK lacks SwiftUIMacros.
let package = Package(
    name: "$BASENAME",
    platforms: [.macOS("26.0")],
    products: [
        .executable(name: "$PRODUCT", targets: ["$PRODUCT"]),
    ],
    targets: [
        .executableTarget(
            name: "$PRODUCT",
            path: "App",
            exclude: [
                "Info.plist",
                "$ENTITLEMENTS_NAME",
            ],
            resources: [
                .copy("Resources"),
            ]
        ),
    ]
)
EOF

# --- App entry ---
cat > "$TARGET/App/${PRODUCT}App.swift" <<EOF
import AppKit
import SwiftUI

@main
struct ${PRODUCT}App: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("$DISPLAY")
                .font(.largeTitle.weight(.semibold))
            Text("SwiftPM · no Xcode")
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 360, minHeight: 220)
        .padding()
    }
}
EOF

# --- Info.plist ---
cat > "$TARGET/App/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleDisplayName</key>
	<string>$DISPLAY</string>
	<key>CFBundleExecutable</key>
	<string>$PRODUCT</string>
	<key>CFBundleIconFile</key>
	<string>AppIcon</string>
	<key>CFBundleIdentifier</key>
	<string>$BUNDLE_ID</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>$DISPLAY</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>0.1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSApplicationCategoryType</key>
	<string>public.app-category.utilities</string>
	<key>LSMinimumSystemVersion</key>
	<string>26.0</string>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
</dict>
</plist>
EOF

# --- Entitlements (empty; hardened runtime still applied) ---
cat > "$TARGET/App/$ENTITLEMENTS_NAME" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict/>
</plist>
EOF

# Placeholder so Resources/ is non-empty for SwiftPM .copy
cat > "$TARGET/App/Resources/.gitkeep" <<EOF
EOF

# --- sdk.sh ---
cp "$(dirname "$0")/sdk.sh" "$TARGET/scripts/sdk.sh"
chmod +x "$TARGET/scripts/sdk.sh"

# --- build-app.sh (generic) ---
cat > "$TARGET/scripts/build-app.sh" <<EOF
#!/usr/bin/env bash
# Build $DISPLAY with SwiftPM (no Xcode) and optionally install to /Applications.
set -euo pipefail

ROOT="\$(cd "\$(dirname "\$0")/.." && pwd)"
cd "\$ROOT"
# shellcheck disable=SC1091
source "\$ROOT/scripts/sdk.sh"

CONFIG="\${1:-release}"
case "\$CONFIG" in
  release|Release) SWIFT_CONFIG=release; LABEL=Release ;;
  debug|Debug)     SWIFT_CONFIG=debug;   LABEL=Debug ;;
  *) echo "usage: \$0 [release|debug]"; exit 2 ;;
esac

APP_NAME="$DISPLAY"
BUNDLE_ID="$BUNDLE_ID"
DIST="\$ROOT/dist"
APP="\$DIST/\$APP_NAME.app"
BIN_NAME="$PRODUCT"
ENTITLEMENTS="\$ROOT/App/$ENTITLEMENTS_NAME"

if [[ -n "\${SDKROOT:-}" ]]; then
  echo "==> SDKROOT=\$SDKROOT"
fi

echo "==> swift build (\$SWIFT_CONFIG)"
swift build -c "\$SWIFT_CONFIG" --product "\$BIN_NAME"

BIN="\$(swift build -c "\$SWIFT_CONFIG" --product "\$BIN_NAME" --show-bin-path)/\$BIN_NAME"
if [[ ! -x "\$BIN" ]]; then
  echo "error: missing binary at \$BIN" >&2
  exit 1
fi

echo "==> assemble \$APP"
rm -rf "\$APP"
mkdir -p "\$APP/Contents/MacOS" "\$APP/Contents/Resources"

cp "\$ROOT/App/Info.plist" "\$APP/Contents/Info.plist"
echo -n 'APPL????' > "\$APP/Contents/PkgInfo"
cp "\$BIN" "\$APP/Contents/MacOS/\$BIN_NAME"
chmod +x "\$APP/Contents/MacOS/\$BIN_NAME"

# Bundle.main Resources (SVGs/icns) — do not rely on Bundle.module inside .app
shopt -s nullglob
for f in "\$ROOT/App/Resources/"*; do
  base="\$(basename "\$f")"
  [[ "\$base" == .gitkeep ]] && continue
  cp "\$f" "\$APP/Contents/Resources/\$base"
done
shopt -u nullglob
echo "    resources: \$(ls "\$APP/Contents/Resources" 2>/dev/null | tr '\\n' ' ')"

echo "==> codesign (ad hoc, hardened runtime)"
codesign --force --sign - --identifier "\$BUNDLE_ID" \\
  --options runtime \\
  --entitlements "\$ENTITLEMENTS" \\
  "\$APP"
codesign --verify --deep --strict "\$APP"
echo "    signed OK"

if [[ "\${MACSKILLS_SKIP_INSTALL:-}" == "1" ]]; then
  echo "==> skip install (MACSKILLS_SKIP_INSTALL=1); app at \$APP"
  exit 0
fi

echo "==> install /Applications/\$APP_NAME.app"
if pgrep -xq "\$BIN_NAME" >/dev/null 2>&1; then
  osascript -e "tell application \\"\$APP_NAME\\" to quit" >/dev/null 2>&1 || true
  sleep 1
fi
rm -rf "/Applications/\$APP_NAME.app"
ditto "\$APP" "/Applications/\$APP_NAME.app"
echo "==> done (\$LABEL). open \\"/Applications/\$APP_NAME.app\\""
EOF
chmod +x "$TARGET/scripts/build-app.sh"

# --- minimal AGENTS.md ---
cat > "$TARGET/AGENTS.md" <<EOF
# $DISPLAY

Native macOS SwiftUI app. Build without Xcode: \`./scripts/build-app.sh\`.

Layout: see macskills \`conventions/swiftpm-app.md\` — UI in \`App/\`, optional Core package for tested logic.
EOF

# --- .gitignore ---
cat > "$TARGET/.gitignore" <<EOF
.DS_Store
.build/
dist/
.swiftpm/
DerivedData/
*.xcuserstate
EOF

echo "init-swiftui-app: scaffolded $PRODUCT ($DISPLAY) at $TARGET"
echo "init-swiftui-app: bundle id $BUNDLE_ID"
