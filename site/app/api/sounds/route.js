import library from '../../../public/catalog.json';
import { search, types } from '../../../lib/browse.mjs';
export async function GET(request) {
  const filters = Object.fromEntries(new URL(request.url).searchParams);
  const error = (msg) => Response.json({ error: msg }, { status: 400 });
  for (const k of Object.keys(filters))
    if (
      ![
        'q',
        'type',
        'family',
        'group',
        'maxDuration',
        'limit',
        'offset',
      ].includes(k)
    )
      return error('Unknown filter: ' + k);
  if (filters.type && !types.includes(filters.type))
    return error('Choose sfx, instrument, note or rhythm.');
  for (const k of ['limit', 'offset']) {
    const v = filters[k];
    if (
      v !== undefined &&
      (!/^\d+$/.test(v) ||
        !Number.isSafeInteger(+v) ||
        (k === 'limit' && (+v < 1 || +v > 100)))
    )
      return error('Use a nonnegative offset and a limit of 1 to 100.');
  }
  if (
    filters.maxDuration != null &&
    (!Number.isFinite(+filters.maxDuration) || +filters.maxDuration <= 0)
  )
    return error('maxDuration must be positive, in seconds.');
  return Response.json(search(library, filters));
}
