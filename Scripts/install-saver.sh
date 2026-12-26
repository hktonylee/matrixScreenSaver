#!/usr/bin/env bash
# Install only the verified local build. Never merge into a previous installation.
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT_DIR/build/MatrixScreenSaver.saver"
PARENT="$HOME/Library/Screen Savers"
DEST="$PARENT/MatrixScreenSaver.saver"

if [[ $# -ne 0 || $EUID -eq 0 || -L "$SOURCE" || -L "$PARENT" || -e "$DEST" || -L "$DEST" ]]; then
  echo "Run as your own user without arguments. Check for links or an existing saver at $DEST." >&2
  exit 1
fi
/usr/bin/codesign --verify --deep --strict "$SOURCE"
/bin/bash "$ROOT_DIR/Tests/standalone.sh"
/bin/mkdir -p "$PARENT"
/bin/mkdir "$DEST"
/usr/bin/ditto "$SOURCE" "$DEST"
/usr/bin/codesign --verify --deep --strict "$DEST"
echo "Installed $DEST"
