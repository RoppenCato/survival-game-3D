/* The steading as Arnor has mended it once the hero has landed elsewhere (Robin, 2026-11-10: "Arnor fixed them"; the 2D game's steadMendTick): run through page.js on the page build.js makes.
   The game's own floor plan with the burnt hall whole, the scorch and the axe marks gone and the fence closed, raised by src/houses.js once more; then the hall's floor, roof and what fills it.
   Writes build/raw/steading/shapes.bin and steading.json; tools/export/steading.gd packs them. All by itself: sh tools/export/steading.sh */
(async () => {
  const X = X3, T = X.things, H = X.houses, B = X.build, I = X.indoors, J = X.land.J, r3 = v => +(+v).toFixed(3), board = T.geo('hBoard_1', 0); if (!board.boundingSphere) board.computeBoundingSphere();
  const Vec = board.boundingSphere.center.constructor, V = (x, y, z) => new Vec(x, y, z);   /* the page's own THREE.Vector3 */
  const wall = w => [w.ax, w.az, w.bx, w.bz, w.t, w.y, w.y0 ?? -99].map(r3), out = {};
  /* the same laid of the sheaves' further shape, for whoever sees a roof from afar, and for its shadow */
  const near = H.Heap.prototype.part, afar = function (name, m, t = 1, jit = 0.09) { if (!/^hThatch/.test(name)) return near.call(this, name, m, t, jit); const e = m.elements, g = T.geo(name, 1), P = g.attributes.position, N = g.attributes.normal, C = g.attributes.color, b = this.p.length / 3, k = (typeof t === 'number' ? t : 1) * (1 + (this.R() - 0.5) * 2 * jit), c = Array.isArray(t) ? t : [1, 1, 1], S = [0, 4, 8].map(i => e[i] ** 2 + e[i + 1] ** 2 + e[i + 2] ** 2);
    for (let q = 0; q < P.count; q++) { const x = P.getX(q), y = P.getY(q), z = P.getZ(q), u = N.getX(q) / S[0], v = N.getY(q) / S[1], w = N.getZ(q) / S[2], n = [0, 1, 2].map(i => e[i] * u + e[4 + i] * v + e[8 + i] * w), l = Math.hypot(...n) || 1; for (let i = 0; i < 3; i++) { this.p.push(e[i] * x + e[4 + i] * y + e[8 + i] * z + e[12 + i]); this.n.push(n[i] / l); } const f = typeof t === 'function' ? t(...this.p.slice(-3)) : c; this.c.push(C.getX(q) * k * f[0], C.getY(q) * k * f[1], C.getZ(q) * k * f[2]); } for (let q = 0; q < g.index.count; q++) this.i.push(b + g.index.getX(q)); };
  class Further extends H.Heap { } Further.prototype.part = afar;
  const both = () => { const a = H.build(T.matFor('table')).children[0].geometry, w = H.walls.length; H.Heap.prototype.part = afar; const b = H.build(T.matFor('table')).children[0].geometry; H.Heap.prototype.part = near; H.walls.length = w; return [a, b]; };
  /* as it stands burnt: the walls that go */
  const n0 = H.walls.length, burnt = both(); const n1 = H.walls.length; out.was = H.walls.slice(n0).map(wall);
  /* ---- the plan mended ---- */
  const x0 = 1160, x1 = 1170, y0 = 1602, y1 = 1609, clean = e => { if (e) for (const k of ['scorch', 'st', 'dmg', 'burnt', 'breach', 'broken']) delete e[k]; };
  for (let x = x0; x < x1; x++) { J.H[x + ',' + y0] = { t: 'wall', m: 0 }; J.H[x + ',' + y1] = { t: x === x0 + 4 ? 'door' : Math.abs(x - x0 - 4) > 1 && (x - x0) % 3 === 1 ? 'window' : 'wall', m: 0 }; }
  for (let y = y0; y < y1; y++) { J.V[x0 + ',' + y] = { t: y === y0 + 1 ? 'window' : 'wall', m: 0 }; J.V[x1 + ',' + y] = { t: 'wall', m: 0 }; }
  for (let x = 1173; x < 1179; x++) for (const y of [1602, 1608]) clean(J.H[x + ',' + y]); for (let y = 1602; y < 1608; y++) for (const x of [1173, 1179]) clean(J.V[x + ',' + y]);
  for (let x = 1173; x < 1179; x++) delete (J.H[x + ',1610'] || {}).scorch;   /* Arnor's own house: the soot only. What is broken in it he mends with the player's hands */
  for (let x = 1159; x < 1167; x++) { const e = J.H[x + ',1617']; if (e) clean(e); else J.H[x + ',1617'] = { t: 'rail', m: 1 }; }
  for (const k in J.posts) if (J.posts[k].m === 0) { delete J.posts[k].burnt; delete J.posts[k].snap; }
  /* the charred rafters that hang into the hall are not laid again */
  const stick = H.Heap.prototype.stick; H.Heap.prototype.stick = function (kind, n, a, ...q) { if (kind === 'hChar' && a.x < -8) return; return stick.call(this, kind, n, a, ...q); };
  const mended = both(); H.Heap.prototype.stick = stick; out.walls = H.walls.slice(n1).map(wall);
  /* ---- the hall: its boards, its roof with the ridge from west to east, the posts that bear it ---- */
  const X0 = -24, X1 = -9, Z0 = 8.55, Z1 = 16.95, CZ = (Z0 + Z1) / 2, HW = (Z1 - Z0) / 2, G = 3.1, SL = 0.95, OV = 0.55, RIDGE = H.WH + HW * SL + 0.30, solids = [], posts = [];
  const raise = Heap => { const E = new Heap(), up = V(0, 1, 0), R = E.R;
  for (let z = Z0 + 0.15; z < Z1; z += 0.3) { let x = X0 + 0.06; while (x < X1 - 0.1) { let l = Math.min(X1 - 0.06 - x, 2.4 + R() * 2.6); if (X1 - 0.06 - x - l < 0.9) l = X1 - 0.06 - x; const y = G + 0.07 + R() * 0.010; E.plank(V(x, y, z), V(x + l - 0.012, y, z), 0.304, 0.06, up, 0.80 + R() * 0.24); x += l; } }
  const roof = new Heap(), cx = -CZ; for (const s of [-1, 1]) H.roofSide_(roof, s, { cx, hw: HW, ov: OV, slope: SL, top: G + RIDGE, za: X0 - 0.75, zb: X1 + 0.75, cols: 20, rows: 5, old: 0 }); H.gables_(roof, [X0, X1], cx, HW, G, SL, RIDGE, OV);
  { const P = roof.p, N = roof.n, b = E.p.length / 3; for (let i = 0; i < P.length; i += 3) { E.p.push(P[i + 2], P[i + 1], -P[i]); E.n.push(N[i + 2], N[i + 1], -N[i]); } for (const c of roof.c) E.c.push(c); for (const i of roof.i) E.i.push(b + i); }
  E.stick('hPost', 3, V(X0 - 0.75, G + RIDGE - 0.2, CZ), V(X1 + 0.75, G + RIDGE - 0.2, CZ), 1.1);
  for (let u = -5.5; u < 7; u += 4) { const x = (X0 + X1) / 2 + u; E.stick('hPost', 3, V(x, G + H.WH - 0.06, Z0), V(x, G + H.WH - 0.06, Z1), 1.05); for (const s of [-1, 1]) { const z = CZ + s * HW / 2; E.stick('hPost', 3, V(x, G - 0.1, z), V(x, G + H.WH + HW / 2 * SL + 0.05, z), 1.30); } }
  for (const s of [-1, 1]) E.stick('hPost', 3, V(X0 + 0.1, G + H.WH + HW / 2 * SL + 0.02, CZ + s * HW / 2), V(X1 - 0.1, G + H.WH + HW / 2 * SL + 0.02, CZ + s * HW / 2), 1.0);
  return E; };
  for (let u = -5.5; u < 7; u += 4) for (const s of [-1, 1]) posts.push([r3((X0 + X1) / 2 + u), r3(CZ + s * HW / 2), 0.16, r3(G + 4), -99]);
  /* ---- what fills it: the villages' own way (src/indoors.js) ---- */
  const o = { id: 'longhouse', x: (X0 + X1) / 2, z: CZ, w: X1 - X0, d: Z1 - Z0, y: G, big: true, m: 3 /* log walls: what hangs on them hangs further out */, door: { x: -17.25, z: Z1 }, win: [[-21.75, Z1], [-12.75, Z1], [X0, 10.35]] }, room = { x0: X0, x1: X1, z0: Z0, z1: Z1, l: 0, y: G, eave: r3(G + H.WH), ridge: r3(G + H.WH + HW * SL), along: 1, loft: null };
  const fire = { id: 'hall', x: -15.6, z: CZ, y: G + 0.1, k: 1, size: 0.62, big: false, l: 0, high: 0.34 }, K = T.KINDS_, was = {}, ns = T.solids.length, nb = B.slabs.length, count = L => L.length, nl = count(I.lamps), nh = count(I.shafts), nm = count(I.smokes); for (const n in K) was[n] = K[n].length;
  T.put('hearth_base', fire.x, fire.z, { y: G + 0.1 }); solids.push([fire.x, r3(fire.z), 0.38, r3(G + 0.45), -99]);
  let a = 7; const dice = () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
  const inner = []; I.furnish({ l: { id: 0 }, o, R: dice, things: [], fires: [fire], WT: H.WH, stop: (ax, az, bx, bz, t, y, yy) => inner.push({ ax, az, bx, bz, t, y, y0: yy }), model: n => n, room });
  /* each with its axes, its place and its tint, as in home.js */ out.things = []; for (const n in K) for (const q of K[n].slice(was[n] || 0)) { const e = q.m.elements; out.things.push([n, [0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14].map(i => +e[i].toFixed(4)), [...q.c].map(r3)]); }
  out.walls.push(...inner.map(wall)); out.solids = solids.concat(posts, T.solids.slice(ns).filter(s => !s.off).map(s => [s.x, s.z, s.r, s.y, s.y0 ?? -99].map(r3)));
  out.slabs = B.slabs.slice(nb).map(s => ({ ...s })); out.room = room; out.fire = fire; out.lamps = I.lamps.slice(nl); out.shafts = I.shafts.slice(nh); out.smokes = I.smokes.slice(nm); if (room.loft) out.room.loft = room.loft;
  /* ---- the shapes: points, normals, colours, corners the other way round for Godot (as home.js) ---- */
  const parts = [], srgb = v => Math.round(255 * Math.max(0, Math.min(1, v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055))); let at = 0; out.shapes = {};
  const put = b => { const q = new Uint8Array(b.buffer, b.byteOffset, b.byteLength), w = at; parts.push(q); at += q.length; return w; };
  const keep = (name, p, n, c, i) => { const col = new Uint8Array(p.length / 3 * 4), ix = Uint32Array.from(i); for (let k = 0; k < p.length / 3; k++) for (let e = 0; e < 3; e++) col[k * 4 + e] = srgb(c[k * 3 + e]); for (let k = 0; k < ix.length; k += 3) { const q = ix[k + 1]; ix[k + 1] = ix[k + 2]; ix[k + 2] = q; }
    out.shapes[name] = { nv: p.length / 3, ni: ix.length, p: put(Float32Array.from(p)), n: put(Float32Array.from(n)), c: put(col), i: put(ix) }; };
  /* house by house: one mesh of it all is drawn whole for every side of every lamp that throws shadows near it */
  const HOUSE = (x, z) => x > -25.5 && x < -8 && z > 7 && z < 18.4 ? 'hall' : Math.abs(x) < 5.4 && z > 6 && z < 17.6 ? 'hut' : Math.abs(x) < 5.4 && z > 17.6 && z < 30.2 ? 'home' : 'yard';
  const split = m => { const P = m.attributes.position.array, N = m.attributes.normal.array, C = m.attributes.color.array, I = m.index.array, L = {}, to = new Int32Array(P.length / 3).fill(-1), whose = new Array(P.length / 3);
    for (let q = 0; q < I.length; q += 3) { const a = I[q], h = whose[a] || HOUSE(P[a * 3], P[a * 3 + 2]), l = L[h] ||= { p: [], n: [], c: [], i: [] }; for (let k = 0; k < 3; k++) { const v = I[q + k]; if (to[v] < 0 || whose[v] !== h) { to[v] = l.p.length / 3; whose[v] = h; for (let e = 0; e < 3; e++) { l.p.push(P[v * 3 + e]); l.n.push(N[v * 3 + e]); l.c.push(C[v * 3 + e]); } } l.i.push(to[v]); } } return L; };
  const [old, old2] = burnt.map(split), [now, now2] = mended.map(split), lay = (n, l) => keep(n, l.p, l.n, l.c, l.i); for (const h of ['hall', 'hut', 'home', 'yard']) lay('steading.burnt.' + h, old[h]); for (const h of ['hut', 'home', 'yard']) lay('steading.' + h, now[h]); lay('steading.burnt.hut.far', old2.hut); lay('steading.hut.far', now2.hut);
  const join = (E, l) => { const b = E.p.length / 3; for (const v of l.p) E.p.push(v); for (const v of l.n) E.n.push(v); for (const v of l.c) E.c.push(v); for (const i of l.i) E.i.push(b + i); return E; };
  for (const [n, Heap] of [['steading.hall', H.Heap], ['steading.hall.far', Further]]) lay(n, join(raise(Heap), now.hall));
  /* what throws the hall's shadow: plain walls with their openings, the roof's two sides and its ends, the posts */
  { const E = new H.Heap(), W = H.WH, wall = (a, b, y0, y1, along, at) => along ? E.box((a + b) / 2, G + (y0 + y1) / 2, at, b - a, y1 - y0, 0.26, '#000') : E.box(at, G + (y0 + y1) / 2, (a + b) / 2, 0.26, y1 - y0, b - a, '#000');
    wall(X0, X1, -0.1, W, true, Z0); wall(Z0, Z1, -0.1, W, false, X1); const open = (a, b, along, at, holes) => { let u = a; for (const [p, q, lo, hi] of holes) { wall(u, p, -0.1, W, along, at); if (lo > 0) wall(p, q, -0.1, lo, along, at); wall(p, q, hi, W, along, at); u = q; } wall(u, b, -0.1, W, along, at); };
    open(X0, X1, true, Z1, [[-22.14, -21.36, 1.15, 2.02], [-18, -16.5, 0, 2.28], [-13.14, -12.36, 1.15, 2.02]]); open(Z0, Z1, false, X0, [[10.04, 10.66, 1.15, 2.02]]);
    const top = V(0, G + RIDGE - 0.12, CZ), side = (s, x) => V(x, G + RIDGE - 0.12 - (HW + OV) * SL, CZ + s * (HW + OV)), ridge = x => V(x, top.y, CZ), a = X0 - 0.75, b = X1 + 0.75; for (const s of [-1, 1]) { E.tri(side(s, a), side(s, b), ridge(b), '#000'); E.tri(side(s, a), ridge(b), ridge(a), '#000'); } for (const x of [X0, X1]) E.tri(V(x, G + W - 0.05, Z0), V(x, G + W - 0.05, Z1), V(x, G + W + HW * SL, CZ), '#000');
    for (const q of posts) E.stick('hPost', 3, V(q[0], G - 0.1, q[1]), V(q[0], G + W + HW / 2 * SL, q[1]), 1.3); for (let u = -5.5; u < 7; u += 4) { const x = (X0 + X1) / 2 + u; E.stick('hPost', 3, V(x, G + W - 0.06, Z0), V(x, G + W - 0.06, Z1), 1.05); } keep('steading.hall.shade', E.p, E.n, E.c, E.i); }
  const all = new Uint8Array(at); let w = 0; for (const q of parts) { all.set(q, w); w += q.length; } await SAVE('shapes.bin', all); await SAVE('steading.json', out);
  return { was: out.was.length, walls: out.walls.length, solids: out.solids.length, slabs: out.slabs.length, things: out.things.length, shapes: Object.fromEntries(Object.entries(out.shapes).map(([n, s]) => [n, s.nv])), lamps: out.lamps, shafts: out.shafts, smokes: out.smokes, loft: room.loft }; })()
