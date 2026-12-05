# macstatusline

A tiny, fast status line for [Claude Code](https://github.com/anthropics/claude-code) on macOS.

```
taha │ Opus 5.5 │ context: █░░░░░░░░░ 10% │ usage: ███░░░░░░░ 31% (3h58m)
```

Shows the current directory, model, context window usage, and your 5-hour session usage with time until it resets.

A slim bash + jq rewrite of [Best-ClaudeCode-statusline](https://github.com/TahaSabir0/Best-ClaudeCode-statusline). It reads the usage numbers Claude Code already passes to the status line, so there are no API calls, no keychain access, no Node, and it renders instantly.

## Install

Needs `jq` (built into recent macOS; otherwise `brew install jq`).

```bash
git clone https://github.com/TahaSabir0/macstatusline.git
cd macstatusline
./install.sh
```

Then restart Claude Code. The installer copies `statusline.sh` to `~/.claude/` and sets `statusLine` in `~/.claude/settings.json` (a backup is saved next to it).

### Manual install

Copy `statusline.sh` to `~/.claude/statusline.sh`, `chmod +x` it, and add to `~/.claude/settings.json`:

```json
{
  "statusLine": { "type": "command", "command": "~/.claude/statusline.sh", "padding": 0 }
}
```

## Colours

| | green | yellow | orange | red 💀 |
|---|---|---|---|---|
| context | < 50% | 50–65% | 65–80% | ≥ 80% |
| usage | < 50% | 50–75% | 75–90% | ≥ 90% |

## Notes

- Claude Code only includes usage data after a session's first API response. Until then the script shows the last known value (cached in `~/.claude/state/statusline-ratelimit.json`) while its window hasn't reset, or `usage: --` if there's nothing cached.
- Usage tracking applies to Claude subscription plans; with an API key the usage segment shows `--`.

## License

MIT
