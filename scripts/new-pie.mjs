#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';

const piesDir = path.resolve(process.cwd(), 'src/content/pies');
const rawArg = process.argv[2];

if (!rawArg) {
  console.error('Usage: npm run new-pie -- "04-key-lime-pie"');
  process.exit(1);
}

const slug = rawArg
  .toLowerCase()
  .trim()
  .replace(/[^a-z0-9-]+/g, '-')
  .replace(/^-+|-+$/g, '');

if (!slug) {
  console.error('Please provide a valid folder slug.');
  process.exit(1);
}

fs.mkdirSync(piesDir, { recursive: true });

// Determine next pieNumber by inspecting existing frontmatter
let maxNum = 0;
for (const entry of fs.readdirSync(piesDir, { withFileTypes: true })) {
  if (!entry.isDirectory() || entry.name.startsWith('_')) continue;
  const mdPath = path.join(piesDir, entry.name, 'index.md');
  if (!fs.existsSync(mdPath)) continue;
  const content = fs.readFileSync(mdPath, 'utf8');
  const match = content.match(/^pieNumber:\s*(\d+)/m);
  if (match) {
    maxNum = Math.max(maxNum, Number.parseInt(match[1], 10));
  }
}

const nextNum = maxNum + 1;
const isBonus = nextNum > 25;
const targetDir = path.join(piesDir, slug);
const targetFile = path.join(targetDir, 'index.md');

if (fs.existsSync(targetFile)) {
  console.error(`Entry already exists at ${targetFile}`);
  process.exit(1);
}

const today = new Date().toISOString().slice(0, 10);
const month = new Date().getUTCMonth() + 1;
const season =
  month <= 2 || month === 12
    ? 'winter'
    : month <= 5
      ? 'spring'
      : month <= 8
        ? 'summer'
        : 'autumn';

const titleFromSlug = slug
  .replace(/^\d+-/, '')
  .split('-')
  .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
  .join(' ');

const template = `---
pieNumber: ${nextNum}
title: ${titleFromSlug}
subtitle: Short evocative descriptor
bakedDate: ${today}
season: ${season}
category: fruit
draft: true
summary: One crisp SEO-friendly sentence describing this pie and what made it memorable.
heroImage: ./hero.jpg
heroAlt: Descriptive alt text for the main finished pie photograph.
gallery: []
#  - image: ./slice.jpg
#    alt: Close-up slice photo description.
#    caption: Optional caption under the polaroid.
#    stage: slice
feelings:
  overall: 4.5
  crustFlakiness: 4.5
  fillingBalance: 4.5
  difficulty: 3
  mood: Kitchen Vibe Here
  verdict: Your honest headline takeaway about how this pie tasted and felt.
  bakeAgain: absolutely
  highlights:
    - What worked brilliantly.
  lessonsLearned:
    - What to tweak next time.
processLog:
  - time: "10:00 AM"
    step: Mix dough
    note: Quick note about butter temperature and hydration.
recipe:
  yield: "1 nine-inch pie (8 slices)"
  prepTime: "45 min"
  bakeTime: "50 min"
  chillTime: "2 hr"
  totalTime: "3 hr 35 min"
  ovenTemp: "400°F"
  panSize: "9-inch stoneware"
  prepTimeIso: "PT45M"
  cookTimeIso: "PT50M"
  totalTimeIso: "PT215M"
  ingredients:
    - group: "Crust"
      items:
        - "160 g (1¼ cups) all-purpose flour"
        - "113 g (1 stick) cold unsalted butter, cubed"
    - group: "Filling"
      items:
        - "Add filling ingredients here"
  instructions:
    - title: "Prepare the shell"
      text: "Describe your crust steps."
    - title: "Bake and cool"
      text: "Describe baking temp, visual cues, and resting time."
  bakerNotes:
    - "Optional note for future-you."
tags:
  - ${season}
---

Write the story of Pie #${String(nextNum).padStart(2, '0')} here in plain Markdown!
`;

fs.mkdirSync(targetDir, { recursive: true });
fs.writeFileSync(targetFile, template, 'utf8');

console.log(
  isBonus
    ? `Created BONUS Pie #${nextNum} scaffold (overtime!) at: src/content/pies/${slug}/index.md`
    : `Created Pie #${nextNum} scaffold at: src/content/pies/${slug}/index.md`,
);
console.log(`Next steps:`);
console.log(`  1. Drop hero.jpg (and any extra photos) into src/content/pies/${slug}/`);
console.log(`  2. Fill in the recipe, feelings, and story in index.md`);
console.log(`  3. Set draft: false when ready to publish`);
