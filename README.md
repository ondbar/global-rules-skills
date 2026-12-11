# Global AI Rules, Skills & Helper Scripts

Versioned source of truth for global AI assistant configuration across agents on macOS:

- **Antigravity (`agy`)**: `~/.gemini/config/skills/` and `~/.gemini/config/rules/*.md`
- **Grok (`grok` / `agent`)**: `~/.grok/skills/`, `~/.grok/agents/`, plus `~/.claude/rules/` & `~/.cursor/rules/` compatibility
- **Claude Code**: `~/.claude/skills/`, `~/.claude/agents/`, `~/.claude/rules/*.md`
- **Cursor**: `~/.cursor/skills/`, `~/.cursor/agents/`, `~/.cursor/rules/*.mdc`
- **Codex / Universal (`~/.agents`)**: `~/.agents/skills/` and `~/.codex/skills/`

## Layout

```text
global-rules-skills/
├── skills/<kebab-name>/SKILL.md   # one folder per skill; may bundle scripts/ and references/
├── agents/<name>.md|dir           # agent definitions
├── rules/<name>.md + <name>.mdc   # paired global rules (.md for Claude/Antigravity, .mdc for Cursor)
├── bin/<tool>.sh                  # user-run helper commands linked into ~/.local/bin
├── tools/                         # setup.sh, install-rules.sh, check.sh, lib.sh
├── Makefile
└── README.md
```

## Distribution Mechanisms

| Content | Mechanism | Target |
| :--- | :--- | :--- |
| `skills/*` | Per-item symlink | `~/.claude/skills`, `~/.cursor/skills`, `~/.gemini/config/skills`, `~/.grok/skills`, `~/.agents/skills`, `~/.codex/skills` |
| `agents/*` | Per-item symlink | `~/.claude/agents`, `~/.cursor/agents`, `~/.grok/agents` |
| `rules/*.md` | Copied (with `trigger: always_on` added for Antigravity if no frontmatter) | `~/.claude/rules`, `~/.gemini/config/rules` |
| `rules/*.mdc` | Copied | `~/.cursor/rules` |
| `bin/*.sh` | Symlinked without `.sh` | `~/.local/bin` |

Per-item symlinks allow multiple hubs (e.g. a shared team hub and this personal hub) to contribute to the same target directories without colliding. Existing real directories/files in target paths are skipped (`[skipped]`) and never overwritten.

## Usage

First-time setup on a Mac:

```bash
git clone <remote> ~/code/global-rules-skills
cd ~/code/global-rules-skills
make setup install-rules && make check
```

Make sure `~/.local/bin` is on your `PATH` (in `~/.zshrc`):

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Daily workflow after pulling or editing:

```bash
git pull
make setup install-rules && make check
```

Available Make targets (`make help`):
- `make setup`: Symlink `skills/*`, `agents/*`, and `bin/*`
- `make install-rules`: Copy `rules/*.md` and `rules/*.mdc` into agent rule dirs
- `make check`: Verify links, detect rule drift, run `bash -n` on scripts, and validate skill frontmatter
- `make all`: Run `setup`, `install-rules`, and `check`

## Conventions

- **Skills**: One kebab-case folder per skill under `skills/`, with `SKILL.md` frontmatter (`name` matching folder name, `description` with `TRIGGER when:` / `SKIP:` lines). Bundle skill scripts inside `skills/<name>/scripts/` and reference them relative to the skill or via `$HOME`.
- **Rules**: Pair each rule as `rules/<name>.md` + `rules/<name>.mdc` with identical body; `.mdc` adds `description` and `alwaysApply: true` frontmatter. Edit rules in this repo, never directly under `~/.claude/rules/`, `~/.cursor/rules/`, or `~/.gemini/config/rules/`.
- **Secrets**: Never store secrets in the repo. Store secrets in macOS Keychain (`security add-generic-password -s <service> -a "$USER" -w ...`). Scripts that prompt for secrets belong in `bin/` (prompt with `read -s`, resolve symlinks via `readlink -f "$0"`).
- **Coexistence**: If sharing a machine with a team hub, keep personal skill/rule names distinct (e.g. prefix personal ones with `me-`).
