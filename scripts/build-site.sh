#!/usr/bin/env bash
# Builds the games.npsquared.online site into ./_site:
# the hub page at the root, and each game from games.txt in its own folder.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf _site _games
mkdir -p _site _games
cp index.html CNAME _site/
touch _site/.nojekyll

grep -vE '^\s*(#|$)' games.txt | while read -r folder repo _; do
  echo "Adding $repo as /$folder/"
  git clone --quiet --depth 1 "https://github.com/$repo.git" "_games/$folder"
  # Copy the built game. Source folders, docs and git data stay out.
  rm -rf "_games/$folder"/{.git,.github,source,README.md,CNAME,.gitignore}
  cp -R "_games/$folder" "_site/$folder"
done

rm -rf _games
echo "Built _site:"
find _site -maxdepth 2 -name index.html | sort
