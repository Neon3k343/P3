#!/bin/bash
#
# make-dmg.sh — builds P3 for macOS and packages it into a .dmg installer.
#
# Usage:  ./scripts/make-dmg.sh
# Output: P3-<version>.dmg in the project root
#
set -euo pipefail

APP_NAME="P3"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
# Build outside ~/Documents: iCloud sync re-tags files there with xattrs
# (FinderInfo / fpfs) that break codesign.
BUILD_DIR="${TMPDIR:-/tmp}/p3-build"

# Read the marketing version straight from the project file
VERSION="$(grep -o '"MARKETING_VERSION": "[^"]*"' "$PROJECT_DIR/P3.xcodeproj/project.xcproj" | head -1 | sed 's/.*: "\(.*\)"/\1/')"
DMG_PATH="$PROJECT_DIR/$APP_NAME-$VERSION.dmg"

echo "==> Building $APP_NAME $VERSION for macOS (Release)..."
# Signing is disabled here on purpose: files under ~/Documents can get
# iCloud xattrs (FinderInfo / fpfs) that make codesign fail mid-build.
# We strip them and sign ad-hoc afterwards instead.
xcodebuild \
  -project "$PROJECT_DIR/P3.xcodeproj" \
  -scheme "$APP_NAME" \
  -configuration Release \
  -destination 'generic/platform=macOS' \
  -derivedDataPath "$BUILD_DIR" \
  CODE_SIGNING_ALLOWED=NO \
  build

APP="$BUILD_DIR/Build/Products/Release/P3.app"

echo "==> Cleaning extended attributes and ad-hoc signing..."
xattr -cr "$APP"
codesign --force --sign - "$APP"

# Stage in /tmp without carrying over any extended attributes.
STAGING="$(mktemp -d /tmp/p3-dmg.XXXXXX)"
trap 'rm -rf "$STAGING"' EXIT

ditto --noextattr "$APP" "$STAGING/P3.app"
ln -s /Applications "$STAGING/Applications"   # drag-to-install shortcut

# Verify the signature before imaging (no mount-point parsing needed)
codesign --verify --strict "$STAGING/P3.app"

echo "==> Creating $DMG_PATH ..."
hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "$STAGING" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

# Sanity check: image integrity
echo "==> Verifying image..."
hdiutil verify "$DMG_PATH" > /dev/null

echo ""
echo "✅ Done: $DMG_PATH"
echo "   (unsigned/ad-hoc: on other Macs, right-click the app → Open the first time)"