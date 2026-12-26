#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [[ $# -ne 0 ]]; then
  echo "Usage: ./install.sh" >&2
  exit 1
fi
"$ROOT_DIR/build.sh"
exec "$ROOT_DIR/Scripts/install-saver.sh"
