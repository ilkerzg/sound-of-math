import assert from 'node:assert/strict';
import fs from 'node:fs';
import katex from 'katex';
import { equation, excerpt } from './lib/equations.mjs';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StdioClientTransport } from '@modelcontextprotocol/sdk/client/stdio.js';
import { search } from './lib/browse.mjs';
const root = new URL('./', import.meta.url);
const all = JSON.parse(fs.readFileSync(new URL('public/catalog.json', root)));
const hash = (b) => createHash('sha256').update(b).digest('hex');
for (const [type, n] of Object.entries({
  sfx: 236,
  instrument: 64,
  note: 12,
  rhythm: 5,
}))
  assert.equal(search(all, { type }).total, n);
for (const k of ['id', 'url', 'sha256'])
  assert.equal(new Set(all.map((r) => r[k])).size, all.length);
assert.equal(all.length, 317);
assert.equal(search(all, { group: 'Foley' }).total, 36);
assert.equal(search(all, { q: 'props' }).total, 20);
assert.equal(search(all, { q: 'doppler' }).results[0].id, 'foley-train-horn');
assert.equal(search(all, { family: 'Film gear' }).total, 4);
assert.equal(search(all, { q: 'revised' }).total, 10);
for (const r of all) {
  const model = equation(r);
  for (const value of [model.latex, model.detail]) {
    assert.doesNotMatch(value, /NaN|undefined|Infinity/);
    katex.renderToString(value, { throwOnError: true, strict: 'error' });
  }
  const code = excerpt(
    r,
    fs.readFileSync(new URL('../' + r.source, root), 'utf8'),
  );
  assert(code.length > 40 && !code.includes('undefined'), r.id);
  if (r.patch.startsWith('fx'))
    assert(code.includes(r.id) && code.includes(r.patch), r.id);
  const data = fs.readFileSync(new URL('public' + r.url, root));
  assert.equal(hash(data), r.sha256, r.id);
  assert.equal(data.length, r.bytes);
  assert.equal(r.wave.length, 144);
  assert(r.peakTime >= 0 && r.peakTime <= r.duration);
  assert(fs.existsSync(new URL('../' + r.source, root)));
}
console.log(
  'Verified the identity, source, timing, sizes and hashes of all 317 WAVs.',
);
const cli = new Client({ name: 'sound-of-math-test', version: '1.0.0' });
await cli.connect(
  new StdioClientTransport({
    command: process.execPath,
    args: [fileURLToPath(new URL('./mcp.mjs', root))],
  }),
);
const call = async (name, args) =>
  JSON.parse((await cli.callTool({ name, arguments: args })).content[0].text);
try {
  assert.equal(cli.getServerVersion().name, 'sound-of-math');
  assert.equal((await cli.listTools()).tools.length, 3);
  const found = await call('search_sounds', {
    q: 'click',
    type: 'sfx',
    maxDuration: 0.5,
  });
  assert(found.results.length && found.results.every((x) => x.duration <= 0.5));
  const id = found.results[0].id;
  const sound = await call('get_sound', { id });
  assert.equal(hash(fs.readFileSync(sound.path)), sound.sha256);
  const recipe = await call('get_patch', { id });
  assert(recipe.code.includes(recipe.patch));
  assert(
    (await cli.callTool({ name: 'get_sound', arguments: { id: 'missing' } }))
      .isError,
  );
  console.log(
    'MCP search, local WAV, SuperCollider lookup and unknown ID checks passed.',
  );
} finally {
  await cli.close();
}
if (process.env.BASE_URL) {
  const get = (path) => fetch(new URL(path, process.env.BASE_URL));
  const a = await (
    await get('/api/sounds?q=click&type=sfx&maxDuration=0.5&limit=2')
  ).json();
  assert.equal(a.results.length, 2);
  const r = await (await get('/api/sounds/' + a.results[0].id)).json();
  assert.equal(
    hash(Buffer.from(await (await get(r.url)).arrayBuffer())),
    r.sha256,
  );
  assert((await get(r.sourceUrl)).ok);
  assert.equal((await get('/api/sounds?limit=-1')).status, 400);
  assert.equal((await get('/api/sounds/nonexistent')).status, 404);
  for (const url of [
    '/',
    '/openapi.json',
    '/llms.txt',
    '/film.mp4',
    '/catalog.json',
  ])
    assert((await get(url)).ok);
  console.log(
    'HTTP routes, audio download, source and error responses passed.',
  );
}
