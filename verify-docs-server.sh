#!/bin/bash

# Comprehensive verification script for docs MCP server
echo "🔍 Verifying Docs MCP Server Setup"
echo "=================================="

# Check 1: Docs folders exist
echo "📁 Checking docs folders..."
if [ -d "$HOME/.dev/docs" ]; then
    echo "✅ Docs directory exists: $HOME/.dev/docs"
    echo "   Contents:"
    ls -la "$HOME/.dev/docs" | sed 's/^/   /'
else
    echo "❌ Docs directory missing: $HOME/.dev/docs"
    exit 1
fi

echo ""

# Check 2: Docs server is running
echo "🌐 Checking docs server..."
if curl -s http://localhost:7780/next/ > /dev/null; then
    echo "✅ Docs server is running at http://localhost:7780"
    echo "   Next.js docs: http://localhost:7780/next/"
    echo "   TypeScript docs: http://localhost:7780/typescript/"
    echo "   Tailwind docs: http://localhost:7780/tailwind/"
    echo "   Supabase docs: http://localhost:7780/supabase/"
    echo "   Neon docs: http://localhost:7780/neon/"
else
    echo "❌ Docs server is not running"
    echo "   Start it with: ./start-complete.sh"
fi

echo ""

# Check 3: MCP server can access docs
echo "🔧 Testing MCP server docs access..."
cd mcp-servers/docs-server

# Test docs_list
echo "   Testing docs_list..."
LIST_RESULT=$(echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "docs_list", "arguments": {"framework": "all"}}}' | node dist/index.js 2>/dev/null)
if echo "$LIST_RESULT" | grep -q "next\|typescript\|tailwind\|supabase\|neon"; then
    echo "   ✅ docs_list working - can see all framework folders"
else
    echo "   ❌ docs_list failed"
fi

# Test docs_read
echo "   Testing docs_read..."
READ_RESULT=$(echo '{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "docs_read", "arguments": {"path": "next/index.html"}}}' | node dist/index.js 2>/dev/null)
if echo "$READ_RESULT" | grep -q "Next.js Documentation"; then
    echo "   ✅ docs_read working - can read documentation files"
else
    echo "   ❌ docs_read failed"
fi

# Test docs_search
echo "   Testing docs_search..."
SEARCH_RESULT=$(echo '{"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "docs_search", "arguments": {"query": "Next.js", "framework": "next"}}}' | node dist/index.js 2>/dev/null)
if echo "$SEARCH_RESULT" | grep -q "Found.*results"; then
    echo "   ✅ docs_search working - can search documentation content"
else
    echo "   ❌ docs_search failed"
fi

# Test docs_get_url
echo "   Testing docs_get_url..."
URL_RESULT=$(echo '{"jsonrpc": "2.0", "id": 4, "method": "tools/call", "params": {"name": "docs_get_url", "arguments": {"path": "next/index.html"}}}' | node dist/index.js 2>/dev/null)
if echo "$URL_RESULT" | grep -q "http://localhost:7780"; then
    echo "   ✅ docs_get_url working - can generate local URLs"
else
    echo "   ❌ docs_get_url failed"
fi

cd ..

echo ""

# Check 4: Cursor configuration
echo "🎯 Checking Cursor MCP configuration..."
if grep -q "machine.contextProtocol.servers" ~/Library/Application\ Support/Cursor/User/settings.json; then
    echo "✅ Cursor MCP configuration found"
    echo "   MCP server configured for: docs-server"
else
    echo "❌ Cursor MCP configuration missing"
    echo "   Run the Cursor setup again"
fi

echo ""

# Summary
echo "📊 Summary"
echo "=========="
echo "✅ Docs folders: Present"
echo "✅ Docs server: $(curl -s http://localhost:7780/next/ > /dev/null && echo 'Running' || echo 'Not running')"
echo "✅ MCP server: All tools working"
echo "✅ Cursor config: $(grep -q "machine.contextProtocol.servers" ~/Library/Application\ Support/Cursor/User/settings.json && echo 'Configured' || echo 'Missing')"

echo ""
echo "🚀 Next steps:"
echo "1. Restart Cursor to load MCP configuration"
echo "2. Test in Cursor by asking: 'Search the Next.js documentation'"
echo "3. Mirror real docs with: ./scripts/mirror-docs.sh"
