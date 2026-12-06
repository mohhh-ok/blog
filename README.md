# Astro Starter Kit: Blog

```sh
pnpm create astro@latest -- --template blog
```

> 🧑‍🚀 **Seasoned astronaut?** Delete this file. Have fun!

Features:

- ✅ Minimal styling (make it your own!)
- ✅ 100/100 Lighthouse performance
- ✅ SEO-friendly with canonical URLs and OpenGraph data
- ✅ Sitemap support
- ✅ RSS Feed support
- ✅ Markdown & MDX support

## 🚀 Project Structure

Inside of your Astro project, you'll see the following folders and files:

```text
├── public/
├── src/
│   ├── components/
│   ├── content/
│   ├── layouts/
│   └── pages/
├── astro.config.mjs
├── README.md
├── package.json
└── tsconfig.json
```

Astro looks for `.astro` or `.md` files in the `src/pages/` directory. Each page is exposed as a route based on its file name.

There's nothing special about `src/components/`, but that's where we like to put any Astro/React/Vue/Svelte/Preact components.

The `src/content/` directory contains "collections" of related Markdown and MDX documents. Use `getCollection()` to retrieve posts from `src/content/blog/`, and type-check your frontmatter using an optional schema. See [Astro's Content Collections docs](https://docs.astro.build/en/guides/content-collections/) to learn more.

Any static assets, like images, can be placed in the `public/` directory.

## 🧞 Commands

All commands are run from the root of the project, from a terminal:

| Command                   | Action                                              |
| :------------------------ | :-------------------------------------------------- |
| `bun install`             | Installs dependencies                               |
| `bun run dev`             | Starts local dev server at `blog.localhost:4351`    |
| `bun run build`           | Build your production site to `./dist/`             |
| `bun run preview`         | Preview your build locally at `blog.localhost:4351` |
| `bun run check`           | Type-check with `astro check`                       |
| `bun run zenn:preview`    | Preview Zenn articles at `blog.localhost:4352`      |
| `bun run zenn:new`        | Create a new Zenn article                           |
| `bun run astro ...`       | Run CLI commands like `astro add`                   |
| `bun run astro -- --help` | Get help using the Astro CLI                        |

## 🔐 Secret scanning

[gitleaks](https://github.com/gitleaks/gitleaks) checks for secrets in two places:

- Before each commit: `bun install` sets up a [lefthook](https://github.com/evilmartians/lefthook) pre-commit hook that runs `gitleaks git --staged` on the staged changes. Install gitleaks first (`brew install gitleaks`); without it the hook stops the commit.
- In CI: `.github/workflows/gitleaks.yml` scans the full history on every push and pull request.

Known false positives go in `.gitleaksignore` (by fingerprint).

## 👀 Want to learn more?

Check out [our documentation](https://docs.astro.build) or jump into our [Discord server](https://astro.build/chat).

## Credit

This theme is based off of the lovely [Bear Blog](https://github.com/HermanMartinus/bearblog/).
