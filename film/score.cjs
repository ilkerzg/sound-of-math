const fs = require('fs'),
  { math, textLine, save } = require('./glyph.cjs');
const activity = require('./activity.cjs');
const S = String.raw,
  clamp = (x) => Math.max(0, Math.min(1, x)),
  smooth = (x) => clamp(x) ** 2 * (3 - 2 * clamp(x)),
  mix = (a, b, x) => a + (b - a) * x;
const source = fs.readFileSync('../audio/score.scd', 'utf8'),
  wav = new Float32Array(fs.readFileSync('track.f32').buffer);
const beat = 60 / 110,
  st = 0.056,
  N = Math.round(wav.length / 800),
  times = [0, 8, 16, 24, 32, 40, 48, 56, 64, 68].map((x) => x * beat + st);
const read = (name) =>
  JSON.parse('[' + source.split(name + ' = [')[1].split('];')[0] + ']');
const A = read('lineA'),
  B = read('lineB'),
  kicks = read('kicks').flatMap((v, i) =>
    v.map((p) => st + (p + 4 * i) * beat),
  );
let line = [
  ...A,
  ...A.slice(0, 10).map((v) => [v[0] + 16, v[1], v[2]]),
  ...[
    [24, 76],
    [24.76, 73],
    [25.51, 69],
    [26, 68],
    [27.51, 66],
    [28, 68],
    [28.75, 71],
    [30, 63],
  ],
  ...B.map((v) => [v[0] + 32, v[1] - 12, v[2]]),
  ...B.map((v) => [v[0] + 48, v[1], v[2]]),
  [64, 66, 1.9],
  [64.77, 73, 0.66],
  [65.53, 80, 0.34],
].map(([b, n, l]) => [st + beat * b, n, beat * (l || 0.35)]);
const ivory = [0.97, 0.981, 1],
  sand = [1, 0.807, 0.53],
  cool = [0.47, 0.85, 1],
  red = [1, 0.55, 0.33],
  soft = [0.76, 0.8, 0.89];
const scenes = Array.from({ length: 10 }, () => []);
function row(k, x, y, em, max, val, col, typ = 0) {
  let obj =
    typeof val === 'string'
      ? typ === 1
        ? textLine(
            val,
            k === 0 || k === 9 ? 0.19 : 0.175,
            '600 104px "Avenir Next"',
          )
        : math(val)
      : val;
  let sc = Math.min(
    (typ === 1 ? (k === 0 || k === 9 ? 65 : 44) : em) / 1000,
    max / obj.w,
  );
  if (!typ || typ === 1)
    console.log(
      k,
      typeof val === 'string' ? val : 'dyn',
      Math.round(sc * obj.w),
      Math.round(sc * obj.h),
    );
  scenes[k].push({ x, y, sc, obj, col, typ });
}
function explain(k, x, y, width, str) {
  row(
    k,
    x,
    y,
    46,
    width,
    textLine(str, 0.006, '400 104px "Helvetica Neue"'),
    [0.9, 0.91, 0.96],
    4,
  );
}
const stripLabels = [
  'GLASS',
  'VOWEL',
  'PAD',
  'BASS',
  'KICK',
  'SNARE',
  'HATS',
  'ECHO L',
  'ECHO R',
].map((s) => textLine(s, 0.108, '600 104px "Avenir Next"'));
const names = {
  73: 'C^{\\sharp}_{5}',
  69: 'A_4',
  68: 'G^{\\sharp}_{4}',
  66: 'F^{\\sharp}_{4}',
  61: 'C^{\\sharp}_{4}',
  64: 'E_4',
};
const freqs = A.slice(0, 10).map(([t, n]) =>
  math(
    names[n] +
      '\\quad f_{' +
      n +
      '}\\approx ' +
      (440 * 2 ** ((n - 69) / 12)).toFixed(2) +
      '\\;\\mathrm{Hz}',
  ),
);
const ducks = Array.from({ length: 53 }, (_, i) =>
  math('d=' + ((100 - i) / 100).toFixed(2)),
);
row(0, 960, 116, 37, 880, 'DIFFRACTION', sand, 1);
explain(0, 960, 210, 1200, 'Higher notes vibrate faster.');
row(0, 960, 355, 139, 1210, S`f_n=440\cdot 2^{\frac{n-69}{12}}`, ivory);
row(0, 960, 512, 59, 920, freqs[0], cool, 2);
row(1, 565, 242, 31, 800, 'KICK DRUM', sand, 1);
explain(1, 565, 341, 930, 'The pitch dives to 46 Hz in 193 ms.');
row(1, 565, 485, 96, 920, S`k=\tanh(1.33\,s+c)`, ivory);
row(1, 565, 611, 64, 840, S`s=\sin(\phi_k+0.9)`, sand);
row(1, 565, 722, 48, 880, S`1660\to163\to70\to49\to46.25\;\mathrm{Hz}`, soft);
row(2, 1322, 246, 31, 890, 'SIDECHAIN', cool, 1);
explain(2, 1322, 337, 940, 'Each kick cuts bass level by up to 52%.');
row(2, 1322, 486, 100, 900, S`B_{\rm out}=d\,B_{\rm in}`, ivory);
row(2, 1322, 620, 77, 800, S`d=1-0.52\,q`, cool);
row(2, 1322, 742, 60, 800, ducks[0], sand, 3);
row(3, 960, 298, 31, 900, 'GLASS TONE', cool, 1);
explain(3, 960, 389, 1150, 'The high overtones fade first.');
row(
  3,
  960,
  521,
  94,
  1590,
  S`g_1=0.74\sin\!\big(\phi+I\sin(2.001\,\phi)\big)`,
  ivory,
);
row(
  3,
  960,
  648,
  61,
  1180,
  S`I:\quad 1.7\;\longrightarrow\;0.43\;\longrightarrow\;0.045`,
  cool,
);
row(4, 565, 196, 32, 900, 'FORMANTS', sand, 1);
explain(4, 565, 292, 950, 'Moving resonances shape a vowel.');
row(4, 565, 415, 87, 880, S`F_1=340+455u`, ivory);
row(4, 565, 529, 87, 880, S`F_2=870+415u`, ivory);
row(4, 565, 647, 87, 880, S`F_3=2610\;\mathrm{Hz}`, ivory);
row(
  4,
  565,
  762,
  53,
  850,
  S`u:\quad 0\;\longrightarrow\;1\;\longrightarrow\;0.19`,
  sand,
);
row(5, 960, 279, 32, 800, 'VIBRATO', sand, 1);
explain(5, 960, 372, 1140, 'The pitch sways 5.15 times a second.');
row(5, 960, 509, 104, 1230, S`f=f_g\,(1+0.0058\,m\,r\,v)`, ivory);
row(5, 960, 648, 72, 1200, S`v=\sin(2\pi\cdot 5.15\,t+0.5)`, sand);
row(6, 960, 116, 32, 1040, 'TIMBRE BLEND', cool, 1);
explain(6, 960, 205, 1320, 'Glass above. A vowel one octave below.');
row(6, 960, 327, 90, 1630, S`P=(1-0.73m)\,G+0.92m\,V+T`, ivory);
row(6, 960, 440, 56, 990, S`m_1=0.30\qquad m_2=0.91`, cool);
row(7, 1296, 229, 31, 800, 'STEREO DELAY', cool, 1);
explain(7, 1296, 321, 1030, 'The left echo arrives 273 ms earlier.');
row(
  7,
  1296,
  506,
  94,
  1030,
  S`(\tau_L,\tau_R)=\frac{60}{110}\,(0.75,1.25)`,
  ivory,
);
row(7, 1296, 686, 67, 880, S`\approx (409,682)\;\mathrm{ms}`, cool);
row(8, 960, 295, 31, 900, 'FINAL MIX', sand, 1);
explain(8, 960, 379, 1200, 'One last kick. The chord keeps ringing.');
row(8, 960, 511, 104, 1650, S`M=D+dN+\sqrt{d}\,(1.18R+0.49E)`, ivory);
row(8, 960, 648, 65, 1000, S`d=1-0.52\,q`, sand);
row(9, 960, 245, 65, 1040, 'SOUND OF MATH', sand, 1);
row(
  9,
  960,
  395,
  85,
  1450,
  textLine('github.com/ilkerzg/sound-of-math', 0.002, '600 104px "Avenir Next"'),
  ivory,
  5,
);
row(
  9,
  960,
  575,
  63,
  1330,
  S`y(t)=a(t)\,\mathcal{L}_{0.878}\!\left[\tanh(1.5X)\right]\qquad a(t)\;\longrightarrow\;0`,
  sand,
);
save();
const pack = [],
  put = (...nums) => pack.push(...nums);
let env = 0,
  pitch = 0;
for (let frame = 0; frame < N; frame++) {
  const t = frame / 60,
    cues = times.map((v, i) =>
      smooth((t - v + (i === 4 ? 0.68 : 0.51)) / (i === 4 ? 1.32 : 1.03)),
    ),
    cur = Math.max(
      0,
      times.findLastIndex((x) => t >= x),
    );
  let s = Math.max(
      0,
      cues.findLastIndex((x) => x >= 1),
    ),
    p = cues[s + 1] || 0,
    g = [];
  let ni = Math.max(
      0,
      line.findLastIndex((x) => x[0] <= t + 0.006),
    ),
    [start, n, length] = line[ni],
    a = Math.max(0, t - start),
    onset = Math.exp(-a * 5.45);
  let k = kicks.findLast((v) => v <= t + 0.006) ?? -12,
    hit = Math.exp(-Math.max(0, t - k) * 7.3);
  let loud = 0;
  for (let j = frame * 800; j < frame * 800 + 800; j++)
    loud += (wav[j] || 0) ** 2;
  env = Math.max(Math.sqrt(loud / 800), env * 0.85);
  let u =
    a < length * 0.6
      ? (1 - Math.exp(-a / (0.6 * length))) / (1 - Math.exp(-1))
      : 1 - 0.81 * clamp((a - 0.6 * length) / (0.85 * length));
  let end = 1 - smooth((t - 39.81) / 0.71);
  pitch = frame ? mix(pitch, n, 0.36) : n;
  put(t, s, p, hit, onset, env, pitch, u, end, cur, (t - times[cur]) / beat, a);
  for (let z = 0; z < stripLabels.length; z++) {
    let power = activity.at(frame, activity.strips[z]),
      line = stripLabels[z],
      color = activity.colors[z];
    let sc = 0.024;
    for (let f of line.list)
      g.push(
        168 + 198 * z + f.x * sc,
        1012 + f.y * sc,
        f.w * sc,
        f.h * sc,
        f.tx,
        f.ty,
        f.tw,
        f.th,
        ...color.map((v) => mix(0.55, v, 0.62 + 0.38 * power)),
        end * (0.69 + 0.31 * power),
        0,
        0,
        0,
        0,
      );
  }
  for (let stage = 0; stage < 10; stage++) {
    let begin = times[stage],
      next = times[stage + 1] || 99;
    if (t < begin - 0.62 || t > next + 0.62) continue;
    for (let { x, y, sc, obj, col, typ } of scenes[stage]) {
      let angle = 0,
        dy = 0,
        hi = 1;
      if (typ === 3) {
        obj = ducks[Math.round(activity.at(frame, 12) * 52)];
      }
      if (typ === 2) {
        obj = freqs[Math.min(9, ni)];
        dy = -10 * Math.exp(-a * 24);
        hi = 1 + 0.26 * onset;
      }
      let elapsed = t - begin,
        span = Math.min(5, next - begin),
        scale =
          1 + 0.012 * (elapsed - span * 0.5) + (typ === 1 ? 0 : 0.004 * hit);
      for (let j = 0; j < obj.list.length; j++) {
        let f = obj.list[j],
          xx = f.x * sc,
          yy = f.y * sc,
          w = f.w * sc,
          h = f.h * sc;
        let rx = xx / (sc * obj.w),
          r = (j * 0.4387) % 1;
        let exit = next - t < 0.62,
          side = exit ? 1 : -1,
          style = (exit ? stage + 1 : stage) % 4;
        let d = exit ? t - next : begin - t;
        let q = smooth(
          (d + 0.34 - side * (rx * 0.22 + (y - 510) * 0.00014)) / 0.62,
        );
        if (stage === 0 && !exit) q = 0;
        if (q > 0.96) continue;
        let alpha = (1 - smooth((q - 0.18) / 0.75)) * end;
        if (style === 3 && typ !== 1) alpha *= 1 - smooth((q - 0.36) / 0.5);
        let X = xx * scale,
          Y = yy * scale,
          sz = scale;
        let drift = (frame / 60 - (begin + span / 2)) * 1.45;
        switch (style) {
          case 1:
            X -= side * q * (303 + 20 * r);
            Y += q * xx * 0.38 - side * q * 172;
            angle = side * q * 0.39;
            sz *= 1 + q * 0.32;
            break;
          case 2:
            X -= side * q * (215 + Math.abs(xx) * 0.42);
            Y += side * q * (155 + 75 * Math.sin(rx * 5));
            angle = -q * 0.44;
            sz *= 1 + q * 0.63;
            break;
          case 3:
            sz *= 1 + q * 1.78;
            X += q * (xx * 1.45);
            Y += q * (y - 510) * 2.45 + side * q * 218;
            angle = q * 0.07 * side;
            break;
          case 0:
            X += side * q * (103 + 45 * Math.cos(5 * rx));
            Y -= side * q * (235 + 70 * r);
            sz *= 1 - q * 0.49;
            angle = 0.5 * Math.sin(rx * 10) * q;
            break;
        }
        let chrom = typ == 2 ? 0.37 : 0;
        if (typ === 4) {
          X = xx;
          Y = yy + side * q * 30;
          sz = 1;
          angle = 0;
          alpha = end * (1 - smooth((q - 0.03) / 0.57));
        }
        if (typ === 5) {
          const reveal = smooth((elapsed + 0.11 - rx * 0.28) / 0.34);
          X = xx;
          Y = yy + (1 - reveal) * 36;
          angle = drift = q = 0;
          sz = 1;
          alpha = reveal * (1 - smooth((t - 40.08) / 0.29));
        }
        if (typ === 1) {
          let page = Math.min(1, Math.max(0, elapsed / span)),
            step =
              stage === 0 ? 1 : smooth((elapsed + 0.35 - rx * 0.44) / 0.85);
          let phase = 1 - step;
          let stretch = 1.02 + 0.12 * page + 0.12 * phase + 0.024 * hit;
          X = xx * (stretch + 0.56 * q + 0.17 * phase);
          Y = yy + side * q * 54 + phase * 62;
          sz = 1;
          w *= stretch * 1.055;
          h *= Math.max(0.05, 1 - 0.91 * (q + phase * 0.6));
          angle = -phase * 0.25 + q * 0.12;
          alpha *= 0.98 - 0.18 * phase;
          hi = (1 + 0.14 * onset) * (1 - 0.04 * Math.sin(t * 5 + rx * 5));
        }
        if (stage === 8) alpha *= smooth((next - t - 0.04) / 0.29);
        if (stage === 9) alpha *= smooth((elapsed + 0.04) / 0.17);
        g.push(
          x + X,
          y + Y + dy + drift,
          w * sz,
          h * sz,
          f.tx,
          f.ty,
          f.tw,
          f.th,
          ...col.map((v) => v * hi),
          alpha,
          angle,
          q,
          chrom,
          0,
        );
      }
    }
  }
  put(g.length / 16, 0, 0, 0, ...g);
}
let data = new Float32Array(pack);
if (!data.every(Number.isFinite)) throw Error('NaN');
fs.writeFileSync('score.bin', Buffer.from(data.buffer));
console.log('Frames', N, 'bytes', data.byteLength);
