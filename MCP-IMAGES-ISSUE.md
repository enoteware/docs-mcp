# MCP Docker Images Issue

## Problem
The official MCP Docker images from `ghcr.io/modelcontextprotocol/` are currently not accessible due to registry access issues:

```
Error response from daemon: error from registry: denied
denied
```

## Affected Images
- `ghcr.io/modelcontextprotocol/browser-tools-mcp:latest`
- `ghcr.io/modelcontextprotocol/puppeteer-mcp:latest`
- `ghcr.io/modelcontextprotocol/stripe-mcp:latest`

## Current Status
✅ **Docs Server Working**: The nginx-based docs server is fully functional
❌ **MCP Services**: Cannot pull official MCP images

## Workarounds

### Option 1: Build MCP Servers Locally
You can build your own MCP servers using the MCP framework:

```bash
# Install MCP framework
npm install -g mcp-framework

# Create a new MCP server
mcp create my-browser-tools
cd my-browser-tools

# Add tools
mcp add tool browser-navigate
mcp add tool browser-click
mcp add tool browser-screenshot

# Build and run
npm run build
node dist/index.js
```

### Option 2: Use Alternative Images
Look for community-built MCP images or build your own based on the official MCP specifications.

### Option 3: Wait for Registry Fix
The GitHub Container Registry access issue may be temporary. Try pulling the images again later.

## Current Working Setup

The docs server is fully functional and can be started with:

```bash
docker compose -f docker-compose.working.yml up -d
```

This provides:
- Local documentation mirrors at http://localhost:7780
- Next.js, TypeScript, Tailwind, Supabase, Neon docs folders
- Ready for content mirroring

## Next Steps

1. **Immediate**: Use the working docs server setup
2. **Short-term**: Build custom MCP servers for your specific needs
3. **Long-term**: Monitor for registry access restoration or find alternative image sources
