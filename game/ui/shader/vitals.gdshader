shader_type canvas_item;
// Health and breath low on the glass (src/ui/vitals.gd): two bands beside each other, bent round him like a bow, or straight over the bar of six. Everything in units of the glass.

uniform vec2 box;              // how large this piece of the glass is
uniform vec2 mid;              // what the bow is bent about; straight: the middle of the bands
uniform float r = 0.0;         // its radius, 0: straight
uniform float reach = 80.0;    // half as long as a band is
uniform vec4 off;              // health: how far out its middle lies, how broad it is; and breath
uniform vec4 now;              // health, what was his before the blow, breath; w: 1 when his breath is all but gone
uniform vec4 seen;             // how much of each is seen: health, breath; z: a beat of light on health

float grain(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	vec4 h = fract(sin(vec4(dot(i, vec2(12.99, 78.2)), dot(i + vec2(1, 0), vec2(12.99, 78.2)), dot(i + vec2(0, 1), vec2(12.99, 78.2)), dot(i + 1.0, vec2(12.99, 78.2)))) * 43758.5);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

// q: along and across, from its middle. A band is a little slimmer to its ends.
float band(vec2 q, float w) {
	float slim = 1.0 - (r > 0.0 ? 0.42 : 0.0) * pow(clamp(abs(q.x) / reach, 0.0, 1.0), 3.0);
	float h = w * 0.5 * slim;
	return length(vec2(max(abs(q.x) - reach + h, 0.0), q.y)) - h;
}

vec4 over(vec4 a, vec4 b) {      // b laid on a
	float o = b.a + a.a * (1.0 - b.a);
	return vec4((b.rgb * b.a + a.rgb * a.a * (1.0 - b.a)) / max(o, 0.0001), o);
}

vec4 bar(vec2 q, float w, float u, float was, vec3 light, vec3 deep, float lit) {
	float d = band(q, w);
	float one = fwidth(q.y) * 0.75;
	vec4 c = vec4(0.05, 0.03, 0.02, 0.34 * smoothstep(7.0, 0.0, d - 1.0));      // a breath of dark round it, for snow and sky
	c = over(c, vec4(0.13, 0.085, 0.055, smoothstep(one, -one, d - 2.6)));      // the wood it lies in
	c = over(c, vec4(0.78, 0.66, 0.45, 0.55 * smoothstep(one, -one, abs(d - 1.9) - 0.35)));      // a thin line of bone
	float in_ = smoothstep(one, -one, d);
	c = over(c, vec4(0.075, 0.05, 0.035, in_));
	float x = (q.x + reach) / (2.0 * reach);
	float side = clamp(q.y / w + 0.5, 0.0, 1.0);
	float g = grain(vec2(q.x * 0.16, q.y * 0.9)) - 0.5;
	float edge = fwidth(x);
	vec3 fill = mix(light, deep, smoothstep(0.1, 1.0, side)) * (1.0 + 0.22 * g) + lit * 0.35;
	c = over(c, vec4(mix(vec3(0.90, 0.72, 0.48), vec3(0.62, 0.42, 0.26), side), in_ * smoothstep(edge, -edge, x - was) * step(0.001, was)));
	c = over(c, vec4(fill, in_ * smoothstep(edge, -edge, x - u) * step(0.001, u)));
	c = over(c, vec4(0.98, 0.88, 0.68, 0.7 * in_ * smoothstep(0.9, 0.2, abs(x - u) * 2.0 * reach) * step(0.004, u) * step(u, 0.996)));      // where it ends
	return c;
}

void fragment() {
	vec2 p = UV * box - mid;
	vec2 q = r > 0.0 ? vec2(-atan(p.y, -p.x) * r, length(p) - r) : p;      // the bow stands at his left and fills from below
	vec4 a = bar(q - vec2(0.0, off.x), off.y, now.x, now.y, vec3(0.83, 0.36, 0.27), vec3(0.52, 0.13, 0.09), seen.z);
	vec4 b = bar(q - vec2(0.0, off.z), off.w, now.z, 0.0, mix(vec3(0.66, 0.72, 0.34), vec3(0.88, 0.70, 0.30), now.w), mix(vec3(0.35, 0.46, 0.17), vec3(0.50, 0.36, 0.12), now.w), 0.0);
	a.a *= seen.x;
	b.a *= seen.y;
	COLOR = over(a, b);
}
