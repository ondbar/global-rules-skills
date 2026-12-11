# Prefer Homebrew for Installing CLI Tools

When you need a new CLI tool (such as `uv`, `git`, `jq`, `ripgrep`, etc.), prefer installing it with Homebrew (`brew install <tool>`):

- **Homebrew (`brew`)**: Auto-installing missing CLI tools via `brew` is allowed without asking first.
- **Direct URLs / `curl` / other installers**: Do not install tools via `curl` pipe-to-shell, direct download links, or alternative installers unless there is a clear reason Homebrew cannot be used — and **ask the user first** before running any non-`brew` installation.
