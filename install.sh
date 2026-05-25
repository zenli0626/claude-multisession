#!/usr/bin/env bash
# Install the multisession skills into your Claude Code skills directory.
# Usage: ./install.sh
set -euo pipefail

DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
mkdir -p "$DEST"

for skill in multisession multisession-v2; do
  src="skills/$skill"
  [ -d "$src" ] || { echo "✗ missing $src — run from the repo root"; exit 1; }
  rm -rf "${DEST:?}/$skill"        # clean replace, never merge stale files
  cp -R "$src" "$DEST/$skill"
  echo "✓ installed $skill -> $DEST/$skill"
done

echo
echo "Done. Open Claude Code and run /multisession-v2 init  (or /multisession init)."
