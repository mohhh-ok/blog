import { getCollection } from "astro:content";
import { PATHS } from "../paths";
import { showEntry } from "../utils";

export async function GET(context: any) {
  const posts = await getCollection("blog", showEntry);
  return new Response(posts.map((post) => new URL(PATHS.posts.post(encodeURIComponent(post.id)), context.site).href).join("\n"));
}
