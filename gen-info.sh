#!/bin/bash
# Generates server-info.json with cwd/branch for each Metro server.
# Reads server config from config.json.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/config.json"
OUT="$SCRIPT_DIR/server-info.json"

if [ ! -f "$CONFIG" ]; then
  echo '{}' > "$OUT"
  exit 0
fi

get_info() {
  local port=$1
  local pid=$(ss -tlnp 2>/dev/null | grep ":${port} " | grep -oP 'pid=\K[0-9]+' | head -1)
  if [ -z "$pid" ]; then
    echo '{"dir":null,"branch":null}'
    return
  fi
  local cwd=$(readlink -f /proc/$pid/cwd 2>/dev/null || echo "")
  if [ -z "$cwd" ]; then
    echo '{"dir":null,"branch":null}'
    return
  fi
  local branch=$(git -C "$cwd" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
  local basename=$(basename "$cwd")
  printf '{"dir":"%s","branch":"%s"}' "$basename" "$branch"
}

# Read servers from config.json and build output
RESULT="{"
FIRST=true
while IFS= read -r line; do
  key=$(echo "$line" | cut -d'|' -f1)
  port=$(echo "$line" | cut -d'|' -f2)
  info=$(get_info "$port")
  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    RESULT+=","
  fi
  RESULT+="\"$key\":$info"
done < <(jq -r '.servers[] | "\(.key)|\(.port)"' "$CONFIG")
RESULT+="}"

echo "$RESULT" > "$OUT"
