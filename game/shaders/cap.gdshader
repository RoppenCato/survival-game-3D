/* The cloud that lies round the mountain's top (src/cap.gd): soft sheets that turn to the eye, going slowly along its sides and thinning where they meet the ground or come near him.
   INSTANCE_CUSTOM: where it goes to from where it starts (x, z), a number of its own, how wide */
shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform, fog_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D seen : hint_depth_texture, filter_nearest, repeat_disable;
uniform float how = 0.;
varying vec2 q; varying float f; varying float s; varying vec3 w;
void vertex(){ vec4 a=INSTANCE_CUSTOM; float t=fract(a.z*7.31+uTime*.0045); f=smoothstep(0.,.25,t)*smoothstep(1.,.75,t); s=a.z; q=VERTEX.xy; w=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz+vec3(a.x,0.,a.y)*t;
	vec3 v=(VIEW_MATRIX*vec4(w,1.)).xyz; v.xy+=q*vec2(a.w,a.w*.40); w.y+=q.y*a.w*.40; VERTEX=v; NORMAL=vec3(0.,0.,1.); }
void fragment(){ float r=length(q); if(r>1.) discard; vec2 u=q*vec2(.20,.10)+s*3.7; float n=texture(uN,u+uTime*vec2(.0016,.0003)).r*.62+texture(uN,u*2.6-uTime*.0021).r*.38;
	vec4 b=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,texture(seen,SCREEN_UV).r,1.); float behind=-b.z/b.w+VERTEX.z;
	float a=smoothstep(1.,.25,r+(.5-n)*.9)*smoothstep(.30,.60,n+.16)*f*how*.62*smoothstep(0.,9.,behind)*smoothstep(3.,22.,-VERTEX.z)*smoothstep(1.,.70,r); /* no rim: the noise carried it past the edge of its disc */
	vec3 c=uHemS*.42+uFogC*.38+sunAt(w.xz)*(.10+.10*smoothstep(-.6,.8,q.y+n-.5)); vec4 g=fogAt(w,uEye); ALBEDO=mix(c,g.rgb,g.a*.85); ALPHA=a; }
