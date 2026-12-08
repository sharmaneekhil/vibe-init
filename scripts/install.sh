#!/usr/bin/env bash
set -euo pipefail

# vibe-init installer: installs latest skills, generates AGENTS/CLAUDE/GEMINI docs,
# protects secrets via .gitignore, and safely merges MCP configs per AI tool.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_DIR="$SKILL_ROOT/assets/templates"
TARGET_DIR="${PWD}"

STACK=""
TOOLS="antigravity,claude,gemini,cursor,opencode"
UI_KIT="none"
ENABLE_NEXT_DEVTOOLS=false
ENABLE_PLAYWRIGHT=false
SKIP_SKILLS=false
SKIP_SCAFFOLD=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: install.sh --stack <nextjs|astro> [options]

Options:
  --stack <nextjs|astro>   Target framework stack (required)
  --tools <list>           Comma-separated AI tools:
                           antigravity,claude,gemini,cursor,opencode,grok
  --ui <name>              Optional UI kit (e.g. shadcn, daisyui, none)
  --next-devtools          Add next-devtools-mcp (Next.js only)
  --playwright             Add @playwright/mcp browser verification server
  --skip-skills            Skip running npx skills add / uv graphify install
  --skip-scaffold          Skip auto-scaffolding when package.json is missing
  --dry-run                Print planned actions without writing files
  -h, --help               Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --stack)
      STACK="${2:-}"
      shift 2
      ;;
    --tools)
      TOOLS="${2:-}"
      shift 2
      ;;
    --ui)
      UI_KIT="${2:-none}"
      shift 2
      ;;
    --next-devtools)
      ENABLE_NEXT_DEVTOOLS=true
      shift
      ;;
    --playwright)
      ENABLE_PLAYWRIGHT=true
      shift
      ;;
    --skip-skills)
      SKIP_SKILLS=true
      shift
      ;;
    --skip-scaffold)
      SKIP_SCAFFOLD=true
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ "$STACK" != "nextjs" && "$STACK" != "astro" ]]; then
  echo "Error: --stack must be 'nextjs' or 'astro'." >&2
  usage
  exit 1
fi

has_tool() {
  local needle="$1"
  [[ ",${TOOLS}," == *",${needle},"* ]]
}

detect_pm() {
  if [[ -f "$TARGET_DIR/bun.lock" || -f "$TARGET_DIR/bun.lockb" ]]; then
    echo "bun|bun run dev|bun run build"
  elif [[ -f "$TARGET_DIR/pnpm-lock.yaml" ]]; then
    echo "pnpm|pnpm dev|pnpm build"
  elif [[ -f "$TARGET_DIR/yarn.lock" ]]; then
    echo "yarn|yarn dev|yarn build"
  else
    echo "npm|npm run dev|npm run build"
  fi
}

IFS='|' read -r PM DEV_CMD BUILD_CMD <<< "$(detect_pm)"

UI_KIT_LINE=""
if [[ -n "$UI_KIT" && "$UI_KIT" != "none" ]]; then
  UI_KIT_LINE="UI Kit: \`${UI_KIT}\` (follow its component conventions with Tailwind CSS v4)."
fi

log() {
  echo "[vibe-init] $*"
}

scaffold_if_missing() {
  if [[ -f "$TARGET_DIR/package.json" ]]; then
    log "Found existing package.json — skipping app scaffold."
    return
  fi

  if [[ "$SKIP_SCAFFOLD" == true ]]; then
    log "Skipping app scaffold (--skip-scaffold)."
    return
  fi

  local raw_name app_slug tmp_dir
  raw_name="$(basename "$TARGET_DIR")"
  app_slug="$(printf '%s' "$raw_name" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g; s/^-*//; s/-*$//')"
  if [[ -z "$app_slug" ]]; then
    app_slug="vibe-app"
  fi

  if [[ "$DRY_RUN" == true ]]; then
    log "[dry-run] No package.json found — would scaffold $STACK app ($app_slug) into $TARGET_DIR"
    return
  fi

  tmp_dir="$(mktemp -d)"
  log "No package.json found — scaffolding fresh $STACK project ($app_slug)..."

  if [[ "$STACK" == "nextjs" ]]; then
    npx --yes create-next-app@latest "$tmp_dir/$app_slug" --yes
  else
    npm create astro@latest "$tmp_dir/$app_slug" -- --template minimal --yes --install --no-git --skip-houston
    (cd "$tmp_dir/$app_slug" && npx --yes astro add tailwind --yes) || log "Note: could not auto-add Tailwind in Astro; install @tailwindcss/vite manually if needed."
  fi

  tar -C "$tmp_dir/$app_slug" -cf - . | tar -C "$TARGET_DIR" -xf -
  rm -rf "$tmp_dir"
  IFS='|' read -r PM DEV_CMD BUILD_CMD <<< "$(detect_pm)"
  log "Scaffolded $STACK project into $TARGET_DIR"
}

ensure_gitignore() {
  local file="$TARGET_DIR/.gitignore"
  local entries=(
    ".env"
    ".env.*"
    "!.env.example"
    "*.key"
    "*.pem"
    "*.p12"
    ".DS_Store"
    "node_modules/"
    "dist/"
    ".next/"
    ".astro/"
  )

  if [[ "$DRY_RUN" == true ]]; then
    log "[dry-run] Would ensure secret/build rules in $file"
    return
  fi

  touch "$file"
  for entry in "${entries[@]}"; do
    if ! grep -qxF "$entry" "$file"; then
      printf '%s\n' "$entry" >> "$file"
    fi
  done
  log "Updated $file with secret and build ignores."
}

render_agents_md() {
  local src="$TEMPLATE_DIR/AGENTS.${STACK}.md"
  local dest="$TARGET_DIR/AGENTS.md"

  if [[ ! -f "$src" ]]; then
    echo "Missing template: $src" >&2
    exit 1
  fi

  if [[ "$DRY_RUN" == true ]]; then
    log "[dry-run] Would render $dest from $src (pm=$PM, ui=$UI_KIT)"
    return
  fi

  if [[ -f "$dest" ]] && ! grep -q "Package manager:" "$dest"; then
    cp "$dest" "${dest}.bak"
    log "Backed up existing AGENTS.md to AGENTS.md.bak"
  fi

  python3 - "$src" "$dest" "$PM" "$DEV_CMD" "$BUILD_CMD" "$UI_KIT_LINE" <<'PY'
import sys
src, dest, pm, dev_cmd, build_cmd, ui_line = sys.argv[1:7]
with open(src, "r", encoding="utf-8") as f:
    text = f.read()
text = (
    text.replace("{{PACKAGE_MANAGER}}", pm)
    .replace("{{DEV_CMD}}", dev_cmd)
    .replace("{{BUILD_CMD}}", build_cmd)
    .replace("{{UI_KIT_LINE}}", ui_line)
)
text = text.replace("\n\n\n", "\n\n")
with open(dest, "w", encoding="utf-8") as f:
    f.write(text)
PY
  log "Generated $dest"
}

copy_doc_if_needed() {
  local name="$1"
  local src="$TEMPLATE_DIR/$name"
  local dest="$TARGET_DIR/$name"

  if [[ "$DRY_RUN" == true ]]; then
    log "[dry-run] Would create $dest"
    return
  fi

  if [[ -f "$dest" ]]; then
    log "Preserving existing $dest"
  else
    cp "$src" "$dest"
    log "Created $dest"
  fi
}

merge_mcp_json() {
  local target_file="$1"
  local root_key="$2"
  local entries_json="$3"

  if [[ "$DRY_RUN" == true ]]; then
    log "[dry-run] Would merge MCP entries into $target_file ($root_key)"
    return
  fi

  mkdir -p "$(dirname "$target_file")"
  python3 - "$target_file" "$root_key" "$entries_json" <<'PY'
import json, os, sys

path, root_key, entries_raw = sys.argv[1:4]
new_entries = json.loads(entries_raw)

data = {}
if os.path.exists(path) and os.path.getsize(path) > 0:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

if root_key == "opencode":
    data.setdefault("$schema", "https://opencode.ai/config.json")
    mcp = data.setdefault("mcp", {})
    if isinstance(mcp.get("servers"), dict):
        mcp["servers"].update(new_entries)
    else:
        mcp.update(new_entries)
else:
    servers = data.setdefault("mcpServers", {})
    servers.update(new_entries)

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  log "Merged MCP config into $target_file"
}

build_mcp_payload() {
  local client="$1"
  python3 - "$client" "$STACK" "$ENABLE_NEXT_DEVTOOLS" "$ENABLE_PLAYWRIGHT" <<'PY'
import json, sys

client, stack, next_devtools, playwright = sys.argv[1:5]
next_devtools = next_devtools == "true"
playwright = playwright == "true"
servers = {}

if stack == "astro":
    if client == "gemini":
        servers["astro-docs"] = {"httpUrl": "https://mcp.docs.astro.build/mcp"}
    elif client == "antigravity":
        servers["astro-docs"] = {"url": "https://mcp.docs.astro.build/mcp"}
    elif client == "opencode":
        servers["astro-docs"] = {
            "type": "remote",
            "url": "https://mcp.docs.astro.build/mcp",
            "enabled": True,
        }
    else:
        servers["astro-docs"] = {
            "type": "http",
            "url": "https://mcp.docs.astro.build/mcp",
        }

if stack == "nextjs" and next_devtools:
    if client == "opencode":
        servers["next-devtools"] = {
            "type": "local",
            "command": ["npx", "-y", "next-devtools-mcp@latest"],
            "enabled": True,
        }
    else:
        servers["next-devtools"] = {
            "command": "npx",
            "args": ["-y", "next-devtools-mcp@latest"],
        }

if playwright:
    if client == "opencode":
        servers["playwright"] = {
            "type": "local",
            "command": ["npx", "@playwright/mcp@latest"],
            "enabled": True,
        }
    else:
        servers["playwright"] = {
            "command": "npx",
            "args": ["@playwright/mcp@latest"],
        }

print(json.dumps(servers))
PY
}

configure_mcps() {
  if has_tool "claude"; then
    local payload
    payload="$(build_mcp_payload claude)"
    if [[ "$payload" != "{}" ]]; then
      merge_mcp_json "$TARGET_DIR/.mcp.json" "mcpServers" "$payload"
    fi
  fi

  if has_tool "cursor"; then
    local payload
    payload="$(build_mcp_payload cursor)"
    if [[ "$payload" != "{}" ]]; then
      merge_mcp_json "$TARGET_DIR/.cursor/mcp.json" "mcpServers" "$payload"
    fi
  fi

  if has_tool "gemini"; then
    local payload
    payload="$(build_mcp_payload gemini)"
    if [[ "$payload" != "{}" ]]; then
      merge_mcp_json "$TARGET_DIR/.gemini/settings.json" "mcpServers" "$payload"
    fi
  fi

  if has_tool "opencode"; then
    local payload
    payload="$(build_mcp_payload opencode)"
    if [[ "$payload" != "{}" ]]; then
      merge_mcp_json "$TARGET_DIR/opencode.json" "opencode" "$payload"
    fi
  fi

  if has_tool "antigravity"; then
    local payload ag_cfg="$HOME/.gemini/config/mcp_config.json"
    payload="$(build_mcp_payload antigravity)"
    if [[ "$payload" != "{}" ]]; then
      if [[ "$DRY_RUN" == true ]]; then
        log "[dry-run] Would merge Antigravity MCP config into $ag_cfg (if writable)"
      elif [[ -w "$(dirname "$ag_cfg")" || -w "$ag_cfg" ]]; then
        if merge_mcp_json "$ag_cfg" "mcpServers" "$payload" 2>/dev/null; then
          true
        else
          log "Note: Could not update $ag_cfg automatically. Add these MCP entries in Antigravity MCP settings: $payload"
        fi
      else
        log "Note: $ag_cfg is outside workspace permissions. Add these MCP entries in Antigravity MCP settings if not present: $payload"
      fi
    fi
  fi
}

install_skills() {
  if [[ "$SKIP_SKILLS" == true ]]; then
    log "Skipping external skill installs (--skip-skills)."
    return
  fi

  local agent_flags=()
  if has_tool "antigravity"; then agent_flags+=(-a antigravity); fi
  if has_tool "claude"; then agent_flags+=(-a claude-code); fi
  if has_tool "gemini"; then agent_flags+=(-a gemini-cli); fi
  if has_tool "cursor"; then agent_flags+=(-a cursor); fi
  if has_tool "opencode"; then agent_flags+=(-a opencode); fi

  local core_repos=(
    "heydamir/unslop"
    "DietrichGebert/ponytail"
    "multica-ai/andrej-karpathy-skills"
    "AgriciDaniel/claude-seo"
  )

  for repo in "${core_repos[@]}"; do
    if [[ "$DRY_RUN" == true ]]; then
      log "[dry-run] npx skills add $repo --all -y ${agent_flags[*]:-}"
    else
      log "Installing latest skills from $repo..."
      npx --yes skills add "$repo" --all -y ${agent_flags[@]+"${agent_flags[@]}"} || log "Warning: failed to install $repo (check network or repo)."
    fi
  done

  if [[ "$STACK" == "nextjs" ]]; then
    local vercel_skills=("vercel-react-best-practices" "web-design-guidelines")
    for skill in "${vercel_skills[@]}"; do
      if [[ "$DRY_RUN" == true ]]; then
        log "[dry-run] npx skills add vercel-labs/agent-skills --skill $skill -y ${agent_flags[*]:-}"
      else
        log "Installing $skill from vercel-labs/agent-skills..."
        npx --yes skills add vercel-labs/agent-skills --skill "$skill" -y ${agent_flags[@]+"${agent_flags[@]}"} || log "Warning: failed to install $skill."
      fi
    done
  fi

  if command -v uv >/dev/null 2>&1; then
    if [[ "$DRY_RUN" == true ]]; then
      log "[dry-run] uv tool install graphifyy && graphify install --project"
    else
      log "Installing/updating graphify..."
      command -v graphify >/dev/null 2>&1 || uv tool install graphifyy || true
      if command -v graphify >/dev/null 2>&1; then
        graphify install --project || true
      fi
    fi
  else
    log "Note: 'uv' not found — skipping graphify install. Install uv later and run: uv tool install graphifyy && graphify install --project"
  fi
}

print_grok_note() {
  if has_tool "grok"; then
    cat <<EOF

--- Grok / Web Chat Summary ---
Paste AGENTS.md from $TARGET_DIR/AGENTS.md into your Grok or OpenRouter web chat
session so it follows Tailwind v4, SEO, unslop, and ponytail rules consistently.
-------------------------------
EOF
  fi
}

log "Bootstrapping $STACK project in $TARGET_DIR (tools: $TOOLS, pm: $PM)"
scaffold_if_missing
ensure_gitignore
render_agents_md
if has_tool "claude"; then
  copy_doc_if_needed "CLAUDE.md"
fi
if has_tool "gemini" || has_tool "antigravity"; then
  copy_doc_if_needed "GEMINI.md"
fi
configure_mcps
install_skills
print_grok_note
log "Done! Next step: run '$DEV_CMD' and start building."
