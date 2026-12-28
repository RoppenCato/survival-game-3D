shader_type canvas_item;
/* struck: the edge of the picture reddens an instant, most on the side the blow came from; the middle, where he fights, stays clean. Nothing shakes. */
uniform float k = 0.;                 /* how hard, fading */
uniform vec2 from = vec2(0., 1.);     /* where the blow came from, on the picture */
uniform float all = .35;              /* how much of it the other sides get */
uniform float broad = .16;            /* how far in it reaches, of the picture's height */
void fragment(){
	vec2 q = UV * 2. - 1.;
	vec2 d = min(UV, 1. - UV) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.);
	vec2 n = clamp(1. - d / broad, 0., 1.);
	float edge = 1. - (1. - n.x * n.x) * (1. - n.y * n.y);
	float side = smoothstep(-.1, 1., dot(normalize(q + vec2(.0001)), from));
	COLOR = vec4(.56, .06, .035, min(.55, edge * (all + (1. - all) * side) * k * .85));
}
