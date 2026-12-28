/* Reads game/text/ and says what is wrong with it.  node studios/lore/check.js        (ends with 1 if anything is)
   It also plays the quests through on paper: from a new game, by what the game asks before each thing can happen (AFTER below, taken from the
   browser version's code), and along three roads through the two chapters. `holds`, `ready` and `turn` are the whole of the quest engine. */
const fs = require('fs'), path = require('path'), zlib = require('zlib');
const ROOT = path.join(__dirname, '../..'), at = (...p) => path.join(ROOT, ...p), faults = [], say = x => faults.push(x);
const read = f => { try { return JSON.parse(fs.readFileSync(at('game/text', f), 'utf8')); } catch (e) { say(f + ': ' + e.message); return null; } };
const book = read('quests.json'), lines = read('lines.json') || {}, pages = read('book.json'), ui = read('ui.json') || {};
const Q = (book && book.quests) || [], byId = Object.fromEntries(Q.map(q => [q.id, q])), was = (book && book.was) || {};

/* ---- conditions ---- */
const leaves = c => c == null ? [] : typeof c === 'string' ? [c] : (c.all || c.any || []).flatMap(leaves);
const wellMade = (c, where) => { if (typeof c === 'string') { if (!/^[a-z]+(:[A-Za-z0-9-]+){0,2}$/.test(c)) say(where + ': not a condition: ' + c); return; } const k = c && Object.keys(c); if (!k || k.length !== 1 || !/^(all|any)$/.test(k[0]) || !Array.isArray(c[k[0]]) || !c[k[0]].length) { say(where + ': neither a condition nor an all/any list'); return; } c[k[0]].forEach(q => wellMade(q, where)); };
/* whether it is true; `is(leaf)` answers for one condition */
const holds = (c, is) => typeof c === 'string' ? is(c) : c.all ? c.all.every(q => holds(q, is)) : c.any.some(q => holds(q, is));
/* the conditions a person or a place ends with him: over their head stands a mark when all before it in its list is true and it is not */
const HAND = /^(talk|gave|offered|rite|learnt|swapped)\b/;
const ready = (c, is, can) => { if (typeof c === 'string') return HAND.test(c) && !is(c) && can(c); if (c.any) return !holds(c, is) && c.any.some(q => ready(q, is, can)); for (const q of c.all) { if (holds(q, is)) continue; return ready(q, is, can); } return false; };

/* ---- what the game asks before each thing can happen (the browser version's rules; `quest:` one that is open or done, `done:` one that is done) ---- */
const A = (...l) => ({ all: l }), O = (...l) => ({ any: l }), T = { all: [] };
const AFTER = {
  'start': T, 'held:stoneAxe': 'start', 'butchered:boar': 'start', 'held:sinew': 'butchered:boar', 'made:bow': 'held:sinew', 'made:quiver': 'butchered:boar', 'held:venison': 'made:bow',
  'talk:arnor:meet': 'start', 'mended:house': A('talk:arnor:meet', 'held:stoneAxe'), 'talk:arnor:mended': 'mended:house', 'talk:arnor:deer': A('talk:arnor:mended', 'butchered:boar'),
  'gave:roastVenison:arnor': A('talk:arnor:deer', 'held:venison'), 'mended:boat': 'gave:roastVenison:arnor', 'talk:arnor:boat': 'mended:boat', 'talk:arnor:graves': 'talk:arnor:meet',
  'killed:boar': 'start', 'killed:deer': 'start', 'killed:wolf': 'seen:brynjasmark',
  'seen:brynjasmark': 'talk:arnor:boat', 'seen:cave': 'talk:arnor:boat', 'seen:saltvik': 'talk:arnor:boat', 'seen:tangholm': 'talk:arnor:boat', 'seen:ulfarstad': 'talk:arnor:boat', 'landed:almey': 'talk:arnor:boat',
  'talk:aslak:brother': 'seen:brynjasmark', 'held:adze': 'seen:cave', 'gave:adze:aslak': A('held:adze', 'seen:brynjasmark'), 'learnt:ship': 'gave:adze:aslak',
  'talk:hallveig:wait': 'seen:brynjasmark', 'offered:wolf': A('talk:hallveig:wait', 'killed:wolf'), 'rite': 'offered:wolf', 'talk:hallveig:altar': 'rite',
  'held:wolfBlood': 'killed:wolf', 'talk:aslak:sail-land': A('learnt:ship', 'rite'), 'claimed': A('held:wolfBlood', 'quest:quest.home'), 'home': 'claimed',
  'talk:aslak:sail-open': A('learnt:ship', 'rite', 'home'), 'learnt:sail': 'talk:aslak:sail-open',
  'held:flint': 'talk:arnor:boat', 'held:timber': 'held:flint', 'held:flax': 'talk:arnor:boat', 'talk:jorunn:greet': 'seen:saltvik', 'swapped:salt': 'talk:jorunn:greet', 'swapped:loomParts': A('talk:jorunn:greet', 'held:flint', 'killed:wolf'), 'has:sailcloth:6': A('swapped:loomParts', 'held:flax'),
  'talk:gamli:meet': 'seen:tangholm', 'made:rod': 'talk:gamli:meet', 'talk:gamli:lesson': 'made:rod', 'held:fish': 'made:rod',
  'stage:karve:3': A('learnt:ship', 'learnt:sail', 'held:timber', 'has:sailcloth:6', 'swapped:salt', 'held:fish'), 'sailed': 'stage:karve:3',
  'heard:elm': 'seen:brynjasmark', 'heard:gamli': 'seen:brynjasmark', 'heard:salt': 'seen:brynjasmark', 'heard:oldman': 'seen:brynjasmark',
  'held:elmWood': 'landed:almey', 'made:elmBow': A('held:elmWood', 'held:sinew'), 'seen:oldman': 'talk:arnor:boat', 'killed:oldman': 'seen:oldman', 'talk:eadric:talk': 'seen:saltvik',
  'learnt:dish': 'seen:brynjasmark', 'made:boarStew': A('learnt:dish', 'swapped:salt'), 'made:venisonBerries': 'learnt:dish', 'made:angelicaBroth': 'learnt:dish', 'made:fishSoup': 'held:fish', 'made:smokedFish': A('held:fish', 'swapped:salt'),
};

/* ---- the quests ---- */
const BOOK = fs.existsSync(at('studios/lore/conditions.md')) ? fs.readFileSync(at('studios/lore/conditions.md'), 'utf8') : (say('studios/lore/conditions.md is missing'), '');
const known = (c, where) => { for (const l of leaves(c)) { if (!AFTER[l]) say(where + ': check.js does not know when ' + l + ' can happen (AFTER)'); if (!BOOK.includes('`' + l + '`')) say(where + ': conditions.md does not list `' + l + '`'); } };
const seenIds = new Set(); const FIELDS = ['id', 'chapter', 'title', 'line', 'hints', 'from', 'opens', 'done', 'needs', 'main', 'more', 'mark'], PEOPLE = ['arnor', 'aslak', 'hallveig', 'jorunn', 'gamli'];
for (const q of Q) {
  const w = q.id, words = q.title.split(/\s+/).length; if (seenIds.has(w)) say(w + ': twice'); seenIds.add(w); for (const f of FIELDS) if (!(f in q)) say(w + ': no ' + f);
  if (words < 2 || words > 4) say(w + ': the title has ' + words + ' words'); if (q.line.length >= 70) say(w + ': the line is ' + q.line.length); if (q.hints.length < 2 || q.hints.length > 3) say(w + ': ' + q.hints.length + ' hints'); q.hints.forEach((h, i) => h.length >= 90 && say(w + ': hint ' + i + ' is ' + h.length)); if (q.more.length >= 70) say(w + ': more is ' + q.more.length);
  for (const t of [q.title, q.line, ...q.hints, q.more]) { if (/\d/.test(t)) say(w + ': a number in "' + t + '" (words, never a count)'); if (/\{/.test(t)) say(w + ': a slot in "' + t + '"'); }
  if (q.past && q.past.length !== q.hints.length) say(w + ': past and hints are not as many'); for (const n of q.needs) if (!byId[n]) say(w + ': needs ' + n + ', which is not there');
  for (const p of [q.from, q.mark]) if (p != null && !PEOPLE.includes(p)) say(w + ': who is ' + p + '?'); wellMade(q.opens, w); wellMade(q.done, w); known(q.opens, w); known(q.done, w); for (const p of q.past || []) if (p) { wellMade(p, w); known(p, w); }
  if (q.mark && !leaves(q.opens).concat(leaves(q.done)).some(l => HAND.test(l) && l.includes(q.mark)) && !(q.mark === 'hallveig')) say(w + ': nothing in it is done with ' + q.mark);
}
{ const n = c => Q.filter(q => q.chapter === c).length; if (n(0) > 6) say('chapter 0 has ' + n(0) + ' quests'); if (n(1) > 12) say('chapter 1 has ' + n(1) + ' quests'); }
/* needs run in no circle */
{ const state = {}; const walk = (id, trail) => { if (state[id] === 2 || !byId[id]) return; if (state[id] === 1) { say('needs run in a circle: ' + trail.concat(id).join(' > ')); return; } state[id] = 1; for (const n of byId[id].needs) walk(n, trail.concat(id)); state[id] = 2; }; for (const q of Q) walk(q.id, []); }
/* from a new game: everything that can ever happen, until nothing more does */
{ const yes = new Set(), open = new Set(), done = new Set(), is = l => l.startsWith('quest:') ? open.has(l.slice(6)) : yes.has(l); for (let more = true; more;) { more = false; for (const l in AFTER) if (!yes.has(l) && holds(AFTER[l], is)) { yes.add(l); more = true; } for (const q of Q) { if (!open.has(q.id) && q.needs.every(n => done.has(n)) && holds(q.opens, is)) { open.add(q.id); more = true; } if (open.has(q.id) && !done.has(q.id) && holds(q.done, is)) { done.add(q.id); more = true; } } }
  for (const l in AFTER) if (!yes.has(l)) say('it can never happen: ' + l); for (const q of Q) if (!done.has(q.id)) say(q.id + (open.has(q.id) ? ': can never be done' : ': can never open')); }

/* ---- the engine, and three roads through the chapters ---- */
class Engine { constructor() { this.yes = new Set(); this.open = []; this.done = []; this.log = []; this.most = 0; this.happen('start'); } is(l) { return this.yes.has(l); }
  happen(l) { this.yes.add(l); this.turn(); }
  /* looked at whenever something happens, until nothing moves: first what is done, then what opens; one that is done before it opens is passed over in silence */
  turn() { const is = l => this.is(l); for (let more = true; more;) { more = false; for (const q of Q) if (this.open.includes(q.id) && holds(q.done, is)) { this.open = this.open.filter(i => i !== q.id); this.done.push(q.id); this.log.push('done ' + q.id); more = true; } for (const q of Q) if (!this.open.includes(q.id) && !this.done.includes(q.id) && q.needs.every(n => this.done.includes(n)) && holds(q.opens, is)) { if (holds(q.done, is)) { this.done.push(q.id); this.log.push('passed ' + q.id); } else { this.open.push(q.id); this.log.push('open ' + q.id); } more = true; } } this.most = Math.max(this.most, this.open.filter(i => byId[i].main).length); }
  marks(can) { const is = l => this.is(l), o = {}, met = who => [...this.yes].some(l => l.startsWith('talk:' + who)); for (const q of Q) if (q.mark) { if (this.open.includes(q.id)) { if (ready(q.done, is, can)) o[q.mark] = met(q.mark) ? '?' : '!'; } else if (!this.done.includes(q.id) && q.needs.every(n => this.done.includes(n)) && ready(q.opens, is, can) && !o[q.mark]) o[q.mark] = '!'; } return o; } }
const START = 'talk:arnor:meet held:stoneAxe mended:house talk:arnor:mended killed:boar butchered:boar held:sinew talk:arnor:deer made:bow made:quiver killed:deer held:venison gave:roastVenison:arnor mended:boat talk:arnor:boat seen:brynjasmark'.split(' ');
const END = 'heard:elm landed:almey held:elmWood made:elmBow heard:gamli seen:tangholm talk:gamli:meet made:rod held:fish talk:gamli:lesson learnt:dish made:venisonBerries seen:ulfarstad seen:oldman killed:oldman held:flax held:flint held:timber heard:salt seen:saltvik talk:jorunn:greet swapped:salt swapped:loomParts has:sailcloth:6 learnt:sail stage:karve:3 sailed'.split(' ');
const ROADS = { 'the brother first': ['talk:aslak:brother', 'talk:hallveig:wait', 'seen:cave', 'held:adze', 'gave:adze:aslak', 'learnt:ship', 'killed:wolf', 'offered:wolf', 'rite', 'talk:hallveig:altar', 'talk:aslak:sail-land', 'held:wolfBlood', 'claimed', 'home', 'talk:aslak:sail-open'],
  'the cave before anybody is spoken to': ['seen:cave', 'held:adze', 'killed:wolf', 'held:wolfBlood', 'claimed', 'home', 'gave:adze:aslak', 'learnt:ship', 'talk:hallveig:wait', 'offered:wolf', 'rite', 'talk:hallveig:altar', 'talk:aslak:sail-open'],
  'the cave before the village is found': ['!seen:brynjasmark', 'seen:cave', 'held:adze', 'killed:deer', 'seen:brynjasmark', 'gave:adze:aslak', 'learnt:ship', 'talk:hallveig:wait', 'killed:wolf', 'offered:wolf', 'rite', 'held:wolfBlood', 'talk:hallveig:altar', 'claimed', 'home', 'talk:aslak:sail-open'],
  'all of it at once': ['talk:hallveig:wait', 'killed:wolf', 'held:wolfBlood', 'talk:aslak:brother', 'seen:cave', 'held:adze', 'gave:adze:aslak', 'learnt:ship', 'claimed', 'offered:wolf', 'rite', 'home', 'talk:aslak:sail-open'] };
const show = process.argv.includes('-v'); for (const [name, road] of Object.entries(ROADS)) { const e = new Engine(); const late = road[0][0] === '!' && road[0].slice(1); for (const l of START.filter(k => k !== late).concat(late ? road.slice(1) : road, END)) { const g = AFTER[l]; if (!g) { say('road "' + name + '": ' + l + ' is unknown'); continue; } if (!holds(g, k => k.startsWith('quest:') ? e.open.includes(k.slice(6)) || e.done.includes(k.slice(6)) : e.is(k))) say('road "' + name + '": ' + l + ' cannot happen yet'); e.happen(l); if (show) console.log('   ' + l.padEnd(26) + e.log.splice(0).join(', ')); }
  if (e.done.length !== Q.length) say('road "' + name + '": left open or unopened: ' + Q.filter(q => !e.done.includes(q.id)).map(q => q.id).join(', ')); if (e.most > 3) say('road "' + name + '": ' + e.most + ' main quests open at once'); console.log('road "' + name + '": every quest ' + (e.done.length === Q.length ? 'done' : 'NOT done') + ', at most ' + e.most + ' main ones open at once'); }
/* the marks as the browser version had them, at the moments that matter */
{ const none = () => true, m = (l, can = none) => { const e = new Engine(); for (const k of l) e.happen(k); return e.marks(can); }, want = (l, who, sign, can) => { const g = m(l, can)[who] || ''; if (g !== sign) say('the mark over ' + who + ' after ' + (l[l.length - 1] || 'the start') + ' is "' + g + '", not "' + sign + '"'); }, to = n => START.slice(0, START.indexOf(n) + 1);
  want([], 'arnor', '!'); want(to('talk:arnor:meet'), 'arnor', ''); want(to('mended:house'), 'arnor', '?'); want(to('talk:arnor:mended'), 'arnor', ''); want(to('held:sinew'), 'arnor', '!'); want(to('talk:arnor:deer'), 'arnor', '', l => !l.startsWith('gave')); want(to('held:venison'), 'arnor', '?'); want(to('gave:roastVenison:arnor'), 'arnor', ''); want(to('mended:boat'), 'arnor', '?'); want(to('talk:arnor:boat'), 'arnor', '');
  want(START, 'aslak', '!'); want(START, 'hallveig', '!'); want(START.concat('talk:aslak:brother'), 'aslak', '', l => !l.startsWith('gave')); want(START.concat('talk:aslak:brother', 'held:adze'), 'aslak', '?'); want(START.concat('talk:hallveig:wait', 'killed:wolf', 'offered:wolf'), 'hallveig', '?'); want(START, 'gamli', '!'); want(START.concat('heard:gamli'), 'gamli', '!'); want(START.concat('talk:gamli:meet', 'made:rod'), 'gamli', '?'); want(START.concat('heard:salt'), 'jorunn', '!'); want(START.concat('heard:salt', 'talk:jorunn:greet'), 'jorunn', '', l => !l.startsWith('swapped')); }

/* ---- the words ---- */
const places = Object.fromEntries(Object.entries(ui).filter(([k]) => k.startsWith('where.')).map(([k, v]) => [k.slice(6), v])), longest = Object.values(places).sort((a, b) => b.length - a.length)[0] || 'the islands';
for (const [id, l] of Object.entries(lines)) { if (!/^(line|rumour)\./.test(id)) say('lines.json: ' + id); if (!Array.isArray(l) || !l.length) { say(id + ': no lines'); continue; } l.forEach((s, i) => { const t = s.replace(/^\([a-z]+\) /, '').replace('{place}', longest); if (t.length >= 80) say(id + '[' + i + '] is ' + t.length + ': ' + t); if (/\{(?!place\})/.test(s)) say(id + '[' + i + ']: an unknown slot'); if (new Set(l).size !== l.length) say(id + ': a line twice'); }); }
/* every id the browser version's code asks for, and as many lines as it counts on */
{ const D = at('reference/browser3d/src'), asked = new Set(); for (const f of fs.readdirSync(D)) for (const m of fs.readFileSync(path.join(D, f), 'utf8').matchAll(/['"`]((?:line|quest|rumour)\.[a-z0-9.-]+)['"`]/g)) asked.add(m[1]); for (const id of asked) if (id.startsWith('quest.') ? !byId[id] && !byId[was[id]] : !lines[id]) say('the code asks for ' + id); console.log(asked.size + ' ids asked for by the browser version, ' + Object.keys(lines).length + ' given');
  const FEW = { 'line.arnor.teach': 3, 'line.arnor.wait.meat': 3, 'line.arnor.stone': 3, 'line.aslak.sail-land': 2, 'line.aslak.sail-house': 2, 'line.aslak.craft': 2, 'line.jorunn.greet': 3, 'line.jorunn.loom': 2, 'line.fisherman.lesson': 3, 'line.blot.wolf': 2, 'line.blot.rite': 7, 'line.cave.traces': 3, 'line.year.opens': 4, 'line.rune.strong-back': 2, 'rumour.ulfarstad': 2 }; for (const id in FEW) if ((lines[id] || []).length < FEW[id]) say(id + ': the code counts on ' + FEW[id] + ' lines'); if ((lines['line.folk.greeting'] || []).length > 13) say('line.folk.greeting: the code passes over the fourteenth to the seventeenth');
  /* a talk that gives or ends a quest */ for (const id of ['line.arnor.meet', 'line.arnor.deer', 'line.arnor.deer.bow', 'line.arnor.supper', 'line.aslak.brother', 'line.aslak.found', 'line.aslak.sail-land', 'line.aslak.sail-open', 'line.blot.wait', 'line.blot.rune', 'line.blot.altar', 'line.fisherman.meet']) if ((lines[id] || []).length > 3) say(id + ': more than three lines'); }

/* ---- the book's pages and the world's words ---- */
if (pages) { const had = new Set(); for (const p of pages.pages) { if (had.has(p.id)) say('book ' + p.id + ': twice'); had.add(p.id); if (!['people', 'places', 'beasts'].includes(p.tab)) say('book ' + p.id + ': tab ' + p.tab); const n = p.text.split(/\s+/).length; if (n > 40) say('book ' + p.id + ': ' + n + ' words'); wellMade(p.opens, 'book ' + p.id); known(p.opens, 'book ' + p.id); } console.log(pages.pages.length + ' pages in the book'); }
{ const I = at('game/data/home/items.json.gz'); if (fs.existsSync(I)) for (const k of Object.keys(JSON.parse(zlib.gunzipSync(fs.readFileSync(I))).ITEM)) if (!ui['item.' + k]) say('ui.json: no item.' + k); for (const [k, v] of Object.entries(ui)) { if (k === 'about') continue; if (typeof v !== 'string' || !v) say('ui.json: ' + k); else if (v.length > 60) say('ui.json: ' + k + ' is ' + v.length); }
  for (const c of new Set(Q.flatMap(q => [q.opens, q.done, ...(q.past || [])]).concat(pages ? pages.pages.map(p => p.opens) : []).flatMap(leaves))) { const m = /^(?:seen|landed):(.+)$/.exec(c); if (m && !/^(cave|oldman)$/.test(m[1]) && !ui['place.' + m[1]]) say('ui.json: no place.' + m[1] + ' (' + c + ')'); } }
if (faults.length) { console.log(faults.map(f => '  ' + f).join('\n')); console.log('LORE: ' + faults.length + ' faults'); process.exit(1); } console.log('LORE: all is well');
