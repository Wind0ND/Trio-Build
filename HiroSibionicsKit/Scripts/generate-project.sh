#!/usr/bin/env bash
# Generate the Xcode project, then fix what XcodeGen cannot express.
# Bare `xcodegen generate` leaves the plugin product referenced as
# HiroSibionicsKitPlugin.framework while the build emits
# HiroSibionicsKitPlugin.loopplugin; use this script instead (see README).
set -euo pipefail

cd "$(dirname "$0")/.."

xcodegen generate
python3 Scripts/fix-plugin-product-ref.py
