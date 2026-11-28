#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
ENV_FILE="$ROOT_DIR/.appstore_connect.env"
PROJECT_PATH="$ROOT_DIR/JudgementGame/JudgementGame.xcodeproj"
EXPORT_OPTIONS="$ROOT_DIR/JudgementGame/ExportOptions.plist"
BUILD_DIR="$ROOT_DIR/JudgementGame/build"
ARCHIVE_PATH="$BUILD_DIR/JudgementGame.xcarchive"
EXPORT_PATH="$BUILD_DIR/TestFlightExport"

if [[ -f "$ENV_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$ENV_FILE"
fi

if [[ -z "${ASC_KEY_ID:-}" || -z "${ASC_ISSUER_ID:-}" || -z "${ASC_KEY_PATH:-}" || "${ASC_KEY_ID:-}" == "YOUR_KEY_ID" || "${ASC_ISSUER_ID:-}" == "YOUR_ISSUER_ID" ]]; then
    echo "Missing App Store Connect API credentials."
    echo "1. Copy .appstore_connect.env.example to .appstore_connect.env"
    echo "2. Set ASC_KEY_ID, ASC_ISSUER_ID, and ASC_KEY_PATH (path to your AuthKey_XXXX.p8 file)"
    exit 1
fi

# Expand leading ~ if present
ASC_KEY_PATH="${ASC_KEY_PATH/#\~/$HOME}"

if [[ ! -f "$ASC_KEY_PATH" ]]; then
    echo "API key file not found at: $ASC_KEY_PATH"
    exit 1
fi

rm -rf "$ARCHIVE_PATH" "$EXPORT_PATH"
mkdir -p "$BUILD_DIR"

echo "==> Archiving JudgementGame for iOS..."
xcodebuild archive \
    -project "$PROJECT_PATH" \
    -scheme "JudgementGame" \
    -configuration Release \
    -destination "generic/platform=iOS" \
    -archivePath "$ARCHIVE_PATH" \
    -allowProvisioningUpdates \
    -authenticationKeyPath "$ASC_KEY_PATH" \
    -authenticationKeyID "$ASC_KEY_ID" \
    -authenticationKeyIssuerID "$ASC_ISSUER_ID"

echo "==> Exporting and uploading to TestFlight..."
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportOptionsPlist "$EXPORT_OPTIONS" \
    -exportPath "$EXPORT_PATH" \
    -allowProvisioningUpdates \
    -authenticationKeyPath "$ASC_KEY_PATH" \
    -authenticationKeyID "$ASC_KEY_ID" \
    -authenticationKeyIssuerID "$ASC_ISSUER_ID"

echo "==> Upload complete! Build will appear in TestFlight shortly."
