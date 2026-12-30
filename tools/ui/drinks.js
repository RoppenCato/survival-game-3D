/* The pictures of the drinks and of the boar with apples, in the manner of the other foods' (dark hand-made line, two tones to each thing):
     node tools/ui/drinks.js [out dir]      (writes game/ui/icon/*.png, 160 by 160; then python tools/ui/lit.py and import once) */
const { createCanvas, loadImage } = require('C:/dev/SG/Game Developer/node_modules/@napi-rs/canvas'), fs = require('fs'), path = require('path');
const OUT = path.resolve(process.argv[2] || path.join(__dirname, '../../game/ui/icon')); fs.mkdirSync(OUT, { recursive: true });
const INK = '#231711', K = 3;      // drawn at three times the size and brought down: soft edges, no stairs
function pic(name, f) { const b = createCanvas(160 * K, 160 * K), c = b.getContext('2d'); c.scale(K, K); c.lineJoin = c.lineCap = 'round'; f(c); const o = createCanvas(160, 160), d = o.getContext('2d'); d.imageSmoothingQuality = 'high'; d.drawImage(b, 0, 0, 160, 160); fs.writeFileSync(path.join(OUT, name + '.png'), o.toBuffer('image/png')); }
const shape = (c, p, fill, w = 4.2) => { c.beginPath(); p(c); if (fill) { c.fillStyle = fill; c.fill(); } if (w) { c.strokeStyle = INK; c.lineWidth = w; c.stroke(); } };
const within = (c, p, f) => { c.save(); c.beginPath(); p(c); c.clip(); f(); c.restore(); };
const oval = (x, y, a, b, t = 0) => c => c.ellipse(x, y, a, b, t, 0, Math.PI * 2);
const berry = (c, x, y, r) => { shape(c, oval(x, y, r, r), '#b3283c', 3); within(c, oval(x, y, r - 1.4, r - 1.4), () => { c.fillStyle = '#7c1a35'; c.beginPath(); c.arc(x + r * .55, y + r * .5, r, 0, 7); c.fill(); c.fillStyle = 'rgba(255,190,190,.75)'; c.beginPath(); c.arc(x - r * .35, y - r * .4, r * .2, 0, 7); c.fill(); }); };
const leaf = (c, x, y, l, w, t, col = '#4f8a3a', dark = '#36652c') => { c.save(); c.translate(x, y); c.rotate(t); const p = c => { c.moveTo(0, 0); c.quadraticCurveTo(l * .45, -w, l, 0); c.quadraticCurveTo(l * .45, w, 0, 0); }; shape(c, p, col, 3); within(c, p, () => { c.fillStyle = dark; c.fillRect(0, 0, l, w); }); c.beginPath(); c.moveTo(2, 0); c.lineTo(l * .8, 0); c.strokeStyle = INK; c.lineWidth = 1.4; c.stroke(); c.restore(); };
const steam = (c, x, y, h) => { c.strokeStyle = 'rgba(244,236,214,.88)'; c.lineWidth = 4.6; c.beginPath(); c.moveTo(x, y); c.bezierCurveTo(x - 9, y - h * .3, x + 9, y - h * .6, x, y - h); c.stroke(); };
/* a cup turned from wood, or of clay: its rim an oval at (x, y), a wide, h high */
function cup(c, x, y, a, h, body, dark, drink, light, o = {}) {
  const b = a * .36, foot = a * (o.foot || .66), side = c => { c.moveTo(x - a, y); c.bezierCurveTo(x - a, y + h * .55, x - foot, y + h * .8, x - foot, y + h); c.quadraticCurveTo(x, y + h + b * .8, x + foot, y + h); c.bezierCurveTo(x + foot, y + h * .8, x + a, y + h * .55, x + a, y); };
  if (o.handle) { shape(c, c => { c.moveTo(x + a - 5, y + h * .16); c.bezierCurveTo(x + a + 34, y + h * .06, x + a + 32, y + h * .74, x + a - 13, y + h * .66); }, null, 17); c.beginPath(); c.moveTo(x + a - 5, y + h * .16); c.bezierCurveTo(x + a + 34, y + h * .06, x + a + 32, y + h * .74, x + a - 13, y + h * .66); c.strokeStyle = body; c.lineWidth = 9; c.stroke(); }
  shape(c, side, body, 4.6);
  within(c, side, () => { c.fillStyle = dark; c.beginPath(); c.moveTo(x + a * .28, y); c.bezierCurveTo(x + a * .42, y + h * .5, x + a * .1, y + h * .8, x + a * .02, y + h + b); c.lineTo(x + a + 4, y + h + b); c.lineTo(x + a + 4, y); c.fill();
    c.strokeStyle = 'rgba(35,23,17,.45)'; c.lineWidth = 2; for (const q of o.hoops || []) { c.beginPath(); c.ellipse(x, y + h * q, a * (1 - q * .2), b, 0, 0, Math.PI); c.stroke(); }
    if (o.staves) { for (let i = -3; i <= 3; i++) { c.beginPath(); c.moveTo(x + i * a * .27, y); c.lineTo(x + i * a * .22, y + h + b); c.stroke(); } c.strokeStyle = '#5b3a22'; c.lineWidth = 9; for (const q of [.26, .82]) { c.beginPath(); c.ellipse(x, y + h * q, a * (1 - q * .22), b, 0, 0, Math.PI); c.stroke(); } } });
  shape(c, side, null, 4.6);
  shape(c, oval(x, y, a, b), body, 4.6);
  const pool = oval(x, y + 1.5, a * .82, b * .76); shape(c, pool, drink, 3);
  within(c, pool, () => { c.fillStyle = light; c.beginPath(); c.ellipse(x - a * .3, y + b * .3, a * .5, b * .5, 0, 0, 7); c.fill(); });
}
pic('berryDrink', c => { cup(c, 74, 62, 48, 66, '#a5744a', '#7d5333', '#8e2036', '#c04458', { hoops: [.34, .42] }); leaf(c, 116, 128, 32, 11, -.25); berry(c, 112, 116, 12); berry(c, 98, 132, 12); berry(c, 124, 135, 11); berry(c, 66, 63, 7); berry(c, 82, 66, 6.5); });
pic('roseTea', c => { steam(c, 60, 44, 32); steam(c, 82, 40, 34); cup(c, 70, 70, 46, 54, '#b98a63', '#8f6243', '#c9922f', '#ecc65f', { handle: 1, foot: .6 }); for (const [x, y, t] of [[112, 128, -.5], [104, 138, -.2], [118, 140, -.9]]) leaf(c, x - 12, y + 6, 26, 8, t, '#7fae93', '#5a8a75'); shape(c, oval(132, 116, 9, 7, .4), '#e8b83a', 3); shape(c, oval(141, 124, 6, 5), '#d2792f', 3); });
pic('cider', c => { cup(c, 70, 50, 42, 84, '#a87a4b', '#80552f', '#dd9a2c', '#f6d069', { handle: 1, foot: .86, staves: 1 }); for (const [x, y, r] of [[52, 48, 6], [64, 44, 7], [78, 45, 7], [90, 49, 6], [72, 52, 7], [58, 54, 5]]) shape(c, oval(x, y, r, r * .72), '#f4e6c2', 1.6); const p = c => { c.moveTo(94, 128); c.bezierCurveTo(98, 104, 138, 100, 146, 122); c.bezierCurveTo(138, 146, 104, 150, 94, 128); }; shape(c, p, '#f3dfa6', 0); c.beginPath(); c.moveTo(94, 128); c.bezierCurveTo(98, 104, 138, 100, 146, 122); c.strokeStyle = '#b02f27'; c.lineWidth = 9; c.stroke(); shape(c, p, null, 4); shape(c, oval(122, 126, 2.6, 4.4, .5), '#5a3520', 1.2); shape(c, oval(113, 128, 2.4, 4.2, -.4), '#5a3520', 1.2); });
pic('hotBerry', c => { steam(c, 54, 46, 34); steam(c, 74, 42, 38); steam(c, 94, 47, 32); cup(c, 74, 74, 54, 48, '#8b5c3a', '#643f27', '#6d1730', '#a92f4c', { foot: .56, hoops: [.3] }); berry(c, 60, 75, 7); berry(c, 88, 78, 7); leaf(c, 70, 80, 26, 7, -.35, '#6fa04a', '#4d7a35'); berry(c, 122, 134, 10); leaf(c, 116, 140, 28, 9, -.05); });
(async () => {      // the roast that is there already, and apples in halves beside it
  const roast = await loadImage(path.join(__dirname, '../../game/ui/icon/roastBoar.png'));
  pic('boarApples', c => { shape(c, oval(80, 100, 72, 40, -.06), '#a87c50', 4.6); within(c, oval(80, 100, 70, 38, -.06), () => { c.fillStyle = '#c69a69'; c.beginPath(); c.ellipse(72, 94, 58, 28, -.06, 0, 7); c.fill(); }); c.drawImage(roast, 18, 10, 118, 118);
    for (const [x, y, s, t] of [[44, 122, 1, -.2], [112, 122, 1.08, .25], [80, 131, .95, 0]]) { c.save(); c.translate(x, y); c.rotate(t); c.scale(s, s); const p = c => { c.moveTo(-19, -2); c.bezierCurveTo(-18, 18, 18, 18, 19, -2); c.quadraticCurveTo(0, -10, -19, -2); }; shape(c, p, '#b8322a', 0); within(c, p, () => { c.fillStyle = '#8a2224'; c.fillRect(4, -10, 30, 40); c.fillStyle = '#f2dea4'; c.beginPath(); c.ellipse(0, -2, 17.5, 6, 0, 0, 7); c.fill(); }); shape(c, p, null, 3.4); shape(c, oval(0, -2, 18, 6.4), null, 1.8); shape(c, oval(-3, -2, 1.6, 2.8, .5), '#5a3520', .8); c.restore(); }
    leaf(c, 126, 112, 24, 8, -.5); });
})();
