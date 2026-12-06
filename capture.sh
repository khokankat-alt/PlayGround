#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
PLAYWRIGHT_DIR="$HOME/.local/share/omgithub-playwright"

# Missing browser installation/display is an infrastructure retry, not an app failure.
if [[ ! -d "$PLAYWRIGHT_DIR/node_modules/playwright" || ! -s "$PLAYWRIGHT_DIR/linux.json" || ( "$(uname -s)" == Linux && ! -s "$PLAYWRIGHT_DIR/display" ) ]]; then
  echo "Playwright browser prerequisites are unavailable; retry capture after worker setup." >&2
  exit 75
fi
if [[ ! -s "$RUNTIME_DIR/scripts/default-capture.mjs" ]]; then
  echo "Capture runtime is unavailable: $RUNTIME_DIR/scripts/default-capture.mjs" >&2
  exit 75
fi

# The runtime opens CAPTURE_URL in its own browser, waits for visible content and loaded fonts,
# saves desktop/mobile PNGs into CAPTURE_DIR, and closes that browser in its finally block.
export CAPTURE_STRICT=1
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
