// The portraits' kit (2026-10-22; Robin: conversation windows and a Lore Book with "more good looking" 2D pictures of the people that
// matter, coherent from one to the next; the second version the same day, after he showed the feel he wants: ink and watercolour that
// look painted, not shapes filled flat). A portrait is drawn in code on a master of 1000 by 1200 px, in the order its parts are laid:
//   shape(d, tone, o)   a wash: the middle tone, mottled as pigment settles; the light toward the upper left and the shade away from it,
//                       soft-edged; the pigment pooled darker at the rim; hatching in the shade if o.hatch
//   ink(pts, w, o)      a hand-drawn ink line through points: thin at both ends, swelling and wavering a little along its length
//   hatch(d, o)         hatching inside a path: parallel strokes, uneven, as a pen lays them
//   line(d, w, o)       a plain stroke along an SVG path
// then the paper's grain on the figure and the ink contour round it, heavier toward the lower right. The light is always from the upper
// left; shades are cooler and bluer than the lit side, never the same hue darkened. See docs/portraits.md for the template.
const GAME = 'C:/dev/SG/Game Developer';
const { createCanvas, Path2D } = require(GAME + '/node_modules/@napi-rs/canvas'); const fs = require('fs');
const W = 1000, H = 1200, INK = '#2a1f1a';
let seed = 7; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
function noiseCanvas(cells, tint, lo, hi) {        // value noise: a small random grid stretched smooth, for blotches of pigment
  const sw = Math.ceil(W / cells) + 2, sh = Math.ceil(H / cells) + 2, s = createCanvas(sw, sh), sc = s.getContext('2d'), im = sc.createImageData(sw, sh), d = im.data;
  for (let i = 0; i < d.length; i += 4) { const v = lo + rnd() * (hi - lo); d[i] = v * tint[0]; d[i + 1] = v * tint[1]; d[i + 2] = v * tint[2]; d[i + 3] = 255; }
  sc.putImageData(im, 0, 0); const b = createCanvas(W, H), bc = b.getContext('2d'); bc.imageSmoothingEnabled = true; bc.imageSmoothingQuality = 'high'; bc.drawImage(s, 0, 0, sw, sh, -cells, -cells, sw * cells, sh * cells); return b;
}
function grainCanvas() {                           // the paper and the pigment's granulation
  const g = createCanvas(W, H), c = g.getContext('2d'), im = c.createImageData(W, H), d = im.data;
  for (let i = 0; i < d.length; i += 4) { const v = 205 + rnd() * 50; d[i] = v; d[i + 1] = v * 0.985; d[i + 2] = v * 0.96; d[i + 3] = 255; }
  c.putImageData(im, 0, 0); const b = createCanvas(W, H), bc = b.getContext('2d'); bc.filter = 'blur(0.9px)'; bc.drawImage(g, 0, 0); bc.filter = 'none';
  for (let k = 0; k < 1400; k++) { bc.fillStyle = `rgba(90,70,60,${0.03 + rnd() * 0.05})`; bc.beginPath(); bc.arc(rnd() * W, rnd() * H, 1.5 + rnd() * 6, 0, 7); bc.fill(); }
  return b;
}
function sample(pts, closed = false, step = 3) {    // points along a Catmull-Rom curve through pts, about step px apart
  const n = pts.length, g = i => closed ? pts[(i + n) % n] : pts[Math.max(0, Math.min(n - 1, i))], out = [];
  for (let i = 0; i < (closed ? n : n - 1); i++) {
    const p0 = g(i - 1), p1 = g(i), p2 = g(i + 1), p3 = g(i + 2), L = Math.hypot(p2[0] - p1[0], p2[1] - p1[1]), m = Math.max(2, Math.ceil(L / step));
    for (let j = 0; j < m; j++) { const t = j / m, t2 = t * t, t3 = t2 * t; out.push([0, 1].map(k => 0.5 * (2 * p1[k] + (-p0[k] + p2[k]) * t + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t2 + (-p0[k] + 3 * p1[k] - 3 * p2[k] + p3[k]) * t3))); }
  }
  out.push(closed ? pts[0] : pts[n - 1]); return out;
}
function portrait(opts = {}) {
  const cv = createCanvas(W, H), c = cv.getContext('2d'), mask = createCanvas(W, H), mc = mask.getContext('2d'), items = [];
  const P = {
    W, H, cv,
    shape(d, tone, o = {}) { items.push({ k: 'shape', p: new Path2D(d), tone, o }); return P; },
    ink(pts, w = 4, o = {}) { items.push({ k: 'ink', pts, w, o }); return P; },
    hatch(d, o = {}) { items.push({ k: 'hatch', p: new Path2D(d), o }); return P; },
    line(d, w = 4.5, o = {}) { items.push({ k: 'line', p: new Path2D(d), w, o }); return P; },
    dot(x, y, r, col) { items.push({ k: 'dot', x, y, r, col }); return P; },
    draw() {
      const blotch = noiseCanvas(46, [0.93, 0.95, 1.0], 150, 255), mottle = noiseCanvas(13, [0.95, 0.96, 1.0], 185, 255), bloom = noiseCanvas(70, [1, 0.97, 0.9], 0, 255), grain = grainCanvas();
      c.lineCap = 'round'; c.lineJoin = 'round';
      const doHatch = (path, o) => {
        const ang = (o.angle == null ? -52 : o.angle) * Math.PI / 180, sp = o.space || 8, ca = Math.cos(ang), sa = Math.sin(ang);
        c.save(); c.clip(path); c.strokeStyle = o.col || INK;
        for (let k = -1600; k < 1600; k += sp * (0.8 + rnd() * 0.4)) {
          c.globalAlpha = (o.alpha || 0.3) * (0.6 + rnd() * 0.6); c.lineWidth = (o.w || 1.7) * (0.7 + rnd() * 0.6);
          const x0 = 500 + k * -sa - 1400 * ca, y0 = 600 + k * ca - 1400 * sa, x1 = 500 + k * -sa + 1400 * ca, y1 = 600 + k * ca + 1400 * sa;
          c.beginPath(); c.moveTo(x0 + rnd() * 2, y0 + rnd() * 2); c.lineTo(x1 + rnd() * 2, y1 + rnd() * 2); c.stroke();
        }
        c.restore(); c.globalAlpha = 1;
      };
      for (const it of items) {
        if (it.k === 'line') { c.globalAlpha = it.o.alpha == null ? 0.9 : it.o.alpha; c.strokeStyle = it.o.col || INK; c.lineWidth = it.w; c.stroke(it.p); c.globalAlpha = 1; continue; }
        if (it.k === 'hatch') { doHatch(it.p, it.o); continue; }
        if (it.k === 'dot') { c.fillStyle = it.col; c.beginPath(); c.arc(it.x, it.y, it.r, 0, 7); c.fill(); continue; }
        if (it.k === 'ink') {                        // a pen line: tapered ends, a slow swell and waver along it
          const s = sample(it.pts, !!it.o.closed, 2.5), n = s.length; if (n < 2) continue; const L = [], R = [], ph = rnd() * 6, ph2 = rnd() * 6, taper = it.o.taper == null ? 0.18 : it.o.taper;
          for (let i = 0; i < n; i++) {
            const a = s[Math.max(0, i - 1)], b = s[Math.min(n - 1, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], ln = Math.hypot(dx, dy) || 1, nx = -dy / ln, ny = dx / ln, t = i / (n - 1);
            const tp = it.o.closed ? 1 : Math.pow(Math.min(1, t / taper, (1 - t) / taper), 0.65), wv = it.w * 0.5 * Math.max(0.12, tp) * (0.82 + 0.3 * Math.sin(t * 9 + ph)), jit = (it.o.wobble == null ? 0.7 : it.o.wobble) * Math.sin(t * 23 + ph2);
            L.push([s[i][0] + nx * (wv + jit), s[i][1] + ny * (wv + jit)]); R.push([s[i][0] - nx * (wv - jit), s[i][1] - ny * (wv - jit)]);
          }
          c.globalAlpha = it.o.alpha == null ? 0.92 : it.o.alpha; c.fillStyle = it.o.col || INK; c.beginPath(); c.moveTo(L[0][0], L[0][1]); for (const q of L) c.lineTo(q[0], q[1]); for (let i = R.length - 1; i >= 0; i--) c.lineTo(R[i][0], R[i][1]); c.closePath(); c.fill(); c.globalAlpha = 1; continue;
        }
        const t = it.tone, o = it.o; mc.fillStyle = '#000'; mc.fill(it.p);
        c.save(); c.clip(it.p);
        c.fillStyle = t.mid; c.fill(it.p);
        if (!o.flat) {
          const sk = o.soft == null ? (opts.bold ? 0.7 : 6) : o.soft;   // (bold, Egerkrans's way: flat two-tone fills, the shade's edge hard)
          if (o.lit && t.lit) { c.filter = `blur(${sk}px)`; c.fillStyle = t.lit; c.fill(new Path2D(o.lit)); c.filter = 'none'; }
          if (o.shade && t.shade) { c.filter = `blur(${sk}px)`; c.fillStyle = t.shade; c.fill(new Path2D(o.shade)); c.filter = 'none'; }
          if (o.deep && t.deep) { c.filter = `blur(${sk * 0.7}px)`; c.fillStyle = t.deep; c.fill(new Path2D(o.deep)); c.filter = 'none'; }
          const mk = o.mottle == null ? (opts.bold ? 0.12 : 1) : o.mottle;  // the pigment settling: blotches darker and cooler, a few lighter blooms
          c.globalCompositeOperation = 'multiply'; c.globalAlpha = 0.34 * mk; c.drawImage(blotch, 0, 0); c.globalAlpha = 0.3 * mk; c.drawImage(mottle, 0, 0);
          c.globalCompositeOperation = 'soft-light'; c.globalAlpha = 0.35 * mk; c.drawImage(bloom, 0, 0); c.globalCompositeOperation = 'source-over'; c.globalAlpha = 1;
          c.globalAlpha = (opts.bold ? 0.12 : 0.42) * (o.wet == null ? 1 : o.wet); c.filter = 'blur(1.6px)'; c.strokeStyle = t.wet || t.shade || t.mid; c.lineWidth = 7; c.stroke(it.p); c.filter = 'none'; c.globalAlpha = 1;   // the rim where the wash dried
          if (o.hatch && o.shade) { c.restore(); doHatch(new Path2D(o.shade), Object.assign({ alpha: 0.22 }, o.hatch === true ? {} : o.hatch)); c.save(); c.clip(it.p); }
        }
        c.restore();
        if (!o.noInk) { c.globalAlpha = opts.bold ? 0.9 : 0.5; c.strokeStyle = INK; c.lineWidth = opts.bold ? 3.2 : 2.2; c.stroke(it.p); c.globalAlpha = 1; }   // a fine line round it, under what comes after
      }
      c.save(); c.globalCompositeOperation = 'multiply'; c.globalAlpha = opts.grain == null ? (opts.bold ? 0.62 : 0.5) : opts.grain;   // the grain, on the figure only
      const gm = createCanvas(W, H), gc = gm.getContext('2d'); gc.drawImage(grain, 0, 0); gc.globalCompositeOperation = 'destination-in'; gc.drawImage(mask, 0, 0); c.drawImage(gm, 0, 0); c.restore();
      const out = createCanvas(W, H), oc = out.getContext('2d'), R = opts.contour || (opts.bold ? 8 : 7);   // the contour, heavier toward the lower right
      for (let a = 0; a < 24; a++) { const ang = a / 24 * Math.PI * 2, k = 1 + (opts.bold ? 0.9 : 0.5) * Math.max(0, Math.cos(ang - Math.PI / 4));   /* thick on the shadow side, thin toward the light */ oc.drawImage(mask, Math.cos(ang) * R * k, Math.sin(ang) * R * k); }
      oc.globalCompositeOperation = 'source-in'; oc.fillStyle = INK; oc.fillRect(0, 0, W, H);
      const fin = createCanvas(W, H), fc = fin.getContext('2d'); fc.drawImage(out, 0, 0); fc.drawImage(cv, 0, 0);
      P.final = fin; return fin;
    },
    save(file) { const f = P.final || P.draw(); fs.writeFileSync(file, f.toBuffer('image/png')); return f; },
  };
  return P;
}
module.exports = { portrait, sample, W, H, INK };
