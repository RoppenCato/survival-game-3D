shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
/* the pale streak behind what flies: from its tail `a` to its head `b`, always turned to the eye and never thinner than the eye can see */
uniform vec3 a; uniform vec3 b; uniform float wide=.035; uniform float k=1.; uniform vec3 tone=vec3(1.,.96,.86); varying vec2 q;
void vertex(){ q=vec2(UV.x,UV.y*2.-1.); vec3 p=(VIEW_MATRIX*vec4(mix(a,b,UV.x),1.)).xyz, u=(VIEW_MATRIX*vec4(b-a,0.)).xyz; vec3 s=normalize(cross(u,p)+vec3(0.,1e-5,0.));
	float w=max(wide,-p.z*2.6/(VIEWPORT_SIZE.y*abs(PROJECTION_MATRIX[1][1])))*mix(.35,1.,UV.x); POSITION=PROJECTION_MATRIX*vec4(p+s*w*q.y,1.); }
void fragment(){ float e=1.-abs(q.y); ALBEDO=tone; ALPHA=k*smoothstep(0.,.75,e)*q.x*mix(.55,.95,q.x); }
