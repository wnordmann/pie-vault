export const SITE = {
  title: 'Pie Vault',
  tagline: '25 Pies of 2027',
  year: 2027,
  goal: 25,
  author: 'The Baker',
  description:
    'A personal baking almanac tracking 25 handmade pies across 2027 — complete with process timelines, honest tasting notes, tested recipes, and kitchen photography.',
  siteUrl: 'https://wnordmann.github.io/pie-vault/',
} as const;

export const SEASON_LABELS = {
  winter: 'Winter',
  spring: 'Spring',
  summer: 'Summer',
  autumn: 'Autumn',
} as const;

export const CATEGORY_LABELS = {
  fruit: 'Fruit',
  custard: 'Custard',
  nut: 'Nut',
  cream: 'Cream',
  savory: 'Savory',
  galette: 'Galette',
  'hand-pie': 'Hand Pie',
} as const;

export const STAGE_LABELS = {
  hero: 'Finished Pie',
  prep: 'Prep',
  crust: 'Crust',
  filling: 'Filling',
  bake: 'Bake',
  slice: 'Slice',
  vibe: 'Kitchen Vibe',
} as const;

export const BAKE_AGAIN_LABELS = {
  absolutely: 'Would Bake Again',
  'with-tweaks': 'With Tweaks',
  'one-and-done': 'One & Done',
} as const;
