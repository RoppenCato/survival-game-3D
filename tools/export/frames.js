/* The empty frame of each module still to be written: its functions from the browser version's source, in Godot's words, doing nothing (docs/building-in-godot.md). Never writes over a file that is there. */
const fs = require('fs'), path = require('path'), R = path.join(__dirname, '../..'), S = path.join(R, 'reference/browser3d/src');
const OTHER = { 'build.show': 'show_ghost', 'paint.show': 'show_brush', 'village.free': 'free_spot', 'build.ceil': 'ceiling' };   /* names Godot keeps for itself */
const snake = s => s.replace(/([a-z0-9])([A-Z])/g, '$1_$2').toLowerCase();
const MOD = { play: 'Play', ui: 'UI', build: 'Build', gather: 'Gather', houses: 'Houses', indoors: 'Indoors', village: 'Village', folk: 'Folk', ch1: 'Ch1', cave: 'Cave', paint: 'Paint', boat: 'Boat', ship: 'Ship', fish: 'Fish', beasts: 'Beasts', fight: 'Fight', foes: 'Foes', light: 'Lights', waves: 'Waves', wild: 'Wild' };
const BACK = { 'build.floor_at': '-INF', 'build.ceil': 'INF', 'houses.roof_over': 'INF', 'waves.level': '0.0', 'waves.depth': '0.0', 'play.count': '0', 'play.max_hp': '100.0', 'play.max_st': '100.0', 'play.give': '0', 'play.room': '99', 'gather.over': '-INF', 'fight.drawing': '0.0', 'village.free': 'null', 'ui.fog': '""' };
const LIST = /^(LIST|list|pieces|slabs|fires|things|plots|bare|doors|wells|seats|places|boats|beds|walls|rooms|mends|logs|flocks|lamps|shafts|smokes)$/;
const RES = { in: 'into', is: 'is_', from: 'from', pass: 'pass_', class: 'cls', var: 'v', func: 'f', match: 'match_', signal: 'sig', as: 'as_', self: 'me', not: 'not_', and: 'and_', or: 'or_', PI: 'pi', y: 'y' };
for (const m in MOD) { const file = path.join(R, 'game/src', (m === 'light' ? 'lights' : m) + '.gd'); if (fs.existsSync(file)) { console.log('there already', file); continue; }
  const s = fs.readFileSync(path.join(S, m + '.js'), 'utf8'), fns = [], vars = []; const seen = new Set();
  for (const e of s.matchAll(/export (?:async )?(let|const|function|class) ([A-Za-z0-9_$]+)\s*(= *(?:\(([^)]*)\)|([a-zA-Z]+)) *=>|\(((?:[^()]|\([^()]*\))*)\))?/g)) { const [, kind, name, arrow, a1, a2, a3] = e; if (seen.has(name)) continue; seen.add(name);
    if (kind === 'function' || arrow && kind !== 'class') { const args = (a1 ?? a2 ?? a3 ?? '').split(/,(?![^{[(]*[}\])])/).map(q => q.trim()).filter(Boolean).map((q, i) => { let [n, d] = q.split(/\s*=\s*/); if (!/^[A-Za-z_]\w*$/.test(n)) n = 'o' + i; n = snake(n); n = RES[n] || n; return n + ' = ' + (d === undefined ? 'null' : /^-?[\d.]+(e\d+)?$/.test(d) ? d.replace(/^(-?)\./, '$10.') : d === "''" ? '""' : 'null'); }); fns.push([snake(name), args]); }
    else if (kind !== 'class') vars.push(name); }
  let o = `class_name ${MOD[m]}\nextends Node3D\n## Not written yet: the empty frame of reference/browser3d/src/${m}.js (tools/export/frames.js). Whoever writes it puts its own words here.\n\nstatic var it: ${MOD[m]}\n`;
  const fn = new Set(fns.map(f => f[0])); for (const v of vars) { const n = /^[A-Z0-9_]+$/.test(v) ? v : snake(v); if (fn.has(n)) continue; o += `static var ${n}: Variant = ${LIST.test(v) ? '[]' : /^[A-Z]/.test(v) ? '{}' : 'null'}\n`; }
  for (const [n, a] of fns) { const back = BACK[m + '.' + n], own = OTHER[m + '.' + n] || n; o += `\nstatic func ${own}(${a.join(', ')}):\n\t${back !== undefined ? 'return ' + back : 'return null'}\n`; }
  fs.writeFileSync(file, o); }
