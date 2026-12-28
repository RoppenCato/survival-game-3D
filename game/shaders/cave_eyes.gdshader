/* Two eyes that throw his torch's light back at him, as a beast's do in the dark: nothing shines in there by itself (src/cave_deep.gd). lit: how much of the torch comes back, shut: 0 open to 1 closed */
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float lit = 0.; uniform float shut = 0.;
void vertex(){ float k=length(MODEL_MATRIX[0].xyz); MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*k,INV_VIEW_MATRIX[1]*k,INV_VIEW_MATRIX[2]*k,MODEL_MATRIX[3]); }
void fragment(){ vec2 q=(UV*2.-1.); q.y/=max(.05,1.-shut); float r=length(q*vec2(1.,1.25)), a=smoothstep(1.,.35,r)*.55+smoothstep(.42,.18,r); ALBEDO=mix(vec3(.30,.34,.16),vec3(.80,.78,.46),smoothstep(.5,.1,r)); ALPHA=a*lit; }
