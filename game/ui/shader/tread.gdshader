shader_type canvas_item;
render_mode blend_add;
/* The trodden and painted ground of one island, into the green of the map's second sheet. */
void fragment() { vec4 s = texture(TEXTURE, UV); COLOR = vec4(0., clamp(s.r + s.g, 0., 1.), 0., 1.); }
