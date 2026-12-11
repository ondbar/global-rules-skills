#!/usr/bin/env bash
set -euo pipefail

SELF="$(readlink -f "$0")"
SCRIPT_DIR="$(cd "$(dirname "$SELF")" && pwd)"

echo "Hello from skill script ($SCRIPT_DIR)"
