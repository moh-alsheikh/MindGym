#!/bin/bash
# Builds MindGym once with Apple's native toolchain; subsequent launches need no toolchain.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
RES="$HERE/Resources"
DEST="$HOME/Applications"
APP="$DEST/MindGym Plus.app"
STAGE=""
cleanup() {
  if [[ -n "$STAGE" && -d "$STAGE" ]]; then /bin/rm -rf "$STAGE"; fi
}
fail() {
  printf '\nERROR: %s\n' "$*" >&2
  printf '\nPress Return to close...'
  read -r _ || true
  exit 1
}
trap cleanup EXIT
printf '\nMindGym Plus 4.1 — native macOS installation\n\n'
[[ "$(uname -s)" == "Darwin" ]] || fail "This installer must be run on a Mac."
[[ -f "$RES/MindGym.m" && -f "$RES/MindGym.html" && -f "$RES/Info.plist" ]] || fail "Extract the entire ZIP folder before installing."
if ! /usr/bin/xcode-select -p >/dev/null 2>&1; then
  fail "Apple Command Line Tools are required for this one-time build. Run: xcode-select --install ; finish the Apple installation and run this installer again."
fi
CLANG="$(/usr/bin/xcrun --sdk macosx --find clang 2>/dev/null)" || fail "The Apple compiler is unavailable. Install or update Command Line Tools for your macOS version."
SDK="$(/usr/bin/xcrun --sdk macosx --show-sdk-path 2>/dev/null)" || fail "The macOS SDK is unavailable. Check Command Line Tools."
[[ -x "$CLANG" && -d "$SDK" ]] || fail "Apple compiler or SDK is missing."
if ! /usr/bin/pgrep -x MindGym >/dev/null 2>&1; then :; else fail "Quit the running MindGym app first, then try again."; fi
/bin/mkdir -p "$DEST"
STAGE="$(/usr/bin/mktemp -d "$DEST/.mindgym-build.XXXXXX")"
BUNDLE="$STAGE/MindGym Plus.app"
/bin/mkdir -p "$BUNDLE/Contents/MacOS" "$BUNDLE/Contents/Resources"
/bin/cp "$RES/Info.plist" "$BUNDLE/Contents/Info.plist"
/bin/cp "$RES/MindGym.html" "$RES/MindGym.icns" "$BUNDLE/Contents/Resources/"
printf 'Compiling native AppKit + WebKit executable...\n'
if ! "$CLANG" -isysroot "$SDK" -mmacosx-version-min=10.15 -fobjc-arc -fblocks -Os \
    "$RES/MindGym.m" -framework Cocoa -framework WebKit -o "$BUNDLE/Contents/MacOS/MindGym"; then
  fail "Compilation failed. Send the compiler error above to support so it can be corrected."
fi
/bin/chmod 755 "$BUNDLE/Contents/MacOS/MindGym"
/usr/bin/plutil -lint "$BUNDLE/Contents/Info.plist" || fail "Invalid application metadata."
/usr/bin/file "$BUNDLE/Contents/MacOS/MindGym"
/usr/bin/codesign --force --sign - "$BUNDLE" || fail "Local application signing failed."
/usr/bin/codesign --verify --strict "$BUNDLE" || fail "Application signature verification failed."
OLD=""
if [[ -e "$APP" ]]; then
  OLD="$DEST/MindGym Plus previous $(date +%Y%m%d-%H%M%S).app"
  [[ ! -e "$OLD" ]] || fail "A backup app with the same timestamp already exists."
  /bin/mv "$APP" "$OLD"
  printf 'Previous app preserved at: %s\n' "$OLD"
fi
if ! /bin/mv "$BUNDLE" "$APP"; then
  if [[ -n "$OLD" && ! -e "$APP" ]]; then /bin/mv "$OLD" "$APP" || true; fi
  fail "Could not move MindGym into your Applications folder."
fi
printf '\nInstalled: %s\n' "$APP"
printf 'Launching MindGym in its own window...\n'
/usr/bin/open "$APP" || fail "Installed successfully, but could not open automatically. Open MindGym Plus from your home Applications folder."
printf '\nDone. You can now close this Terminal window.\n'
