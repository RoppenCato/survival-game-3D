/* The pictures of what Old Aslak teaches in his store, in the manner of the other icons (dark hand-made line, two tones to each thing):
     node tools/ui/lessons.js [out dir]      (writes game/ui/icon/l_*.png, 160 by 160; then python tools/ui/lit.py and import once) */
const { createCanvas } = require('C:/dev/SG/Game Developer/node_modules/@napi-rs/canvas'), fs = require('fs'), path = require('path');
const OUT = path.resolve(process.argv[2] || path.join(__dirname, '../../game/ui/icon')); fs.mkdirSync(OUT, { recursive: true });
const INK = '#231711', K = 3;
function pic(name, f) { const b = createCanvas(160 * K, 160 * K), c = b.getContext('2d'); c.scale(K, K); c.lineJoin = c.lineCap = 'round'; f(c); const o = createCanvas(160, 160), d = o.getContext('2d'); d.imageSmoothingQuality = 'high'; d.drawImage(b, 0, 0, 160, 160); fs.writeFileSync(path.join(OUT, name + '.png'), o.toBuffer('image/png')); }
const shape = (c, p, fill, w = 4.2) => { c.beginPath(); p(c); if (fill) { c.fillStyle = fill; c.fill(); } if (w) { c.strokeStyle = INK; c.lineWidth = w; c.stroke(); } };
const within = (c, p, f) => { c.save(); c.beginPath(); p(c); c.clip(); f(); c.restore(); };
const line = (c, pts, w, col = INK) => { c.beginPath(); pts.forEach(([x, y], i) => i ? c.lineTo(x, y) : c.moveTo(x, y)); c.strokeStyle = col; c.lineWidth = w; c.stroke(); };

/* the hull on her slip: strakes from stem to stern, ribs over the rail where the last boards are still to come */
pic('l_ship', c => {
  shape(c, c => { c.moveTo(14, 146); c.lineTo(20, 134); c.lineTo(144, 134); c.lineTo(148, 146); c.closePath(); }, '#6d4a2e');
  for (const x of [44, 80, 116]) shape(c, c => { c.moveTo(x - 6, 134); c.lineTo(x - 4, 116); c.lineTo(x + 4, 116); c.lineTo(x + 6, 134); c.closePath(); }, '#7d5636', 3.4);
  for (let i = 0; i < 6; i++) { const x = 42 + i * 15; line(c, [[x, 88], [x + (i - 2.5) * 1.6, 56 + Math.abs(i - 2.5) * 1.5]], 9); line(c, [[x, 88], [x + (i - 2.5) * 1.6, 57 + Math.abs(i - 2.5) * 1.5]], 4.4, '#c79a63'); }
  const hull = c => { c.moveTo(12, 34); c.bezierCurveTo(10, 62, 22, 74, 40, 78); c.lineTo(120, 78); c.bezierCurveTo(138, 74, 150, 62, 148, 34); c.bezierCurveTo(158, 70, 146, 104, 112, 118); c.lineTo(48, 118); c.bezierCurveTo(14, 104, 2, 70, 12, 34); };
  shape(c, hull, '#b07b46', 5); within(c, hull, () => { c.fillStyle = '#80552f'; c.beginPath(); c.moveTo(0, 124); c.bezierCurveTo(40, 100, 120, 100, 160, 124); c.lineTo(160, 160); c.lineTo(0, 160); c.fill(); for (const y of [90, 101]) { c.beginPath(); c.moveTo(4, y - 44); c.bezierCurveTo(20, y, 40, y, 80, y); c.bezierCurveTo(120, y, 140, y, 156, y - 44); c.strokeStyle = INK; c.lineWidth = 2.6; c.stroke(); } });
  shape(c, hull, null, 5); });

const cloth = c => { c.moveTo(24, 40); c.bezierCurveTo(60, 48, 100, 48, 136, 40); c.bezierCurveTo(146, 76, 146, 106, 138, 134); c.bezierCurveTo(100, 146, 60, 146, 22, 134); c.bezierCurveTo(14, 106, 14, 76, 24, 40); };
const yard = c => { line(c, [[12, 34], [148, 34]], 13); line(c, [[12, 34], [148, 34]], 7, '#9a6b3e'); line(c, [[80, 12], [80, 34]], 12); line(c, [[80, 12], [80, 34]], 6, '#9a6b3e'); };
/* a sail of plain cloth, sewn of lengths */
pic('l_sail', c => { shape(c, cloth, '#e4d6b4', 4.6); within(c, cloth, () => { c.fillStyle = 'rgba(150,124,80,.35)'; c.beginPath(); c.moveTo(96, 30); c.bezierCurveTo(120, 80, 116, 120, 92, 160); c.lineTo(160, 160); c.lineTo(160, 30); c.fill(); for (const x of [48, 80, 112]) { c.setLineDash([5, 4]); line(c, [[x, 44], [x + (x - 80) * .08, 140]], 2.4, 'rgba(35,23,17,.7)'); c.setLineDash([]); } }); shape(c, cloth, null, 4.6); yard(c); });
/* one with a border and lozenges */
pic('l_patterns', c => { shape(c, cloth, '#e4d6b4', 4.6); within(c, cloth, () => { c.fillStyle = '#a33328'; for (let i = 0; i < 6; i++) for (let j = 0; j < 5; j++) { const x = 20 + i * 25 + (j % 2) * 12.5, y = 50 + j * 21; c.beginPath(); c.moveTo(x, y - 13); c.lineTo(x + 11, y); c.lineTo(x, y + 13); c.lineTo(x - 11, y); c.fill(); } c.strokeStyle = '#a33328'; c.lineWidth = 17; c.beginPath(); cloth(c); c.stroke(); }); shape(c, cloth, null, 4.6); yard(c); });
/* bowls of dye */
pic('l_dyes', c => { for (const [x, y, a, col, li] of [[48, 66, 36, '#a33328', '#cf6a52'], [114, 72, 34, '#2f5d80', '#6595b4'], [80, 112, 42, '#c98a24', '#eebf5a']]) { const b = a * .36; shape(c, c => { c.moveTo(x - a, y); c.bezierCurveTo(x - a, y + a * .7, x - a * .4, y + a * .8, x, y + a * .8); c.bezierCurveTo(x + a * .4, y + a * .8, x + a, y + a * .7, x + a, y); c.closePath(); }, '#8f6243', 4.4); shape(c, c => c.ellipse(x, y, a, b, 0, 0, 7), '#b98a63', 4.4); shape(c, c => c.ellipse(x, y + 1, a * .82, b * .76, 0, 0, 7), col, 2.6); c.fillStyle = li; c.beginPath(); c.ellipse(x - a * .28, y + b * .25, a * .4, b * .34, 0, 0, 7); c.fill(); } });
/* a painted shield */
pic('l_paints', c => { shape(c, c => c.arc(80, 82, 62, 0, 7), '#ddd0ae', 5); for (let i = 0; i < 4; i++) { c.fillStyle = i % 2 ? '#2f5d80' : '#a33328'; if (i % 2 === 0 || true) { c.beginPath(); c.moveTo(80, 82); c.arc(80, 82, 58, i * Math.PI / 2, i * Math.PI / 2 + Math.PI / 4); c.fill(); line(c, [[80, 82], [80 + 58 * Math.cos(i * Math.PI / 2), 82 + 58 * Math.sin(i * Math.PI / 2)]], 2.6); line(c, [[80, 82], [80 + 58 * Math.cos(i * Math.PI / 2 + Math.PI / 4), 82 + 58 * Math.sin(i * Math.PI / 2 + Math.PI / 4)]], 2.6); } } c.beginPath(); c.arc(80, 82, 58, 0, 7); c.strokeStyle = '#7a5231'; c.lineWidth = 7; c.stroke(); shape(c, c => c.arc(80, 82, 62, 0, 7), null, 4.6); shape(c, c => c.arc(80, 82, 17, 0, 7), '#8d8f8c', 4.4); c.fillStyle = '#c9cbc4'; c.beginPath(); c.arc(75, 76, 7, 0, 7); c.fill(); });
/* a carved stem head: neck, jaw, a curl of mane */
pic('l_heads', c => {
  const p = c => { c.moveTo(58, 152); c.bezierCurveTo(74, 118, 52, 92, 50, 66); c.bezierCurveTo(48, 34, 72, 16, 98, 22); c.lineTo(142, 40); c.bezierCurveTo(150, 46, 146, 56, 136, 56); c.lineTo(108, 58); c.lineTo(138, 72); c.bezierCurveTo(140, 82, 128, 86, 118, 82); c.lineTo(96, 76); c.bezierCurveTo(92, 104, 112, 124, 104, 152); c.closePath(); };
  shape(c, c => { c.moveTo(54, 40); c.bezierCurveTo(34, 34, 22, 50, 30, 62); c.bezierCurveTo(36, 70, 48, 64, 44, 56); }, '#a87443', 4.4); shape(c, c => { c.moveTo(50, 72); c.bezierCurveTo(28, 70, 20, 88, 30, 98); c.bezierCurveTo(38, 104, 48, 96, 42, 88); }, '#a87443', 4.4);
  shape(c, p, '#b98350', 5); within(c, p, () => { c.fillStyle = '#80552f'; c.beginPath(); c.moveTo(84, 160); c.bezierCurveTo(98, 118, 78, 96, 84, 70); c.lineTo(120, 86); c.lineTo(130, 160); c.fill(); for (let i = 0; i < 3; i++) { c.beginPath(); c.ellipse(70 + i * 3, 104 + i * 18, 12, 6, .3, 0, 7); c.strokeStyle = INK; c.lineWidth = 2.6; c.stroke(); } });
  shape(c, p, null, 5); shape(c, c => c.arc(92, 40, 6.5, 0, 7), '#e8c25a', 3.4); for (const x of [112, 122, 131]) shape(c, c => { c.moveTo(x, 57); c.lineTo(x + 3, 65); c.lineTo(x + 6, 56.5); }, '#efe5cb', 2); });
