const extra = {
  Motion: 'transition whoosh sweep swoosh flyby',
  Interface: 'interface ui digital button feedback',
  Materials: 'physical foley material',
  Instruments: 'pitched playable tone synth',
  Notes: 'pitch chromatic note',
  Rhythms: 'music groove beat drums',
};
const cues = {
  'Key clicks': 'clicks type typing mechanical mouse tap',
  'Soft pops': 'cute tap bubble',
  'Air sweeps': 'air wind swipe',
  'Clock risers': 'rise build tension',
  'Reverse bells': 'reversed swell',
  Confirmation: 'success confirm positive notify notification',
  'Startup chords': 'boot chime startup',
  'Soft Impact': 'thump punch knock hit impact',
  Glass: 'bright fragile ring ding',
  'Digital glitches': 'digital glitch error computer',
  Water: 'drip drop splash liquid',
  Metal: 'metallic clang strike',
  Wood: 'knock wood wooden hit',
};
export const types = ['sfx', 'instrument', 'note', 'rhythm'];
export function match(item, filters) {
  const { q = '', type = '', family = '', group = '', maxDuration } = filters;
  if (
    (type && item.type !== type) ||
    (group && group !== item.group) ||
    (family && item.family !== family) ||
    (maxDuration != null && item.duration > +maxDuration)
  )
    return false;
  const haystack = [
    item.name,
    item.id,
    item.family,
    item.type,
    item.group,
    item.patch,
    item.bpm,
    extra[item.group],
    cues[item.family],
  ]
    .join(' ')
    .toLowerCase();
  return q
    .toLowerCase()
    .trim()
    .split(/\s+/)
    .every((word) => haystack.includes(word));
}
export function details(item) {
  const { wave, ...rest } = item;
  return {
    ...rest,
    format: 'wav',
    sampleRate: 48000,
    bitDepth: 24,
    channels: 2,
    sourceUrl: '/patches/' + item.source,
  };
}
export function search(items, filters) {
  const { limit = 20, offset = 0 } = filters;
  const matches = items.filter((row) => match(row, filters));
  return {
    total: matches.length,
    offset: +offset,
    results: matches.slice(+offset, +offset + +limit).map(details),
  };
}
