FROM node:22-alpine

# Install dependencies
WORKDIR /app
COPY package*.json ./
RUN npm install

# Copy source code
COPY . .

# Build the application
RUN npm run build

# Remove dev dependencies
RUN npm prune --omit=dev

# Create docs directory
RUN mkdir -p /docs

# Expose port (for health checks)
EXPOSE 3000

# Set environment variables
ENV DOCS_PATH=/docs
ENV NODE_ENV=production

# No health check needed for MCP servers (they run on stdio)

# Run the MCP server in a way that keeps it alive
# Since MCP servers expect stdio communication, we need to keep stdin open
CMD ["sh", "-c", "tail -f /dev/null | node dist/index.js"]
