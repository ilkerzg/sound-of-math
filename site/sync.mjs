import { copyFileSync, existsSync, mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const source = fileURLToPath(new URL('../', import.meta.url));
const output = fileURLToPath(new URL('./public/', import.meta.url));

function include(file, dest) {
  if (!existsSync(source + file) && existsSync(output + dest)) return;
  mkdirSync(dirname(output + dest), { recursive: true });
  copyFileSync(source + file, output + dest);
}

for (const file of [
  'library/interface.scd',
  'library/instruments.scd',
  'library/motion.scd',
  'library/foley.scd',
  'library/material.scd',
  'audio/instruments.scd',
  'audio/presets.scd',
  'audio/score.scd',
  'audio/effects.scd',
]) {
  include(file, 'patches/' + file);
}
include('media/preview.mp4', 'film.mp4');
include('media/cover.jpg', 'cover.jpg');
