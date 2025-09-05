# Documentation MCP Server

A self-contained Model Context Protocol (MCP) server that provides AI agents with access to embedded documentation for Next.js, TypeScript, Tailwind CSS, Supabase, and Neon.

## 🚀 Quick Start

```bash
# Start the MCP server
./start-self-contained.sh

# Check if it's working
docker ps --filter "name=docs-mcp-server-only"
```

## 📚 What's Included

- **Next.js** - React framework documentation
- **TypeScript** - Language and compiler documentation  
- **Tailwind CSS** - Utility-first CSS framework
- **Supabase** - Backend-as-a-Service platform
- **Neon** - Serverless PostgreSQL database

## 🔧 Management Commands

### Start/Stop
```bash
./start-self-contained.sh    # Start the MCP server
docker compose -f docker-compose.mcp-only.yml down  # Stop
```

### Documentation Updates
```bash
./refresh-docs.sh           # Download fresh docs and rebuild container
./check-docs-age.sh         # Check when docs were last updated
```

## 🤖 Agent Integration

### Cursor Configuration
Add to your Cursor MCP settings:
```json
{
  "mcpServers": {
    "docs-server": {
      "command": "docker",
      "args": ["exec", "-i", "docs-mcp-server-only", "node", "dist/index.js"],
      "description": "Self-contained documentation server"
    }
  }
}
```

### Available MCP Tools
- `docs_search` - Search across all documentation
- `docs_read` - Read specific documentation files
- `docs_list` - List available documentation files  
- `docs_get_url` - Get local URLs for documentation

## 📖 Agent Instructions

For comprehensive agent instructions, see [`AGENT_INSTRUCTIONS.md`](./AGENT_INSTRUCTIONS.md).

## 🏗️ Architecture

### Self-Contained Design
- Documentation is **embedded in the Docker container** during build
- No external file dependencies or volume mounts
- Completely portable and reliable
- Updates only when you explicitly refresh

### Documentation Storage
```
Container: /docs/
├── next/docs.html (600KB)
├── typescript/docs.html (176KB)  
├── tailwind/docs.html (352KB)
├── supabase/docs.html (264KB)
└── neon/docs.html (524KB)
```

## 🔄 Update Workflow

1. **Check age**: `./check-docs-age.sh`
2. **Refresh when needed**: `./refresh-docs.sh` 
3. **Documentation is stable** until next manual refresh

This approach gives you:
- ✅ Fresh docs when you need them
- ✅ Stable, embedded docs for daily use
- ✅ No surprise changes or network dependencies
- ✅ Complete control over update timing

## 🛠️ Development

### File Structure
```
├── mcp-servers/docs-server/
│   ├── Dockerfile.simple          # Self-contained build
│   ├── src/index.ts               # MCP server implementation
│   └── package.json
├── docker-compose.mcp-only.yml    # Container configuration
├── cursor-mcp-config.json         # Agent configuration
└── AGENT_INSTRUCTIONS.md          # Agent usage guide
```

### Building Manually
```bash
docker compose -f docker-compose.mcp-only.yml build --no-cache
docker compose -f docker-compose.mcp-only.yml up -d
```

## 📋 Requirements

- Docker Desktop
- Node.js 22+ (for local development)

## 🎯 Benefits

- **No External Dependencies** - Everything embedded in container
- **Offline Capable** - Works without internet connection
- **Version Controlled** - Update only when you choose
- **Error Resistant** - No file system or permission issues
- **Portable** - Container works anywhere Docker runs