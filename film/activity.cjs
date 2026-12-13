const fs = require('node:fs');
const raw = (name) => {
  const b = fs.readFileSync(name);
  return new Float32Array(b.buffer, b.byteOffset, b.length / 4);
};
const signal = raw('taps.f32'),
  stereo = raw('stereo.f32');
const samples = stereo.length / 2,
  frames = Math.round(samples / 800);
if (signal.length !== 16 * samples)
  throw Error('Analysis and score lengths differ');
const strips = [0, 1, 8, 2, 3, 4, 5, 9, 10];
const colors = [
  [0.24, 0.79, 1],
  [1, 0.52, 0.25],
  [0.69, 0.56, 1],
  [0.35, 0.55, 1],
  [1, 0.7, 0.32],
  [1, 0.45, 0.41],
  [0.98, 0.9, 0.67],
  [0.26, 0.88, 0.94],
  [0.56, 0.65, 1],
];
const out = new Float32Array(frames * (16 + 160 * strips.length));
const reference = [
  0.125, 0.095, 0.29, 0.38, 0.068, 0.032, 0.046, 0.046, 0.092, 0.046, 0.046,
  0.037, 1, 1, 0.24, 0.24,
];
let peakError = 0;
for (let n = 0; n < samples; n++) {
  for (let j = 0; j < 2; j++)
    peakError = Math.max(
      peakError,
      Math.abs(signal[n * 16 + 14 + j] - stereo[n * 2 + j]),
    );
}
console.log('Analysis vs. master, largest absolute sample error:', peakError);
if (!(peakError < 0.000005))
  throw Error(
    'The recording changed. Rebuild full and analysis before rendering.',
  );
const stride = 16 + 160 * strips.length;
for (let i = 0; i < frames; i++) {
  const base = i * stride,
    start = i * 800;
  for (let ch = 0; ch < 16; ch++) {
    let e = 0;
    for (let p = start; p < Math.min(samples, start + 800); p++)
      e += signal[p * 16 + ch] ** 2;
    let power = Math.sqrt(e / 800);
    let decay = [4, 5, 6].includes(ch) ? 0.78 : 0.87;
    out[base + ch] =
      ch === 12
        ? Math.max(0, Math.min(1, signal[(start + 320) * 16 + 12] || 0))
        : Math.max(
            i ? out[base - stride + ch] * decay : 0,
            Math.min(1, power / reference[ch]),
          );
  }
  for (let j = 0; j < strips.length; j++) {
    const ch = strips[j];
    for (let x = 0; x < 160; x++) {
      let z = 0;
      const first = start + 800 + (x - 160) * 200;
      if (first >= 0)
        for (let n = first; n < Math.min(first + 200, samples); n++)
          z = Math.max(
            z,
            Math.abs(signal[n * 16 + ch]) *
              (ch === 2 ? signal[n * 16 + 13] : 1),
          );
      out[base + 16 + 160 * j + x] = Math.min(
        1,
        (z / reference[ch]) ** 0.83 * 0.54,
      );
    }
  }
}
fs.writeFileSync('activity.bin', Buffer.from(out.buffer));
module.exports = {
  colors,
  strips,
  at: (frame, ch) => out[frame * stride + ch],
};
