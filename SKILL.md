---
name: vibe-init
description: >-
  Bootstrap a Next.js (latest + Tailwind CSS v4) or Astro web app with
  professional UI/UX, Google SEO, clean-code skills, generated AGENTS.md /
  CLAUDE.md / GEMINI.md instructions, and stack-specific MCP configs across
  Antigravity, Claude Code, Gemini CLI, Cursor, Grok, and OpenCode.
  Use when starting a new web project, pasting the vibe-init skill/repo link,
  or setting up project rules, skills, and MCPs.
---

# vibe-init

Bootstrap a production-ready **Next.js (latest + Tailwind CSS v4)** or **Astro**
web app designed to look hand-crafted, ship fast, and rank on Google — across
both flagship AIs and budget/free models.

## Step 1: Ask 4 Quick Questions

Ask the user these 4 questions first (wait for answers before running changes).
**Do NOT ask about database, auth, or payments.**

1. **Stack (Required):** `Next.js` (latest + Tailwind CSS v4) or `Astro`?
2. **AI Tools used in this project (Required, multi-select):**
   - Priority 1: `Antigravity`, `Claude Code`, `Gemini CLI`, `Cursor`, `Grok / Web Chat`
   - Priority 2 (Free / Budget via OpenRouter / OpenCode): `OpenCode` (DeepSeek, NVIDIA NIM, free LLMs)
3. **Design / UI Kit (Optional):** e.g., `shadcn/ui`, `daisyUI`, or `none` (skip for pure Tailwind CSS).
4. **Optional Verification MCPs (Optional):**
   - `next-devtools-mcp` (Next.js only — live build/route diagnostics)
   - `@playwright/mcp` (browser layout & console verification)

## Step 2: Check Execution Mode

### Mode A: Terminal / IDE Agent (Antigravity, Claude Code, Gemini CLI, Cursor, OpenCode)

Run [scripts/install.sh](./scripts/install.sh) from the project root with the
user's choices (if `package.json` is missing, it automatically scaffolds a
fresh Next.js + Tailwind v4 or Astro project; if `package.json` already exists,
it skips scaffolding). For example:

```bash
bash <skill-dir>/scripts/install.sh \
  --stack nextjs \
  --tools antigravity,claude,gemini,cursor,opencode \
  --ui shadcn \
  --next-devtools \
  --playwright
```

*(Omit optional flags `--ui`, `--next-devtools`, or `--playwright` if skipped.
Use `--stack astro` for Astro projects.)*

If you only received this `SKILL.md` via a pasted GitHub link (no local
`scripts/` directory yet):
1. Install `vibe-init` first via `npx skills add sharmaneekhil/vibe-init --skill vibe-init -y` (or clone it temporarily), then run `install.sh`, **OR**
2. Follow the manual setup steps in:
   - [references/core-rules.md](./references/core-rules.md) (shared skills, `.gitignore`, SEO/security rules)
   - [references/nextjs-tailwind.md](./references/nextjs-tailwind.md) (when stack = Next.js)
   - [references/astro.md](./references/astro.md) (when stack = Astro)

### Mode B: Grok / Browser Web Chat (No Terminal or File Access)

If you cannot run shell commands or write files:
1. Read the relevant reference file ([references/nextjs-tailwind.md](./references/nextjs-tailwind.md) or [references/astro.md](./references/astro.md)) and [references/core-rules.md](./references/core-rules.md).
2. Output:
   - One copy-paste terminal command to install the latest skills via `npx skills add`
   - The exact `AGENTS.md` (and `CLAUDE.md` / `GEMINI.md` if selected) contents to save at the project root
   - The exact MCP JSON snippet for the selected AI tool(s) (never include real API keys)

## Step 3: Verify & Report

After running `install.sh` (or manual setup), verify:
1. `.gitignore` ignores `.env`, `.env.*`, `*.key`, `*.pem`, and build outputs.
2. `AGENTS.md` exists at the project root with the detected package manager (`bun`, `pnpm`, `yarn`, or `npm`) and optional UI kit note.
3. Selected MCP config files (`.mcp.json`, `.gemini/settings.json`, `.cursor/mcp.json`, `opencode.json`) are valid JSON and contain **zero hardcoded secrets**.
4. For **Antigravity**, note whether `~/.gemini/config/mcp_config.json` needs the Astro Docs (`https://mcp.docs.astro.build/mcp`) or Next.js/Playwright MCP entry added globally if not already enabled.
5. Report what was installed, what files were created/updated, and remind the user of the exact command to start coding (`<pm> run dev`).
