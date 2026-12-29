/* What the map's shaders share: where a spot of the paper is in the world, and the hand's unevenness. World places are (x, z); paper is in units. */
uniform vec2 mid;                  /* the place in the middle of the paper */
uniform float zoom = 3.;           /* units to a metre */
uniform vec2 size = vec2(100.);    /* of the paper, in units */
uniform vec2 up = vec2(0., -1.);   /* what way is up on it: north, or where he looks */
uniform float fade = 1.;           /* how far what was found since the map was last open has come out */
uniform float known = 0.;          /* 1: all of it is shown, as on the small map */
uniform float snow = 0.;           /* 1: the year stands at winter, */
uniform float gold = 0.;           /* or at autumn */
uniform float ring = 0.;           /* the radius, if it is round */
uniform sampler2D seen : filter_linear, repeat_disable;
uniform vec3 seen_at = vec3(-520., -920., 2080.);   /* the corner of what he has seen and how wide it is: a water's own (chart.gd) */
#define SEEN0 seen_at.xy
#define SEENS seen_at.z

/* in whole numbers: with fractions the card reckons a corner two ways, and the squares show */
float hash(vec2 p) { ivec2 i = ivec2(p); uint h = uint(i.x) * 374761393u + uint(i.y) * 668265263u; h = (h ^ (h >> 13u)) * 1274126177u; return float((h ^ (h >> 16u)) & 65535u) / 65535.; }
float noise(vec2 p) { vec2 i = floor(p), f = p - i; f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1., 0.)), f.x), mix(hash(i + vec2(0., 1.)), hash(i + vec2(1.)), f.x), f.y); }
float fbm(vec2 p) { return (noise(p) * .5 + noise(p * 2.03 + 17.3) * .25 + noise(p * 4.01 - 9.1) * .125 + noise(p * 8.1 + 3.7) * .0625) / .9375; }
