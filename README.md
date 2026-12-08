# vibe-init

One skill to set up **Next.js (latest + Tailwind v4)** or **Astro** projects so they look professional, ship fast, and rank on Google — across **Antigravity, Claude Code, Gemini CLI, Cursor, Grok, and OpenCode** (DeepSeek, NVIDIA, free LLMs).

---

## How to Use (Project-Based)

### Option 1: Paste the GitHub Link in Any New Project

Copy and paste this into your AI tool when you start a new web app:

> Use `https://github.com/sharmaneekhil/vibe-init` (`SKILL.md`) to set up this project.

### Option 2: Install Into Your Project via Terminal

Run this inside your project folder:

```bash
npx skills add sharmaneekhil/vibe-init
```

---

## How It Works

When you run `vibe-init`, it asks you **4 quick questions**:

1. **Stack:** `Next.js` (latest + Tailwind CSS v4) or `Astro`
2. **AI Tools:** Antigravity, Claude Code, Gemini CLI, Cursor, Grok, OpenCode
3. **UI Kit (optional):** e.g. `shadcn/ui`, `daisyUI`, or skip
4. **Extra Checks (optional):** `next-devtools-mcp` (Next.js) and/or `@playwright/mcp`

Then it automatically sets up:

- **Fresh Project (if no `package.json`):** Scaffolds a new **Next.js (latest + Tailwind v4)** or **Astro** app automatically so `npm run dev` works right away (skips if `package.json` already exists).
- **Latest Skills (`npx skills add`):**
  - `heydamir/unslop` — clean, custom-looking UI (no generic AI slop)
  - `DietrichGebert/ponytail` — simple, clean code without over-engineering
  - `multica-ai/andrej-karpathy-skills` — careful edits and real build checks
  - `AgriciDaniel/claude-seo` — technical SEO, Schema, and Google ranking
  - `Graphify-Labs/graphify` — codebase map for larger projects (if `uv` is installed)
  - `vercel-react-best-practices` + `web-design-guidelines` (for Next.js)
- **AI Instructions:** Creates `AGENTS.md`, `CLAUDE.md`, and `GEMINI.md` tuned for your stack and package manager (`bun`, `pnpm`, `yarn`, or `npm`).
- **MCP Servers:**
  - **Astro:** Official Astro Docs MCP (`https://mcp.docs.astro.build/mcp`)
  - **Next.js (optional):** `next-devtools-mcp`
  - **Browser Check (optional):** `@playwright/mcp`
- **Secret Safety:** Updates `.gitignore` to block `.env*`, `*.key`, and `*.pem`. No API keys are ever stored in this repo.
