#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPS="$ROOT/.deps"
NLEE_DIR="$DEPS/NLEE-Engine"
NLEE_URL="https://github.com/suisuisui734-spec/NLEE-Engine.git"

mkdir -p "$DEPS"
if [[ ! -d "$NLEE_DIR/.git" ]]; then
  git clone --filter=blob:none "$NLEE_URL" "$NLEE_DIR"
else
  git -C "$NLEE_DIR" fetch --prune origin
fi

git -C "$NLEE_DIR" checkout --detach origin/main
printf 'NLEE source: '
git -C "$NLEE_DIR" rev-parse HEAD
