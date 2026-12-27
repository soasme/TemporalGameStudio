#!/bin/sh
# Publish site/ as the gh-pages branch of origin, as one commit without history.
set -e
cd "$(dirname "$0")/.."
# A new push cancels a build that GitHub has queued, so do not pile them up.
if [ -z "$FORCE" ] && command -v gh >/dev/null; then
    case $(gh api "repos/{owner}/{repo}/actions/runs?per_page=1&event=dynamic" --jq '.workflow_runs[0].status' 2>/dev/null) in
    queued|in_progress|pending) echo "GitHub is still building the last one; try again later, or set FORCE=1"; exit 0 ;;
    esac
fi
from=$(git rev-parse --short HEAD) url=$(git remote get-url origin)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R site/. "$work"
git -C "$work" init -q -b gh-pages
git -C "$work" add -A
git -C "$work" -c user.name="$(git config user.name)" -c user.email="$(git config user.email)" commit -q -m "Site built from $from"
git -C "$work" push -q --force "$url" gh-pages
echo "published $from"
