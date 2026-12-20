import rss from '@astrojs/rss';
import type { APIContext } from 'astro';
import { SITE } from '../config/site';
import { formatPieNumber, getPieUrl, getPublishedPies } from '../utils/pies';

export async function GET(context: APIContext) {
  const pies = await getPublishedPies();
  return rss({
    title: `${SITE.title} — ${SITE.tagline}`,
    description: SITE.description,
    site: context.site ?? SITE.siteUrl,
    items: [...pies].reverse().map((pie) => ({
      title: `${formatPieNumber(pie.data.pieNumber)} ${pie.data.title}`,
      pubDate: pie.data.bakedDate,
      description: `${pie.data.summary} (${pie.data.feelings.overall}/5 — ${pie.data.feelings.mood})`,
      link: getPieUrl(pie),
    })),
    customData: '<language>en-us</language>',
  });
}
