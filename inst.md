# MCP + Local Docs + Type Sources — Full Setup Guide

> Got it 👍 — here's a single giant Markdown doc that combines the official MCP setup guide you uploaded with the extended instructions we built for your Next.js / TypeScript / Tailwind / Supabase / Neon workflow.
>
> You can drop this into your repo (e.g. /.agents/MCP-Docs-Setup.md) and have Claude Code (or any coding agent) build from it.

This document combines the base **MCP Stack Setup & Operations Guide** with an extended workflow for forcing coding agents to use up-to-date documentation and type definitions for **Next.js, TypeScript, Tailwind, Supabase, and Neon**.

---

## Part 1: MCP Stack — Setup & Operations Guide

### Overview
This guide documents how to set up and run Model Context Protocol (MCP) servers in Docker.  
It also covers firewall/port setup and how to connect them to VS Code.

### Docker Compose Setup
Example `docker-compose.mcp.yml`:

```yaml
version: "3.9"
services:
  mcp-browser:
    image: ghcr.io/modelcontextprotocol/browser-tools-mcp:latest
    container_name: mcp-browser
    restart: unless-stopped
    ports:
      - "7800:7800"

  mcp-puppeteer:
    image: ghcr.io/modelcontextprotocol/puppeteer-mcp:latest
    container_name: mcp-puppeteer
    restart: unless-stopped
    ports:
      - "7801:7801"

  mcp-stripe:
    image: ghcr.io/modelcontextprotocol/stripe-mcp:latest
    container_name: mcp-stripe
    restart: unless-stopped
    environment:
      STRIPE_API_KEY: ${STRIPE_API_KEY}
    ports:
      - "7802:7802"
```

### Environment Variables

Create a `.env.mcp` file in your project root:

```bash
STRIPE_API_KEY=sk_test_yourapikeyhere
```

### Run Commands

**Start the stack:**
```bash
docker compose -f docker-compose.mcp.yml --env-file .env.mcp up -d
```

**Stop the stack:**
```bash
docker compose -f docker-compose.mcp.yml down
```

**View logs (example for puppeteer):**
```bash
docker compose -f docker-compose.mcp.yml logs -f mcp-puppeteer
```

### Firewall & Networking
- Ensure ports 7800–7802 are open for local connections (or your chosen port range).
- WSL2 users: make sure Windows Firewall rules allow inbound TCP on these ports.

### VS Code Integration
1. In VS Code, open Command Palette → Preferences: Open User Settings (JSON).
2. Add MCP servers under `machine.contextProtocol.servers`, for example:

```json
"machine.contextProtocol.servers": {
  "browser":   { "url": "ws://localhost:7800" },
  "puppeteer": { "url": "ws://localhost:7801" },
  "stripe":    { "url": "ws://localhost:7802" }
}
```

### Validation

Run `docker ps` and confirm all containers (mcp-browser, mcp-puppeteer, mcp-stripe) are healthy.
You should then be able to connect from your coding agents to these MCP servers.

### Notes
- Adjust ports if 7800–7802 are already in use.
- Add more MCPs by extending the docker-compose file with additional services.

---

## Part 2: Local Docs + Real Type Sources Setup

The following setup lets you force-feed the latest docs and type definitions into your coding agents.

### 1. Add a Local Docs Server

Extend your `docker-compose.mcp.yml`:

```yaml
services:
  docs-nginx:
    image: nginx:alpine
    container_name: docs-nginx
    restart: unless-stopped
    ports:
      - "7780:80"
    volumes:
      - ~/.dev/docs:/usr/share/nginx/html:ro
```

**Create local folders:**
```bash
mkdir -p ~/.dev/docs/{next,typescript,tailwind,supabase,neon}
```

**Bring up the stack:**
```bash
docker compose -f docker-compose.mcp.yml up -d
```

**Local mirrors will be available at:**
- Next.js → http://localhost:7780/next/
- TypeScript → http://localhost:7780/typescript/
- Tailwind → http://localhost:7780/tailwind/
- Supabase → http://localhost:7780/supabase/
- Neon → http://localhost:7780/neon/

---

### 2. VS Code MCP Hookup

In `settings.json`:

```json
"machine.contextProtocol.servers": {
  "browser":   { "url": "ws://localhost:7800" },
  "puppeteer": { "url": "ws://localhost:7801" }
}
```

---

### 3. Routing Rules for Coding Agents

Add to your agent/system prompt:

#### Docs Routing Rule
When you need API or config details for Next.js, TypeScript, Tailwind, Supabase, or Neon, first try these local mirrors:
- Next.js → http://localhost:7780/next/
- TypeScript → http://localhost:7780/typescript/
- Tailwind → http://localhost:7780/tailwind/
- Supabase → http://localhost:7780/supabase/
- Neon → http://localhost:7780/neon/

If not found locally, then search the open web.

#### Type Sources of Truth
- TypeScript lib .d.ts: `node_modules/typescript/lib/*.d.ts`
- Supabase DB types: `./src/types/supabase.database.ts`

Never invent types. Prefer narrowing over assertions. Respect tsconfig.json rules.

---

### 4. Always-On Reference Files

Create `.agents/refs/` and add these:

#### `.agents/refs/index.md`
```markdown
# Local Docs Index
- Next.js:     http://localhost:7780/next/
- TypeScript:  http://localhost:7780/typescript/
- Tailwind:    http://localhost:7780/tailwind/
- Supabase:    http://localhost:7780/supabase/
- Neon:        http://localhost:7780/neon/

# Local Type Sources
- TS lib: node_modules/typescript/lib/*.d.ts
- Supabase DB Types: ./src/types/supabase.database.ts
```

#### `.agents/refs/typescript.md`
```markdown
# TypeScript Quick Refs (v5.6)
- Lib .d.ts path: node_modules/typescript/lib/
- tsconfig.json: enable noUncheckedIndexedAccess, exactOptionalPropertyTypes
- Narrowing: use guards/predicates, avoid `as` unless justified
- Fix patterns:
  - "Possibly undefined" → guard or optional chaining
  - "Not assignable" → adjust generic constraints, don't cast blindly
```

#### `.agents/refs/next.md`
```markdown
# Next.js App Router
- Routing: app/ directory, layouts, loading.tsx
- Server Components default; Client Components with "use client"
- Route Handlers: app/api/*/route.ts
- Server Actions: export async function action()
- Metadata & SEO: metadata export in layout.tsx
- Env: NEXT_PUBLIC_* for safe client values
```

#### `.agents/refs/tailwind.md`
```markdown
# Tailwind v4 + Semantic Tokens
- No raw palette classes; use semantic tokens only
- Tokens defined in :root and [data-theme="dark"]
- Typography: semantic sizes (e.g., text-title) not raw text-3xl
- Prefer DS utilities: btn-*, card-*, alert-*
```

#### `.agents/refs/supabase.md`
```markdown
# Supabase
- Auth: use server-side helpers in Next.js
- RLS: enforce row-level policies; don't bypass with service key
- Generated types: npx supabase gen types typescript --project-id <ID> > src/types/supabase.database.ts
- Storage: signed URLs for client
```

#### `.agents/refs/neon.md`
```markdown
# Neon (Postgres)
- Use pooled connections
- Env: NEON_DATABASE_URL
- Keep migrations tracked (drizzle/knex)
- Use parameterized queries and indexes
```

---

### 5. Real Types Setup

**Install TS locally:**
```bash
pnpm add -D typescript@latest
```

**Real lib .d.ts at:**
```
node_modules/typescript/lib/
```

**Generate Supabase types:**
```bash
npx supabase gen types typescript --project-id <YOUR_PROJECT_ID> > src/types/supabase.database.ts
```

---

### 6. Guardrails (Agent Rules)
- Resolution order: Local docs → project files → open web
- No invented types
- Prefer inference & narrowing
- Respect tsconfig rules strictly

---

### 7. Optional: Daily Docs Sync
- Maintain a `scripts/refresh-docs.sh` to curl/mirror latest HTML from official docs into `~/.dev/docs`.
- Add search via Lunr.js to your local docs if you want agent-accessible search.

---

## TL;DR
- Run MCP stack in Docker (browser, puppeteer, stripe, etc.).
- Extend with docs-nginx to serve local mirrors of Next.js, TypeScript, Tailwind, Supabase, Neon.
- Add `.agents/refs/` with pinned versions, quick links, and type sources.
- Route coding agents to use local docs + real type sources first.
- Generate Supabase types and expose TypeScript's real lib definitions.

This makes your agents TypeScript- and stack-accurate, cutting down errors.

---

> **Question:** Do you want me to also seed the `~/.dev/docs` folders with a **starter set of top pages** (like TypeScript handbook narrowing, Next.js App Router intro, Tailwind semantic tokens page, Supabase auth docs) so your agents have something right away without you mirroring manually?