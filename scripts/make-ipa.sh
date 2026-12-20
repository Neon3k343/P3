#!/bin/bash
#
# make-ipa.sh — builds P3 for iOS and packages it into an unsigned .ipa.
#
# Usage:  ./scripts/make-ipa.sh
# Output: P3-<version>.ipa in the project root
#
# The IPA is intentionally left unsigned (no paid Apple Developer account
# needed). Re-sign it before install, e.g. with Sideloadly/AltStore, or
# install the .app directly via Xcode → Window → Devices and Simulators.
#
set -euo pipefail

APP_NAME="P3"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
# Build outside ~/Documents: iCloud sync re-tags files there with xattrs
# (FinderInfo / fpfs) that break codesign later.
BUILD_DIR="${TMPDIR:-/tmp}/p3-ipa-build"

# Read the marketing version straight from the project file
VERSION="$(grep -o '"MARKETING_VERSION": "[^"]*"' "$PROJECT_DIR/P3.xcodeproj/project.xcproj" | head -1 | sed 's/.*: "\(.*\)"/\1/')"
IPA_PATH="$PROJECT_DIR/$APP_NAME-$VERSION.ipa"

echo "==> Building $APP_NAME $VERSION for iOS (Release, unsigned)..."
xcodebuild \
  -project "$PROJECT_DIR/P3.xcodeproj" \
  -scheme "$APP_NAME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$BUILD_DIR" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY= \
  build

APP="$BUILD_DIR/Build/Products/Release-iphoneos/$APP_NAME.app"

# Stage in /tmp without carrying over any extended attributes.
STAGING="$(mktemp -d /tmp/p3-ipa.XXXXXX)"
trap 'rm -rf "$STAGING"' EXIT

mkdir -p "$STAGING/Payload"
ditto --noextattr "$APP" "$STAGING/Payload/$APP_NAME.app"

echo "==> Packaging $IPA_PATH ..."
rm -f "$IPA_PATH"
(cd "$STAGING" && zip -qry "$IPA_PATH" Payload)

# Sanity check: the archive must contain the executable. (List first, then
# grep — grep -q would SIGPIPE unzip and trip pipefail.)
echo "==> Verifying archive..."
ARCHIVE_LISTING="$(unzip -l "$IPA_PATH")"
if ! grep -q "Payload/$APP_NAME.app/$APP_NAME$" <<< "$ARCHIVE_LISTING"; then
  echo "ERROR: executable not found in archive" >&2
  exit 1
fi

echo ""
echo "✅ Done: $IPA_PATH"
echo "   (unsigned — re-sign with Sideloadly/AltStore before installing)"