#!/bin/sh
# Install `later` for agents other than Claude Code (Codex, Cursor, Copilot, OpenCode, Deep Code…).
# Claude Code users: use the plugin instead (see README).
#   sh install.sh            -> skill in ~/.agents/skills/later, command in ~/.local/bin/later
#   sh install.sh --codex    -> also prints the Codex hooks config to add
set -e
SRC=$(cd "$(dirname "$0")" && pwd)
SKILLS=${AGENTS_SKILLS_DIR:-$HOME/.agents/skills}
BIN=${LATER_BIN_DIR:-$HOME/.local/bin}
mkdir -p "$SKILLS" "$BIN"
rm -rf "$SKILLS/later" && cp -R "$SRC/skills/later" "$SKILLS/later"
chmod +x "$SKILLS/later/scripts/later"
ln -sf "$SKILLS/later/scripts/later" "$BIN/later"
echo "later: skill  -> $SKILLS/later"
echo "later: command -> $BIN/later  ($(command -v later >/dev/null 2>&1 && echo 'on PATH' || echo "add $BIN to PATH"))"
if [ "$1" = --codex ]; then
  echo
  echo "Add these hooks to ~/.codex/hooks.json (merge if the file exists), then trust them via /hooks in Codex:"
  cat "$SRC/integrations/codex/hooks.json"
fi
echo
echo "Agents without hooks: add integrations/agents-md/AGENTS.snippet.md to your AGENTS.md."
