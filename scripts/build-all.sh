#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="/opt/homebrew/bin:$HOME/.blood/bin:$PATH"

echo "==> 1/3 Building & verifying W3C DTCG tokens via Style Dictionary v4..."
npm --prefix "$ROOT" run build:tokens
npm --prefix "$ROOT" run verify:tokens

echo "==> 2/3 Checking, linting, testing, and emitting Blood 3D clay shaders..."
(
  cd "$ROOT"
  blood check
  blood lint blood/clay3d/
  blood test
  blood run hemorphic_clay.main -- "$ROOT"
)

echo "==> 3/3 Running Hemorphic Swift Package tests..."
swift test --disable-sandbox --package-path "$ROOT"

echo "All Hemorphic pipelines passed."
