#!/usr/bin/env bash
# Inspect the built artifact without loading it into a host.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BINARY="$ROOT/build/MatrixScreenSaver.saver/Contents/MacOS/MatrixScreenSaver"

# Permit only the workspace symbols needed for display power notifications.
imports="$(nm -u "$BINARY" | grep -Ev '^(_OBJC_CLASS_\$_NSWorkspace|_NSWorkspaceScreensDid(Sleep|Wake)Notification)$')"
literals="$(strings -a "$BINARY")"
libraries="$(otool -L "$BINARY")"

if grep -E '_(posix_spawn[^ ]*|exec[lv][^ ]*|fork|vfork|system|popen|openpty|forkpty|posix_openpt|dlopen|dlsym|socket|connect|mmap|getenv)$|NSTask|NSWorkspace|NSAppleScript|NSURLSession|SecItem' <<< "$imports"; then
  echo "Unexpected standalone import" >&2
  exit 1
fi
if grep -E '^(openURL|openFile|openApplication|launchApplication|launchAppWithBundleIdentifier)|CmdCapture|CmdSceneEnabled|CmdOutputHoldSeconds|CommandsRunInSequence|CommandsShuffleSequence|^Commands$|/bin/(ba|z)?sh|SharedWallpaperFrame|WallpaperFrameReader|https?://' <<< "$literals"; then
  echo "Unexpected standalone capability" >&2
  exit 1
fi
if tail -n +2 <<< "$libraries" | grep -Ev '^[[:space:]]+(/System/Library/Frameworks/|/usr/lib/)'; then
  echo "Unexpected non-system dependency" >&2
  exit 1
fi
