shader_type canvas_item;
// He himself in the arched window: cut to the arch, with a thin inked line round him as in the picture outside.
uniform sampler2D arch : filter_linear;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float near = 0.0;
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 0.5236;
		near = max(near, texture(TEXTURE, UV + vec2(cos(a), sin(a)) * TEXTURE_PIXEL_SIZE * 2.1).a);
	}
	vec3 ink = vec3(0.12, 0.075, 0.05);
	vec3 col = mix(ink, min(vec3(1.0), pow(c.rgb / max(0.02, c.a), vec3(0.90)) * 1.06), c.a);      // a little lifted, for he stands before a light sky
	COLOR = vec4(col, max(c.a, near * 0.9) * texture(arch, UV).a);
}
