#!/usr/bin/env bash
set -uo pipefail

# shellcheck source=tools/lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

rc=0

check_rule_file() {
  local label="$1"
  local expected="$2"
  local installed="$3"
  local name="$4"
  if [ ! -f "$installed" ]; then
    echo "MISSING $label rule $name (run make install-rules)"
    rc=1
  elif ! cmp -s "$expected" "$installed"; then
    echo "DRIFT   $label rule $name differs from installed copy"
    rc=1
  fi
}

# 1. Check for broken symlinks across all skill/agent targets
for d in "${SKILL_TARGETS[@]}" "${AGENT_TARGETS[@]}"; do
  [ -d "$d" ] || continue
  for l in "$d"/*; do
    [ -L "$l" ] || continue
    [ -e "$l" ] || { echo "BROKEN  $l"; rc=1; }
  done
done

# 2. Check that every repo skill is linked into every target
for item in "$REPO_ROOT"/skills/*/; do
  [ -d "$item" ] || continue
  name="$(basename "$item")"
  for d in "${SKILL_TARGETS[@]}"; do
    if [ ! -e "$d/$name" ]; then
      echo "MISSING skill link $d/$name (run make setup)"
      rc=1
    fi
  done
done

# 3. Check that every repo agent is linked into every target
for item in "$REPO_ROOT"/agents/*; do
  [ -e "$item" ] || continue
  base="$(basename "$item")"
  case "$base" in
    README.md|.gitkeep|.DS_Store) continue ;;
  esac
  if [ ! -d "$item" ] && [[ "$base" != *.md ]]; then
    continue
  fi
  for d in "${AGENT_TARGETS[@]}"; do
    if [ ! -e "$d/$base" ]; then
      echo "MISSING agent link $d/$base (run make setup)"
      rc=1
    fi
  done
done

# 4. Check bin/* symlinks in ~/.local/bin
for f in "$REPO_ROOT"/bin/*; do
  [ -f "$f" ] || continue
  base="$(basename "$f")"
  case "$base" in
    README.md|.gitkeep|.DS_Store) continue ;;
  esac
  link="$BIN_DIR/${base%.sh}"
  if [ ! -L "$link" ] || [ ! -e "$link" ]; then
    echo "MISSING bin link $link (run make setup)"
    rc=1
  fi
done

# 5. Check rules drift (.md -> Claude & Antigravity, .mdc -> Cursor)
tmp_agy="$(mktemp)"
trap 'rm -f "$tmp_agy"' EXIT

for f in "$REPO_ROOT"/rules/*.md; do
  [ -f "$f" ] || continue
  base="$(basename "$f")"
  check_rule_file "claude" "$f" "$CLAUDE_RULES_DIR/$base" "$base"
  render_agy_rule "$f" > "$tmp_agy"
  check_rule_file "antigravity" "$tmp_agy" "$AGY_RULES_DIR/$base" "$base"
done

for f in "$REPO_ROOT"/rules/*.mdc; do
  [ -f "$f" ] || continue
  base="$(basename "$f")"
  check_rule_file "cursor" "$f" "$CURSOR_RULES_DIR/$base" "$base"
done

# 6. Lint shell scripts and skill frontmatter
for s in "$REPO_ROOT"/tools/*.sh "$REPO_ROOT"/bin/*.sh "$REPO_ROOT"/skills/*/scripts/*.sh; do
  [ -f "$s" ] || continue
  if ! bash -n "$s"; then
    echo "SYNTAX  $s failed bash -n"
    rc=1
  fi
done

for skill_dir in "$REPO_ROOT"/skills/*/; do
  [ -d "$skill_dir" ] || continue
  folder="$(basename "$skill_dir")"
  skill_md="$skill_dir/SKILL.md"
  if [ ! -f "$skill_md" ]; then
    echo "INVALID skill $folder missing SKILL.md"
    rc=1
    continue
  fi
  if ! grep -q "^name: ${folder}$" "$skill_md"; then
    echo "INVALID skill $folder: SKILL.md frontmatter 'name:' must match folder name"
    rc=1
  fi
  if ! grep -q "^description:" "$skill_md"; then
    echo "INVALID skill $folder: SKILL.md frontmatter missing 'description:'"
    rc=1
  fi
done

[ $rc -eq 0 ] && echo "OK: links resolve, rules match, scripts & skills valid"
exit $rc
