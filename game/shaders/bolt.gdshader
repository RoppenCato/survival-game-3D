shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* a far stroke of lightning */
void fragment(){ ALBEDO=vec3(.93,.95,1.); ALPHA=1.; }
