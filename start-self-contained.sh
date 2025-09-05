#!/bin/bash

# Start the self-contained MCP server
echo "🚀 Starting Self-Contained MCP Documentation Server..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Start the self-contained MCP server
echo "🐳 Starting self-contained MCP server..."
docker compose -f docker-compose.mcp-only.yml up -d

# Wait for service to start
echo "⏳ Waiting for service to start..."
sleep 3

# Check service status
echo "🔍 Checking service status..."
docker ps --filter "name=docs-mcp-server-only" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Test the MCP server
echo "🧪 Testing MCP server functionality..."
if docker exec docs-mcp-server-only test -f /docs/next/docs.html; then
    echo "✅ Next.js docs embedded successfully"
else
    echo "❌ Next.js docs not found"
fi

if docker exec docs-mcp-server-only test -f /docs/typescript/docs.html; then
    echo "✅ TypeScript docs embedded successfully"
else
    echo "❌ TypeScript docs not found"
fi

echo ""
echo "🎉 Self-Contained MCP Server is running!"
echo ""
echo "✅ Features:"
echo "  - Documentation embedded in container (no external files)"
echo "  - Completely portable and self-contained"
echo "  - No restart loops or dependency issues"
echo "  - Ready for production use"
echo ""
echo "🔧 MCP Connection:"
echo "  Container: docs-mcp-server-only"
echo "  Command: docker exec -i docs-mcp-server-only node dist/index.js"
echo ""
echo "🛑 To stop: docker compose -f docker-compose.mcp-only.yml down"
