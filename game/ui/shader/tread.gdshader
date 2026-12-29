shader_type canvas_item;
render_mode blend_add;
/* The trodden and painted ground of one island, into the green of the map's second sheet; what is laid with stone (cobbles, flags) into the lowest of its blue, under where the fields begin: map.gdshader. */
uniform sampler2D laid_ : filter_linear, repeat_disable, hint_default_black;
uniform bool laid = false;
void fragment() {
	vec4 s = texture(TEXTURE, UV), t = laid ? texture(laid_, UV) : vec4(0.);
	float stone = clamp(t.b + t.a, 0., 1.);
	COLOR = vec4(0., clamp(s.r + s.g, 0., 1.) * (1. - stone), .13 * stone, 1.);
}
