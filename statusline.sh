#!/bin/bash
# dir | model | context bar | 5h usage bar (reset countdown)
# rate_limits is only present after the session's first API response, so the
# last known value is cached and reused (while its window hasn't reset yet).
cache="$HOME/.claude/state/statusline-ratelimit.json"
input=$(cat)

five=$(printf '%s' "$input" | jq -c '.rate_limits.five_hour // empty | select(.used_percentage != null)' 2>/dev/null)
if [ -n "$five" ]; then
  mkdir -p "${cache%/*}" && printf '%s' "$five" > "$cache"
elif [ -s "$cache" ]; then
  five=$(jq -c 'select((.resets_at // 0) > now)' "$cache" 2>/dev/null)
fi
[ -z "$five" ] && five=null

printf '%s' "$input" | exec jq -rj --arg sep $' │ ' --argjson five "$five" '
  def color(p; y; o; r):
    if p < y then "\u001b[38;5;40m" elif p < o then "\u001b[38;5;220m"
    elif p < r then "\u001b[38;5;208m" else "\u001b[38;5;196m" end;
  def bar(p): ((p / 10) | floor | [., 0] | max | [., 10] | min) as $f
    | ("█" * $f) + ("░" * (10 - $f));
  def meter(p; y; o; r): (p | round) as $p
    | color($p; y; o; r) + (if $p >= r then "💀 " else "" end)
      + bar($p) + " \($p)%\u001b[0m";

  (.context_window.used_percentage // 0) as $ctx
  | [ (.workspace.current_dir // .cwd // "~" | split("/") | last),
      (.model.display_name // "Claude"),
      "context: " + meter($ctx; 50; 65; 80),
      ( if $five == null then "usage: \u001b[2m--\u001b[0m"
        else
          ((($five.resets_at // 0) - now) | if . < 0 then 0 else . end | floor) as $s
          | "usage: " + meter($five.used_percentage; 50; 75; 90)
            + "\u001b[2m (" + (if $s >= 3600 then "\($s / 3600 | floor)h" else "" end)
            + "\($s % 3600 / 60 | floor)m)\u001b[0m"
        end )
    ] | join($sep)'
