# Cursor MCP Integration Setup

## ✅ MCP Server Added to Cursor

Your custom docs MCP server has been successfully configured in Cursor!

### 🔧 Configuration Details

**Location**: `~/Library/Application Support/Cursor/User/settings.json`

**MCP Server Configuration**:
```json
{
  "machine.contextProtocol.servers": {
    "docs-server": {
      "command": "/Users/elliotnoteware/Documents/doc-mcp-eltron/mcp-servers/docs-server/run-standalone.sh"
    }
  }
}
```

### 🚀 Available MCP Tools

Your docs MCP server provides these tools to Cursor:

1. **`docs_search`** - Search for content in local documentation
   - Parameters: `query` (string), `framework` (optional: next, typescript, tailwind, supabase, neon, all)

2. **`docs_read`** - Read a specific documentation file
   - Parameters: `path` (string) - e.g., "next/routing/page"

3. **`docs_list`** - List available documentation files
   - Parameters: `framework` (optional: next, typescript, tailwind, supabase, neon, all)

4. **`docs_get_url`** - Get the local URL for a documentation path
   - Parameters: `path` (string) - e.g., "next/routing/page"

### 📚 Documentation URLs

- **Next.js**: http://localhost:7780/next/
- **TypeScript**: http://localhost:7780/typescript/
- **Tailwind**: http://localhost:7780/tailwind/
- **Supabase**: http://localhost:7780/supabase/
- **Neon**: http://localhost:7780/neon/

### 🔄 How to Use

1. **Restart Cursor** to load the new MCP configuration
2. **Start the docs server** (if not already running):
   ```bash
   ./start-complete.sh
   ```
3. **Use in Cursor**: The MCP tools will be available in Cursor's AI features

### 🧪 Testing

Test the MCP server:
```bash
./test-mcp.sh
```

### 🛠️ Troubleshooting

**If MCP server doesn't work:**

1. **Check if docs server is running**:
   ```bash
   docker ps --filter "name=docs-nginx"
   ```

2. **Test standalone MCP server**:
   ```bash
   cd mcp-servers/docs-server
   ./run-standalone.sh
   ```

3. **Check Cursor logs** for MCP connection errors

4. **Verify configuration**:
   ```bash
   cat ~/Library/Application\ Support/Cursor/User/settings.json | grep -A 10 "machine.contextProtocol"
   ```

### 📝 Example Usage in Cursor

Once configured, you can ask Cursor things like:
- "Search the Next.js documentation for routing information"
- "Read the TypeScript documentation about type narrowing"
- "List all available Tailwind documentation files"
- "Get the local URL for the Supabase auth documentation"

The MCP server will automatically search through your local documentation mirrors and provide relevant information!
