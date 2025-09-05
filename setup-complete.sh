#!/bin/bash

# Complete MCP Stack Setup Script
echo "🚀 Setting up MCP Stack with Local Docs..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Create docs folders if they don't exist
echo "📁 Creating docs folder structure..."
mkdir -p ~/.dev/docs/{next,typescript,tailwind,supabase,neon}

# Create placeholder content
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
    <p>This is a placeholder. Replace with actual Next.js documentation.</p>
</body>
</html>
EOF

cat > ~/.dev/docs/typescript/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>TypeScript Documentation</title>
    <style>body{font-family:Arial,sans-serif;margin:40px;}</style>
</head>
<body>
    <h1>TypeScript Documentation</h1>
    <p>Local TypeScript docs will be mirrored here.</p>
    <p>This is a placeholder. Replace with actual TypeScript documentation.</p>
</body>
</html>
EOF

cat > ~/.dev/docs/tailwind/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Tailwind Documentation</title>
    <style>body{font-family:Arial,sans-serif;margin:40px;}</style>
</head>
<body>
    <h1>Tailwind Documentation</h1>
    <p>Local Tailwind docs will be mirrored here.</p>
    <p>This is a placeholder. Replace with actual Tailwind documentation.</p>
</body>
</html>
EOF

cat > ~/.dev/docs/supabase/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Supabase Documentation</title>
    <style>body{font-family:Arial,sans-serif;margin:40px;}</style>
</head>
<body>
    <h1>Supabase Documentation</h1>
    <p>Local Supabase docs will be mirrored here.</p>
    <p>This is a placeholder. Replace with actual Supabase documentation.</p>
</body>
</html>
EOF

cat > ~/.dev/docs/neon/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Neon Documentation</title>
    <style>body{font-family:Arial,sans-serif;margin:40px;}</style>
</head>
<body>
    <h1>Neon Documentation</h1>
    <p>Local Neon docs will be mirrored here.</p>
    <p>This is a placeholder. Replace with actual Neon documentation.</p>
</body>
</html>
EOF

# Start the working docs server
echo "🐳 Starting docs server..."
docker compose -f docker-compose.working.yml up -d

# Wait for container to start
sleep 3

# Check if docs server is working
if curl -s http://localhost:7780/next/ > /dev/null; then
    echo "✅ Docs server is running successfully!"
else
    echo "❌ Docs server failed to start"
    exit 1
fi

echo ""
echo "🎉 MCP Stack Setup Complete!"
echo ""
echo "✅ Working Components:"
echo "  - Docs Server: http://localhost:7780"
echo "  - Next.js:     http://localhost:7780/next/"
echo "  - TypeScript:  http://localhost:7780/typescript/"
echo "  - Tailwind:    http://localhost:7780/tailwind/"
echo "  - Supabase:    http://localhost:7780/supabase/"
echo "  - Neon:        http://localhost:7780/neon/"
echo ""
echo "📚 Reference Files:"
echo "  - .agents/refs/ - Quick reference files for coding agents"
echo "  - vscode-settings-example.json - VS Code MCP configuration"
echo ""
echo "⚠️  MCP Services Status:"
echo "  - Browser Tools: Not available (registry access issue)"
echo "  - Puppeteer:    Not available (registry access issue)"
echo "  - Stripe:       Not available (registry access issue)"
echo ""
echo "🔧 Next Steps:"
echo "  1. Mirror actual documentation to ~/.dev/docs/ folders"
echo "  2. Configure VS Code with MCP settings"
echo "  3. Build custom MCP servers if needed (see mcp-servers/ folder)"
echo "  4. Monitor for MCP image registry access restoration"
echo ""
echo "📖 See MCP-IMAGES-ISSUE.md for details on MCP service alternatives"
