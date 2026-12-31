#!/usr/bin/env bash
# Builds the games.npsquared.online site into ./_site:
# the hub page at the root, and each game from games.txt in its own folder.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf _site _games
mkdir -p _site _games
cp index.html CNAME _site/
cp icons/* _site/
touch _site/.nojekyll

grep -vE '^\s*(#|$)' games.txt | while read -r folder repo _; do
  echo "Adding $repo as /$folder/"
  git clone --quiet --depth 1 "https://github.com/$repo.git" "_games/$folder"
  # Copy the built game. Source folders, docs and git data stay out.
  rm -rf "_games/$folder"/{.git,.github,source,README.md,CNAME,.gitignore}
  cp -R "_games/$folder" "_site/$folder"
done

rm -rf _games

# Add the visit counters (GoatCounter and Cloudflare Web Analytics) to every
# page, hub and games, just before </head>. The snippets live in
# scripts/analytics.html.
find _site -name '*.html' -print0 | while IFS= read -r -d '' page; do
  if grep -q '</head>' "$page"; then
    awk -v snippet="scripts/analytics.html" '
      !done && /<\/head>/ { while ((getline line < snippet) > 0) print line; done = 1 }
      { print }' "$page" > "$page.tmp" && mv "$page.tmp" "$page"
    echo "Counter added to ${page#_site/}"
  fi
done

# Add the favicon tags to every page that doesn't already set its own icon,
# so the hub and each game get the Games 9999 icon. The tags are in
# scripts/icons.html.
find _site -name '*.html' -print0 | while IFS= read -r -d '' page; do
  if grep -q '</head>' "$page" && ! grep -qiE '<link[^>]+rel="?(shortcut )?icon' "$page"; then
    awk -v snippet="scripts/icons.html" '
      !done && /<\/head>/ { while ((getline line < snippet) > 0) print line; done = 1 }
      { print }' "$page" > "$page.tmp" && mv "$page.tmp" "$page"
    echo "Icon added to ${page#_site/}"
  fi
done

echo "Built _site:"
find _site -maxdepth 2 -name index.html | sort
