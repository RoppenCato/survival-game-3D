shader_type canvas_item;
// What comes over the whole picture for a moment: red from its edges when he is hurt or low, gold when a thing is his, white for lightning.
uniform float red = 0.0;
uniform float white = 0.0;
uniform float gold = 0.0;

void fragment() {
	float edge = smoothstep(0.55, 1.35, length((UV * 2.0 - 1.0) * vec2(0.92, 1.0)));
	float r = red * edge * 0.85;
	float g = gold * (0.10 + 0.55 * edge);
	float a = g + r * (1.0 - g);
	vec3 c = mix(vec3(0.50, 0.06, 0.035), vec3(0.98, 0.80, 0.42), g / max(0.001, a));
	COLOR = vec4(mix(c, vec3(1.0), white), a + white * (1.0 - a));
}
