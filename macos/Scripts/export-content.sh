#!/bin/sh
# Rebuild the bundled data after editing the shared web content.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
node "$ROOT/native/export-content.cjs" "$ROOT/macos/Sources/GermanGuide/Resources/guide-content.json"
