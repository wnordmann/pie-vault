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

## Adding Real Content (Replacing Test Posts)

### 1. Personalize your site info (one-time)
- Edit `src/config/site.ts` — update `title`, `tagline`, `author`, `year`, `goal`, and `description`.
- Edit `src/pages/about.astro` — customize the About page copy in your own voice.
- If you move off GitHub Pages to a custom domain, also update `site` / `base` in `astro.config.mjs` and the sitemap URL in `public/robots.txt`.

### 2. Clear out the 3 sample test folders (when you're ready)

```bash
rm -rf src/content/pies/01-test src/content/pies/02-test src/content/pies/03-test
```

*(Keep `src/content/pies/_template/` — folders starting with `_` are ignored during builds and serve as a handy reference.)*

### 3. Add a real pie

Use the scaffold script to create the next numbered folder (it auto-increments past `#25` into **Bonus Pies** if you overshoot your goal!):

```bash
npm run new-pie -- "01-brown-butter-apple"
```

Then:
1. **Drop your photos** directly into `src/content/pies/01-brown-butter-apple/` (`hero.jpg` plus any optional `slice.jpg`, `process.jpg`, etc.). Any `.jpg`, `.jpeg`, `.png`, or `.webp` is automatically resized and converted to responsive WebP during builds.
2. **Edit `index.md`** — fill in:
   - Basics (`pieNumber`, `title`, `subtitle`, `bakedDate`, `season`, `category`, `summary`)
   - Photos (`heroImage: ./hero.jpg`, `heroAlt`, and optional `gallery` items)
   - Feelings (`overall` **1–5 controls the red-to-green wedge color on the pie chart**, plus `crustFlakiness`, `fillingBalance`, `difficulty`, `mood`, `verdict`, `bakeAgain`, `highlights`, and `lessonsLearned`)
   - Optional `processLog` timeline
   - Full `recipe` (automatically generates Schema.org `Recipe` JSON-LD)
   - Your story in plain Markdown below the second `---`
3. **Publish it** by changing `draft: true` to `draft: false`. (Leaving `draft: true` lets you save works-in-progress without showing them live.)

### 4. Preview & deploy live

```bash
npm run dev       # Preview at http://localhost:4321/pie-vault/
git add .
git commit -m "Add Pie #01: Brown Butter Apple"
git push origin main
```

GitHub Actions automatically builds and publishes to **https://wnordmann.github.io/pie-vault/** in ~30 seconds. (You can also edit or upload pie folders directly in the GitHub web UI without a terminal.)

> **Workspace Skill (`publish-pie`):** This repo includes an Antigravity agent skill at [`.agents/skills/publish-pie/SKILL.md`](.agents/skills/publish-pie/SKILL.md). When you open this repo with Antigravity, you can simply share your pie notes and photos and ask the agent to log or publish the pie—it will follow the schema, optimize/validate the build, and deploy it for you.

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
