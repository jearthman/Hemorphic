#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-mac}"

case "$MODE" in
  mac)
    echo "Launching native macOS SwiftUI Hemorphic Playground..."
    swift run --package-path "$ROOT" HemorphicPlayground
    ;;
  web)
    echo "Opening interactive Hemorphic WebGL + CSS specimen..."
    open "$ROOT/examples/web-specimen/index.html"
    ;;
  fonts)
    echo "Opening interactive Hemorphic Font Pairing Specimen..."
    open "$ROOT/examples/web-specimen/fonts.html"
    ;;
  all)
    echo "Opening WebGL specimen and launching native macOS SwiftUI Playground..."
    open "$ROOT/examples/web-specimen/index.html"
    swift run --package-path "$ROOT" HemorphicPlayground
    ;;
  *)
    echo "Usage: ./scripts/playground.sh [mac|web|fonts|all]"
    exit 1
    ;;
esac
