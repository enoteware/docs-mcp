#!/bin/bash

# Auto-update documentation script
# Can be run manually or via cron job

echo "🔄 Updating local documentation..."

cd "$(dirname "$0")"

# Check if Docker containers are running
if ! docker ps | grep -q "docs-mcp-server"; then
    echo "⚠️  Starting MCP services first..."
    docker compose -f docker-compose.complete.yml up -d
    sleep 5
fi

# Update documentation
./scripts/mirror-docs.sh

# Restart MCP server to pick up changes
echo "🔄 Restarting MCP server..."
docker compose -f docker-compose.complete.yml restart docs-mcp-server

echo "✅ Documentation update complete!"
echo "📊 Storage usage:"
du -sh ~/.dev/docs/*
