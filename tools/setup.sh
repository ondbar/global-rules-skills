#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=tools/lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

# Link each sub-directory (and *.md files for agents) individually into every
# target dir ($2...). Per-item links let several hubs (team + personal) share
# the same ~/.claude/skills, ~/.gemini/config/skills, etc.
link_each() {
  local src="$1"
  shift
  [ -d "$src" ] || return 0

  for target in "$@"; do
    [ -L "$target" ] && rm -f "$target" # old single-folder symlink -> real dir
    mkdir -p "$target"
    for item in "$src"/*; do
      [ -e "$item" ] || continue
      local base
      base="$(basename "$item")"
      case "$base" in
        README.md|.gitkeep|.DS_Store) continue ;;
      esac
      if [ ! -d "$item" ] && [[ "$base" != *.md ]]; then
        continue
      fi

      local link="$target/$base"
      if [ -L "$link" ]; then
        ln -sfn "${item%/}" "$link"
        echo "[updated] $link"
      elif [ -e "$link" ]; then
        echo "[skipped] $link is a real directory or file"
      else
        ln -s "${item%/}" "$link"
        echo "[linked]  $link"
      fi
    done
  done
}

link_each "$REPO_ROOT/skills" "${SKILL_TARGETS[@]}"
link_each "$REPO_ROOT/agents" "${AGENT_TARGETS[@]}"

# bin/* -> ~/.local/bin (commands you run yourself, e.g. scripts that take secrets)
mkdir -p "$BIN_DIR"
for f in "$REPO_ROOT"/bin/*; do
  [ -f "$f" ] || continue
  base="$(basename "$f")"
  case "$base" in
    README.md|.gitkeep|.DS_Store) continue ;;
  esac
  chmod +x "$f"
  name="${base%.sh}"
  ln -sfn "$f" "$BIN_DIR/$name"
  echo "[bin]     $BIN_DIR/$name"
done

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "WARNING: add $BIN_DIR to PATH (export PATH=\"\$HOME/.local/bin:\$PATH\")" ;;
esac
