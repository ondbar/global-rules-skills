#!/usr/bin/env bash
set -euo pipefail

# Resolve symlinks so ~/.local/bin/hello finds siblings inside the repo
SELF="$(readlink -f "$0")"
BIN_DIR="$(cd "$(dirname "$SELF")" && pwd)"
ROOT="$(cd "$BIN_DIR/.." && pwd)"

echo "Hello from global-rules-skills ($ROOT)"
