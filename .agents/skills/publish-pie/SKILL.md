---
name: publish-pie
description: >-
  Guides the agent through adding, drafting, updating, or publishing pie entries
  in the Pie Vault Astro blog (including clearing sample test posts, placing
  co-located photos, writing schema-valid frontmatter, validating the build, and
  deploying to GitHub Pages). Use this skill whenever the user asks to add a pie,
  log a bake, attach pie photos, replace test entries, edit a pie recipe or
  rating, or publish new content to Pie Vault.
---

# Publish Pie Workflow

Follow these steps whenever adding or updating entries in `src/content/pies/`.

## 1. Clearing Sample Test Posts (If Requested)

Remove only the sample test folders—keep `_template/` intact (Astro ignores folders starting with `_`):

```bash
rm -rf src/content/pies/01-test src/content/pies/02-test src/content/pies/03-test
```

For one-time site personalization, point the user to `src/config/site.ts` (`title`, `tagline`, `author`, `year`, `goal`, `description`) and `src/pages/about.astro`.

## 2. Gather Entry Details

Before writing `index.md`, make sure you have (or ask concisely for) the essentials:
- **Title** & optional subtitle
- **Baked date** (`YYYY-MM-DD`)
- **Photos** (at least one hero photo; any `.jpg`, `.jpeg`, `.png`, or `.webp` works)
- **Feelings**: `overall` rating (`1`–`5`, drives the red-to-green progress wheel color), `crustFlakiness` (`1`–`5`), `fillingBalance` (`1`–`5`), `difficulty` (`1`–`5`), short `mood`, honest `verdict`, and `bakeAgain` stamp
- **Recipe**: yield, times, oven temp, pan size, grouped ingredients, instructions, and optional baker notes
- **Story** (Markdown prose) & optional timestamped `processLog`

Do not fabricate real tasting opinions or bake photos—ask the user if key facts are missing.

## 3. Scaffold the Folder & Place Photos

Run the helper script with a lowercase hyphenated slug (prefix with the zero-padded number):

```bash
npm run new-pie -- "01-brown-butter-apple"
```

- `scripts/new-pie.mjs` auto-assigns the next sequential `pieNumber` (and never caps at 25: Pie `#26+` automatically prints a **BONUS** notice and unlocks Overtime UI).
- Copy or save the user's photo(s) directly inside `src/content/pies/<slug>/` (e.g., `hero.jpg`, `slice.jpg`, `process.jpg`).
- Reference images relatively in frontmatter (`./hero.jpg`, `./slice.jpg`). Astro optimizes all of them into responsive `.webp` files at build time.

## 4. Frontmatter Reference (`src/content.config.ts`)

Use exact valid values so Zod validation succeeds:

- **`pieNumber`**: integer `>= 1` (uncapped; `#26+` renders as golden **Overtime Bonus** pies with outer medallions on the wheel)
- **`title`**: non-empty string
- **`subtitle`**: optional string
- **`bakedDate`**: `YYYY-MM-DD`
- **`season`**: `'winter' | 'spring' | 'summer' | 'autumn'`
- **`category`**: `'fruit' | 'custard' | 'nut' | 'cream' | 'savory' | 'galette' | 'hand-pie'`
- **`draft`**: `true` (hidden work-in-progress) or `false` (published live)
- **`summary`**: concise SEO meta description (1 sentence)
- **`heroImage`**: relative path to main photo (e.g., `./hero.jpg`)
- **`heroAlt`**: descriptive alt text for accessibility and SEO
- **`gallery`**: optional array of `{ image: './file.jpg', alt: '...', caption?: '...', stage?: 'prep' | 'crust' | 'filling' | 'bake' | 'slice' | 'vibe' }`
- **`feelings`**:
  - `overall`: number `1`–`5` (**controls red-to-green wedge color on the pie wheel**)
  - `crustFlakiness`, `fillingBalance`, `difficulty`: numbers `1`–`5`
  - `mood`, `verdict`: non-empty strings
  - `bakeAgain`: `'absolutely' | 'with-tweaks' | 'one-and-done'`
  - `highlights`, `lessonsLearned`: optional string arrays
- **`processLog`**: optional array of `{ time, step, note }`
- **`recipe`**:
  - Required strings: `yield`, `prepTime`, `bakeTime`, `totalTime`, `ovenTemp`, `panSize`
  - Optional strings: `chillTime`, plus ISO-8601 durations `prepTimeIso`, `cookTimeIso`, `totalTimeIso` (e.g., `PT45M`) for Google `Recipe` JSON-LD
  - `ingredients`: non-empty array of `{ group, items: [...] }`
  - `instructions`: non-empty array of `{ title?, text }`
  - `bakerNotes`: optional string array
- **`tags`**: optional string array

Write the narrative body below the closing `---` in plain Markdown.

## 5. Validate

Always run type-checking and a full production static build before declaring done:

```bash
npm run check && npm run build
```

Confirm exit code `0`, zero errors/warnings, and that `dist/pies/<slug>/index.html` is generated when `draft: false` (and omitted when `draft: true`).

## 6. Preview or Deploy

- **Local preview:** `npm run dev` → open `http://localhost:4321/pie-vault/`
- **Deploy live:** Stage only the intended changes, commit, and push to `main`:

```bash
git add src/content/pies/<slug>
git commit -m "Add Pie #XX: <Title>"
git push origin main
```

GitHub Actions (`.github/workflows/deploy.yml`) automatically rebuilds and publishes to `https://wnordmann.github.io/pie-vault/`. Confirm the workflow run succeeds with `gh run list --repo wnordmann/pie-vault --limit 1`.
