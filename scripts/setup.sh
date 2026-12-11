#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ ! -d .git ]]; then
  echo "Not a git repository. Clone new-sopet-app first:"
  echo "  git clone https://github.com/SOPet-Co-Ltd/new-sopet-app.git"
  exit 1
fi

git config core.hooksPath .githooks
echo "Registered git hooks at .githooks"

sh "$ROOT/scripts/sync-repos.sh"

echo ""
echo "Setup done. Install turbo at the root once (if needed), then: yarn dev"
