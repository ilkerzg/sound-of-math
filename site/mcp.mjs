import { equation, excerpt } from './lib/equations.mjs';
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { z } from 'zod';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { search, details, types } from './lib/browse.mjs';
const base = new URL('./public/', import.meta.url);
const data = JSON.parse(readFileSync(new URL('catalog.json', base), 'utf8'));
const server = new McpServer({ name: 'sound-of-math', version: '1.0.0' });
const annotations = {
  readOnlyHint: true,
  destructiveHint: false,
  idempotentHint: true,
  openWorldHint: false,
};
const asText = (value) => ({
  content: [{ type: 'text', text: JSON.stringify(value) }],
});
const missing = () => ({
  isError: true,
  content: [
    { type: 'text', text: 'No such sound ID. Use search_sounds first.' },
  ],
});
const resolve = (item) => fileURLToPath(new URL('.' + item.url, base));
server.registerTool(
  'search_sounds',
  {
    description:
      'Find downloadable WAV files by keywords, family, type or maximum duration in seconds. Results include the peak time for picture sync. Use get_sound to obtain the local file path.',
    inputSchema: {
      q: z.string().optional(),
      type: z.enum(types).optional(),
      family: z.string().optional(),
      group: z.string().optional(),
      maxDuration: z.number().positive().optional(),
      limit: z.number().int().min(1).max(30).default(8),
      offset: z.number().int().min(0).default(0),
    },
    annotations,
  },
  async (args) => {
    const { total, results, offset } = search(data, args);
    return asText({
      total,
      offset,
      results: results.map(
        ({ id, name, family, type, duration, peakTime }) => ({
          id,
          name,
          family,
          type,
          duration,
          peakTime,
        }),
      ),
    });
  },
);
server.registerTool(
  'get_sound',
  {
    description:
      'Return a local WAV path, format, SHA-256, synthesis parameters and the file containing the SuperCollider definition.',
    inputSchema: { id: z.string() },
    annotations,
  },
  async ({ id }) => {
    const item = data.find((row) => row.id === id);
    if (!item) return missing();
    return asText({
      ...details(item),
      path: resolve(item),
      sourcePath: fileURLToPath(new URL('../' + item.source, import.meta.url)),
    });
  },
);
server.registerTool(
  'get_patch',
  {
    description:
      'Read the SuperCollider source module for an existing sound and its selected parameter values. No code is executed.',
    inputSchema: { id: z.string() },
    annotations,
  },
  async ({ id }) => {
    const item = data.find((row) => row.id === id);
    if (!item) return missing();
    const code = readFileSync(
      new URL('../' + item.source, import.meta.url),
      'utf8',
    );
    return asText({
      id,
      patch: item.patch,
      params: item.params,
      file: item.source,
      equation: equation(item),
      snippet: excerpt(item, code),
      code,
    });
  },
);
await server.connect(new StdioServerTransport());
