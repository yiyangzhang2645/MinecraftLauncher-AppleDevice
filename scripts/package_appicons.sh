#!/usr/bin/env bash
# Stage the generated icon into the built app bundle (macOS runner step).
set -euo pipefail
APP_DIR="${1:?usage: package_appicons.sh <app-bundle-dir>}"
mkdir -p "$APP_DIR/icon"
cp Resources/icon/AppIcon-1024.png "$APP_DIR/icon/AppIcon-1024.png"
