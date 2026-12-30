/* The rock of the cave as a solid, out of its description (assets/world/cave.json): halls and ways, beds lying aslant, broken along joints into blocks, tight places, an abyss, holes where the day
   comes in; and the rays by which its light is worked out. tools/world/cave.js calls it, on as many threads as the computer has: this file holds what each of them does. After the 2D game's carver
   (reference/browser3d/tools/bake_cave.js), which made one cave; this one makes what the description says. */
const { parentPort, workerData, isMainThread } = require('worker_threads'), fs = require('fs'), path = require('path');
const J = JSON.parse(fs.readFileSync(path.join(__dirname, `../../assets/world/${process.env.CAVE || 'cave'}.json`), 'utf8'));

/* ---- noise ---- */
const rng = s => { let a = s >>> 0; return () => { a = (a + 0x6D2B79F5) >>> 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; };
const TB = new Float32Array(65536), PM = new Uint16Array(65536); { const R = rng(91); for (let i = 0; i < 65536; i++) { TB[i] = R(); PM[i] = i; } for (let i = 65535; i > 0; i--) { const j = R() * (i + 1) | 0, t = PM[i]; PM[i] = PM[j]; PM[j] = t; } }
const hs = (i, j, k, s = 0) => TB[PM[(PM[(i * 73 + s * 1997) & 65535] + j * 179) & 65535] + k * 283 & 65535];
const fr = q => q * q * (3 - 2 * q), mix = (a, b, t) => a + (b - a) * t, cl = (v, a = 0, b = 1) => v < a ? a : v > b ? b : v, st = (a, b, v) => fr(cl((v - a) / (b - a)));
function n3(x, y, z, s) { const i = Math.floor(x), j = Math.floor(y), k = Math.floor(z), u = fr(x - i), v = fr(y - j), w = fr(z - k); return mix(mix(mix(hs(i, j, k, s), hs(i + 1, j, k, s), u), mix(hs(i, j + 1, k, s), hs(i + 1, j + 1, k, s), u), v), mix(mix(hs(i, j, k + 1, s), hs(i + 1, j, k + 1, s), u), mix(hs(i, j + 1, k + 1, s), hs(i + 1, j + 1, k + 1, s), u), v), w); }
const smin = (a, b, k) => { const h = Math.max(0, k - Math.abs(a - b)) / k; return Math.min(a, b) - h * h * k * 0.25; }, smax = (a, b, k) => -smin(-a, -b, k);

/* ---- the plan ---- */
const ROOMS = J.rooms, HOLES = J.holes, SUN = J.sun.slice(); { const l = Math.hypot(...SUN); SUN.forEach((v, i) => SUN[i] = v / l); }
/* every stretch of a way by itself: from, to, whether tight */
const LEGS = []; for (const w of J.ways) for (let i = 0; i + 1 < w.at.length; i++) { const a = w.at[i], b = w.at[i + 1]; LEGS.push({ a, b, ex: b[0] - a[0], ez: b[1] - a[1], q: (b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2, tight: w.tight ? 1 : 0, step: w.step || 0, n: w.n }); }
const along = (l, x, z) => cl(((x - l.a[0]) * l.ex + (z - l.a[1]) * l.ez) / l.q), legOff = (l, x, z, u) => Math.hypot(x - l.a[0] - l.ex * u, z - l.a[1] - l.ez * u);
const seg = (x, z, P) => { let m = 1e9; for (let i = 0; i + 1 < P.length; i++) { const [ax, az] = P[i], ex = P[i + 1][0] - ax, ez = P[i + 1][1] - az, t = cl(((x - ax) * ex + (z - az) * ez) / (ex * ex + ez * ez)); m = Math.min(m, Math.hypot(x - ax - ex * t, z - az - ez * t)); } return m; };
const off = (x, z) => { let m = seg(x, z, J.path); for (const P of J.off) m = Math.min(m, seg(x, z, P)); return m; };       /* how far from where feet go */
/* 1 in the narrowest of a tight place, 0 where he can stand */
const tight = (x, z) => { let m = 0; for (const l of LEGS) if (l.tight) { const u = along(l, x, z), d = legOff(l, x, z, u), h = mix(l.a[4], l.b[4], u); if (d < 3.5) m = Math.max(m, st(3.4, 1.8, d) * st(2.6, 1.7, h)); } return m; };
const POOL = J.pool, poolAt = (x, z) => Math.hypot((x - POOL.x) / POOL.rx, (z - POOL.z) / POOL.rz) - 1 + (n3(x * 0.4, 0, z * 0.4, 61) - 0.5) * 0.45;
/* the abyss: how far outside it a spot lies, seen from above; its bed; its roof where no hall stands over it */
const GAP = J.chasm, WIDE = GAP.wide, SPAN = J.bridge || { z: 1e4, none: 1 }, GZ0 = WIDE[0][0], GZ1 = WIDE[WIDE.length - 1][0], DEEP = ROOMS.find(r => r.n === 'deep');
const gapX = z => GAP.x + GAP.bend * Math.sin((z - (SPAN.none ? 0 : SPAN.z)) * 0.1), gapW = z => { for (let i = 0; i + 1 < WIDE.length; i++) if (z <= WIDE[i + 1][0]) return mix(WIDE[i][1], WIDE[i + 1][1], cl((z - WIDE[i][0]) / (WIDE[i + 1][0] - WIDE[i][0]))); return 0.4; };
const gap = (x, z) => z < GZ0 - 3 || z > GZ1 + 3 || Math.abs(x - GAP.x) > 20 ? 9 : Math.max(Math.abs(x - gapX(z)) - gapW(z) + (n3(x * 0.22, 0, z * 0.22, 23) - 0.5) * 3.4 * st(1.2, 5, Math.abs(z - SPAN.z)), GZ0 - z, z - GZ1);
const bed = (x, z) => mix(GAP.bed + (n3(x * 0.2, 0, z * 0.2, 26) - 0.5) * 1.2, GAP.shore, st(GAP.at[0], GAP.at[1], z)) + (n3(x * 0.8, 1, z * 0.8, 26) - 0.5) * 0.3;

/* ---- the solid: metres into the rock, under nought in the open ---- */
const H = J.cell, [X0, Y0, Z0] = J.box[0], NX = Math.ceil((J.box[1][0] - X0) / H), NY = Math.ceil((J.box[1][1] - Y0) / H), NZ = Math.ceil((J.box[1][2] - Z0) / H), W = NX, WW = NX * NY, N = NX * NY * NZ;
const P = 2.5, dome = (q, v) => Math.pow(Math.pow(q, P) + Math.pow(v, P), 1 / P) - 1;
const beamAt = (h, y) => { const u = (y - h.y) / SUN[1]; return [h.x + SUN[0] * u, h.z + SUN[2] * u]; };
/* which halls, stretches and holes can matter over a spot of the floor */
function round(x, z) { return { rooms: ROOMS.filter(r => Math.abs(x - r.x) < r.rx + 7 && Math.abs(z - r.z) < r.rz + 7), legs: LEGS.filter(l => legOff(l, x, z, along(l, x, z)) < 8), holes: HOLES.filter(h => { const [a, b] = beamAt(h, h.top + 4), e = [a - h.x, b - h.z], t = cl(((x - h.x) * e[0] + (z - h.z) * e[1]) / (e[0] ** 2 + e[1] ** 2)); return Math.hypot(x - h.x - e[0] * t, z - h.z - e[1] * t) < h.r + 9; }) }; }
/* how high the turf stands round a hole that has a rim */
const rimAt = (h, x, z) => h.rim + (n3(x * 0.30, 0, z * 0.30, 72) - 0.5) * 1.5;
/* how far out of the open a spot is, before the rock is broken up */
function open(x, y, z, C) { let d = 9; for (const r of C.rooms) { const dx = x - r.x, dz = z - r.z, c = Math.cos(r.a), s = Math.sin(r.a), v = Math.max(0, y - r.y) / r.h; d = smin(d, dome(Math.hypot((dx * c + dz * s) / r.rx, (dz * c - dx * s) / r.rz), v) * Math.min(r.rx, r.rz, r.h) * 0.92, 1.6); }
  for (const l of C.legs) { const u = along(l, x, z), h = legOff(l, x, z, u); if (h > 8) continue; const w = mix(l.a[3], l.b[3], u), hh = mix(l.a[4], l.b[4], u); d = smin(d, dome(h / w, Math.max(0, y - mix(l.a[2], l.b[2], u)) / hh) * w, l.tight ? 0.4 : 0.9); }
  for (const h of C.holes) { const [ax, az] = beamAt(h, y), r = h.r + Math.max(0, y - h.top + 3) * 0.55; if (y > h.y + 2) { const q = Math.hypot(x - ax, z - az) - r + (n3(x * 0.8, y * 0.5, z * 0.8, 71) - 0.5) * 1.3; d = smin(d, Math.max(q, h.y + 3 - y), 0.8); }
    /* the land lies open round it: a rim to look up at and over it nothing, or its wall would come back beyond as rock that hangs in the sky */ if (h.rim != null && y > h.rim - 3) d = smin(d, Math.max(rimAt(h, x, z) - y, Math.hypot(x - ax, z - az) - h.r - 12), 0.7); }
  return d; }
/* the floor's height, everywhere: run together out of the halls and the ways near the spot (the bed of the abyss is by itself) */
function rough(x, z) { let S = 0, Y = 0; const put = (d, y) => { const w = Math.exp(-1.5 * Math.max(-1.2, d)); S += w; Y += w * y; };
  for (const r of ROOMS) { const c = Math.cos(r.a), s = Math.sin(r.a), dx = x - r.x, dz = z - r.z; put((Math.hypot((dx * c + dz * s) / r.rx, (dz * c - dx * s) / r.rz) - 1) * Math.min(r.rx, r.rz), r.y); }
  for (const l of LEGS) { const u = along(l, x, z); put(legOff(l, x, z, u) - mix(l.a[3], l.b[3], u), mix(l.a[2], l.b[2], u)); }
  let y = Y / S; const w = st(0.6, 2.6, off(x, z)) * (1 - tight(x, z)); y += (n3(x * 0.45, 1, z * 0.45, 31) - 0.5) * (0.22 + 0.6 * w) + (n3(x * 1.3, 2, z * 1.3, 32) - 0.5) * (0.07 + 0.14 * w); { /* the floor breaks in low steps away from where feet go */ const q = 0.24, f = y / q, i = Math.floor(f); y = mix(y, (i + st(0.62, 1, f - i)) * q, 0.75 * w); }
  /* old steps, higher than his knee, hewn by somebody with longer legs; where feet go little ones have been cut in them */ for (const l of LEGS) if (l.step) { const u = along(l, x, z), d = legOff(l, x, z, u), w0 = mix(l.a[3], l.b[3], u), f = mix(l.a[2], l.b[2], u) / l.step, i = Math.floor(f); if (d < w0 + 1.5) y = mix(y, (i + st(0.88, 1, f - i)) * l.step, st(0.65, 1.15, off(x, z)) * st(w0 + 1.5, w0 + 0.4, d)); }
  /* earth and stones that came down through the holes */ { const a = HOLES[0], d = Math.hypot(x - a.x - 0.6, z - a.z - 0.8); y += 1.25 * st(4.2, 0.4, d) * (0.8 + 0.4 * n3(x, 3, z, 33)) * st(0.4, 2.2, off(x, z)); } { const a = HOLES[3], d = Math.hypot((x - a.x) * 0.9, z - a.z); y += 1.35 * st(5.6, 0.8, d); }
  { const q = poolAt(x, z); if (q < 0.35) y = mix(y, POOL.y - 1.15 * st(0.02, -0.55, q) - 0.05, st(0.35, 0.02, q)); } return y; }
/* and hollows where water stands; where the floor falls away beside one, a low rim of what the water has laid down holds it */
let HOLLOW = null; function ground(x, z) { HOLLOW ??= J.puddles.map(([a, b, r, deep]) => [a, b, r, deep, Array.from({ length: 32 }, (_, i) => rough(a + Math.cos(i / 32 * 6.283) * r * 1.25, b + Math.sin(i / 32 * 6.283) * r * 1.25)).sort((p, q) => p - q)[12]]); let y = rough(x, z); for (const [a, b, r, deep, low] of HOLLOW) { const d = Math.hypot(x - a, z - b) / r + (n3(x * 1.1, 6, z * 1.1, 34) - 0.5) * 0.50; if (d > 2.4) continue; if (y < low + 0.02) y = mix(y, low + 0.02, st(2.1, 1.35, d)); y = mix(y, low - deep, st(1.25, 0.60, d)); } return y; }
/* the joints: the nearest two of the points strewn through the rock */
const V2 = [0, 0]; function joint(x, y, z, s) { const i = Math.floor(x), j = Math.floor(y), k = Math.floor(z); let a = 9, b = 9, h = 0; for (let c = -1; c <= 1; c++) for (let e = -1; e <= 1; e++) for (let f = -1; f <= 1; f++) { const p = i + c, q = j + e, r = k + f, dx = p + hs(p, q, r, s) - x, dy = q + hs(p, q, r, s + 1) - y, dz = r + hs(p, q, r, s + 2) - z, d = dx * dx + dy * dy + dz * dz; if (d < a) { b = a; a = d; h = hs(p, q, r, s + 3); } else if (d < b) b = d; } V2[0] = h; V2[1] = Math.sqrt(b) - Math.sqrt(a); return V2; }
const beds = new Float32Array(400); { const R = rng(12); for (let i = 0; i < 400; i++) beds[i] = R(); }
const dip = (x, y, z) => (y + 0.20 * x - 0.13 * z + 1.7 * (n3(x * 0.09, 0, z * 0.09, 41) - 0.5)) / 1.05 + 120;
/* what the beds, the joints and the weather add to an even wall; big: a great hall's walls stand further out and in */
function broken(x, y, z, big) { const s = dip(x, y, z), i = Math.floor(s), f = s - i, b = mix(beds[i % 400], beds[(i + 1) % 400], st(0.78, 1, f)), A = 0.35 + 0.95 * n3(x * 0.11, y * 0.11, z * 0.11, 42); let d = (b - 0.5) * A; const q = joint(x * 0.42 + y * 0.08, y * 0.55, z * 0.42, 51); d += (q[0] - 0.5) * 0.85; d -= 0.16 * (1 - st(0, 0.14, q[1])); d += (n3(x * 0.9, y * 0.9, z * 0.9, 43) - 0.5) * 0.55;
  if (big > 0) { d += big * (n3(x * 0.13, y * 0.09, z * 0.13, 44) - 0.5) * 3.6; const g = joint(x * 0.17, y * 0.12, z * 0.17, 55); d += big * ((g[0] - 0.5) * 2.0 - 0.5 * (1 - st(0, 0.10, g[1]))); } return d; }

let V, DT, GY, SV, SEE, BRIGHT, LIVE, AOP, AON, AOUT;
function use(S) { V = new Float32Array(S.V); GY = new Float32Array(S.GY); if (S.DT) DT = new Float32Array(S.DT); if (S.SV) SV = new Uint8Array(S.SV); if (S.SEE) { SEE = new Int32Array(S.SEE); BRIGHT = new Uint8Array(S.BRIGHT); LIVE = new Int32Array(S.LIVE); } if (S.AOP) { AOP = new Float32Array(S.AOP); AON = new Float32Array(S.AON); AOUT = new Uint8Array(S.AOUT); } }

/* ---- what each thread does: a slab of the rock ---- */
function carve(k) { for (let i = 0; i < NX; i++) { const x = X0 + i * H, z = Z0 + k * H, C = round(x, z), c0 = gap(x, z), inG = c0 < 4; const g = GY[k * NX + i] = C.rooms.length || C.legs.length ? ground(x, z) : 0; if (!C.rooms.length && !C.legs.length && !C.holes.length && !inG) continue;
    const sq = tight(x, z), near = st(3.4, 1.4, off(x, z)), ex = (n3(x * 0.12, 5, z * 0.12, 21) - 0.5) * 4 * (1 - near), ez = (n3(x * 0.12, 9, z * 0.12, 22) - 0.5) * 4 * (1 - near), wob = 1.1 * (1 - 0.8 * sq), rough = 1 - 0.72 * sq;
    const low = inG ? bed(x, z) : g, big = C.rooms.some(r => r.h > 12) ? 1 : 0, inHall = big ? st(1.34, 1.20, Math.hypot((x - DEEP.x) / DEEP.rx, (z - DEEP.z) / DEEP.rz)) : 0, foot = off(x, z), wide = mix(1.0, 0.72, sq), tall = mix(2.2, 1.34, sq), lid = GAP.roof + 3 * (n3(x * 0.2, 4, z * 0.2, 27) - 0.5);
    for (let j = 0; j < NY; j++) { const y = Y0 + j * H; if (y < low - 1.6) continue; let v = 9; const o = i + j * W + k * WW;
      const up = Math.max(0, y - g);
      if (y > g - 1.6) { const kx = ex + (n3(x * 0.3, y * 0.3, z * 0.3, 24) - 0.5) * wob, kz = ez + (n3(x * 0.3, y * 0.3, z * 0.3, 25) - 0.5) * wob; let d = open(x + kx, y, z + kz, C); if (d < 4) { if (d > -4) d += broken(x, y, z, big * st(2.5, 7, up)) * rough; v = smax(d, g - y, 0.55); }
        if (foot < 2) v = Math.min(v, Math.max(foot - wide, y - g - tall, g - y));      /* however the rock breaks, where feet go there is room */ }
      if (inG && y < g + 1) { let c = c0; if (Math.abs(c) < 3) c += broken(x, y * 0.8, z, 0.6) * mix(0.5, 1, st(1.0, 4, Math.abs(z - SPAN.z)) ); const top = mix(lid, g + 0.6, inHall); const s = smax(smax(c, y - top, 2.2), low - y, 0.6); v = smin(v, s, 0.5); }
      V[o] = Math.min(v, 1); } } }
const val = (x, y, z) => { const a = cl((x - X0) / H, 0, NX - 1.01), b = cl((y - Y0) / H, 0, NY - 1.01), c = cl((z - Z0) / H, 0, NZ - 1.01), i = a | 0, j = b | 0, k = c | 0, u = a - i, v = b - j, w = c - k, o = i + j * W + k * WW; return mix(mix(mix(V[o], V[o + 1], u), mix(V[o + W], V[o + W + 1], u), v), mix(mix(V[o + WW], V[o + WW + 1], u), mix(V[o + WW + W], V[o + WW + W + 1], u), v), w); };

/* ---- light ---- */
const inHole = (x, y, z, m = 1.6) => HOLES.some(h => { const [a, b] = beamAt(h, y), d = Math.hypot(x - a, z - b); return y > h.y - 1 && d < h.r + m || h.rim != null && y > h.rim - 1 && d < h.r + 11; });
const skyAt = (x, y, z) => { if (z < -4.6) return 0.75; for (const h of HOLES) if (y > h.top - 0.35) { const [a, b] = beamAt(h, y), d = Math.hypot(x - a, z - b); if (d < h.r + 4 || h.rim != null && y > h.rim + 2 && d < h.r + 14) return 1.35; } return 0; }, LOWEST = Math.min(...HOLES.map(h => h.top)) - 0.6;
/* a ray: gives 1 the sky (HIT[3] how bright), 0 rock at HIT, -1 lost */
const HIT = [0, 0, 0, 0]; function ray(x, y, z, a, b, c, far = 90) { let t = 0.12; while (t < far) { const X = x + a * t, Y = y + b * t, Z = z + c * t, i = (X - X0) / H | 0, j = (Y - Y0) / H | 0, k = (Z - Z0) / H | 0; if (i < 1 || j < 1 || k < 1 || i >= NX - 1 || j >= NY - 1 || k >= NZ - 1) return -1; if (Z < -4.6 || Y > LOWEST) { const s = skyAt(X, Y, Z); if (s) { HIT[3] = s; return 1; } } const d = DT[i + j * W + k * WW]; if (d <= 0) { HIT[0] = X - a * 0.2; HIT[1] = Y - b * 0.2; HIT[2] = Z - c * 0.2; return 0; } t += Math.max(0.16, d - 0.24); } return -1; }
const SS = 0.5, SW = Math.ceil(NX * H / SS), SH = Math.ceil(NY * H / SS), SD = Math.ceil(NZ * H / SS), LS = 0.9, LW = Math.ceil(NX * H / LS), LH = Math.ceil(NY * H / LS), LD = Math.ceil(NZ * H / LS), LN = LW * LH * LD;
function sun(k) { for (let j = 0; j < SH; j++) for (let i = 0; i < SW; i++) { const x = X0 + (i + 0.5) * SS, y = Y0 + (j + 0.5) * SS, z = Z0 + (k + 0.5) * SS; if (!inHole(x, y, z, 3.4)) continue; let n = 0; for (let q = 0; q < 8; q++) { const X = x + ((q & 1) - 0.5) * 0.26, Y = y + ((q >> 1 & 1) - 0.5) * 0.26, Z = z + ((q >> 2) - 0.5) * 0.26; if (val(X, Y, Z) < 0 && ray(X, Y, Z, ...SUN, 90) === 1 && HIT[3] > 1) n++; } SV[i + j * SW + k * SW * SH] = n * 31.875; } }
const DIRS = []; { const n = 200, g = Math.PI * (3 - Math.sqrt(5)); for (let i = 0; i < n; i++) { const y = 1 - 2 * (i + 0.5) / n, r = Math.sqrt(1 - y * y); DIRS.push([Math.cos(i * g) * r, y, Math.sin(i * g) * r]); } } const ND = DIRS.length, HD = DIRS.filter((_, i) => i % 4 === 0);
const cellAt = (x, y, z) => cl((x - X0) / LS | 0, 0, LW - 1) + cl((y - Y0) / LS | 0, 0, LH - 1) * LW + cl((z - Z0) / LS | 0, 0, LD - 1) * LW * LH;
/* what each spot of the open sees, five hundred spots at a time */
function rays(b) { for (let n = b * 500; n < Math.min(LIVE.length, b * 500 + 500); n++) { const o = LIVE[n], x = X0 + (o % LW + 0.5) * LS, y = Y0 + ((o / LW | 0) % LH + 0.5) * LS, z = Z0 + ((o / LW / LH | 0) + 0.5) * LS; for (let d = 0; d < ND; d++) { const D = DIRS[d], r = ray(x, y, z, D[0], D[1], D[2]), q = n * ND + d; if (r === 1) { SEE[q] = -1; BRIGHT[q] = HIT[3] * 100; } else if (r === 0) { SEE[q] = cellAt(HIT[0], HIT[1], HIT[2]); BRIGHT[q] = SV[cl((HIT[0] - X0) / SS | 0, 0, SW - 1) + cl((HIT[1] - Y0) / SS | 0, 0, SH - 1) * SW + cl((HIT[2] - Z0) / SS | 0, 0, SD - 1) * SW * SH] / 255 * 50; } else SEE[q] = -2; } } }
/* how closed in each point of the rock is, two thousand at a time */
function shut(b) { for (let v = b * 2000; v < Math.min(AOUT.length, b * 2000 + 2000); v++) { const x = AOP[v * 3], y = AOP[v * 3 + 1], z = AOP[v * 3 + 2], a = AON[v * 3], e = AON[v * 3 + 1], c = AON[v * 3 + 2]; let s = 0, w = 0; for (const [p, q, r] of HD) { const d = p * a + q * e + r * c; if (d < 0.08) continue; w += d; const h = ray(x + a * 0.22, y + e * 0.22, z + c * 0.22, p, q, r, 2.6); s += d * (h === 0 ? cl(Math.hypot(HIT[0] - x, HIT[1] - y, HIT[2] - z) / 2.6) ** 1.2 * 0.75 : 1); } AOUT[v] = Math.round(cl(s / w) * 255); } }

const JOB = { carve, sun, rays, shut };
if (!isMainThread && workerData && workerData.cave) parentPort.on('message', m => { use(m.S); const next = new Int32Array(m.next); let k; while ((k = Atomics.add(next, 0, 1)) < m.n) JOB[m.job](k); parentPort.postMessage(1); });

module.exports = { J, rng, n3, hs, mix, cl, st, smin, smax, ROOMS, HOLES, SUN, LEGS, along, legOff, off, tight, POOL, poolAt, GAP, SPAN, gapX, gap, bed, H, X0, Y0, Z0, NX, NY, NZ, W, WW, N, beamAt, rimAt, ground, val, inHole, ray, HIT, SS, SW, SH, SD, LS, LW, LH, LD, LN, DIRS, ND, cellAt, use, file: __filename, seg, DEEP };
