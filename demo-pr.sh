#!/usr/bin/env bash
# =============================================================================
# demo-pr.sh — one-command live PR demo for the IaC quality gate.
#
#   ./demo-pr.sh bad     Open a PR with a misconfigured change   -> gate BLOCKS it (red)
#   ./demo-pr.sh good     Open a PR with a clean change          -> gate PASSES it (green)
#   ./demo-pr.sh clean    Close demo PRs and delete demo-* branches (reset for re-run)
#
# Requires: git + gh (logged in). Run from the repo root.
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")"

kind="${1:-}"

if [ "$kind" = "clean" ]; then
  echo "Cleaning up demo PRs / branches ..."
  git checkout -q main 2>/dev/null || true
  for b in $(git ls-remote --heads origin 'demo-*' 2>/dev/null | awk '{print $2}' | sed 's@refs/heads/@@'); do
    gh pr close "$b" --delete-branch 2>/dev/null || git push origin --delete "$b" 2>/dev/null || true
    echo "  removed $b"
  done
  echo "Done."
  exit 0
fi

case "$kind" in
  bad)  src="demo/bad/main.tf";   title="Add infra change";          body="Deploying new infrastructure.";            expect="RED (the gate BLOCKS it)" ;;
  good) src="demo/fixed/main.tf"; title="Add infra change (fixed)";  body="Deploying new infrastructure (reviewed)."; expect="GREEN (the gate PASSES it)" ;;
  *)    echo "usage: ./demo-pr.sh bad | good | clean"; exit 1 ;;
esac

branch="demo-${kind}-$(date +%H%M%S)"

git checkout -q main
git pull -q origin main
git checkout -q -b "$branch"
cp "$src" demo/live/main.tf
git add demo/live/main.tf
git commit -q -m "$title"
git push -q -u origin "$branch"
gh pr create --base main --head "$branch" --title "$title" --body "$body" >/dev/null

url="$(gh pr view "$branch" --json url --jq .url)"
echo ""
echo "  PR opened:  $url"
echo "  Watch the checks run - expect: $expect (~30-60s)."
echo ""
gh pr view "$branch" --web 2>/dev/null || true
