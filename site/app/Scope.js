'use client';
import { useEffect, useRef } from 'react';

const tau = Math.PI * 2;
const { sin, cos } = Math;
function paint(ctx, width, height, t, cursor, sound, energy, order) {
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.clearRect(0, 0, width, height);
  const scale = Math.min(width / 2.07, height / 1.29);
  ctx.translate(width / 2, height / 2);
  ctx.scale(scale, scale);
  const id = sound.id
    .split('')
    .reduce((n, c) => (31 * n + c.charCodeAt(0)) % 967, 0);
  const seed = order === 0 ? 0 : id / 967;
  const angle = -0.21 + 0.07 * sin(t * 0.33) + cursor.y * 0.21 + seed * 0.22;
  ctx.rotate(angle);
  const phase = 0.22 + 0.21 * sin(t * 0.62) + cursor.x * 0.39 + seed * 2.1;
  const wobble = 0.5 + 0.5 * sin(t * 0.54);
  const loops = width > 920 ? 302 : 214;
  const paths = [];
  const c = 0.49 + seed * 0.25;
  const h = 2 + (id % 3 === 0 && order !== 0 ? 1 : 0);
  const section = width > 920 ? 108 : 80;
  const point = (u) => {
    const a = tau * u;
    const x = 0.683 * sin(a) + 0.049 * sin(a * 3 + t * 0.31);
    const y = 0.266 * sin(h * a + phase) + 0.046 * cos(a * 3 + t * 0.41);
    const z = 0.43 * cos(a) + 0.15 * cos(h * a + phase);
    return [x, y, z];
  };
  for (let i = 0; i < loops; i++) {
    const u = i / loops;
    const a = tau * u;
    const [x, y, z] = point(u);
    const [x1, y1, z1] = point(u + 0.0004);
    let dx = x1 - x,
      dy = y1 - y,
      dz = z1 - z;
    const len = Math.hypot(dx, dy, dz);
    dx /= len;
    dy /= len;
    dz /= len;
    const n = Math.hypot(dx, dy) || 1;
    const nx = -dy / n,
      ny = dx / n;
    const band = sound.wave[Math.floor(u * sound.wave.length)] / 100;
    const radius =
      (0.158 +
        0.05 * sin(3 * a + t * 0.62) +
        0.035 * cos(2 * a - phase) +
        0.04 * band) *
      (1 + energy * 0.19);
    const spin = a * 1.5 + t * 0.27 + seed * 4;
    const path = new Path2D();
    for (let j = 0; j <= section; j++) {
      const b = (tau * j) / section;
      const rr =
        radius *
        (1 + 0.11 * sin(3 * b + spin * 2) + 0.17 * cos(2 * b - spin * 2));
      const r = rr * cos(b),
        s = rr * sin(b);
      const xx = x + r * nx - s * ny * dz,
        yy = y + r * ny + s * nx * dz;
      const zoom = 1 + (z + s * n) * 0.14;
      path.lineTo(xx * zoom, yy * zoom);
    }
    path.closePath();
    const intensity =
      (0.78 + z * 0.32) * (0.76 + 0.24 * sin(a * 3 + c + t * 0.6));
    paths.push({ path, z, intensity, a });
  }
  paths.sort((a, b) => a.z - b.z);
  ctx.globalCompositeOperation = 'source-over';
  const palette = ['#ff4d16', '#ff6426', '#ff8950', '#ffbb83'];
  ctx.lineWidth = 1.18 / scale;
  for (const { path, z, intensity, a } of paths) {
    ctx.fillStyle = 'rgba(13,10,8,0.048)';
    ctx.fill(path);
    ctx.strokeStyle =
      palette[Number(z > -0.12) + Number(z > 0.21) + Number(z > 0.45)];
    ctx.globalAlpha = 0.5 + 0.48 * intensity;
    ctx.stroke(path);
    ctx.globalAlpha = 1;
  }
  ctx.globalCompositeOperation = 'lighter';
  for (const { path, z, intensity, a } of paths) {
    ctx.strokeStyle = z > 0.18 ? '#ff9960' : '#ff4e18';
    ctx.lineWidth = (0.6 + energy * 0.42) / scale;
    ctx.globalAlpha = 0.12 + intensity * 0.38;
    ctx.stroke(path);
    ctx.lineWidth = 5 / scale;
    ctx.globalAlpha = 0.018 + 0.034 * intensity;
    ctx.stroke(path);
  }
  ctx.globalAlpha = 1;
  ctx.globalCompositeOperation = 'source-over';
}
export default function Scope({ sound, audio, animate, order }) {
  const canvas = useRef(null);
  const clock = useRef(0);
  const cursor = useRef({ x: 0, y: 0 });
  useEffect(() => {
    const el = canvas.current;
    const ctx = el.getContext('2d');
    if (!ctx || typeof Path2D === 'undefined') return;
    let frame = 0,
      visible = false,
      prev = 0,
      level = 0,
      force = true;
    const pointer = { x: 0, y: 0 };
    const render = (now) => {
      if (!visible || document.hidden) return;
      if (force || now - prev > 1000 / 25) {
        const player = audio.current;
        const active = player && !player.paused;
        const i = active
          ? Math.floor(
              (player.currentTime / sound.duration) * sound.wave.length,
            )
          : -1;
        level += (Math.sqrt((sound.wave[i] || 0) / 100) - level) * 0.5;
        if (animate) {
          clock.current +=
            Math.min((now - prev) / 1000, 0.07) * (1.01 + 1.2 * level);
          for (const key of ['x', 'y'])
            pointer[key] += (cursor.current[key] - pointer[key]) * 0.1;
        }
        prev = now;
        paint(
          ctx,
          el.width,
          el.height,
          clock.current,
          pointer,
          sound,
          animate ? level : 0,
          order,
        );
        force = false;
      }
      if (animate) frame = requestAnimationFrame(render);
    };
    const refresh = () => {
      cancelAnimationFrame(frame);
      force = true;
      if (visible && !document.hidden) frame = requestAnimationFrame(render);
    };
    const observer = new IntersectionObserver(([entry]) => {
      visible = entry.isIntersecting;
      refresh();
    });
    const size = new ResizeObserver(() => {
      const dpr = Math.min(2, window.devicePixelRatio || 1);
      el.width = Math.max(1, Math.round(el.clientWidth * dpr));
      el.height = Math.max(1, Math.round(el.clientHeight * dpr));
      refresh();
    });
    observer.observe(el);
    size.observe(el);
    document.addEventListener('visibilitychange', refresh);
    return () => {
      cancelAnimationFrame(frame);
      document.removeEventListener('visibilitychange', refresh);
      observer.disconnect();
      size.disconnect();
    };
  }, [sound, animate, order, audio]);
  return (
    <canvas
      ref={canvas}
      aria-hidden="true"
      onPointerMove={(e) => {
        const r = e.currentTarget.getBoundingClientRect();
        cursor.current = {
          x: (2 * (e.clientX - r.x)) / r.width - 1,
          y: (2 * (e.clientY - r.y)) / r.height - 1,
        };
      }}
      onPointerLeave={() => {
        cursor.current = { x: 0, y: 0 };
      }}
    />
  );
}
