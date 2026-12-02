#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPS="$ROOT/.deps"
NLEE_DIR="$DEPS/NLEE-Engine"
NLEE_URL="https://github.com/suisuisui734-spec/NLEE-Engine.git"
# Verified upstream commit; update this pin only after reviewing the NLEE change.
NLEE_COMMIT="6da4252b2031df2e3302ce1d64d63cd7b5f22961"

mkdir -p "$DEPS"
if [[ ! -d "$NLEE_DIR/.git" ]]; then
  git init "$NLEE_DIR"
  git -C "$NLEE_DIR" remote add origin "$NLEE_URL"
fi

git -C "$NLEE_DIR" fetch --depth=1 origin "$NLEE_COMMIT"
git -C "$NLEE_DIR" checkout --detach FETCH_HEAD

ACTUAL="$(git -C "$NLEE_DIR" rev-parse HEAD)"
if [[ "$ACTUAL" != "$NLEE_COMMIT" ]]; then
  echo "NLEE revision mismatch: expected $NLEE_COMMIT, got $ACTUAL" >&2
  exit 1
fi

printf 'Pinned NLEE source: %s\n' "$ACTUAL"
