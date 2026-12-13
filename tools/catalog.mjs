import { readFileSync, writeFileSync } from 'node:fs';

const readme = new URL('../README.md', import.meta.url);
const data = JSON.parse(
  readFileSync(new URL('../site/public/catalog.json', import.meta.url)),
);
const heading = '## All sounds';
const names = {
  Foley: 'Foley SFX',
  Motion: 'Motion SFX',
  Interface: 'Interface SFX',
  Materials: 'Material SFX',
  Instruments: 'Instrument presets',
  Notes: 'Chromatic notes',
  Rhythms: 'Drum patterns',
};
const lines = [
  readFileSync(readme, 'utf8').split(heading)[0].trimEnd(),
  '',
  heading,
  '',
  'Each name links to the 24-bit stereo WAV. [Browse by sound and equation](https://soundofmath.vercel.app).',
];
for (const [group, title] of Object.entries(names)) {
  const rows = data.filter((item) => item.group === group);
  lines.push(
    '',
    '<details>',
    `<summary>${title} (${rows.length})</summary>`,
    '',
  );
  for (const family of new Set(rows.map((item) => item.family))) {
    if (group !== 'Rhythms' && group !== 'Notes')
      lines.push(`**${family}**`, '');
    for (const item of rows.filter((r) => r.family === family)) {
      const info = item.bpm
        ? `${item.bpm} BPM`
        : item.midi != null
          ? `${Number(item.params.freq.toFixed(2))} Hz`
          : `${item.duration.toFixed(2)} s`;
      lines.push(`- [${item.name}](site/public${item.url}) (${info})`);
    }
    lines.push('');
  }
  lines.push('</details>');
}
writeFileSync(readme, lines.join('\n') + '\n');
