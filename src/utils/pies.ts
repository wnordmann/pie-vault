import { getCollection, type CollectionEntry } from 'astro:content';
import { SITE } from '../config/site';

export type PieEntry = CollectionEntry<'pies'>;

export async function getPublishedPies(): Promise<PieEntry[]> {
  const entries = await getCollection('pies', ({ data }) => !data.draft);
  return entries.sort((a, b) => a.data.pieNumber - b.data.pieNumber);
}

export function formatPieNumber(num: number): string {
  return `#${String(num).padStart(2, '0')}`;
}

export function isBonusPie(pieNumber: number): boolean {
  return pieNumber > SITE.goal;
}

const BASE = import.meta.env.BASE_URL.endsWith('/')
  ? import.meta.env.BASE_URL
  : `${import.meta.env.BASE_URL}/`;

export function withBase(path: string): string {
  return `${BASE}${path.replace(/^\/+/, '')}`;
}

export function getPieUrl(pie: PieEntry): string {
  return withBase(`/pies/${pie.id}/`);
}

export function formatBakedDate(date: Date): string {
  return new Intl.DateTimeFormat('en-US', {
    month: 'long',
    day: 'numeric',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(date);
}

export function formatShortDate(date: Date): string {
  return new Intl.DateTimeFormat('en-US', {
    month: 'short',
    day: 'numeric',
    timeZone: 'UTC',
  }).format(date);
}

export function renderStars(score: number): string {
  const rounded = Math.round(score);
  return '★'.repeat(Math.max(0, Math.min(5, rounded))) + '☆'.repeat(Math.max(0, 5 - rounded));
}

export function getRatingColor(rating: number): string {
  const clamped = Math.max(1, Math.min(5, rating));
  const lo = Math.floor(clamped);
  const hi = Math.ceil(clamped);
  const t = clamped - lo;
  if (lo === hi || t < 0.01) {
    return `var(--rating-${lo})`;
  }
  const hiPct = Math.round(t * 100);
  const loPct = 100 - hiPct;
  return `color-mix(in oklch, var(--rating-${lo}) ${loPct}%, var(--rating-${hi}) ${hiPct}%)`;
}

export interface PieStats {
  bakedCount: number;
  remaining: number;
  bonusCount: number;
  goalMet: boolean;
  percentComplete: number;
  avgOverall: number;
  avgCrust: number;
  avgFilling: number;
  avgDifficulty: number;
  seasons: Record<'winter' | 'spring' | 'summer' | 'autumn', number>;
  categories: Record<string, number>;
  bakeAgain: Record<'absolutely' | 'with-tweaks' | 'one-and-done', number>;
  totalPhotos: number;
}

export function computePieStats(pies: PieEntry[]): PieStats {
  const bakedCount = pies.length;
  const remaining = Math.max(0, SITE.goal - bakedCount);
  const bonusCount = Math.max(0, bakedCount - SITE.goal);
  const goalMet = bakedCount >= SITE.goal;
  const percentComplete = Math.round((bakedCount / SITE.goal) * 100);

  const avg = (selector: (pie: PieEntry) => number) => {
    if (bakedCount === 0) return 0;
    const sum = pies.reduce((acc, pie) => acc + selector(pie), 0);
    return Math.round((sum / bakedCount) * 10) / 10;
  };

  const seasons = { winter: 0, spring: 0, summer: 0, autumn: 0 };
  const categories: Record<string, number> = {};
  const bakeAgain = { absolutely: 0, 'with-tweaks': 0, 'one-and-done': 0 };
  let totalPhotos = 0;

  for (const pie of pies) {
    seasons[pie.data.season] += 1;
    categories[pie.data.category] = (categories[pie.data.category] ?? 0) + 1;
    bakeAgain[pie.data.feelings.bakeAgain] += 1;
    totalPhotos += 1 + pie.data.gallery.length;
  }

  return {
    bakedCount,
    remaining,
    bonusCount,
    goalMet,
    percentComplete,
    avgOverall: avg((p) => p.data.feelings.overall),
    avgCrust: avg((p) => p.data.feelings.crustFlakiness),
    avgFilling: avg((p) => p.data.feelings.fillingBalance),
    avgDifficulty: avg((p) => p.data.feelings.difficulty),
    seasons,
    categories,
    bakeAgain,
    totalPhotos,
  };
}
