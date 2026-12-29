shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* a beast's track, for him who has the Tracker: a print in ink with a pale edge. It is drawn as if it lay nearer the eye than it does, so that the grass over it does not hide it; trees, rocks and he himself do */
void vertex(){ vec3 v=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz; float d=length(v); POSITION=PROJECTION_MATRIX*vec4(v*(1.-min(2.6,d*.24)/d),1.); }
void fragment(){ ALBEDO=COLOR.rgb; ALPHA=COLOR.a; }
