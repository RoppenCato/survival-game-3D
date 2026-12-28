shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
/* A breath of colour on the piece he looks at. */
uniform vec3 tone = vec3(.3,.8,.3);
void vertex(){ POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.)); POSITION.z+=.00002*POSITION.w; }
void fragment(){ ALBEDO=tone; ALPHA=.15; }
