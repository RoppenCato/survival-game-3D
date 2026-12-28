shader_type spatial;
/* Lies unseen in a moored boat: it only says how near it is, before the sea is drawn, so that no water shows inside her. */
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled;
void fragment(){ ALBEDO=vec3(0.); ALPHA=0.; }
