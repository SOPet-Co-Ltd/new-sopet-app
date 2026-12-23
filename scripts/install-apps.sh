#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PKG="$ROOT/package.json"
PKG_BAK="$ROOT/package.json.install-apps-bak"

restore_pkg() {
  if [[ -f "$PKG_BAK" ]]; then
    mv "$PKG_BAK" "$PKG"
    rm -f "$PKG_BAK"
  fi
}
trap restore_pkg EXIT

if [[ ! -f "$PKG" ]]; then
  echo "error: missing $PKG" >&2
  exit 1
fi
if [[ -f "$PKG_BAK" ]]; then
  echo "error: stale $PKG_BAK exists; remove it and retry" >&2
  exit 1
fi

strip_workspaces() {
  python3 - <<'PY'
import json
from pathlib import Path

path = Path("package.json")
pkg = json.loads(path.read_text())
pkg.pop("workspaces", None)
path.write_text(json.dumps(pkg, indent=2) + "\n")
PY
}

echo "===== Disabling Yarn workspaces for per-app install ====="
cp "$PKG" "$PKG_BAK"
strip_workspaces

install_app() {
  local dir="$1"
  echo "===== INSTALL $dir ====="
  if [[ ! -f "$dir/package.json" ]]; then
    echo "error: missing $dir/package.json (run yarn repos:sync?)" >&2
    exit 1
  fi
  (
    cd "$dir"
    yarn install --frozen-lockfile
  )
  echo "===== DONE $dir ====="
}

install_app "$ROOT/sopet-backend"
install_app "$ROOT/sopet-storefront"
install_app "$ROOT/sopet-admin"
install_app "$ROOT/sopet-admin/mcp"

echo "===== Install turbo at app root ====="
yarn install --frozen-lockfile

restore_pkg
trap - EXIT

echo "===== All app installs complete ====="