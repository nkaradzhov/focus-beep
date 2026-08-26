# focus-beep

A Claude Code plugin that plays a sound when Claude **finishes a turn** or **needs your
input** — but **only when your terminal is not the focused app**. Tab away and you get
pinged; keep watching and it stays silent.

Unlike other sound-notification plugins, focus-beep is **focus-aware**, needs **no
permission prompt**, and is **terminal-agnostic** (works in Zed, iTerm, Terminal, Ghostty,
VS Code, … with zero config).

## How it works

- Hooks into the `Stop` event (Claude finished) and `Notification` event
  (`permission_prompt`, `idle_prompt`, `agent_needs_input` — Claude is blocked on you).
- `$__CFBundleIdentifier` — set by macOS LaunchServices to the bundle id of the app running
  Claude, inherited down to the hook — identifies *your* terminal automatically.
- `lsappinfo` (LaunchServices) reports the frontmost app's bundle id **without** an
  Accessibility/Automation grant (unlike `osascript`/System Events).
- Match → you're watching → silent. No match → play `Glass.aiff` via `afplay`.

## Requirements

- **macOS.** On Linux/Windows the script exits silently (no-op) — `lsappinfo`/`afplay` are
  macOS-only.

## Install

```bash
# In Claude Code:
/plugin marketplace add nkaradzhov/focus-beep
/plugin install focus-beep@focus-beep
```

Then **restart Claude Code** and approve the hooks when prompted (check `/hooks`).

## Toggle on/off (no restart)

The script checks for a flag file each run:

```bash
touch ~/.claude/focus-beep.off   # mute
rm ~/.claude/focus-beep.off      # unmute
```

Optional one-word shell toggle — add to `~/.zshrc`:

```sh
toggle_beep() {
  local f=~/.claude/focus-beep.off
  [ -f "$f" ] && { rm "$f"; echo "🔔 focus-beep ON"; } || { touch "$f"; echo "🔕 focus-beep OFF"; }
}
```

## Configure

Set these in your environment (e.g. `~/.zshrc`) before launching Claude:

| Variable | Default | Purpose |
| --- | --- | --- |
| `FOCUS_BEEP_SOUND` | `/System/Library/Sounds/Glass.aiff` | Sound to play (see `/System/Library/Sounds`) |
| `FOCUS_BEEP_OFF` | `~/.claude/focus-beep.off` | Path to the mute flag file |

## Uninstall

```bash
/plugin uninstall focus-beep@focus-beep
```

## Notes

- Distinguishes at the **app** level, not window level: a second window of the same terminal
  app counts as "focused."
- If you also have a hand-rolled Stop/Notification hook in `~/.claude/settings.json`, remove
  it after installing to avoid double beeps.
