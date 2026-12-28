shader_type canvas_item;
// What comes over the whole picture for a moment: red from its edges when he is hurt or low, white for lightning, gold when a thing is his.
uniform float red = 0.0;
uniform float white = 0.0;
uniform float gold = 0.0;

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float e = smoothstep(0.55, 1.35, length(q * vec2(0.92, 1.0)));
	float a = red * e * 0.85;
	vec3 c = vec3(0.50, 0.06, 0.035) * a;
	float g = gold * (0.10 + 0.55 * e);
	c = mix(c, vec3(0.98, 0.80, 0.42), g / max(0.001, g + a * (1.0 - g)));
	a = a + g * (1.0 - a);
	vec3 col = a > 0.0 ? mix(vec3(0.50, 0.06, 0.035), vec3(0.98, 0.80, 0.42), g / max(0.001, a)) : vec3(0.0);
	COLOR = vec4(mix(col, vec3(1.0), white), a + white * (1.0 - a));
}
