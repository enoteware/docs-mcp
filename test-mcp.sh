#!/bin/bash

# Test script for MCP server
echo "🧪 Testing MCP Server..."

# Start the MCP server in the background
cd mcp-servers/docs-server
./run-standalone.sh &
MCP_PID=$!

# Wait for server to start
sleep 2

# Test MCP server with a simple request
echo "📋 Testing MCP server tools..."

# Send a list tools request
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/list"}' | timeout 5 node dist/index.js

# Clean up
kill $MCP_PID 2>/dev/null

echo "✅ MCP server test completed"
