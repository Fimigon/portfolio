#!/usr/bin/env bash
# Usage: peaks.sh index.html peaks.json
# Raises each game's peak in peaks.json ({"placeId": peak}) to its current
# player count. The game list comes from GAMES in index.html.
set -euo pipefail
get() { curl -fsS --retry 3 --retry-all-errors -m 20 "$1"; }

ids=""
for place in $(grep -oE 'placeId: [0-9]+' "$1" | grep -oE '[0-9]+'); do
  u=$(get "https://apis.roblox.com/universes/v1/places/$place/universe" | jq -r '.universeId // empty' | tr -d '\r')
  ids="${ids:+$ids,}$u"
done

live=$(get "https://games.roblox.com/v1/games?universeIds=$ids")
[ -s "$2" ] || echo '{}' > "$2"
jq -S --argjson live "$live" '
  reduce $live.data[] as $g (.;
    ($g.rootPlaceId | tostring) as $k
    | .[$k] = ([.[$k] // 0, $g.playing // 0] | max))' "$2" > "$2.tmp"
mv "$2.tmp" "$2"
