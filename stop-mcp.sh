#!/bin/bash

# MCP Stack Stop Script
echo "🛑 Stopping MCP Stack..."

# Stop the MCP stack
docker compose -f docker-compose.mcp.yml down

echo "✅ MCP Stack stopped!"
