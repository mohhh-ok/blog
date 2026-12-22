import rss from "@astrojs/rss";
import { SITE_DESCRIPTION, SITE_TITLE } from "../consts";
import { PATHS } from "../paths";
import { getSortedPosts } from "../posts";

export async function GET(context: { site?: URL }) {
  const posts = await getSortedPosts();

  return rss({
    title: SITE_TITLE,
    description: SITE_DESCRIPTION,
    site: context.site ?? "https://mohhh-ok.github.io",
    items: posts.map((post) => ({
      title: post.data.title,
      description: post.data.description,
      pubDate: post.data.pubDate,
      link: PATHS.posts.post(post.id),
      categories: post.data.categories,
    })),
  });
}
