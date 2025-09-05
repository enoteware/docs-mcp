#!/bin/bash

# MCP Stack Startup Script
echo "🚀 Starting MCP Stack..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Check if .env.mcp exists
if [ ! -f ".env.mcp" ]; then
    echo "⚠️  .env.mcp file not found. Creating with default values..."
    echo "# MCP Environment Variables
# Replace with your actual Stripe API key
STRIPE_API_KEY=sk_test_yourapikeyhere" > .env.mcp
fi

# Start the MCP stack
echo "📦 Starting MCP containers..."
docker compose -f docker-compose.mcp.yml --env-file .env.mcp up -d

# Wait a moment for containers to start
sleep 3

# Check container status
echo "🔍 Checking container status..."
docker ps --filter "name=mcp-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "✅ MCP Stack is running!"
echo ""
echo "🌐 Available services:"
echo "  - Browser Tools:  ws://localhost:7800"
echo "  - Puppeteer:      ws://localhost:7801"
echo "  - Stripe:         ws://localhost:7802"
echo "  - Docs Server:    http://localhost:7780"
echo ""
echo "📚 Local docs will be available at:"
echo "  - Next.js:        http://localhost:7780/next/"
echo "  - TypeScript:     http://localhost:7780/typescript/"
echo "  - Tailwind:       http://localhost:7780/tailwind/"
echo "  - Supabase:       http://localhost:7780/supabase/"
echo "  - Neon:           http://localhost:7780/neon/"
echo ""
echo "🛑 To stop the stack, run: ./stop-mcp.sh"
