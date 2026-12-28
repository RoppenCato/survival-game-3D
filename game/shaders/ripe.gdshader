shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, blend_mix;
/* a soft warm glow on what is about to strike him: now it is time to parry. Behind something, his own back too, only a trace of it is left */
uniform sampler2D depths:hint_depth_texture, filter_nearest;
uniform float k=0.; uniform float size=.3; varying vec2 q; varying float far;
void vertex(){ q=UV*2.-1.; vec4 p=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.); far=-p.z; p.xy+=VERTEX.xy*2.*size; POSITION=PROJECTION_MATRIX*p; }
void fragment(){ vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,texture(depths,SCREEN_UV).r,1.); float near=-v.z/v.w;
	float r=length(q), g=exp(-r*r*4.2)*(1.-smoothstep(.75,1.,r)); ALBEDO=mix(vec3(1.,.55,.14),vec3(1.,.82,.44),smoothstep(.35,1.,g)); ALPHA=k*g*.70*mix(.16,1.,smoothstep(-.45,-.12,near-far)); }
