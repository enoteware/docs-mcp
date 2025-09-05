#!/bin/bash

# Documentation Mirroring Script
# Downloads and mirrors official documentation to local docs server

set -e

DOCS_DIR="$HOME/.dev/docs"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "🔄 Starting documentation mirroring process..."

# Create docs directory if it doesn't exist
mkdir -p "$DOCS_DIR"

# Function to download and process a website
mirror_site() {
    local name="$1"
    local url="$2"
    local target_dir="$DOCS_DIR/$name"
    
    echo "📥 Mirroring $name documentation from $url..."
    
    # Create target directory
    mkdir -p "$target_dir"
    
    # Use wget to mirror the site
    wget \
        --recursive \
        --no-clobber \
        --page-requisites \
        --html-extension \
        --convert-links \
        --restrict-file-names=windows \
        --domains "$(echo "$url" | sed 's|https\?://||' | cut -d'/' -f1)" \
        --no-parent \
        --directory-prefix="$target_dir" \
        --wait=1 \
        --random-wait \
        --user-agent="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36" \
        "$url" || {
        echo "⚠️  Failed to mirror $name from $url"
        echo "   This might be due to rate limiting or access restrictions"
        echo "   You can manually download and place files in $target_dir"
        return 1
    }
    
    echo "✅ Successfully mirrored $name documentation"
}

# Function to create a simple index if mirroring fails
create_fallback_index() {
    local name="$1"
    local url="$2"
    local target_dir="$DOCS_DIR/$name"
    
    mkdir -p "$target_dir"
    
    cat > "$target_dir/index.html" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>$name Documentation</title>
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; margin: 40px; line-height: 1.6; }
        .container { max-width: 800px; margin: 0 auto; }
        .header { border-bottom: 2px solid #e1e5e9; padding-bottom: 20px; margin-bottom: 30px; }
        .content { margin-bottom: 30px; }
        .link { display: inline-block; background: #007acc; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin: 10px 10px 10px 0; }
        .link:hover { background: #005a9e; }
        .note { background: #f8f9fa; border-left: 4px solid #007acc; padding: 15px; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>$name Documentation</h1>
            <p>Local documentation mirror for coding agents</p>
        </div>
        
        <div class="content">
            <div class="note">
                <strong>Note:</strong> This is a placeholder page. The actual $name documentation should be mirrored here.
            </div>
            
            <h2>Quick Links</h2>
            <a href="$url" class="link" target="_blank">Official $name Documentation</a>
            
            <h2>Setup Instructions</h2>
            <p>To mirror the actual documentation:</p>
            <ol>
                <li>Run: <code>./scripts/mirror-docs.sh</code></li>
                <li>Or manually download and place files in: <code>$target_dir</code></li>
            </ol>
            
            <h2>For Coding Agents</h2>
            <p>This local mirror should contain the latest $name documentation for reference during development.</p>
        </div>
    </div>
</body>
</html>
EOF
}

# Mirror documentation sites
echo "🌐 Mirroring documentation from official sources..."

# Next.js
mirror_site "next" "https://nextjs.org/docs" || create_fallback_index "next" "https://nextjs.org/docs"

# TypeScript
mirror_site "typescript" "https://www.typescriptlang.org/docs" || create_fallback_index "typescript" "https://www.typescriptlang.org/docs"

# Tailwind CSS
mirror_site "tailwind" "https://tailwindcss.com/docs" || create_fallback_index "tailwind" "https://tailwindcss.com/docs"

# Supabase
mirror_site "supabase" "https://supabase.com/docs" || create_fallback_index "supabase" "https://supabase.com/docs"

# Neon
mirror_site "neon" "https://neon.tech/docs" || create_fallback_index "neon" "https://neon.tech/docs"

echo ""
echo "✅ Documentation mirroring complete!"
echo ""
echo "📚 Local documentation available at:"
echo "  - Next.js:     http://localhost:7780/next/"
echo "  - TypeScript:  http://localhost:7780/typescript/"
echo "  - Tailwind:    http://localhost:7780/tailwind/"
echo "  - Supabase:    http://localhost:7780/supabase/"
echo "  - Neon:        http://localhost:7780/neon/"
echo ""
echo "🔄 To update documentation, run this script again"
