# Project Agent Rules — Astro + Tailwind CSS v4

Package manager: `{{PACKAGE_MANAGER}}` | Dev: `{{DEV_CMD}}` | Verify build: `{{BUILD_CMD}}`
{{UI_KIT_LINE}}

## 1. Non-Negotiable Coding Discipline
- **Minimalism (`ponytail` + `karpathy-guidelines`):** Make the smallest surgical change that solves the request. No unrequested abstractions, extra dependencies, or dead code.
- **Use Astro Docs MCP:** When unsure about Astro APIs, Content Collections, Actions, or Adapters, query the `astro-docs` MCP server instead of guessing from memory.
- **Verify before finishing:** Run `{{BUILD_CMD}}` after edits. Do not report done without observing a passing build.

## 2. Astro (Latest) & Tailwind CSS v4 Rules
- **Tailwind v4 in Astro:** Use `@tailwindcss/vite` in `astro.config.*` and `@import "tailwindcss";` + `@theme { ... }` in CSS. NEVER install legacy `@astrojs/tailwind` or create Tailwind v3 configs.
- **Zero-JS by Default:** Keep pages and components in `.astro`. Only add framework islands (`client:load`, `client:visible`, `client:idle`) when client interactivity is strictly required.
- **Content & Assets:** Use Content Collections (`src/content.config.ts`) for blogs/docs/marketing content and `<Image />` / `<Picture />` from `astro:assets` for optimized images.

## 3. UI Polish & Anti-Slop (`unslop`)
- Avoid AI-slop defaults: generic purple-indigo gradients, glowing blobs, "New ✨" badges, boxy card bloat, and uneven spacing.
- Ensure crisp typography, intentional whitespace, accessible contrast, and clean mobile layout.

## 4. Google Ranking & SEO (`claude-seo`)
- Every page must pass unique `title`, `description`, `canonical` URL, and Open Graph / Twitter tags to the shared base `<Layout>`.
- Configure `@astrojs/sitemap` (`site` in `astro.config.*`), `public/robots.txt`, favicon, and OG image.
- Use one `<h1>` per page with clean `h2`/`h3` hierarchy and JSON-LD structured data (`SoftwareApplication`, `Article`, `FAQPage`) where relevant.

## 5. Security & Secrets
- NEVER hardcode API keys, tokens, or `.env` values in code, logs, or docs.
- NEVER expose server secrets via `PUBLIC_*` environment variables.
