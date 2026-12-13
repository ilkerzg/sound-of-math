import { equation } from '../../../../lib/equations.mjs';
import library from '../../../../public/catalog.json';
import { details } from '../../../../lib/browse.mjs';
export async function GET(request, { params }) {
  const { id } = await params;
  const item = library.find((x) => x.id === id);
  return item
    ? Response.json({ ...details(item), equation: equation(item) })
    : Response.json({ error: 'Unknown sound.' }, { status: 404 });
}
