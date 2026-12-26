#!/bin/sh
# Publish site/ as the gh-pages branch of origin, as one commit without history.
set -e
cd "$(dirname "$0")/.."
from=$(git rev-parse --short HEAD) url=$(git remote get-url origin)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R site/. "$work"
git -C "$work" init -q -b gh-pages
git -C "$work" add -A
git -C "$work" -c user.name="$(git config user.name)" -c user.email="$(git config user.email)" commit -q -m "Site built from $from"
git -C "$work" push -q --force "$url" gh-pages
echo "published $from"
