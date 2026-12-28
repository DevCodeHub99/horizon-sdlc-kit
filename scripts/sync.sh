#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "Usage: $0 <existing-agent-dir> [...]" >&2; exit 1; fi
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO_ROOT/skills/horizon-sdlc"
VERSION="$(tr -d '[:space:]' < "$REPO_ROOT/VERSION")"
# References first; activate the new core last. Never remove unrelated files.
files=(references/playbook.md references/security.md references/reference.md references/autonomy.md references/technology.md SKILL.md)
for file in "${files[@]}"; do
  [ -f "$SRC/$file" ] && [ ! -L "$SRC/$file" ] || { echo "Invalid source: $file" >&2; exit 1; }
done
# Preflight every target before any write. Owner must stop agents and verify paths.
for dir in "$@"; do
  [ -d "$dir" ] && [ ! -L "$dir" ] || { echo "Invalid agent directory: $dir" >&2; exit 1; }
  for rel in .agents .agents/skills .agents/skills/horizon-sdlc .agents/skills/horizon-sdlc/references .horizon-backups; do
    p="$dir/$rel"
    if [ -L "$p" ] || { [ -e "$p" ] && [ ! -d "$p" ]; }; then
      echo "Unsafe directory: $p" >&2; exit 1
    fi
  done
  for file in "${files[@]}"; do
    p="$dir/.agents/skills/horizon-sdlc/$file"
    if [ -L "$p" ] || { [ -e "$p" ] && [ ! -f "$p" ]; }; then
      echo "Unsafe destination: $p" >&2; exit 1
    fi
  done
done

tmp=''
trap 'if [ -n "$tmp" ]; then rm -f -- "$tmp"; fi' EXIT
for dir in "$@"; do
  dest="$dir/.agents/skills/horizon-sdlc"
  mkdir -p "$dest/references"
  backup=''
  changed=0
  for file in "${files[@]}"; do
    target="$dest/$file"
    if [ -f "$target" ] && cmp -s "$SRC/$file" "$target"; then continue; fi
    if [ -f "$target" ]; then
      if [ -z "$backup" ]; then
        mkdir -p "$dir/.horizon-backups"
        backup="$(mktemp -d "$dir/.horizon-backups/horizon-XXXXXXXX")"
      fi
      mkdir -p "$backup/$(dirname "$file")"
      cp -p -- "$target" "$backup/$file"
    fi
    tmp="$(mktemp "$(dirname "$target")/.horizon-sync-XXXXXXXX")"
    cp -- "$SRC/$file" "$tmp"
    cmp -s "$SRC/$file" "$tmp"
    mv -f -- "$tmp" "$target"
    tmp=''
    cmp -s "$SRC/$file" "$target"
    changed=$((changed + 1))
  done
  echo "Horizon v$VERSION: verified ${#files[@]} files, changed $changed -> $dest"
  if [ -n "$backup" ]; then echo "Previous managed files: $backup"; fi
done
