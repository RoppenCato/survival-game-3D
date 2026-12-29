shader_type canvas_item;
/* The mist between two waters: pale, a little lighter overhead, in slow banks that lie flat. COLOR.a is how far it has closed. */
uniform vec3 pale = vec3(.80, .845, .855);
uniform vec3 deep = vec3(.585, .660, .690);
float hash(vec2 p) { ivec2 i = ivec2(p); uint h = uint(i.x) * 374761393u + uint(i.y) * 668265263u; h = (h ^ (h >> 13u)) * 1274126177u; return float((h ^ (h >> 16u)) & 65535u) / 65535.; }
float noise(vec2 p) { vec2 i = floor(p), f = p - i; f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1., 0.)), f.x), mix(hash(i + vec2(0., 1.)), hash(i + vec2(1.)), f.x), f.y); }
void fragment() {
	vec2 p = vec2(UV.x * 5., UV.y * 11.) + 40.;
	float n = noise(p) * .55 + noise(p * 2.1 + 9.) * .30 + noise(p * 4.3 + 21.) * .15;
	COLOR.rgb = mix(deep, pale, clamp(.13 + .75 * n + .25 * (1. - UV.y), 0., 1.));
}
