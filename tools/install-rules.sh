#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=tools/lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

mkdir -p "$CLAUDE_RULES_DIR" "$CURSOR_RULES_DIR" "$AGY_RULES_DIR"

md_count=0
for f in "$REPO_ROOT"/rules/*.md; do
  [ -f "$f" ] || continue
  base="$(basename "$f")"
  cp "$f" "$CLAUDE_RULES_DIR/$base"
  render_agy_rule "$f" > "$AGY_RULES_DIR/$base"
  md_count=$((md_count + 1))
done

mdc_count=0
for f in "$REPO_ROOT"/rules/*.mdc; do
  [ -f "$f" ] || continue
  cp "$f" "$CURSOR_RULES_DIR/$(basename "$f")"
  mdc_count=$((mdc_count + 1))
done

echo "rules installed ($md_count .md -> Claude/Antigravity, $mdc_count .mdc -> Cursor)"
