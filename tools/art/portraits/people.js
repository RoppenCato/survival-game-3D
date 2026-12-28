// The portraits of those who matter, in the bold style Robin approved for Arnor (2026-10-22): flat two-tone fills with grain, a dark line thick on the shadow side, hair and beard as
// designed shapes, one warm accent. The template (crop, head size, eye line, light) is Colin, AD's: C:/dev/SG/Art Director/docs/portraits.md; kit.js and head.js are copies of his.
// Clothes, hair and colours are those of the figures that walk about (game/src/folk.gd, SET).
//   node tools/art/portraits/people.js <folder> [name ..]        a master of 1000 by 1200 and <name>.png of 480 by 576 (game/ui/portrait/)
const K = require('./kit.js'), H = require('./head.js'), { spline: S, lerp, off } = H, fs = require('fs');
const poly = q => 'M' + q.map(v => v[0].toFixed(1) + ' ' + v[1].toFixed(1)).join(' L') + ' Z';
const mix = (a, b, t) => '#' + [1, 3, 5].map(i => Math.round(parseInt(a.slice(i, i + 2), 16) * (1 - t) + parseInt(b.slice(i, i + 2), 16) * t).toString(16).padStart(2, '0')).join('');
const cool = (c, t = 0.52) => mix(c, '#2a2438', t), tone = (mid, t) => ({ mid, shade: cool(mid, t), lit: mix(mid, '#fff0d8', 0.22) });
function bust(m, tones, o = {}) {
  const L = H.landmarks(m), O = { scale: 500, cx: 520, cy: 360 }, p = H.turn(L, Object.assign({ yaw: 34 }, O)), at = (x, y, z) => p.P([x, y, z]), wide = o.wide || 1;
  const Bp = H.turn(L, Object.assign({ yaw: 16 }, O)).P, bd = (x, y, z) => Bp([x * wide, y, z]), D = K.portrait({ bold: true }), T = tones, ink = (q, w, k) => D.ink(q, w, k);
  const B = { D, p, at, bd, T, ink };
  B.flat = (d, col) => D.shape(d, { mid: col }, { flat: true, noInk: true });
  B.rim = (q, w) => T.rim && ink(q, w * 0.75, { col: T.rim, alpha: 0.9, wobble: 0.3, taper: 0.3 });
  // a tapestry band along a run of points: a ground, a zigzag, two edges
  B.band = (run, w, ground, zig, edge, step = 26) => {
    const s = K.sample(run, false, 4), n = s.length, side = (i, k) => { const a = s[Math.max(0, i - 1)], b = s[Math.min(n - 1, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1; return [s[i][0] - dy / l * k, s[i][1] + dx / l * k]; };
    const all = [...s.keys()]; D.shape(poly(all.map(i => side(i, w / 2)).concat(all.reverse().map(i => side(i, -w / 2)))), { mid: ground, shade: cool(ground) }, {});
    const every = Math.max(2, Math.round(step / 4 / 2)), z = []; for (let i = 0, k = 0; i < n; i += every, k++) z.push(side(i, (k % 2 ? 1 : -1) * w * 0.24));
    for (let i = 1; i < z.length; i++) ink([z[i - 1], lerp(z[i - 1], z[i], 0.5), z[i]], w * 0.20, { col: zig, alpha: 1, taper: 0.02, wobble: 0 });
    for (const k of [-0.42, 0.42]) ink([...s.keys()].filter(i => i % 4 === 0 || i === n - 1).map(i => side(i, w * k)), w * 0.10, { col: edge, alpha: 1, taper: 0.02, wobble: 0.2 });
  };
  // ---- the body
  B.torso = (t, far = 0.28) => {
    D.shape(S([bd(-0.96, -1.78, 0.02), bd(-0.97, -1.2, 0.02), bd(-0.93, -0.9, 0.0), bd(-0.8, -0.75, -0.03), bd(-0.5, -0.62, -0.08), bd(-0.22, -0.52, -0.1), bd(0.24, -0.53, -0.1), bd(0.5, -0.62, -0.08), bd(0.8, -0.75, -0.03), bd(0.93, -0.9, 0.02), bd(0.97, -1.2, 0.04), bd(0.96, -1.78, 0.06)], true, 0.4), t,
      { shade: poly([bd(far, -0.66, 0.2), bd(0.6, -0.7, -0.05), bd(0.86, -0.84, 0), bd(0.96, -1.1, 0.04), bd(0.96, -1.78, 0.06), bd(far + 0.22, -1.78, 0.32), bd(far + 0.18, -1.2, 0.32), bd(far + 0.08, -0.95, 0.3)]) + ' ' + poly([bd(-0.74, -1.08, 0.16), bd(-0.66, -1.2, 0.2), bd(-0.68, -1.78, 0.2), bd(-0.78, -1.78, 0.18)]) });
    for (const sx of [-1, 1]) { ink([bd(sx * 0.74, -1.06, 0.16), bd(sx * 0.76, -1.4, 0.18), bd(sx * 0.78, -1.78, 0.18)], sx > 0 ? 6 : 4, { alpha: 0.9 }); ink([bd(sx * 0.7, -0.8, -0.02), bd(sx * 0.82, -0.9, 0.05), bd(sx * 0.87, -1.04, 0.1)], sx > 0 ? 3.6 : 2.6, { alpha: 0.7 }); }
  };
  B.neck = (thin = 1) => { const n = (x, y, z) => at(x * thin, y, z); D.shape(S([n(-0.24, -0.20, -0.19), n(-0.205, -0.36, -0.15), n(-0.19, -0.58, -0.10), bd(-0.13, -0.68, 0.1), bd(0.0, -0.76, 0.2), bd(0.15, -0.68, 0.14), n(0.19, -0.52, 0.12), n(0.2, -0.4, 0.1)], true, 0.3), T.skin, { shade: S([n(-0.21, -0.36, -0.16), n(0.2, -0.38, 0.1), n(0.2, -0.6, 0.12), n(0.09, -0.6, 0.14), n(0.04, -0.5, 0.16), n(-0.205, -0.46, -0.13)], true, 0.3) }); };
  B.collar = (t, open = 0) => { const y = -open; D.shape(S([bd(-0.21, -0.55, 0.06), bd(-0.12, -0.65 + y * 0.6, 0.2), bd(0.0, -0.70 + y, 0.24), bd(0.15, -0.66 + y * 0.6, 0.2), bd(0.28, -0.57, 0.06), bd(0.33, -0.62, 0.08), bd(0.17, -0.75 + y * 0.6, 0.22), bd(0.0, -0.80 + y, 0.26), bd(-0.14, -0.74 + y * 0.6, 0.22), bd(-0.26, -0.60, 0.1)]), t, { shade: poly([bd(0.04, -0.76 + y, 0.24), bd(0.28, -0.57, 0.07), bd(0.33, -0.62, 0.08), bd(0.16, -0.76 + y, 0.22)]) }); };
  // a cloak laid over both shoulders and pinned on the breast, a woven band along its edge
  B.cloak = (t, ground, zig) => {
    const top = [bd(-0.90, -0.80, 0.0), bd(-0.62, -0.62, -0.04), bd(-0.32, -0.50, 0.0), bd(-0.26, -0.62, 0.14), bd(-0.16, -0.92, 0.32), bd(-0.10, -1.14, 0.40)], topR = [bd(-0.02, -1.12, 0.40), bd(0.12, -0.92, 0.34), bd(0.32, -0.66, 0.14), bd(0.36, -0.50, 0.0), bd(0.66, -0.62, -0.04), bd(0.92, -0.80, 0.0)];
    const low = [bd(1.05, -1.02, 0.04), bd(0.90, -1.16, 0.18), bd(0.62, -1.28, 0.32), bd(0.30, -1.42, 0.40), bd(-0.04, -1.55, 0.42)], lowL = [bd(-0.10, -1.55, 0.42), bd(-0.42, -1.44, 0.38), bd(-0.72, -1.28, 0.28), bd(-0.94, -1.12, 0.14), bd(-1.04, -1.00, 0.02)];
    D.shape(S(topR.concat(low), true, 0.35), t, { shade: S([bd(0.36, -0.56, 0.0), bd(0.66, -0.66, -0.04), bd(0.96, -0.84, 0.0), bd(1.05, -1.02, 0.04), bd(0.90, -1.16, 0.18), bd(0.62, -1.28, 0.32), bd(0.44, -1.36, 0.38), bd(0.50, -1.10, 0.34), bd(0.42, -0.80, 0.2)], true, 0.3) });
    B.rim([bd(0.66, -0.64, -0.04), bd(0.88, -0.77, 0.0), bd(1.0, -0.93, 0.03)], 9);
    D.shape(S(top.concat(lowL), true, 0.35), t, { shade: S([bd(-0.26, -0.62, 0.14), bd(-0.16, -0.92, 0.32), bd(-0.10, -1.14, 0.40), bd(-0.10, -1.50, 0.42), bd(-0.24, -1.44, 0.40), bd(-0.27, -1.10, 0.36), bd(-0.36, -0.78, 0.2)], true, 0.3) });
    B.band([bd(-1.02, -0.98, 0.02), bd(-0.92, -1.09, 0.14), bd(-0.71, -1.245, 0.28), bd(-0.42, -1.40, 0.38), bd(-0.13, -1.505, 0.42)], 38, ground, zig, mix(t.mid, '#2a1f1a', 0.5)); B.band([bd(-0.02, -1.505, 0.42), bd(0.30, -1.38, 0.40), bd(0.62, -1.24, 0.32), bd(0.89, -1.12, 0.18), bd(1.03, -0.98, 0.04)], 38, cool(ground, 0.25), cool(zig, 0.18), cool(t.mid, 0.6));
    for (const [a, b, c] of [[[-0.50, -0.66, 0.02], [-0.56, -0.90, 0.22], [-0.46, -1.16, 0.34]], [[-0.72, -0.76, 0.0], [-0.76, -0.94, 0.14], [-0.72, -1.08, 0.24]], [[0.54, -0.68, 0.02], [0.52, -0.92, 0.24], [0.42, -1.16, 0.36]]]) ink([bd(...a), bd(...b), bd(...c)], 3.4, { alpha: 0.75 });
  };
  // a ring pin of bronze: the ring open at the foot with two knobs, the pin through it
  B.pin = (c, r = 40) => { const br = tone('#b98a3c'); ink([off(c, -r * 0.62, -r * 1.7), off(c, 0, 0), off(c, r * 0.62, r * 1.75)], 13, { taper: 0.04, wobble: 0 }); ink([off(c, -r * 0.6, -r * 1.66), off(c, 0, 0), off(c, r * 0.6, r * 1.7)], 7, { col: '#d9ad5a', alpha: 1, taper: 0.04, wobble: 0 }); const ring = Array.from({ length: 27 }, (_, i) => { const a = Math.PI * (0.62 + 1.76 * i / 26); return off(c, Math.cos(a) * r, Math.sin(a) * r); }); ink(ring, 19, { taper: 0.01, wobble: 0 }); ink(ring, 12, { col: br.mid, alpha: 1, taper: 0.01, wobble: 0 }); ink(ring.slice(5, 14), 4, { col: '#ecca82', alpha: 1, wobble: 0 }); for (const q of [ring[0], ring[26]]) { D.dot(q[0], q[1], 11, K.INK).dot(q[0], q[1], 8, '#c99a48'); } };
  // ---- the head
  B.head = (f = {}) => {
    const s = T.skin; B.flat(S(p.cranium), s.mid);
    const jaw = f.soft ? off(p.LjawMid, -8, -6) : off(p.LjawMid, 2, 0), face = [p.hairline, off(p.Ltemple, 3, 0), off(p.LbrowOut, 7, 2), lerp(p.LeyeOut, p.Lcheek, 0.45), off(p.Lcheek, 5, 2), lerp(p.Lcheek, p.LjawMid, 0.5), jaw, p.chin, p.chinBot, p.RjawMid, p.Rjaw, p.RearLobe, off(p.RearFront, 6, -10), off(p.Rtemple, 10, -10)];
    D.shape(S(face, true, 0.5), s, { noInk: true,
      shade: poly([off(p.LbrowPeak, -6, -20), off(p.Ltemple, 3, 0), off(p.LbrowOut, 7, 2), lerp(p.LeyeOut, p.Lcheek, 0.45), off(p.Lcheek, 5, 2), jaw, off(p.chin, 24, 0), off(p.Lmouth, -2, 6), off(p.Lwing, 4, 4), off(p.noseTip, 9, -2), off(p.noseMid, 9, 0), off(p.noseRoot, 7, 2), off(p.LeyeIn, -4, -8)]) +
        ' ' + poly([off(p.RbrowIn, 2, 8), off(p.RbrowPeak, 0, 10), off(p.ReyeOut, -10, 4), off(p.ReyeOut, -4, 13), off(p.ReyeBot, 0, 11), off(p.ReyeIn, 8, 8), off(p.noseRoot, -2, 6)]) +
        ' ' + poly([off(p.Rnostril, -4, 0), p.columella, off(p.Lnostril, 2, 0), off(p.lipTop, 2, 4), off(p.lipTop, -14, 2)]) +
        (f.hollow ? '' : ' ' + S([off(p.Rjaw, 4, -22), lerp(p.Rjaw, p.RjawMid, 0.5).map((v, i) => v + (i ? -20 : 0)), off(p.RjawMid, 10, -14), off(p.chinBot, -6, -6), off(p.chinBot, 0, 6), p.RjawMid, p.Rjaw], true, 0.3)),
      deep: poly([off(p.noseTip, 4, 6), p.columella, off(p.Lnostril, 2, 0), off(p.Lwing, 4, 2), off(p.noseTip, 11, 8)]) });
    ink([off(p.RearLobe, 4, 4), p.Rjaw, p.RjawMid, p.chinBot, off(p.chin, 0, 10)], 4.4, { taper: 0.12 });      // the jaw's own line; none over the brow, or a bald man wears a seam
if (f.hollow) { const a = lerp(p.RearLobe, p.Rcheek, 0.42), b = lerp(p.Rcheek, p.Rmouth, 0.52); B.flat(poly([off(a, 0, 20), off(lerp(a, b, 0.5), 0, 26), off(b, 0, 16), off(b, -6, 54), off(lerp(a, b, 0.62), -4, 58)]), mix(s.mid, s.shade, 0.3)); }
    B.rim([off(p.Ltemple, -1, 10), off(p.LbrowOut, 3, 6), lerp(p.LeyeOut, p.Lcheek, 0.45).map((v, i) => v + (i ? 0 : -4)), off(p.Lcheek, 0, 4), lerp(p.Lcheek, p.LjawMid, 0.4).map((v, i) => v + (i ? 0 : -3))], 9);
    // weather in the cheeks: a long wedge along the cheekbone in a tint of the skin itself, and on the nose
    if (f.ruddy) { const c = mix(s.mid, '#b8483a', f.ruddy), m = lerp(p.Rcheek, p.Rwing, 0.46), g = Array.from({ length: 14 }, (_, i) => { const a = i / 7 * Math.PI, x = Math.cos(a) * 66, y = Math.sin(a) * 23 * (1 + 0.25 * Math.cos(a)); return off(m, x * 0.97 - y * 0.2, y + x * 0.17 + 14); }); B.flat(S(g, true, 0.5), mix(s.mid, c, 0.42)); B.flat(poly([off(p.noseTip, -16, -18), off(p.noseTip, 3, -20), off(p.noseTip, 6, 4), off(p.noseTip, -14, 6)]), c); }
    if (f.freckles) for (let i = 0; i < 26; i++) { const a = i * 2.4, k = Math.sqrt(i / 26), q = off(lerp(p.Rcheek, p.Rwing, 0.62), Math.cos(a) * k * 78, 6 + Math.sin(a) * k * 26); D.dot(q[0], q[1], 1.8 + (i % 3) * 0.7, mix(s.mid, '#7a3f28', 0.45)); }
    for (const [x, y, k] of f.soot || []) { const c = B.at(x, y, 0.30); B.flat(S([off(c, -34 * k, -4 * k), off(c, -8 * k, -14 * k), off(c, 26 * k, -9 * k), off(c, 38 * k, 4 * k), off(c, 6 * k, 10 * k), off(c, -20 * k, 12 * k)], true, 0.5), mix(s.mid, '#3a2c2c', 0.42)); }
    const w = f.fine || 1;
    ink([off(p.noseRoot, 6, 4), off(p.noseMid, 9, 0), off(p.noseTip, 9, -6), off(p.noseTip, 7, 5)], 5.4 * w, { taper: 0.12 }); ink([off(p.noseTip, 6, 6), off(p.columella, 3, 1), off(p.Lnostril, 2, 1)], 4.6 * w, { taper: 0.15 }); ink([off(p.Rwing, 2, -14), off(p.Rwing, -6, -2), off(p.Rwing, -2, 9)], 3 * w, { taper: 0.2 });
    B.flat(poly([off(p.Rnostril, -5, -1), off(p.Rnostril, 8, -3), off(p.Rnostril, 11, 3), off(p.Rnostril, -2, 5)]), '#3e2a2a');
    const age = f.age || 0;                       // the lines of the years: the fold from the nose, crow's feet, bags, the brow
    if (age > 0) { ink([off(p.Rwing, -8, 2), lerp(p.Rwing, p.Rmouth, 0.5).map((v, i) => v + (i ? 0 : -14)), off(p.Rmouth, -14, 6)], 2.6 + age * 0.5, { alpha: 0.55 + age * 0.1 }); ink([off(p.ReyeOut, -8, 2), off(p.ReyeOut, -26, 6)], 2.8, { alpha: 0.7 }).ink([off(p.ReyeOut, -6, 10), off(p.ReyeOut, -24, 20)], 2.6, { alpha: 0.6 }); }
    if (age > 3) { for (const [x, y] of [[-0.055, -0.245], [-0.02, -0.238], [0.03, -0.238]]) ink([B.at(x, y, 0.43), B.at(x * 1.15, y - 0.022, 0.43)], 2, { alpha: 0.5 }); ink([off(p.Rmouth, -4, 14), off(p.Rmouth, -16, 34), off(p.Rmouth, -14, 58)], 3, { alpha: 0.6 }); ink([lerp(p.Rjaw, p.RjawMid, 0.55).map((v, i) => v + (i ? -34 : 10)), lerp(p.RjawMid, p.chinBot, 0.3).map((v, i) => v + (i ? -22 : 0)), lerp(p.RjawMid, p.chinBot, 0.62).map((v, i) => v + (i ? -30 : 0))], 2.8, { alpha: 0.45 }); for (const x of [-0.10, 0.06]) ink([B.at(x, -0.52, 0.12), B.bd(x, -0.66, 0.16)], 2.8, { alpha: 0.5 }); }
    if (age > 1) { ink([off(p.ReyeOut, -2, 18), lerp(off(p.ReyeBot, 0, 16), off(p.ReyeIn, 0, 14), 0.4), off(p.ReyeIn, 4, 16)], 2.8, { alpha: 0.6 }); ink([off(p.LeyeIn, 2, 14), off(p.LeyeBot, 0, 14), off(p.LeyeOut, 0, 12)], 2.2, { alpha: 0.5 }); ink([off(p.RbrowIn, 14, -10), off(p.RbrowIn, 16, 12)], 3.4, { alpha: 0.75 }); ink([off(p.Rcheek, 34, 66), off(p.Rcheek, 52, 92), off(p.Rcheek, 58, 124)], 2.6, { alpha: 0.45 }); ink([off(p.ReyeOut, -10, -5), off(p.ReyeOut, -26, -8)], 2.4, { alpha: 0.55 }); }
    for (let i = 0; i < (f.brow || 0); i++) ink([0.18, 0.45, 0.72, 0.95].map(t => lerp(lerp(p.Rtemple, p.hairline, 0.3), lerp(p.hairline, p.Ltemple, 0.55), t)).map((q, k) => off(q, 0, 56 - i * 27 + [4, -4, -3, 4][k] + (i % 2) * 2)), 2.9, { alpha: 0.6 - i * 0.05 });
  };
  B.eyes = (e = {}) => {
    const s = T.skin, lid = e.lid == null ? 0.5 : e.lid;       // how far the lid hangs, 0 open to 1 narrowed
    B.flat(S([p.ReyeIn, off(p.ReyeTop, 0, 1 + lid * 7), off(p.ReyeOut, 0, 2), off(p.ReyeBot, 0, -lid * 3)]), '#ddd2bf'); B.flat(S([p.LeyeIn, off(p.LeyeTop, 0, 1 + lid * 5), off(p.LeyeOut, 0, 2), off(p.LeyeBot, 0, -lid * 2)]), '#cbbca6');
    const w = Math.hypot(p.ReyeOut[0] - p.ReyeIn[0], p.ReyeOut[1] - p.ReyeIn[1]), a = lerp(p.ReyeIn, p.ReyeOut, 0.34), b = lerp(p.LeyeIn, p.LeyeOut, 0.44), y = lid * 3 - 1;
    D.dot(a[0], a[1] + y, w * 0.20, K.INK).dot(a[0], a[1] + y, w * 0.165, T.iris).dot(a[0], a[1] + y, w * 0.085, '#1c1412').dot(b[0], b[1] + y, w * 0.155, K.INK).dot(b[0], b[1] + y, w * 0.125, cool(T.iris, 0.25)).dot(b[0], b[1] + y, w * 0.065, '#1c1412');
    B.flat(S([off(p.ReyeIn, 2, -10), off(p.ReyeTop, 0, -12), off(p.ReyeOut, -2, -6), off(p.ReyeOut, 0, 3), off(p.ReyeTop, 0, 1 + lid * 7), off(p.ReyeIn, 0, 3)]), s.shade); B.flat(S([off(p.LeyeIn, -2, -8), off(p.LeyeTop, 0, -10), off(p.LeyeOut, 2, -4), off(p.LeyeOut, 0, 3), off(p.LeyeTop, 0, 1 + lid * 6), off(p.LeyeIn, 0, 3)]), s.shade);
    D.dot(a[0] + 4, a[1] + y - 3, w * 0.05, '#f6eee0').dot(b[0] + 3, b[1] + y - 2, w * 0.04, '#f6eee0');
    ink([off(p.ReyeOut, -3 - (e.lash || 0) * 5, 3 - (e.lash || 0) * 3), off(p.ReyeTop, 0, 1 + lid * 8), off(p.ReyeIn, 2, 2)], 7, { taper: 0.1 }).ink([off(p.LeyeIn, -1, 2), off(p.LeyeTop, 0, 1 + lid * 6), off(p.LeyeOut, 4, 3)], 6, { taper: 0.1 });
    ink([off(p.ReyeOut, 0, 4), off(p.ReyeBot, 0, -lid * 2), off(p.ReyeIn, 0, 3)], 2.4, { alpha: 0.7 });
  };
  // brows: thick, how far they are drawn down toward the nose, tufted for the old
  B.brows = (t, thick = 1, down = 0, tuft = 0) => {
    for (const [In, Pk, Out, w] of [[p.RbrowIn, p.RbrowPeak, p.RbrowOut, 20], [p.LbrowIn, p.LbrowPeak, p.LbrowOut, 15]]) {
      const h = w * thick, sd = Out[0] < In[0] ? -1 : 0.25, top = K.sample([off(In, 2, 3 + down - h * 0.2), off(Pk, 0, -h * 0.55), off(Out, 2, -2)], false, 24), bot = K.sample([off(Out, -5, 6), off(Pk, 0, h * 0.4), off(In, 5, 9 + down + h * 0.12)], false, 9), jag = [];
      top.forEach((q, i) => { jag.push(q); if (i < top.length - 1) { const n = top[i + 1], k = [1, 0.45, 0.8, 0.3, 1, 0.6][i % 6], m = lerp(q, n, 0.5 + 0.35 * k); jag.push(off(m, sd * tuft * 9 * k, -(3 + tuft * 6 * k))); } });
      if (tuft) { const e = off(Out, sd * 14, 9); D.shape(poly(jag.concat([e], bot)), t, { shade: poly([e, ...K.sample([off(Out, -5, 1), off(Pk, 0, h * 0.1), off(In, 5, 5 + down)], false, 9), ...bot.slice().reverse()]) }); for (const u of [0.3, 0.55, 0.78]) { const a = lerp(In, Pk, Math.min(1, u * 1.6)), q = u > 0.62 ? lerp(Pk, Out, (u - 0.62) * 2.2) : a; ink([off(q, 0, 6 + down * (1 - u)), off(q, sd * 7, -1), off(q, sd * 15, -5)], 2, { alpha: 0.5 }); } } else B.flat(poly(jag.concat(bot)), t.mid);
    }
  };
  B.mouth = (lip, set = 0, full = 1) => {          // set: over 0 the corners go up, under 0 down
    const y = set * 0.012; D.shape(S([at(-0.085, -0.288 + y, 0.40), at(-0.03, -0.272 - 0.004 * full, 0.43), at(0.0, -0.277, 0.44), at(0.03, -0.272 - 0.004 * full, 0.43), at(0.08, -0.288 + y, 0.40), at(0.04, -0.312 - 0.012 * full, 0.42), at(-0.03, -0.314 - 0.012 * full, 0.42)]), { mid: lip, shade: cool(lip, 0.35) }, { shade: poly([at(-0.085, -0.288 + y, 0.40), at(-0.03, -0.268, 0.43), at(0.03, -0.268, 0.43), at(0.08, -0.288 + y, 0.40), at(0.0, -0.292, 0.44)]), noInk: true });
    ink([at(-0.098, -0.286 + y * 1.6, 0.39), at(-0.03, -0.290, 0.43), at(0.03, -0.291, 0.43), at(0.092, -0.286 + y * 1.6, 0.39)], 4.6, { taper: 0.2 }); ink([at(-0.03, -0.345 - 0.012 * full, 0.41), at(0.02, -0.35 - 0.012 * full, 0.41)], 2.6, { alpha: 0.55 });
  };
  B.ear = () => { const e = [p.RearTop, off(p.RearBack, -4, 0), p.RearLobe, off(p.RearFront, 4, 6), off(p.RearFront, 6, -18)]; D.shape(S(e, true, 0.5), T.skin, { shade: poly([off(p.RearBack, -4, 0), p.RearLobe, off(p.RearLobe, 10, -16), off(p.RearBack, 12, -8)]) }); ink([off(p.RearTop, 4, 14), off(p.RearBack, 10, 0), off(p.RearLobe, 5, -16)], 3.4, { alpha: 0.85 }); };
  // a run of the skull's outline, grown by g, from the brow over the crown to the nape
  const cr = p.cranium, near = q => { let bi = 0, b0 = 1e9; cr.forEach((c, i) => { const d = Math.hypot(c[0] - q[0], c[1] - q[1]); if (d < b0) { b0 = d; bi = i; } }); return bi; }, cc = at(0, 0.12, -0.06);
  B.over = (from, to, g) => { const a = near(from), b = near(to), out = []; for (let i = a, k = 0; k < 61; i = (i - 1 + cr.length) % cr.length, k++) { const v = [cr[i][0] - cc[0], cr[i][1] - cc[1]], n = Math.hypot(...v), h = typeof g === 'function' ? g(v[0] / n, v[1] / n) : g; if (k % 2 === 0 || i === b) out.push([cr[i][0] + v[0] / n * h, cr[i][1] + v[1] / n * h]); if (i === b) break; } return out; };
  // a plait along a run: lobes that lap over each other from side to side
  B.plait = (run, w, t, step = 0.8) => { const s = K.sample(run, false, 3), n = s.length, e = Math.max(4, Math.round(w * step / 3)); for (let i = 0, k = 0; i + e * 1.5 < n; i += e, k++) { const a = s[i], b = s[Math.min(n - 1, Math.round(i + e * 1.9))], dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1, nx = -dy / l, ny = dx / l, sd = k % 2 ? 1 : -1, h = w * (1 - 0.35 * Math.pow(i / n, 2)), q = (u, v) => [a[0] + dx * u + nx * v * h, a[1] + dy * u + ny * v * h];
      D.shape(S([q(-0.05, sd * 0.10), q(0.2, sd * 0.50), q(0.62, sd * 0.52), q(1.05, -sd * 0.06), q(0.8, -sd * 0.30), q(0.35, -sd * 0.20)], true, 0.5), t, { shade: S([q(0.45, -sd * 0.30), q(0.8, -sd * 0.32), q(1.06, -sd * 0.05), q(0.75, sd * 0.22), q(0.6, 0)], true, 0.4) }); } };
  // long shapes of hair or beard: an outline, and the few lines within it
  B.lines = (L_, w, col, alpha = 0.8) => { for (const q of L_) ink(q, w, col ? { alpha, col } : { alpha }); };
  return B;
}
const PEOPLE = {};
const save = (n, B, dir) => { B.D.draw(); const f = `${dir}/${n}_master.png`, c = B.D.save(f), { createCanvas } = require('C:/dev/SG/Game Developer/node_modules/@napi-rs/canvas'), s = createCanvas(480, 576), x = s.getContext('2d'); x.imageSmoothingEnabled = true; x.imageSmoothingQuality = 'high'; x.drawImage(c, 0, 0, 480, 576); fs.writeFileSync(`${dir}/${n}.png`, s.toBuffer('image/png')); console.log('wrote', n); };
module.exports = { bust, PEOPLE, tone, cool, mix, poly, S, lerp, off, K };
if (require.main === module) { require('./faces.js'); const [dir, ...names] = process.argv.slice(2); fs.mkdirSync(dir, { recursive: true }); for (const n of names.length ? names : Object.keys(PEOPLE)) save(n, PEOPLE[n](), dir); }
