#!/usr/bin/env bash
# Shared constants and helpers for tools/*.sh

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$HOME/.local/bin"

SKILL_TARGETS=(
  "$HOME/.claude/skills"
  "$HOME/.cursor/skills"
  "$HOME/.gemini/config/skills"
  "$HOME/.grok/skills"
  "$HOME/.agents/skills"
  "$HOME/.codex/skills"
)

AGENT_TARGETS=(
  "$HOME/.claude/agents"
  "$HOME/.cursor/agents"
  "$HOME/.grok/agents"
)

CLAUDE_RULES_DIR="$HOME/.claude/rules"
CURSOR_RULES_DIR="$HOME/.cursor/rules"
AGY_RULES_DIR="$HOME/.gemini/config/rules"

# Antigravity (.gemini/config/rules/*.md) requires `trigger:` YAML frontmatter;
# files without frontmatter are silently ignored by agy.
render_agy_rule() {
  local src="$1"
  local first_line
  first_line="$(head -n 1 "$src" || true)"
  if [ "$first_line" = "---" ]; then
    cat "$src"
  else
    printf -- '---\ntrigger: always_on\n---\n\n'
    cat "$src"
  fi
}
