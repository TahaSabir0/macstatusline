#!/bin/bash
# Installs statusline.sh into ~/.claude and points Claude Code at it.
set -e
command -v jq >/dev/null || { echo "jq is required (brew install jq)"; exit 1; }

dir="$(cd "$(dirname "$0")" && pwd)"
settings="$HOME/.claude/settings.json"
mkdir -p "$HOME/.claude"
cp "$dir/statusline.sh" "$HOME/.claude/statusline.sh"
chmod +x "$HOME/.claude/statusline.sh"

[ -s "$settings" ] || echo '{}' > "$settings"
cp "$settings" "$settings.backup.$(date +%s)"
tmp=$(mktemp)
jq '.statusLine = {type: "command", command: "~/.claude/statusline.sh", padding: 0}' "$settings" > "$tmp"
mv "$tmp" "$settings"

echo "Installed. Restart Claude Code or start a new session."
