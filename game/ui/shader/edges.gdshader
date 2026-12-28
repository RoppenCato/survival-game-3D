shader_type canvas_item;
/* What comes over the whole picture for a moment: red along its edges when he is hurt or low, gold when a thing is his, white for lightning. The middle, where he fights, stays clean. */
uniform float red = 0.0;
uniform float white = 0.0;
uniform float gold = 0.0;

void fragment() {
	vec2 d = min(UV, 1.0 - UV) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);   /* how far in from the edge, in heights of the picture */
	vec2 near = clamp(1.0 - d / 0.13, 0.0, 1.0);
	float edge = 1.0 - (1.0 - near.x * near.x) * (1.0 - near.y * near.y);
	float r = min(0.5, red * edge * 0.62);
	float g = gold * (0.06 + 0.5 * edge);
	float a = g + r * (1.0 - g);
	vec3 c = mix(vec3(0.56, 0.06, 0.035), vec3(0.98, 0.80, 0.42), g / max(0.001, a));
	COLOR = vec4(mix(c, vec3(1.0), white), a + white * (1.0 - a));
}
