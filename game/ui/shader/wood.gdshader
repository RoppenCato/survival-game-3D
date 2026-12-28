shader_type canvas_item;
render_mode blend_add;
/* Each tree a soft dot in the red of the map's second sheet: where they stand close it is a wood. */
uniform vec2 corner;
varying vec2 at;
void vertex() { at = VERTEX * 2. - 1.; VERTEX = INSTANCE_CUSTOM.xy - corner + at * 8.5; }
void fragment() { COLOR = vec4(.34 * max(0., 1. - dot(at, at)), 0., 0., 1.); }
