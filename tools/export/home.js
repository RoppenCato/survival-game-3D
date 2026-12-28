/* The whole of home water out of the browser version (run through page.js on the page build.js makes): every model's shapes, where every thing stands on all eleven islands,
   what can be gathered, what stops a man, the villages' houses, doors, beds and fires, the building pieces with their rules, the small pictures of the menus.
   Numbers go to build/raw/home/; tools/export/shapes.gd makes Godot's own meshes of the shapes, pack_home.js squeezes the rest into game/data. */
(async () => {
  const X = X3, G = I3, T = X.things, land = X.land, B = X.build, V = X.village, H = X.houses, home = {}, r3 = v => +(+v).toFixed(3);
  /* ---- the shapes: points, normals, colours (and how much it sways), corners; the corners the other way round for Godot ---- */
  const index = {}; let chunks = [], at = 0, file = 0;
  const srgb = v => Math.round(255 * Math.max(0, Math.min(1, v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055)));
  const put = a => { const b = new Uint8Array(a.buffer, a.byteOffset, a.byteLength), o = at; chunks.push(b); at += b.length; return o; };
  const flush = async () => { if (!at) return; const all = new Uint8Array(at); let o = 0; for (const c of chunks) { all.set(c, o); o += c.length; } await SAVE(`home/shapes_${file}.bin`, all); file++; chunks = []; at = 0; };
  const shape = async g => { const p = g.attributes.position, m = g.attributes.normal, C = g.attributes.color, S = g.attributes.sway, n = p.count, P = new Float32Array(n * 3), N = new Float32Array(n * 3), c = new Uint8Array(n * 4), ix = g.index ? Uint32Array.from(g.index.array) : Uint32Array.from({ length: n }, (_, i) => i);
    for (let i = 0; i < n; i++) { P[i * 3] = p.getX(i); P[i * 3 + 1] = p.getY(i); P[i * 3 + 2] = p.getZ(i); N[i * 3] = m.getX(i); N[i * 3 + 1] = m.getY(i); N[i * 3 + 2] = m.getZ(i); c[i * 4] = C ? srgb(C.getX(i)) : 255; c[i * 4 + 1] = C ? srgb(C.getY(i)) : 255; c[i * 4 + 2] = C ? srgb(C.getZ(i)) : 255; c[i * 4 + 3] = S ? Math.round(255 * Math.max(0, Math.min(1, S.getX(i)))) : 0; }
    for (let i = 0; i < ix.length; i += 3) { const q = ix[i + 1]; ix[i + 1] = ix[i + 2]; ix[i + 2] = q; }
    if (at > 60e6) await flush(); return { f: file, nv: n, ni: ix.length, p: put(P), n: put(N), c: put(c), i: put(ix) }; };
  const cls = n => { const q = T.matFor(n); return q === T.matFor('rock_1') ? 'rock' : q === T.matFor('bush_1') ? 'fir' : q === T.matFor('oak_1') ? 'tree' : q === T.matFor('fern_1') ? 'plant' : 'thing'; };
  const TREE = /^(pine|oak|birch|elm|oldPine)_/, K = T.KINDS_, names = [...new Set([...Object.keys(T.MI_), ...Object.keys(K)])].filter(n => !/^troll|^kHead|^kArm/.test(n));
  for (const n of names) { let g; try { g = T.geo(n, 0); } catch (e) { console.log('no shape', n); continue; } const L = T.MI_[n].lods.length, b = T.box(n), q = index[n] = { mat: cls(n), box: b, lods: [await shape(g)] }; if (L > 1) q.lods.push(await shape(T.geo(n, 1))); if (TREE.test(n)) q.far = await shape(T.farTree_(n)); }
  /* the building pieces, each variant as `piece.<kind>.<variant>` */
  const VARS = X.pieces.VARS; for (const k of [...B.LIST, ...Object.keys(B.KIND).filter(k => !B.LIST.includes(k))]) { const n = VARS[k] || 1; for (let v = 0; v < n; v++) { try { const g = B.shapeOf(k, v); g.computeBoundingBox(); const b = g.boundingBox; index[`piece.${k}.${v}`] = { mat: 'thing', box: [[b.min.x, -b.max.z, b.min.y], [b.max.x, -b.min.z, b.max.y]], lods: [await shape(g)] }; } catch (e) { console.log('no piece', k, v, e.message); } } }
  try { const g = B.shapeOf('leaf', 0); index['piece.leaf.0'] = { mat: 'thing', lods: [await shape(g)] }; } catch (e) { console.log('no leaf'); }
  home.pieces = JSON.parse(JSON.stringify(B.KIND)); home.piece_list = B.LIST; home.piece_vars = VARS;
  /* ---- Arnor's house: each gap new and old ---- */
  { const g = H.build(T.matFor('table')); g.updateMatrixWorld(true); const baked = o => { const c = o.geometry.clone(); c.applyMatrix4(o.matrixWorld); return c; };   /* the houses themselves: tools/export/steading.js */
    home.mends = []; for (const m of H.mends) { index[`mend.${m.i}.new`] = { mat: 'thing', lods: [await shape(baked(m.neu))] }; if (m.old) index[`mend.${m.i}.old`] = { mat: 'thing', lods: [await shape(baked(m.old))] }; home.mends.push({ i: m.i, x: m.x, y: m.y, z: m.z, out: m.out, a: [m.a.x, m.a.z], b: [m.b.x, m.b.z], w: m.w.map(w => [w.ax, w.az, w.bx, w.bz, w.t, w.y, w.y0 ?? -99].map(r3)) }); } home.bones = H.BONES; }
  /* the trodden floors of the villages and the tilled fields: the meshes set straight in the scene that belong to a land */
  { const sets = new Set(); for (const s of T.SETS_) for (const k of 'abc') if (s[k]) sets.add(s[k]); let n = 0; for (const o of G.scene.children) if (o.isMesh && !o.isInstancedMesh && !sets.has(o) && o.land !== undefined && o.geometry.attributes.color) { const c = o.geometry.clone(); o.updateMatrixWorld(true); c.applyMatrix4(o.matrixWorld); index['floor.' + o.land + '.' + n++] = { mat: 'floor', land: o.land, lods: [await shape(c)] }; } home.floors = n; }
  await flush(); await SAVE('home/shapes.json', index);
  /* ---- where everything stands: sixteen numbers each, kind by kind ---- */
  { const L = [], ix = {}; let n = 0; for (const k in K) { ix[k] = [n, K[k].length]; K[k].forEach((q, i) => { q.ix = [k, i]; const e = q.m.elements; L.push(e[0], e[1], e[2], e[4], e[5], e[6], e[8], e[9], e[10], e[12], e[13], e[14], ...q.c, q.off ? 1 : 0); n++; }); } await SAVE('home/things.bin', Float32Array.from(L)); home.things = ix; }
  home.grow = T.grow.map(g => ({ id: g.id, l: g.l || 0, k: g.k, x: r3(g.x), y: r3(g.y), z: r3(g.z), q: g.q?.ix, alt: g.alt?.ix, ...(g.sp ? { sp: g.sp } : {}), ...(g.r ? { r: g.r } : {}), hp: g.hp }));
  { const S = [...new Set([...T.stockOf(T.round), ...T.solids])], of = new Map(); for (const k in K) K[k].forEach(q => { if (q.solid) of.set(q.solid, q.ix); }); home.solids = S.map(q => [r3(q.x), r3(q.z), r3(q.r), Math.min(r3(q.y), 999), q.y0 === undefined ? -99 : r3(q.y0), ...(of.has(q) ? of.get(q) : [])]); }
  { const W = [...new Set([...T.stockOf(V.wallStore), ...H.walls])]; home.walls = W.map(w => [w.ax, w.az, w.bx, w.bz, w.t, w.y, w.y0 ?? -99, w.fence ? 1 : 0].map(r3)); }
  const lot = o => o && { id: o.id, x: o.x, z: o.z, w: o.w, d: o.d, y: o.y, m: o.m, big: o.big, what: o.what, ruin: o.ruin, v: o.v, win: o.win, door: o.door && { x: o.door.x, y: o.door.y, z: o.door.z } };
  const WT = 2.8; home.rooms = H.rooms.map(r => { const o = r.lot, q = { x0: r.x0, x1: r.x1, z0: r.z0, z1: r.z1, l: r.l || 0, y: r.y ?? 3.1, lot: lot(o), loft: r.loft || null }; const cx = (r.x0 + r.x1) / 2, cz = (r.z0 + r.z1) / 2; q.ridge = r3(r.ceil(cx, cz)); q.eave = r3(r.ceil(r.x0 + 0.01, r.z0 + 0.01)); q.along = Math.abs(r.ceil(r.x0 + 0.01, cz) - q.ridge) < 0.05 ? 1 : 0; return q; });
  const plain = o => JSON.parse(JSON.stringify(o, (k, v) => v && v.isObject3D ? undefined : typeof v === 'number' ? r3(v) : k === 'lot' ? lot(v) : v));
  home.marks = plain(T.marks); home.benches = plain(T.benches); home.tables = plain(T.tables); home.beds = plain(T.beds); home.chests = plain(T.chests); home.fire = plain(T.fire);
  for (const k of ['things', 'plots', 'fires', 'doors', 'wells', 'seats', 'places', 'boats', 'beds']) home['v_' + k] = plain(V[k]); home.deck = V.DECK; home.roofs = plain(V.roofs()); home.slabs = plain(B.slabs);
  for (const k of ['lamps', 'shafts', 'smokes']) home[k] = plain(X.indoors[k]);
  home.lands = land.lands.map(l => plain({ id: l.id, name: l.name, role: l.role, cx: l.cx, cz: l.cz, r: l.r, x0: l.x0, z0: l.z0, x1: l.x1, z1: l.z1, step: l.step, ramps: l.ramps, water: l.water, fences: l.fences, fields: l.fields, plots: l.plots, vill: l.vill, cave: l.cave, look: l.look, shelter: l.shelter }));
  home.J = plain({ P: land.J.P, props: land.J.props.filter(p => /grave|wreck|weir|net/i.test(p[0])), items: land.J.items }); home.KNOLL = land.KNOLL; home.lore = land.J.lore; home.mouth = X.cave.MOUTH;
  await SAVE('home/home.json', home);
  /* ---- the menus' pictures ---- */
  const png = async (n, src) => { if (!src) return; const b = await (await fetch(src)).arrayBuffer(); await SAVE('home/ui/' + n + (src.startsWith('data:image/webp') ? '.webp' : src.startsWith('data:image/jp') ? '.jpg' : '.png'), b); }; const ICO = X.ui.ICO_, PIC = X.ui.PIC_; for (const k in ICO) await png('icon/' + k, ICO[k]); for (const k in PIC.ico) if (!ICO[k]) await png('icon/' + k, PIC.ico[k]); for (const k in PIC.hud) await png('frame/' + k, PIC.hud[k]);
  await SAVE('home/items.json', JSON.parse(JSON.stringify({ ITEM: X.play.ITEM, RECIPES: X.play.RECIPES, CHAIN: X.play.CHAIN, SWAPS: X.goods.SWAPS, LESSONS: X.goods.LESSONS, KARVE: X.goods.KARVE, CUTS: X.goods.CUTS })));
  return { shapes: Object.keys(index).length, files: file, things: Object.values(home.things).reduce((a, b) => a + b[1], 0), grow: home.grow.length, solids: home.solids.length, walls: home.walls.length, rooms: home.rooms.length, folk: X.folk.list.length };
})()
