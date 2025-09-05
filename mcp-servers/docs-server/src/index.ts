#!/usr/bin/env node

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js';
import fs from 'fs-extra';
import path from 'path';
import mime from 'mime-types';

class DocsMCPServer {
  private server: Server;
  private docsPath: string;

  constructor() {
    this.docsPath = process.env.DOCS_PATH || path.join(process.env.HOME || '', '.dev/docs');
    
    this.server = new Server(
      {
        name: 'docs-mcp-server',
        version: '1.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    this.setupToolHandlers();
  }

  private setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => {
      return {
        tools: [
          {
            name: 'docs_search',
            description: 'Search for content in local documentation',
            inputSchema: {
              type: 'object',
              properties: {
                query: {
                  type: 'string',
                  description: 'Search query to find in documentation',
                },
                framework: {
                  type: 'string',
                  description: 'Framework to search in (next, typescript, tailwind, supabase, neon)',
                  enum: ['next', 'typescript', 'tailwind', 'supabase', 'neon', 'all'],
                  default: 'all',
                },
              },
              required: ['query'],
            },
          },
          {
            name: 'docs_read',
            description: 'Read a specific documentation file',
            inputSchema: {
              type: 'object',
              properties: {
                path: {
                  type: 'string',
                  description: 'Path to the documentation file (e.g., next/routing/page)',
                },
              },
              required: ['path'],
            },
          },
          {
            name: 'docs_list',
            description: 'List available documentation files',
            inputSchema: {
              type: 'object',
              properties: {
                framework: {
                  type: 'string',
                  description: 'Framework to list files for',
                  enum: ['next', 'typescript', 'tailwind', 'supabase', 'neon', 'all'],
                  default: 'all',
                },
              },
            },
          },
          {
            name: 'docs_get_url',
            description: 'Get the local URL for a documentation path',
            inputSchema: {
              type: 'object',
              properties: {
                path: {
                  type: 'string',
                  description: 'Documentation path (e.g., next/routing/page)',
                },
              },
              required: ['path'],
            },
          },
        ],
      };
    });

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'docs_search':
            return await this.searchDocs(args?.query as string, (args?.framework as string) || 'all');
          case 'docs_read':
            return await this.readDoc(args?.path as string);
          case 'docs_list':
            return await this.listDocs((args?.framework as string) || 'all');
          case 'docs_get_url':
            return await this.getDocUrl(args?.path as string);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Error: ${error instanceof Error ? error.message : String(error)}`,
            },
          ],
        };
      }
    });
  }

  private async searchDocs(query: string, framework: string) {
    const results: Array<{path: string, content: string, framework: string}> = [];
    
    const frameworks = framework === 'all' 
      ? ['next', 'typescript', 'tailwind', 'supabase', 'neon']
      : [framework];

    for (const fw of frameworks) {
      const frameworkPath = path.join(this.docsPath, fw);
      if (await fs.pathExists(frameworkPath)) {
        const files = await this.findFiles(frameworkPath, ['.html', '.md', '.txt']);
        
        for (const file of files) {
          try {
            const content = await fs.readFile(file, 'utf-8');
            if (content.toLowerCase().includes(query.toLowerCase())) {
              const relativePath = path.relative(frameworkPath, file);
              results.push({
                path: relativePath,
                content: content.substring(0, 500) + (content.length > 500 ? '...' : ''),
                framework: fw
              });
            }
          } catch (error) {
            // Skip files that can't be read
          }
        }
      }
    }

    if (results.length === 0) {
      return {
        content: [
          {
            type: 'text',
            text: `No results found for "${query}" in ${framework} documentation.`,
          },
        ],
      };
    }

    const resultText = results.map(r => 
      `**${r.framework}/${r.path}**\n${r.content}\n---`
    ).join('\n\n');

    return {
      content: [
        {
          type: 'text',
          text: `Found ${results.length} results for "${query}":\n\n${resultText}`,
        },
      ],
    };
  }

  private async readDoc(docPath: string) {
    // Handle different path formats
    const normalizedPath = docPath.startsWith('/') ? docPath.slice(1) : docPath;
    const fullPath = path.join(this.docsPath, normalizedPath);
    
    if (!await fs.pathExists(fullPath)) {
      throw new Error(`Documentation file not found: ${docPath}`);
    }

    const stats = await fs.stat(fullPath);
    if (stats.isDirectory()) {
      // If it's a directory, look for index.html
      const indexPath = path.join(fullPath, 'index.html');
      if (await fs.pathExists(indexPath)) {
        const content = await fs.readFile(indexPath, 'utf-8');
        return {
          content: [
            {
              type: 'text',
              text: content,
            },
          ],
        };
      } else {
        // List directory contents
        const files = await fs.readdir(fullPath);
        return {
          content: [
            {
              type: 'text',
              text: `Directory: ${docPath}\n\nFiles:\n${files.map(f => `- ${f}`).join('\n')}`,
            },
          ],
        };
      }
    } else {
      const content = await fs.readFile(fullPath, 'utf-8');
      return {
        content: [
          {
            type: 'text',
            text: content,
          },
        ],
      };
    }
  }

  private async listDocs(framework: string) {
    const frameworks = framework === 'all' 
      ? ['next', 'typescript', 'tailwind', 'supabase', 'neon']
      : [framework];

    const results: Array<{framework: string, files: string[]}> = [];

    for (const fw of frameworks) {
      const frameworkPath = path.join(this.docsPath, fw);
      if (await fs.pathExists(frameworkPath)) {
        const files = await this.findFiles(frameworkPath, ['.html', '.md', '.txt']);
        const relativeFiles = files.map(f => path.relative(frameworkPath, f));
        results.push({ framework: fw, files: relativeFiles });
      }
    }

    const resultText = results.map(r => 
      `**${r.framework}**:\n${r.files.map(f => `  - ${f}`).join('\n')}`
    ).join('\n\n');

    return {
      content: [
        {
          type: 'text',
          text: resultText || 'No documentation files found.',
        },
      ],
    };
  }

  private async getDocUrl(docPath: string) {
    const normalizedPath = docPath.startsWith('/') ? docPath.slice(1) : docPath;
    const url = `http://localhost:7780/${normalizedPath}`;
    
    return {
      content: [
        {
          type: 'text',
          text: `Local documentation URL: ${url}`,
        },
      ],
    };
  }

  private async findFiles(dir: string, extensions: string[]): Promise<string[]> {
    const files: string[] = [];
    
    try {
      const entries = await fs.readdir(dir, { withFileTypes: true });
      
      for (const entry of entries) {
        const fullPath = path.join(dir, entry.name);
        
        if (entry.isDirectory()) {
          const subFiles = await this.findFiles(fullPath, extensions);
          files.push(...subFiles);
        } else if (entry.isFile()) {
          const ext = path.extname(entry.name).toLowerCase();
          if (extensions.includes(ext)) {
            files.push(fullPath);
          }
        }
      }
    } catch (error) {
      // Skip directories that can't be read
    }
    
    return files;
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Docs MCP server running on stdio');
  }
}

const server = new DocsMCPServer();
server.run().catch(console.error);
