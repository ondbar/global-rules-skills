# Prefer Homebrew for Installing CLI Tools

When you need a new CLI tool (such as `uv`, `git`, `jq`, `ripgrep`, etc.), prefer installing it with Homebrew (`brew install <tool>`):

- **Homebrew (`brew`)**: Auto-installing missing CLI tools via `brew` is allowed without asking first.
- **Direct URLs / `curl` / other installers**: Do not install tools via `curl` pipe-to-shell, direct download links, or alternative installers unless there is a clear reason Homebrew cannot be used — and **ask the user first** before running any non-`brew` installation.

## Exception: Java and Kotlin via SDKMAN

Java (JDKs) and Kotlin are managed with SDKMAN (installed in `~/.sdkman`), not Homebrew:

- Install, switch and upgrade them with `sdk install` / `sdk use` / `sdk default` / `sdk upgrade` (e.g. `sdk install java <version>-tem`, `sdk install kotlin`). Allowed without asking first, like `brew`.
- Do not `brew install` `openjdk`, `openjdk@*` or `kotlin`, and avoid brew formulas that pull in `openjdk` as a dependency when an SDKMAN candidate exists.
- In non-interactive shells, load SDKMAN first: `source "$HOME/.sdkman/bin/sdkman-init.sh"`.
- SDKMAN was installed with its curl installer; update it with `sdk selfupdate`, not brew.
