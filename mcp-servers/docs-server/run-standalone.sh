#!/bin/bash

# Standalone MCP Server Runner
# This script runs the MCP server directly without Docker for Cursor integration

# Set the docs path
export DOCS_PATH="$HOME/.dev/docs"

# Change to the server directory
cd "$(dirname "$0")"

# Check if node_modules exists, if not install dependencies
if [ ! -d "node_modules" ]; then
    echo "Installing dependencies..."
    npm install
fi

# Build if dist doesn't exist
if [ ! -d "dist" ]; then
    echo "Building TypeScript..."
    npm run build
fi

# Run the MCP server
echo "Starting docs MCP server..."
node dist/index.js
