/* build/raw/home into the game: home.json and things.bin squeezed into game/data/home, the menus' pictures into game/ui.  node tools/export/pack_home.js */
const fs = require('fs'), path = require('path'), zlib = require('zlib'), R = path.join(__dirname, '../..'), raw = path.join(R, 'build/raw/home'), out = path.join(R, 'game/data/home'); fs.mkdirSync(out, { recursive: true });
for (const f of ['home.json', 'things.bin', 'items.json']) { const z = zlib.gzipSync(fs.readFileSync(path.join(raw, f)), { level: 9 }); fs.writeFileSync(path.join(out, f + '.gz'), z); console.log(f, (z.length / 1e6).toFixed(2), 'MB'); }
fs.cpSync(path.join(raw, 'ui'), path.join(R, 'game/ui'), { recursive: true });
