# Core Rules & Shared Setup

## 1. Shared Mandatory Skills (Always Install Latest)

Run non-interactively via `npx skills add`:

```bash
npx skills add heydamir/unslop -y
npx skills add DietrichGebert/ponytail -y
npx skills add multica-ai/andrej-karpathy-skills -y
npx skills add AgriciDaniel/claude-seo -y
```

Target specific agents when requested with `-a <agent>`:
`antigravity`, `claude-code`, `gemini-cli`, `cursor`, `opencode`.

### Graphify (For Growing Codebases)

Install once globally with `uv` (if available), then register in the project:

```bash
uv tool install graphifyy
graphify install --project
```

*(If `uv` is not installed, skip gracefully and remind the user to install `uv` when the codebase grows large.)*

## 2. Secret & `.gitignore` Protection

Ensure `.gitignore` includes at minimum:

```gitignore
.env
.env.*
!.env.example
*.key
*.pem
*.p12
.DS_Store
node_modules/
dist/
.next/
.astro/
```

Never hardcode API keys or paste secrets into `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, or MCP JSON files. For OpenCode or local configs that ever need a token, use `{env:VAR_NAME}` / `${env:VAR_NAME}` placeholders only.

## 3. Google Ranking & Pro Quality Defaults

Every generated `AGENTS.md` enforces:
- **SEO & Metadata:** Unique `<title>`, `<meta name="description">`, canonical URL, Open Graph (`og:image`), Twitter card, `sitemap.xml`, `robots.txt`, and JSON-LD Schema (`SoftwareApplication` / `Article` / `FAQPage`).
- **Structure & Speed:** Exactly one `<h1>` per page, clean `h2/h3` hierarchy, image width/height/alt attributes, minimal client JavaScript, and responsive mobile layout.
- **Design Polish (`unslop`):** No generic purple-blue AI gradients, glow blobs, emoji badge spam, or boxy clutter.
- **Minimal Engineering (`ponytail` + `karpathy-guidelines`):** Smallest working change, no unrequested abstractions, and verify with the project's build command before reporting done.
