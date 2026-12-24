#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <agent-dir-1> [agent-dir-2 ...]"
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL_SRC="$REPO_ROOT/skills/horizon-sdlc/SKILL.md"
VERSION="$(tr -d '[:space:]' < "$REPO_ROOT/VERSION")"

for dir in "$@"; do
  dest_dir="$dir/.agents/skills/horizon-sdlc"
  mkdir -p "$dest_dir"
  cp "$SKILL_SRC" "$dest_dir/SKILL.md"
  echo "Synced Horizon v$VERSION -> $dest_dir/SKILL.md"
done
