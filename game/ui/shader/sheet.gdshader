shader_type canvas_item;
render_mode blend_disabled;
/* One island's (or all of home water's) heights laid on the map's sheet at one bit to the metre: red metres to the shore, green height, blue metres into a lake or river. */
uniform sampler2D far : filter_linear, repeat_disable;
uniform vec4 far_at;            /* corner, step, - */
uniform vec2 far_n;
uniform sampler2D fine : filter_linear, repeat_disable;
uniform vec4 fine_at;           /* corner, step, 1 if there is one */
uniform vec2 fine_n;
uniform vec2 corner;
uniform vec4 water[96];
uniform float wide[96];
uniform float level[96];        /* how high a lake stands: only what lies under that is water, or every lake was a full circle over its own banks (Roy); a river 1000 */
uniform int waters = 0;
varying vec2 w;
void vertex() { w = VERTEX + corner; }
void fragment() {
	vec2 q = texture(far, ((w - far_at.xy) / far_at.z + .5) / far_n).gr;
	if (fine_at.w > .5) {
		vec2 f = texture(fine, ((w - fine_at.xy) / fine_at.z + .5) / fine_n).gr;
		if (f.x < -13.5) discard;
		q = mix(q, f, smoothstep(-13.5, -6., f.x));
	}
	float lake = -30.;
	for (int i = 0; i < waters; i++) {
		vec2 a = water[i].xy, e = water[i].zw - a;
		float u = clamp(dot(w - a, e) / max(1e-4, dot(e, e)), 0., 1.);
		lake = max(lake, min(wide[i] - distance(w, a + e * u), (level[i] - q.y) * 7.));
	}
	COLOR = vec4(q, lake, 1.);
}
