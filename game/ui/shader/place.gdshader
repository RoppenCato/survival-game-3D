shader_type canvas_item;
// A place's picture in the book, cut out of the map (tools/ui/places.sh): what he has not seen of it is bare vellum, as on the map itself. src/ui/plates.gd

uniform sampler2D seen : filter_linear, repeat_disable;
uniform sampler2D paper : filter_linear_mipmap, repeat_enable;
uniform vec3 seen_at;            // a corner of what he has seen, and how wide it is
uniform vec4 at;                 // the picture: a corner in the world, and its size, metres
uniform float lit = 1.0;

float n2(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)), dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5453);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

void fragment() {
	vec2 w = at.xy + UV * at.zw;
	float s = texture(seen, (w - seen_at.xy) / seen_at.z).r;
	float k = smoothstep(0.34, 0.60, s + (n2(w * 0.09) - 0.5) * 0.20 + (n2(w * 0.4) - 0.5) * 0.08);
	vec3 v = texture(paper, UV * vec2(1.1, 0.65)).rgb * vec3(0.99, 0.965, 0.90);
	float rim = smoothstep(0.0, 0.5, k) * smoothstep(1.0, 0.5, k);
	vec3 c = mix(v, texture(TEXTURE, UV).rgb, k) * (1.0 - 0.16 * rim);
	COLOR = vec4(c * lit, COLOR.a);
}
