// head.js: the portraits' head, built in depth and turned (2026-10-22; Robin found the first Arnor's proportions "very weird": the
// features had been placed by eye on a flat page). The landmarks of a standard head (the head 1 tall, crown to chin; x across the face,
// y up, z out of the face) follow the old canon: the eyes halfway down, the brow, the nose's base and the chin a third apart, an eye's
// width between the eyes, the ears between the brow and the nose's base. A character changes a few measures (jaw, nose, brow, neck),
// never the canon. turn() rotates the head three-quarters toward the right and projects it onto the master (1000 by 1200).
const DEF = { eyeGap: 0.02, jaw: 0.30, cheek: 0.30, noseLen: 1, noseW: 1, noseOut: 1, brow: 1, eyeW: 1, neck: 0.24, chinOut: 0, mouthW: 1 };
function landmarks(m = {}) {
  const k = Object.assign({}, DEF, m), L = {};
  const s = (n, x, y, z) => { L['R' + n] = [-x, y, z]; L['L' + n] = [x, y, z]; };   // R: the near side (the subject's right, toward the viewer's left)
  L.crown = [0, 0.5, -0.06]; L.back = [0, 0.14, -0.5]; L.nape = [0, -0.2, -0.38];
  L.hairline = [0, 0.27, 0.36]; L.glabella = [0, 0.05, 0.4 + 0.02 * (k.brow - 1)];
  const g = k.eyeGap;   // (Robin, 2026-10-22: the eyes looked too close together; a little more than an eye's width between them now)
  s('eyeIn', 0.068 * k.eyeW + g, 0, 0.36 - g * 0.3); s('eyeOut', 0.215 * k.eyeW + g, 0.012, 0.29 - g * 0.6); s('eyeTop', 0.14 * k.eyeW + g, 0.03, 0.35 - g * 0.4); s('eyeBot', 0.14 * k.eyeW + g, -0.018, 0.345 - g * 0.4);
  s('browIn', 0.06 + g * 0.8, 0.075, 0.395 - g * 0.3); s('browPeak', 0.15 + g, 0.098, 0.385 - g * 0.4); s('browOut', 0.245 + g, 0.075, 0.3 - g * 0.6);
  L.noseRoot = [0, 0.01, 0.39]; L.noseMid = [0, -0.08, 0.43 + 0.03 * (k.noseOut - 1)]; L.noseTip = [0, -0.165 * k.noseLen, 0.475 + 0.05 * (k.noseOut - 1)]; L.columella = [0, -0.2 * Math.min(1.1, k.noseLen), 0.44];
  s('wing', 0.07 * k.noseW, -0.18, 0.385); s('nostril', 0.04 * k.noseW, -0.205, 0.42);
  s('mouth', 0.088 * k.mouthW, -0.285, 0.375); L.lipTop = [0, -0.268, 0.43]; L.lipBot = [0, -0.315, 0.42];
  L.chin = [0, -0.47, 0.37 + k.chinOut]; L.chinBot = [0, -0.5, 0.28];
  s('jaw', k.jaw, -0.33, -0.02); s('jawMid', k.jaw * 0.75, -0.43, 0.18); s('cheek', k.cheek, -0.06, 0.2); s('temple', 0.34, 0.13, 0.1);
  s('earTop', 0.37, 0.06, -0.06); s('earFront', 0.37, -0.06, 0.0); s('earLobe', 0.36, -0.17, -0.05); s('earBack', 0.39, -0.03, -0.15);
  s('neckF', k.neck * 0.7, -0.62, 0.12); s('neckB', k.neck, -0.6, -0.22); L.neckFront = [0, -0.62, 0.17];
  return L;
}
// the cranium as an ellipsoid (its silhouette), the body as two shoulders and a chest
const CRANIUM = { c: [0, 0.12, -0.06], r: [0.37, 0.39, 0.46] };
function turn(L, o = {}) {
  const yaw = (o.yaw == null ? 36 : o.yaw) * Math.PI / 180, cs = Math.cos(yaw), sn = Math.sin(yaw), S = o.scale || 520, cx = o.cx == null ? 540 : o.cx, cy = o.cy == null ? 380 : o.cy;
  const P = p => [cx + (p[0] * cs + p[2] * sn) * S, cy - p[1] * S];
  const depth = p => -p[0] * sn + p[2] * cs;
  const out = {}; for (const k in L) out[k] = P(L[k]);
  const pts = [];                                   // the cranium's outline, turned: the ellipsoid sampled densely, projected, and its convex hull
  for (let i = 0; i < 96; i++) for (let j = 0; j <= 40; j++) { const u = i / 96 * Math.PI * 2, v = -1 + j / 20, w = Math.sqrt(Math.max(0, 1 - v * v)); pts.push(P([CRANIUM.c[0] + CRANIUM.r[0] * w * Math.cos(u), CRANIUM.c[1] + CRANIUM.r[1] * v, CRANIUM.c[2] + CRANIUM.r[2] * w * Math.sin(u)])); }
  pts.sort((p, q) => p[0] - q[0] || p[1] - q[1]); const cross = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]), lo = [], hi = [];
  for (const p of pts) { while (lo.length >= 2 && cross(lo[lo.length - 2], lo[lo.length - 1], p) <= 0) lo.pop(); lo.push(p); }
  for (let i = pts.length - 1; i >= 0; i--) { const p = pts[i]; while (hi.length >= 2 && cross(hi[hi.length - 2], hi[hi.length - 1], p) <= 0) hi.pop(); hi.push(p); }
  const hull = lo.slice(0, -1).concat(hi.slice(0, -1)), sil = [];
  let per = 0; for (let i = 0; i < hull.length; i++) { const p = hull[i], q = hull[(i + 1) % hull.length]; per += Math.hypot(q[0] - p[0], q[1] - p[1]); }
  for (let k = 0, acc = 0, i = 0; k < 48; k++) { const want = per * k / 48; while (true) { const p = hull[i % hull.length], q = hull[(i + 1) % hull.length], L2 = Math.hypot(q[0] - p[0], q[1] - p[1]); if (acc + L2 >= want) { const t = (want - acc) / (L2 || 1); sil.push([p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]); break; } acc += L2; i++; } }   // 48 points evenly round it
  out.cranium = sil; out.P = P; out.depth = depth; out.S = S;
  return out;
}
// a smooth closed or open path through points (Catmull-Rom as cubic Béziers), in SVG syntax
function spline(pts, closed = true, tension = 0.5) {
  const n = pts.length, g = i => closed ? pts[(i + n) % n] : pts[Math.max(0, Math.min(n - 1, i))];
  let d = `M${pts[0][0].toFixed(1)} ${pts[0][1].toFixed(1)}`;
  for (let i = 0; i < (closed ? n : n - 1); i++) {
    const p0 = g(i - 1), p1 = g(i), p2 = g(i + 1), p3 = g(i + 2), k = tension / 3;
    d += ` C${(p1[0] + (p2[0] - p0[0]) * k).toFixed(1)} ${(p1[1] + (p2[1] - p0[1]) * k).toFixed(1)} ${(p2[0] - (p3[0] - p1[0]) * k).toFixed(1)} ${(p2[1] - (p3[1] - p1[1]) * k).toFixed(1)} ${p2[0].toFixed(1)} ${p2[1].toFixed(1)}`;
  }
  return d + (closed ? ' Z' : '');
}
const lerp = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
const off = (p, dx, dy) => [p[0] + dx, p[1] + dy];
module.exports = { landmarks, turn, spline, lerp, off, DEF };
