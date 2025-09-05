#!/bin/bash

# Check when documentation was last updated
echo "📅 Documentation Age Check"
echo "=========================="

if ! docker ps --filter "name=docs-mcp-server-only" --format "{{.Names}}" | grep -q "docs-mcp-server-only"; then
    echo "❌ MCP server is not running. Start it with: ./start-self-contained.sh"
    exit 1
fi

echo ""
echo "📋 Container creation time:"
docker inspect docs-mcp-server-only --format="{{.Created}}" | cut -d'T' -f1

echo ""
echo "📄 Documentation file timestamps (inside container):"
docker exec docs-mcp-server-only sh -c "ls -la /docs/*/docs.html" | while read line; do
    echo "   $line"
done

echo ""
echo "📊 Documentation sizes:"
docker exec docs-mcp-server-only sh -c "du -sh /docs/*"

echo ""
echo "💡 To refresh documentation: ./refresh-docs.sh"
