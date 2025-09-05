# Documentation MCP Server - Agent Instructions

## What This MCP Server Provides

This MCP server gives you access to **locally mirrored documentation** for popular development frameworks and tools. Use it when you need to reference official documentation for:

- **Next.js** - React framework, routing, API routes, deployment
- **TypeScript** - Type system, compiler options, advanced types  
- **Tailwind CSS** - Utility classes, configuration, responsive design
- **Supabase** - Database, authentication, real-time subscriptions
- **Neon** - Serverless PostgreSQL, branching, connection pooling

## When to Use This MCP Server

✅ **Use this server when:**
- User asks about specific framework features or APIs
- You need to verify current documentation or syntax
- Looking up configuration options or best practices
- Need examples from official documentation
- User wants to know "how to do X in framework Y"

❌ **Don't use this server for:**
- General programming concepts not specific to these frameworks
- Third-party libraries not covered in the documentation
- Debugging specific user code (unless you need to reference docs)

## Available Tools

### 1. `docs_search` - Your Primary Tool
**Best for:** Finding information when you know what you're looking for but not exactly where.

```typescript
// Search across all frameworks
docs_search({ query: "authentication", framework: "all" })

// Search within specific framework  
docs_search({ query: "server components", framework: "next" })
```

### 2. `docs_list` - Discover Available Content
**Best for:** Understanding what documentation is available.

```typescript
// See all available docs
docs_list({ framework: "all" })

// List specific framework docs
docs_list({ framework: "supabase" })
```

### 3. `docs_read` - Read Specific Files
**Best for:** Reading complete documentation files when you know the exact path.

```typescript
docs_read({ path: "next/nextjs.org/docs.html" })
```

### 4. `docs_get_url` - Get Browser Links
**Best for:** Providing users with links they can click to view documentation.

```typescript
docs_get_url({ path: "tailwind/configuration" })
```

## Best Practices

1. **Start with Search**: Use `docs_search` first to find relevant content
2. **Be Specific**: Include framework names in your search queries
3. **Provide Context**: When sharing results, explain what the documentation says
4. **Include Links**: Use `docs_get_url` to give users clickable links
5. **Search Multiple Terms**: Try different keywords if first search doesn't find what you need

## Example Workflow

```typescript
// User asks: "How do I set up authentication in Next.js with Supabase?"

// Step 1: Search Next.js docs for auth
const nextAuth = await docs_search({ 
  query: "authentication middleware", 
  framework: "next" 
});

// Step 2: Search Supabase docs for Next.js integration
const supabaseNext = await docs_search({ 
  query: "Next.js authentication setup", 
  framework: "supabase" 
});

// Step 3: Provide comprehensive answer with links
const nextUrl = await docs_get_url({ path: "next/authentication" });
const supabaseUrl = await docs_get_url({ path: "supabase/auth" });
```

## Framework-Specific Tips

- **Next.js**: Search for "app router", "pages router", "middleware", "API routes"
- **TypeScript**: Look for "types", "interfaces", "generics", "configuration"
- **Tailwind**: Search for class names, "configuration", "responsive", "dark mode"
- **Supabase**: Try "auth", "database", "realtime", "storage", "edge functions"
- **Neon**: Search for "branching", "connection", "migrations", "pooling"

## Error Handling

If you get no results:
1. Try broader search terms
2. Search "all" frameworks instead of specific ones
3. Use `docs_list` to see what's actually available
4. The documentation might need updating with the mirror script

Remember: This is **local documentation** - it's fast, doesn't count against API limits, and works offline!
