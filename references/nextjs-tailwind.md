# Next.js (Latest) + Tailwind CSS v4 Profile

## 1. Extra Skills (Install Latest)

```bash
npx skills add vercel-labs/agent-skills --skill vercel-react-best-practices -y
npx skills add vercel-labs/agent-skills --skill web-design-guidelines -y
```

## 2. Optional Verification MCPs

### `next-devtools-mcp` (Next.js 16+ live diagnostics via `/_next/mcp`)

- **Claude Code (`.mcp.json`) / Cursor (`.cursor/mcp.json`) / Antigravity (`~/.gemini/config/mcp_config.json`):**
  ```json
  {
    "mcpServers": {
      "next-devtools": {
        "command": "npx",
        "args": ["-y", "next-devtools-mcp@latest"]
      }
    }
  }
  ```
- **Gemini CLI (`.gemini/settings.json`):** `gemini mcp add next-devtools npx -y next-devtools-mcp@latest`
- **OpenCode (`opencode.json`):**
  ```json
  {
    "mcp": {
      "next-devtools": {
        "type": "local",
        "command": ["npx", "-y", "next-devtools-mcp@latest"],
        "enabled": true
      }
    }
  }
  ```

### `@playwright/mcp` (Optional Browser Verification)

Same structure as above with:
- `"command": "npx"`, `"args": ["@playwright/mcp@latest"]`
- OpenCode: `"type": "local"`, `"command": ["npx", "@playwright/mcp@latest"]`, `"enabled": true`

## 3. Critical Stack Rules (Prevent Free-LLM Hallucinations)

- **Tailwind CSS v4 (CSS-first):** Use `@import "tailwindcss";` and `@theme { ... }` in `globals.css`. Do NOT create `tailwind.config.js` or use `@tailwind base;` / `@tailwind utilities;`.
- **Next.js App Router:** Server Components by default; add `'use client'` only on leaf interactive components.
- **SEO:** Use Next.js Metadata API (`export const metadata` / `generateMetadata`), `app/sitemap.ts`, `app/robots.ts`, `opengraph-image`, and JSON-LD `<script type="application/ld+json">`.
- **Security:** Never expose private keys via `NEXT_PUBLIC_*`. Validate all inputs in Route Handlers and Server Actions.
