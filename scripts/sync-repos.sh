#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

failures=0

sync_one() {
  local dir="$1"
  local url="$2"

  if [[ ! -d "$dir/.git" ]]; then
    echo "==> clone $dir from origin/main"
    if ! git clone --branch main "$url" "$dir"; then
      echo "!! failed to clone $dir"
      failures=$((failures + 1))
    fi
    return
  fi

  echo "==> update $dir (main @ origin)"
  (
    cd "$dir"
    if ! git fetch origin main; then
      echo "!! fetch failed: $dir"
      exit 1
    fi
    if ! git checkout main; then
      echo "!! checkout main failed: $dir"
      exit 1
    fi
    if ! git pull --ff-only origin main; then
      echo "!! fast-forward pull failed: $dir (local commits or dirty tree?)"
      exit 1
    fi
  ) || failures=$((failures + 1))
}

sync_one sopet-backend https://github.com/SOPet-Co-Ltd/new-sopet-backend.git
sync_one sopet-storefront https://github.com/SOPet-Co-Ltd/new-sopet-storefront.git
sync_one sopet-admin https://github.com/BlackBoxBanner/new-sopet-admin.git

if [[ "$failures" -gt 0 ]]; then
  echo ""
  echo "$failures app repo(s) did not sync. Fix local changes in those folders and run: yarn repos:sync"
  exit 1
fi

echo ""
echo "All three app repos are on origin/main."