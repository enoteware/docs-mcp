#!/bin/bash

# Test script to verify MCP server can access docs
echo "🧪 Testing MCP Server Docs Access..."

# Start the MCP server in the background
cd mcp-servers/docs-server
./run-standalone.sh &
MCP_PID=$!

# Wait for server to start
sleep 3

echo "📋 Testing MCP server tools..."

# Test 1: List docs
echo "1. Testing docs_list tool..."
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "docs_list", "arguments": {"framework": "all"}}}' | gtimeout 10 node dist/index.js 2>/dev/null || echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "docs_list", "arguments": {"framework": "all"}}}' | node dist/index.js

echo ""
echo "2. Testing docs_search tool..."
echo '{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "docs_search", "arguments": {"query": "Next.js", "framework": "next"}}}' | timeout 10 node dist/index.js

echo ""
echo "3. Testing docs_read tool..."
echo '{"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "docs_read", "arguments": {"path": "next/index.html"}}}' | timeout 10 node dist/index.js

# Clean up
kill $MCP_PID 2>/dev/null
wait $MCP_PID 2>/dev/null

echo ""
echo "✅ MCP server docs access test completed"
