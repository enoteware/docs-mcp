#!/bin/bash

# Complete MCP Stack with Docs Server
echo "🚀 Starting Complete MCP Stack with Docs Server..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Create docs folders if they don't exist
echo "📁 Creating docs folder structure..."
mkdir -p ~/.dev/docs/{next,typescript,tailwind,supabase,neon}

# Create placeholder content if docs are empty
if [ ! -f ~/.dev/docs/next/index.html ]; then
    echo "📝 Creating placeholder documentation..."
    cat > ~/.dev/docs/next/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Next.js Documentation</title>
    <style>body{font-family:Arial,sans-serif;margin:40px;}</style>
</head>
<body>
    <h1>Next.js Documentation</h1>
    <p>Local Next.js docs will be mirrored here.</p>
    <p>Run <code>./scripts/mirror-docs.sh</code> to mirror actual documentation.</p>
</body>
</html>
EOF
fi

# Build and start the complete stack
echo "🔨 Building docs MCP server..."
docker compose -f docker-compose.complete.yml build docs-mcp-server

echo "🐳 Starting complete MCP stack..."
docker compose -f docker-compose.complete.yml up -d

# Wait for services to start
echo "⏳ Waiting for services to start..."
sleep 5

# Check service status
echo "🔍 Checking service status..."
docker ps --filter "name=docs-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Test the services
echo "🧪 Testing services..."

# Test docs server
if curl -s http://localhost:7780/next/ > /dev/null; then
    echo "✅ Docs server is running at http://localhost:7780"
else
    echo "❌ Docs server is not responding"
fi

# Test MCP server health
if docker exec docs-mcp-server node -e "console.log('Health check')" > /dev/null 2>&1; then
    echo "✅ Docs MCP server is healthy"
else
    echo "⚠️  Docs MCP server health check failed"
fi

echo ""
echo "🎉 Complete MCP Stack is running!"
echo ""
echo "✅ Available Services:"
echo "  - Docs Server:    http://localhost:7780"
echo "  - Docs MCP:       ws://localhost:7803 (for MCP clients)"
echo ""
echo "📚 Documentation URLs:"
echo "  - Next.js:        http://localhost:7780/next/"
echo "  - TypeScript:     http://localhost:7780/typescript/"
echo "  - Tailwind:       http://localhost:7780/tailwind/"
echo "  - Supabase:       http://localhost:7780/supabase/"
echo "  - Neon:           http://localhost:7780/neon/"
echo ""
echo "🔧 MCP Server Tools:"
echo "  - docs_search:    Search documentation content"
echo "  - docs_read:      Read specific documentation files"
echo "  - docs_list:      List available documentation files"
echo "  - docs_get_url:   Get local URL for documentation"
echo ""
echo "🛑 To stop: docker compose -f docker-compose.complete.yml down"
