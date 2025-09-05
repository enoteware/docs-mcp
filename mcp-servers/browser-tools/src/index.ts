#!/usr/bin/env node

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js';
import puppeteer from 'puppeteer';

class BrowserToolsMCPServer {
  private server: Server;
  private browser: any = null;

  constructor() {
    this.server = new Server(
      {
        name: 'browser-tools-mcp',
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
            name: 'browser_navigate',
            description: 'Navigate to a URL in the browser',
            inputSchema: {
              type: 'object',
              properties: {
                url: {
                  type: 'string',
                  description: 'The URL to navigate to',
                },
              },
              required: ['url'],
            },
          },
          {
            name: 'browser_screenshot',
            description: 'Take a screenshot of the current page',
            inputSchema: {
              type: 'object',
              properties: {
                fullPage: {
                  type: 'boolean',
                  description: 'Whether to capture the full page',
                  default: false,
                },
              },
            },
          },
          {
            name: 'browser_click',
            description: 'Click on an element',
            inputSchema: {
              type: 'object',
              properties: {
                selector: {
                  type: 'string',
                  description: 'CSS selector for the element to click',
                },
              },
              required: ['selector'],
            },
          },
        ],
      };
    });

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'browser_navigate':
            return await this.navigate(args.url);
          case 'browser_screenshot':
            return await this.screenshot(args.fullPage || false);
          case 'browser_click':
            return await this.click(args.selector);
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

  private async ensureBrowser() {
    if (!this.browser) {
      this.browser = await puppeteer.launch({
        headless: true,
        args: ['--no-sandbox', '--disable-setuid-sandbox'],
      });
    }
    return this.browser;
  }

  private async navigate(url: string) {
    const browser = await this.ensureBrowser();
    const page = await browser.newPage();
    await page.goto(url);
    const title = await page.title();
    return {
      content: [
        {
          type: 'text',
          text: `Navigated to ${url}. Page title: ${title}`,
        },
      ],
    };
  }

  private async screenshot(fullPage: boolean) {
    const browser = await this.ensureBrowser();
    const pages = await browser.pages();
    if (pages.length === 0) {
      throw new Error('No pages available. Navigate to a URL first.');
    }
    const page = pages[0];
    const screenshot = await page.screenshot({ fullPage });
    const base64 = screenshot.toString('base64');
    return {
      content: [
        {
          type: 'text',
          text: `Screenshot taken (${fullPage ? 'full page' : 'viewport'}): data:image/png;base64,${base64}`,
        },
      ],
    };
  }

  private async click(selector: string) {
    const browser = await this.ensureBrowser();
    const pages = await browser.pages();
    if (pages.length === 0) {
      throw new Error('No pages available. Navigate to a URL first.');
    }
    const page = pages[0];
    await page.click(selector);
    return {
      content: [
        {
          type: 'text',
          text: `Clicked on element: ${selector}`,
        },
      ],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Browser Tools MCP server running on stdio');
  }
}

const server = new BrowserToolsMCPServer();
server.run().catch(console.error);
