#!/usr/bin/env bash
# Run swift test under Command Line Tools (SDK 26 pin + TestingMacros plugin path).
# usage: test.sh <absolute-package-directory>
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: test.sh <absolute-package-directory>" >&2
  exit 2
fi

PKG="$1"
if [[ "$PKG" != /* || ! -d "$PKG" ]]; then
  echo "add-swift-testing: need absolute existing package dir" >&2
  exit 2
fi
if [[ ! -f "$PKG/Package.swift" ]]; then
  echo "add-swift-testing: no Package.swift in $PKG" >&2
  exit 1
fi

CLT="/Library/Developer/CommandLineTools"
CLT_SDKS="$CLT/SDKs"
if [[ -z "${SDKROOT:-}" ]]; then
  if [[ -d "$CLT_SDKS/MacOSX26.sdk" ]]; then
    export SDKROOT="$CLT_SDKS/MacOSX26.sdk"
  else
    FALLBACK="$(ls -d "$CLT_SDKS"/MacOSX26*.sdk 2>/dev/null | sort -V | tail -1 || true)"
    [[ -n "$FALLBACK" ]] && export SDKROOT="$FALLBACK"
  fi
fi

PLUGIN="$CLT/usr/lib/swift/host/plugins/testing"
ARGS=(test)
if [[ -d "$PLUGIN" ]]; then
  ARGS+=(-Xswiftc -plugin-path -Xswiftc "$PLUGIN")
fi

if [[ -n "${SDKROOT:-}" ]]; then
  echo "==> SDKROOT=$SDKROOT"
fi
cd "$PKG"
exec swift "${ARGS[@]}"
