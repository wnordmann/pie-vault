# Pie Vault — 25 Pies of 2027

A static, SEO-first, photography-rich baking blog built with **Astro 7** and handcrafted CSS. Every pie lives in its own folder with a single Markdown file and co-located photos—drop a folder in `src/content/pies/`, rebuild, and it goes live everywhere (homepage, 25-wedge progress wheel, tracker ledger, Photo Pantry, RSS feed, and sitemap).

## Quick Start

```bash
npm install
npm run dev       # Start local dev server
npm run check     # TypeScript + Astro diagnostics
npm run build     # Build static site into dist/
npm run preview   # Preview built site locally
```

## Adding a New Pie

Use the scaffold script to create the next numbered folder:

```bash
npm run new-pie -- "04-key-lime-pie"
```

Then:
1. Drop `hero.jpg` (and optional process/slice photos) into `src/content/pies/04-key-lime-pie/`.
2. Edit `index.md` — fill in the story, **feelings scorecard**, **processLog**, and **recipe**.
3. Change `draft: true` to `draft: false`.
4. Commit & push — your host automatically optimizes every photo into WebP/srcset variants and publishes the page.

You can also copy `src/content/pies/_template/` directly (folders starting with `_` are ignored during builds).

## Customizing Your Site

Update your domain, title, author name, and yearly goal in two places:
- `astro.config.mjs` — update `site` to your real domain (used for canonical URLs, sitemap, RSS, and OpenGraph image URLs).
- `src/config/site.ts` — update `title`, `tagline`, `author`, `year`, `goal`, and `description`.
- `public/robots.txt` — update the sitemap URL to match your domain.

## Easy Static Hosting Options

Because `npm run build` outputs pure static HTML/CSS/images into `dist/`, you can host it anywhere for free:
- **Cloudflare Pages**: Connect repo → Build command `npm run build`, output directory `dist`.
- **Netlify**: Included `netlify.toml` auto-configures build command, publish directory, and cache headers.
- **GitHub Pages**: Included `.github/workflows/deploy.yml` auto-deploys on push to `main` (enable Pages → GitHub Actions in repo settings).
- **Vercel**: Auto-detects Astro, zero config needed.

## Features

- **SEO & Structured Data**: Canonical URLs, OpenGraph/Twitter cards, XML sitemap, RSS 2.0 feed, and Schema.org `Recipe`, `BlogPosting`, and `BreadcrumbList` JSON-LD on every pie page.
- **25-Pie Progress Wheel & Tracker**: Custom SVG 25-wedge pie chart color-coded from red (1★) to green (5★) by overall rating, full 25-slot stamp card, seasonal/style breakdowns, and Hall of Crust leaderboard.
- **Overtime Bonus Pies (#26+)**: No hard cap at 25! If you overshoot your goal, `npm run new-pie` keeps numbering upward and pies #26+ automatically unlock golden **Bonus** stamps, an *Overtime Bonus Bakes* ledger section, and clickable golden medallions on an outer overtime ring around the progress wheel.
- **Photo Pantry & Native Lightbox**: Responsive polaroid contact sheet with stage filters and animated native `<dialog>` lightbox with keyboard navigation.
- **Heirloom Bakery CSS**: Automatic light/dark theming via `color-scheme: light dark` and `light-dark()`, crimped pastry borders, rubber stamps, container queries, scroll-driven progress/reveals, cross-document view transitions, and print-friendly recipe cards.
