#!/bin/bash

# Refresh Documentation in Self-Contained MCP Server
echo "🔄 Refreshing documentation in self-contained MCP server..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

echo "📋 Current documentation status:"
if docker ps --filter "name=docs-mcp-server-only" --format "{{.Names}}" | grep -q "docs-mcp-server-only"; then
    echo "✅ MCP server is currently running"
    RESTART_AFTER=true
else
    echo "⏸️  MCP server is not running"
    RESTART_AFTER=false
fi

echo ""
echo "🛑 Stopping current MCP server..."
docker compose -f docker-compose.mcp-only.yml down

echo ""
echo "🔄 Rebuilding container with fresh documentation..."
echo "   This will download the latest docs from:"
echo "   - Next.js: https://nextjs.org/docs"
echo "   - TypeScript: https://typescriptlang.org/docs"
echo "   - Tailwind: https://tailwindcss.com/docs"
echo "   - Supabase: https://supabase.com/docs"
echo "   - Neon: https://neon.tech/docs"
echo ""

# Rebuild with no cache to ensure fresh downloads
docker compose -f docker-compose.mcp-only.yml build --no-cache

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Container rebuilt with fresh documentation!"
    
    if [ "$RESTART_AFTER" = true ]; then
        echo ""
        echo "🚀 Restarting MCP server with updated docs..."
        docker compose -f docker-compose.mcp-only.yml up -d
        
        # Wait for service to start
        sleep 3
        
        # Verify it's working
        if docker exec docs-mcp-server-only test -f /docs/next/docs.html; then
            echo "✅ MCP server restarted successfully with fresh docs"
        else
            echo "❌ Issue detected after restart"
        fi
    else
        echo ""
        echo "💡 To start the MCP server with fresh docs:"
        echo "   ./start-self-contained.sh"
    fi
    
    echo ""
    echo "📊 Updated documentation sizes:"
    docker exec docs-mcp-server-only sh -c "du -sh /docs/*" 2>/dev/null || echo "   (Start server to see sizes)"
    
else
    echo ""
    echo "❌ Failed to rebuild container. Check the error messages above."
    exit 1
fi

echo ""
echo "🎉 Documentation refresh complete!"
echo "💡 The docs are now embedded in the container and won't change until you run this script again."
