shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
/* what the Raven's sight finds behind a wall: its shape in pale ink. In plain sight there is nothing of it to see */
uniform sampler2D depths:hint_depth_texture, filter_nearest;
uniform float k=0.; uniform vec3 tone=vec3(.93,.88,.74); varying float far;
void vertex(){ vec4 p=MODELVIEW_MATRIX*vec4(VERTEX,1.); far=-p.z; }
void fragment(){ vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,texture(depths,SCREEN_UV).r,1.); float near=-v.z/v.w;
	float e=1.-abs(dot(normalize(NORMAL),normalize(VIEW))); float hid=smoothstep(.35,.9,far-near);
	float line=smoothstep(.55,.85,e), hatch=smoothstep(.55,.75,sin((FRAGCOORD.x+FRAGCOORD.y)*.42)*.5+.5);
	ALBEDO=mix(tone,vec3(.16,.12,.10),(1.-line)*.35); ALPHA=k*hid*(line*.85+(1.-line)*(.13+.13*hatch)); }
