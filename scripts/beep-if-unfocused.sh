#!/bin/sh
# focus-beep — play a sound when Claude finishes a turn or needs you, but ONLY when the
# terminal that launched this session is NOT the frontmost macOS app.
# Wired to the Stop and Notification hook events.

# macOS only: bail quietly elsewhere so the plugin is a harmless no-op on Linux/Windows.
command -v lsappinfo >/dev/null 2>&1 || exit 0
command -v afplay    >/dev/null 2>&1 || exit 0

SOUND="${FOCUS_BEEP_SOUND:-/System/Library/Sounds/Glass.aiff}"   # override via env if you like
OFF_FLAG="${FOCUS_BEEP_OFF:-$HOME/.claude/focus-beep.off}"        # toggle file (see README)

# Muted? Toggle by creating/removing OFF_FLAG — takes effect immediately, no restart.
[ -f "$OFF_FLAG" ] && exit 0

# Bundle id of the app running Claude (dev.zed.Zed, com.googlecode.iterm2, com.apple.Terminal…).
# Set by macOS LaunchServices and inherited down to this hook — no config, terminal-agnostic.
mine="$__CFBundleIdentifier"

# Frontmost app's bundle id via LaunchServices — no Accessibility/Automation permission needed.
front=$(lsappinfo info -only bundleid "$(lsappinfo front)" 2>/dev/null)

# Our terminal is frontmost -> you're watching -> stay silent.
if [ -n "$mine" ]; then
  case "$front" in
    *\"$mine\"*) exit 0 ;;
  esac
fi

# Unfocused (or we couldn't identify our terminal) -> notify.
# Backgrounded so the hook returns immediately; afplay uses CoreAudio, not the tty.
afplay "$SOUND" >/dev/null 2>&1 &
exit 0
