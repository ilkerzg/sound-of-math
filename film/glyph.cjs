const fs = require('fs'),
  { createCanvas, Path2D } = require('@napi-rs/canvas'),
  mj = require('./math.cjs');
const SIZE = 4096,
  canvas = createCanvas(SIZE, SIZE),
  c = canvas.getContext('2d');
let ax = 2,
  ay = 2,
  row = 0,
  memo = new Map();
const tile = (key, w, h, paint) => {
  if (memo.has(key)) return memo.get(key);
  w = Math.ceil(w) + 12;
  h = Math.ceil(h) + 12;
  if (ax + w >= SIZE) {
    ay += row + 4;
    ax = 2;
    row = 0;
  }
  if (ay + h >= SIZE) throw Error('atlas exceeds limit');
  let o = { tx: ax, ty: ay, tw: w, th: h };
  c.save();
  c.translate(ax + 6, ay + 6);
  c.fillStyle = '#fff';
  paint(c);
  c.restore();
  memo.set(key, o);
  ax += w + 4;
  row = Math.max(row, h);
  return o;
};
const sym = (d, id) => {
  let s = 0.228;
  if (memo.has(d)) return memo.get(d);
  let p = new Path2D(d);
  let [x, y, x1, y1] = p.computeTightBounds();
  if (!isFinite(x)) throw Error('bad ' + id);
  let o = tile(d, (x1 - x) * s, (y1 - y) * s, (c) => {
    c.scale(s, -s);
    c.translate(-x, -y1);
    c.fill(p);
  });
  return Object.assign(o, {
    x: x - 6 / s,
    y: -y1 - 6 / s,
    w: o.tw / s,
    h: o.th / s,
    id,
  });
};
const solid = tile('#bar', 16, 16, (c) => c.fillRect(0, 0, 16, 16));
let rect = { tx: solid.tx + 8, ty: solid.ty + 8, tw: 12, th: 12, id: '#bar' };
function fit(l) {
  let x1 = Math.min(...l.map((g) => g.x)),
    x2 = Math.max(...l.map((g) => g.x + g.w)),
    y1 = Math.min(...l.map((g) => g.y)),
    y2 = Math.max(...l.map((g) => g.y + g.h));
  l.forEach((g) => {
    g.x += g.w / 2 - (x1 + x2) / 2;
    g.y += g.h / 2 - (y1 + y2) / 2;
  });
  return { list: l, w: x2 - x1, h: y2 - y1 };
}
const cache = new Map();
function math(tex) {
  if (cache.has(tex)) return cache.get(tex);
  let svg = mj(tex);
  if (svg.includes('merror') || svg.includes('<text'))
    throw Error(tex + '\n' + svg.slice(0, 400));
  let a = [{ x: 0, y: 0, sx: 1, sy: 1 }],
    list = [];
  for (let m of svg.matchAll(/<(\/?)(g|path|rect)\b([^>]*)>/g)) {
    if (m[1]) {
      if (m[2] === 'g') a.pop();
      continue;
    }
    let g = m[2],
      att = m[3],
      { x, y, sx, sy } = a.at(-1),
      d = Object.fromEntries(
        [...att.matchAll(/([\w-]+)="([^"]*)"/g)].map((v) => [v[1], v[2]]),
      );
    if (d.transform)
      for (let t of d.transform.matchAll(/(\w+)\(([^)]*)\)/g)) {
        let v = t[2].split(/[, ]+/).map(Number);
        if (t[1] === 'translate') {
          x += sx * v[0];
          y += sy * (v[1] || 0);
        } else if (t[1] === 'scale') {
          sx *= v[0];
          sy *= v[1] ?? v[0];
        } else throw Error(t[0]);
      }
    if (g === 'g') {
      a.push({ x, y, sx, sy });
      continue;
    }
    if (g === 'path') {
      if (!d.d) continue;
      let s = sym(d.d, d['data-c']);
      list.push({
        ...s,
        x: x + s.x * sx,
        y: y - s.y * sy,
        w: s.w * sx,
        h: -s.h * sy,
      });
    }
    if (g === 'rect') {
      let w = Number(d.width) * sx,
        h = Number(d.height) * sy;
      list.push({
        ...rect,
        x: x + (+d.x || 0) * sx,
        y: y + (+d.y || 0) * sy + Math.min(0, h),
        w,
        h: Math.abs(h),
      });
    }
  }
  let out = fit(list);
  cache.set(tex, out);
  return out;
}
function textLine(str, tracking = 0.18, font = '600 104px "Avenir Next"') {
  let list = [],
    x = 0;
  c.font = font;
  for (let ch of str) {
    let m = c.measureText(ch);
    if (ch != ' ') {
      let w = m.actualBoundingBoxRight + m.actualBoundingBoxLeft,
        h = m.actualBoundingBoxAscent + m.actualBoundingBoxDescent;
      let s = tile(font + ch, w, h, (ctx) => {
        ctx.font = font;
        ctx.fillText(ch, m.actualBoundingBoxLeft, m.actualBoundingBoxAscent);
      });
      list.push({
        ...s,
        id: ch,
        x: x + ((-m.actualBoundingBoxLeft - 6) / 104) * 1000,
        y: ((-m.actualBoundingBoxAscent - 6) / 104) * 1000,
        w: (s.tw / 104) * 1000,
        h: (s.th / 104) * 1000,
      });
    }
    x += (m.width / 104) * 1000 + tracking * 1000;
  }
  return fit(list);
}
function save() {
  let px = canvas.data(),
    out = Buffer.alloc(SIZE * SIZE);
  for (let i = 0; i < out.length; i++) out[i] = px[i * 4 + 3];
  console.log('Glyph atlas', memo.size, 'sprites,' + (ay + row) + ' rows');
  fs.writeFileSync('atlas.bin', out);
}
module.exports = { math, textLine, save };
