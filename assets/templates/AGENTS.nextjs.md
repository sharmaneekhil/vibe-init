# Project Agent Rules — Next.js + Tailwind CSS v4

Package manager: `{{PACKAGE_MANAGER}}` | Dev: `{{DEV_CMD}}` | Verify build: `{{BUILD_CMD}}`
{{UI_KIT_LINE}}

## 1. Non-Negotiable Coding Discipline
- **Minimalism (`ponytail` + `karpathy-guidelines`):** Make the smallest surgical change that solves the request. No unrequested abstractions, wrapper layers, or dead code.
- **State assumptions:** If requirements are ambiguous, clarify before guessing.
- **Verify before finishing:** Run `{{BUILD_CMD}}` (and lint/typecheck if configured) after edits. Do not claim success without observing a passing build.

## 2. Next.js (Latest) & Tailwind CSS v4 Rules
- **Tailwind v4 is CSS-first:** Configure theme tokens in CSS using `@import "tailwindcss";` and `@theme { ... }`. NEVER create `tailwind.config.js` or use `@tailwind base;` / `@tailwind utilities;`.
- **App Router & Server First:** Default to React Server Components. Add `'use client'` only to small leaf components that truly need browser state/events.
- **Performance (`vercel-react-best-practices`):** Avoid client-side fetch waterfalls; use `next/image` with explicit dimensions/fill and `next/font` for web fonts.
- **Diagnostics:** If `next-devtools` MCP is enabled, inspect live dev server errors/routes via MCP instead of guessing.

## 3. UI Polish & Anti-Slop (`unslop`)
- Avoid AI-slop defaults: generic purple-indigo gradients, glowing blobs, "New ✨" badges, cluttered card grids, and inconsistent spacing.
- Follow `web-design-guidelines`: visible focus states, semantic buttons/links, accessible contrast, and clean mobile responsiveness.

## 4. Google Ranking & SEO (`claude-seo`)
- Every public route must define unique `title`, `description`, `alternates.canonical`, and Open Graph / Twitter metadata via Next.js Metadata API (`export const metadata` or `generateMetadata`).
- Maintain `app/sitemap.ts` and `app/robots.ts`, plus `favicon` and `opengraph-image`.
- Use one `<h1>` per page with logical `h2`/`h3` hierarchy and JSON-LD structured data (`SoftwareApplication`, `Article`, `FAQPage`) where relevant.

## 5. Security & Secrets
- NEVER hardcode API keys, tokens, or `.env` values in code, logs, or docs.
- NEVER expose server secrets with `NEXT_PUBLIC_*`. Validate and authorize all inputs inside Route Handlers and Server Actions.
