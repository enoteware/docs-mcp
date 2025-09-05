# Documentation MCP Server

A Model Context Protocol (MCP) server that provides access to local mirrors of popular development documentation including Next.js, TypeScript, Tailwind CSS, Supabase, and Neon.

## Overview

This MCP server allows AI agents to search, read, and navigate through locally mirrored documentation. It's designed to provide fast, offline access to development documentation without API rate limits.

## Available Tools

### `docs_search`
Search for content across all documentation or within specific frameworks.

**Parameters:**
- `query` (required): Search query string
- `framework` (optional): Framework to search in (`next`, `typescript`, `tailwind`, `supabase`, `neon`, `all`)

**Example:**
```json
{
  "name": "docs_search",
  "arguments": {
    "query": "React components",
    "framework": "next"
  }
}
```

### `docs_read`
Read a specific documentation file by path.

**Parameters:**
- `path` (required): Path to the documentation file

**Example:**
```json
{
  "name": "docs_read",
  "arguments": {
    "path": "next/nextjs.org/docs.html"
  }
}
```

### `docs_list`
List available documentation files for one or all frameworks.

**Parameters:**
- `framework` (optional): Framework to list files for (`next`, `typescript`, `tailwind`, `supabase`, `neon`, `all`)

**Example:**
```json
{
  "name": "docs_list",
  "arguments": {
    "framework": "all"
  }
}
```

### `docs_get_url`
Get the local HTTP URL for accessing documentation in a browser.

**Parameters:**
- `path` (required): Documentation path

**Example:**
```json
{
  "name": "docs_get_url",
  "arguments": {
    "path": "next/routing/page"
  }
}
```

## Supported Frameworks

- **Next.js** - React framework for production web applications
- **TypeScript** - Typed superset of JavaScript
- **Tailwind CSS** - Utility-first CSS framework
- **Supabase** - Open source Firebase alternative
- **Neon** - Serverless PostgreSQL platform

## Usage with MCP Clients

### Connection
The server runs on stdio and expects JSON-RPC 2.0 messages.

```bash
node dist/index.js
```

### Docker Usage
When running in Docker (recommended):

```bash
docker exec -i docs-mcp-server node dist/index.js
```

### Environment Variables
- `DOCS_PATH`: Path to documentation directory (default: `~/.dev/docs`)
- `NODE_ENV`: Environment mode (default: `production`)

## HTTP Access
Documentation is also available via HTTP at `http://localhost:7780/{framework}/`

## Updating Documentation
Run the mirror script to update documentation:
```bash
./scripts/mirror-docs.sh
```

## Architecture
- **MCP Server**: Provides programmatic access via JSON-RPC
- **Nginx Server**: Serves documentation via HTTP
- **Local Storage**: Documentation stored in `~/.dev/docs/`

## Error Handling
The server gracefully handles missing files and provides informative error messages. If documentation is not found, it will suggest running the mirror script to download it.
