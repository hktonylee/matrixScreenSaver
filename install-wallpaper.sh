#!/usr/bin/env bash
# The optional wallpaper installer manages both components.
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [[ $# -eq 0 ]]; then
  "$ROOT_DIR/build-wallpaper.sh"
  set -- "$ROOT_DIR/build/Matrix Wallpaper.app" "$ROOT_DIR/build/MatrixScreenSaver.saver"
elif [[ $# -eq 1 ]]; then
  set -- "$1" "$(dirname "$1")/MatrixScreenSaver.saver"
fi
exec /bin/bash "$ROOT_DIR/Scripts/product-lifecycle.sh" install "$@"
