import { CATEGORIES } from "@/categories";
import { glob } from "astro/loaders";
import { defineCollection, z } from "astro:content";

// 日本語あいうえおアイウエオ
// 全角スペース =>

// pubDate は "YYYY-MM-DD" が UTC の 0 時として入る。CI は UTC で動くので、今日は日本時間の日付で比べる
const isFutureDate = (date: Date) =>
  date.toISOString().slice(0, 10) >
  new Date().toLocaleDateString("sv-SE", { timeZone: "Asia/Tokyo" });

const blog = defineCollection({
  loader: glob({ base: "./src/content/posts", pattern: "**/*.{md,mdx}" }),
  schema: ({ image }) =>
    z.object({
      title: z.string(),
      description: z.string().optional(),
      pubDate: z.coerce.date(),
      draft: z.boolean().optional().default(false),
      categories: z.array(z.enum(CATEGORIES)).optional(),
      updatedDate: z.coerce.date().optional(),
      heroImage: image().optional(),
      lang: z.string().optional().default("ja"),
    })
    .refine((post) => post.draft || !isFutureDate(post.pubDate), {
      message:
        "公開する記事の pubDate が未来の日付です。公開する日に直してください（AGENTS.md「frontmatter」）",
      path: ["pubDate"],
    }),
});

const works = defineCollection({
  loader: glob({ base: "./src/content/works", pattern: "**/*.{md,mdx}" }),
  schema: ({ image }) =>
    z.object({
      title: z.string(),
      draft: z.boolean().optional().default(false),
      personal: z.boolean().optional().default(false),
      summary: z.string().optional(),
      // ホームの「作ったもの」に載せる作品と並び順（小さい順）。付けない作品は載せない
      featured: z.number().optional(),
      startDate: z.coerce.date().optional(),
      endDate: z.coerce.date().optional(),
      aboutYear: z.coerce.number().optional(),
      techs: z.array(z.string()).optional(),
      updatedDate: z.coerce.date().optional(),
      heroImage: image().optional(),
    }),
});

export const collections = { blog, works };
