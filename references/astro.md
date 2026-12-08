# Astro (Latest) + Tailwind CSS v4 Profile

## 1. Official Astro Docs MCP Setup

Reference: `https://docs.astro.build/en/guides/build-with-ai/`
- **Endpoint:** `https://mcp.docs.astro.build/mcp` (Streamable HTTP)

### Exact Config Per AI Tool

- **Antigravity (`~/.gemini/config/mcp_config.json`):**
  ```json
  {
    "mcpServers": {
      "astro-docs": {
        "url": "https://mcp.docs.astro.build/mcp"
      }
    }
  }
  ```
- **Claude Code (`.mcp.json`) & Cursor (`.cursor/mcp.json`):**
  ```json
  {
    "mcpServers": {
      "astro-docs": {
        "type": "http",
        "url": "https://mcp.docs.astro.build/mcp"
      }
    }
  }
  ```
- **Gemini CLI (`.gemini/settings.json`) — MUST use `httpUrl`, not `url`:**
  ```json
  {
    "mcpServers": {
      "astro-docs": {
        "httpUrl": "https://mcp.docs.astro.build/mcp"
      }
    }
  }
  ```
- **OpenCode (`opencode.json`):**
  ```json
  {
    "mcp": {
      "astro-docs": {
        "type": "remote",
        "url": "https://mcp.docs.astro.build/mcp",
        "enabled": true
      }
    }
  }
  ```

## 2. Optional Verification MCP (`@playwright/mcp`)

If selected, add `"playwright"` using `npx @playwright/mcp@latest` (see `nextjs-tailwind.md` for exact per-tool JSON).

## 3. Critical Stack Rules (Prevent Free-LLM Hallucinations)

- **Tailwind CSS v4 in Astro:** Use `@tailwindcss/vite` in `astro.config.mjs` and `@import "tailwindcss";` in CSS — NOT legacy `@astrojs/tailwind`.
- **Zero-JS by Default:** Keep `.astro` components server/static. Only hydrate interactive islands (`client:load`, `client:visible`, `client:idle`) when needed.
- **Content Collections:** Use `src/content.config.ts` (Content Layer API) and query `astro-docs` MCP before guessing APIs.
- **SEO:** Use `@astrojs/sitemap`, `public/robots.txt`, canonical `<link>`, Open Graph tags, `astro:assets` `<Image />`, and JSON-LD schema in the base layout.
- **Security:** Never expose private secrets via `PUBLIC_*` env vars.
