#!/usr/bin/env bash
# Builds the public pages from README.md and zh-tw.md.
#
# GitHub Actions is disabled for this organization, so GitHub Pages cannot run
# Jekyll here. It publishes the files in the repository root as they are
# (.nojekyll), which means the built HTML has to be committed.
#
#   tools/site/build.sh          rebuild index.html, zh-tw.html and assets/
#   tools/site/build.sh --check  fail if the committed pages are out of date
#
# Needs Ruby and Bundler.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

export BUNDLE_GEMFILE="$root/tools/site/Gemfile"
export BUNDLE_PATH="${BUNDLE_PATH:-$root/tools/site/vendor}"
export JEKYLL_ENV=production
export PAGES_REPO_NWO=Newsleopard/claude-mcp-docs

sources=(README.md zh-tw.md _config.yml)
outputs=(index.html zh-tw.html assets)

mkdir "$work/src"
for f in "${sources[@]}"; do cp "$root/$f" "$work/src/"; done
# The theme puts this in the stylesheet address. A value taken from the sources
# keeps the output the same until the sources change.
JEKYLL_BUILD_REVISION="$(cd "$work/src" && cat "${sources[@]}" | git hash-object --stdin)"
export JEKYLL_BUILD_REVISION

bundle check >/dev/null 2>&1 || bundle install
# Jekyll loads the plugin group only when the current folder has a Gemfile.
cp "$BUNDLE_GEMFILE" "$BUNDLE_GEMFILE.lock" "$work/"
cd "$work"
bundle exec jekyll build --quiet \
  --config "$work/src/_config.yml,$root/tools/site/_config.build.yml" \
  --source "$work/src" --destination "$work/out"

if [[ "${1:-}" == "--check" ]]; then
  for f in "${outputs[@]}"; do diff -r "$root/$f" "$work/out/$f"; done
  echo "The committed pages are up to date."
else
  for f in "${outputs[@]}"; do rm -rf "${root:?}/$f"; cp -R "$work/out/$f" "$root/$f"; done
  echo "Built: ${outputs[*]}. Commit them together with the Markdown change."
fi
