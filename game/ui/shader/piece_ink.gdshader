shader_type canvas_item;
/* The inked line round a piece's picture, and thinner ones where one plane meets another. */
uniform float wide = 2.0;

vec4 at(sampler2D t, vec2 uv) { return texture(t, uv); }

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float near = 0.0;
	float edge = 0.0;
	vec3 own = c.rgb / max(0.02, c.a);
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 0.5236;
		vec2 d = vec2(cos(a), sin(a)) * TEXTURE_PIXEL_SIZE;
		near = max(near, texture(TEXTURE, UV + d * wide).a);
		vec4 q = texture(TEXTURE, UV + d * wide * 0.45);
		edge = max(edge, length(q.rgb / max(0.02, q.a) - own) * step(0.9, q.a));
	}
	vec3 ink = vec3(0.12, 0.075, 0.05);
	vec3 col = mix(own, ink, smoothstep(0.16, 0.42, edge) * 0.55);
	COLOR = vec4(mix(ink, col, c.a), max(c.a, near * 0.95));
}
