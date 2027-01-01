/* The picture of Rested (src/rested.gd): a bed with a fur over it and a small moon, in the manner of the foods' and drinks' (drinks.js):
     node tools/ui/rested.js [out dir]      (writes game/ui/icon/rested.png, 160 by 160; then python tools/ui/lit.py and import once) */
const { createCanvas } = require('C:/dev/SG/Game Developer/node_modules/@napi-rs/canvas'), fs = require('fs'), path = require('path');
const OUT = path.resolve(process.argv[2] || path.join(__dirname, '../../game/ui/icon')), INK = '#231711', K = 3;
const b = createCanvas(160 * K, 160 * K), c = b.getContext('2d'); c.scale(K, K); c.lineJoin = c.lineCap = 'round';
const shape = (p, fill, w = 4.4) => { c.beginPath(); p(); if (fill) { c.fillStyle = fill; c.fill(); } if (w) { c.strokeStyle = INK; c.lineWidth = w; c.stroke(); } };
const within = (p, f) => { c.save(); c.beginPath(); p(); c.clip(); f(); c.restore(); };
const poly = (...q) => () => { q.forEach(([x, y], i) => i ? c.lineTo(x, y) : c.moveTo(x, y)); c.closePath(); };
// the moon
shape(() => { c.arc(112, 36, 23, .15, 4.25); c.bezierCurveTo(96, 34, 112, 54, 134.7, 39.4); c.closePath(); }, '#f3d98a', 4);
// the far post and the head of the bed, with a round carved in it
const head = () => { c.moveTo(14, 134); c.lineTo(14, 62); c.bezierCurveTo(14, 46, 38, 46, 38, 62); c.lineTo(38, 134); c.closePath(); };
shape(head, '#a5744a'); within(head, () => { c.fillStyle = '#7d5333'; c.fillRect(28, 40, 14, 100); });
shape(() => c.ellipse(25, 66, 5.5, 5.5, 0, 0, 7), '#e0b070', 2.4);
// the pillow
shape(() => { c.moveTo(38, 92); c.bezierCurveTo(36, 72, 72, 70, 74, 84); c.bezierCurveTo(76, 98, 50, 100, 38, 98); c.closePath(); }, '#efe3c6', 4);
// the board along its side, and the foot
shape(poly([36, 112], [140, 112], [140, 130], [36, 130]), '#a5744a'); within(poly([36, 112], [140, 112], [140, 130], [36, 130]), () => { c.fillStyle = '#7d5333'; c.fillRect(30, 122, 120, 12); });
const foot = () => { c.moveTo(132, 138); c.lineTo(132, 88); c.bezierCurveTo(132, 76, 150, 76, 150, 88); c.lineTo(150, 138); c.closePath(); };
// the fur, hanging over the side in tufts
const fur = () => { c.moveTo(58, 96); c.bezierCurveTo(70, 74, 112, 72, 136, 86); c.lineTo(138, 116); for (const [x, y] of [[130, 126], [124, 115], [115, 127], [108, 116], [98, 128], [91, 116], [81, 126], [74, 114], [64, 121]]) c.lineTo(x, y); c.bezierCurveTo(56, 112, 54, 104, 58, 96); c.closePath(); };
shape(fur, '#8d7c6c', 0);
within(fur, () => { c.fillStyle = '#665649'; c.beginPath(); c.moveTo(50, 108); c.bezierCurveTo(84, 100, 116, 102, 146, 104); c.lineTo(146, 140); c.lineTo(50, 140); c.fill(); c.strokeStyle = 'rgba(232,218,196,.75)'; c.lineWidth = 2.6; for (const [x, y] of [[74, 90], [88, 85], [102, 87], [116, 86], [82, 97], [98, 96], [113, 96], [126, 95]]) { c.beginPath(); c.moveTo(x, y); c.lineTo(x + 3, y + 7); c.stroke(); } });
shape(fur, null); shape(foot, '#b98354'); within(foot, () => { c.fillStyle = '#7d5333'; c.fillRect(143, 70, 12, 80); });
const o = createCanvas(160, 160), d = o.getContext('2d'); d.imageSmoothingQuality = 'high'; d.drawImage(b, 0, 0, 160, 160); fs.writeFileSync(path.join(OUT, 'rested.png'), o.toBuffer('image/png'));
