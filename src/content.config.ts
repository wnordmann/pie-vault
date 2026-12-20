import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

const pies = defineCollection({
  loader: glob({
    pattern: ['**/*.md', '!**/_*', '!**/_*/**'],
    base: './src/content/pies',
  }),
  schema: ({ image }) =>
    z.object({
      pieNumber: z.number().int().min(1).max(25),
      title: z.string().min(1),
      subtitle: z.string().optional(),
      bakedDate: z.coerce.date(),
      season: z.enum(['winter', 'spring', 'summer', 'autumn']),
      category: z.enum([
        'fruit',
        'custard',
        'nut',
        'cream',
        'savory',
        'galette',
        'hand-pie',
      ]),
      draft: z.boolean().default(false),
      summary: z.string().min(1),
      heroImage: image(),
      heroAlt: z.string().min(1),
      gallery: z
        .array(
          z.object({
            image: image(),
            alt: z.string().min(1),
            caption: z.string().optional(),
            stage: z
              .enum(['prep', 'crust', 'filling', 'bake', 'slice', 'vibe'])
              .optional(),
          }),
        )
        .default([]),
      feelings: z.object({
        overall: z.number().min(1).max(5),
        crustFlakiness: z.number().min(1).max(5),
        fillingBalance: z.number().min(1).max(5),
        difficulty: z.number().min(1).max(5),
        mood: z.string().min(1),
        verdict: z.string().min(1),
        bakeAgain: z.enum(['absolutely', 'with-tweaks', 'one-and-done']),
        highlights: z.array(z.string()).default([]),
        lessonsLearned: z.array(z.string()).default([]),
      }),
      processLog: z
        .array(
          z.object({
            time: z.string().min(1),
            step: z.string().min(1),
            note: z.string().min(1),
          }),
        )
        .default([]),
      recipe: z.object({
        yield: z.string().min(1),
        prepTime: z.string().min(1),
        bakeTime: z.string().min(1),
        chillTime: z.string().optional(),
        totalTime: z.string().min(1),
        ovenTemp: z.string().min(1),
        panSize: z.string().min(1),
        prepTimeIso: z.string().optional(),
        cookTimeIso: z.string().optional(),
        totalTimeIso: z.string().optional(),
        ingredients: z
          .array(
            z.object({
              group: z.string().min(1),
              items: z.array(z.string().min(1)).min(1),
            }),
          )
          .min(1),
        instructions: z
          .array(
            z.object({
              title: z.string().optional(),
              text: z.string().min(1),
            }),
          )
          .min(1),
        bakerNotes: z.array(z.string()).default([]),
      }),
      tags: z.array(z.string()).default([]),
    }),
});

export const collections = { pies };
