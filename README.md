# Games 9999

The games site at **https://games.npsquared.online**. The landing page shows a card with an animated dot-matrix preview for each game, and each game is served from its own folder on the same domain:

- [Pocket Snake](https://games.npsquared.online/snake/)
- [Brick Game 9999](https://games.npsquared.online/bricks/)
- [Tic Tac Toe](https://games.npsquared.online/tictactoe/)
- [Dot Rally](https://games.npsquared.online/rally/)

## How it works

Each game keeps living in its own repository. A GitHub Actions workflow (`.github/workflows/pages.yml`) runs `scripts/build-site.sh`, which copies this landing page plus every repo listed in `games.txt` into one site and publishes it with GitHub Pages. It runs on every push to `main`, once a day, and on demand from the **Actions** tab (**Publish games.npsquared.online** → **Run workflow**), so a change to a game shows up after the next run.

To build and preview locally: `./scripts/build-site.sh`, then serve `_site/` (for example `python3 -m http.server -d _site`).

## Visit counts

The build adds the GoatCounter and Cloudflare Web Analytics snippets in `scripts/analytics.html` to every page just before `</head>`, so the hub and each game are counted without touching the game repos. Counts show at https://npsquared.goatcounter.com, with the host at the start of each path (for example `games.npsquared.online/snake/`). Cloudflare's numbers are under **Web Analytics** > games.npsquared.online. Neither sets cookies. Pages opened from `localhost` or a file aren't counted.

## Icons

The tab and home-screen icons (a purple T brick falling onto a coloured stack) live in `icons/` and are copied to the site root by the build. The build also adds the tags in `scripts/icons.html` to every page that doesn't set its own icon, so each game shows it too. A game can use its own icon by adding a `<link rel="icon">` to its page. To change the art, edit it in `scripts/make-icons.py` and run `python3 scripts/make-icons.py games icons` (needs Pillow).

## Adding a game

1. Put the game's web build in a public repo, with `index.html` at the root.
2. Add a line to `games.txt`: the folder name, then the repo, for example `fox  npsquared/thinking-fox`.
3. Add a card for it in `index.html` with `href="fox/"`.
4. Push to `main`.

Builds from game engines work too, with one limit: GitHub Pages can't set custom response headers.

- **Godot 4**: export for Web with **Thread Support** turned off (Godot 4.3 and later). Threaded exports need special headers that Pages can't send.
- **Unity**: in Player Settings → Publishing Settings, either turn on **Decompression Fallback** or set **Compression Format** to **Disabled**.
- Files over 100 MB can't go in a normal GitHub repo. Keep builds under that, or use Git LFS.

## One-time setup

1. Cloudflare (which runs DNS for npsquared.online) → **DNS** → **Records** → add a **CNAME** with Name `games` and Target `npsquared.github.io`, with Proxy status **DNS only** (grey cloud). GitHub has to see the request directly to issue the HTTPS certificate.
2. In this repo, **Settings → Pages**: set **Source** to **GitHub Actions**, set **Custom domain** to `games.npsquared.online`, and tick **Enforce HTTPS** once the certificate is ready.
