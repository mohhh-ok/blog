import { getCollection } from "astro:content";
import { showEntry } from "../utils";

export async function GET(context: any) {
  const posts = await getCollection("blog", showEntry);
  return new Response(posts.map((post) => `${context.site}blog/posts/${encodeURIComponent(post.id)}/`).join("\n"));
}
