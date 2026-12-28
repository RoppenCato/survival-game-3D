/* What the map's shaders share: where a spot of the paper is in the world, and the hand's unevenness. World places are (x, z); paper is in units. */
uniform vec2 mid;                  /* the place in the middle of the paper */
uniform float zoom = 3.;           /* units to a metre */
uniform vec2 size = vec2(100.);    /* of the paper, in units */
uniform vec2 up = vec2(0., -1.);   /* what way is up on it: north, or where he looks */
uniform float fade = 1.;           /* how far what was found since the map was last open has come out */
uniform float known = 0.;          /* 1: all of it is shown, as on the small map */
uniform float ring = 0.;           /* the radius, if it is round */
uniform sampler2D seen : filter_linear, repeat_disable;
const vec2 SEEN0 = vec2(-520., -920.);   /* chart.gd has the same */
const float SEENS = 2080.;

float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float noise(vec2 p) { vec2 i = floor(p), f = p - i; f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1., 0.)), f.x), mix(hash(i + vec2(0., 1.)), hash(i + vec2(1.)), f.x), f.y); }
float fbm(vec2 p) { return (noise(p) * .5 + noise(p * 2.03 + 17.3) * .25 + noise(p * 4.01 - 9.1) * .125 + noise(p * 8.1 + 3.7) * .0625) / .9375; }
