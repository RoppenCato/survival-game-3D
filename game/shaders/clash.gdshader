shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;
/* iron on iron: a bright ring that opens round the place, broken like a line drawn by hand, and four short strokes flung out of it */
uniform float t=0.; uniform float s=0.; uniform float size=1.; uniform sampler2D uN : repeat_enable; varying vec2 vQ;
void vertex(){ vQ=UV*2.-1.; vec4 p=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.); p.xy+=vQ*size; p.z+=.5; POSITION=PROJECTION_MATRIX*p; }
void fragment(){ float r=length(vQ), a=atan(vQ.y,vQ.x)+s; float o=1.-pow(1.-min(1.,t*1.15),3.); float R=mix(.10,.82,o), w=mix(.15,.012,o); float n=sin(a*7.+s*3.)*.5+sin(a*13.-s)*.5; float ring=1.-smoothstep(w*.5,w,abs(r-R+n*.018)); ring*=smoothstep(-.95,-.35,n+1.-t*1.5);
	float ray=pow(abs(cos(a*2.+s)),60.)*step(R*.55,r)*(1.-smoothstep(R*.9,R*1.28,r)); float k=max(ring,ray*(1.-t)); float core=(1.-smoothstep(0.,.20,r))*(1.-smoothstep(0.,.35,t)); k=max(k,core);
	ALBEDO=mix(vec3(1.,.86,.55),vec3(1.,.98,.92),1.-smoothstep(0.,.55,t)); ALPHA=clamp(k,0.,1.)*(1.-smoothstep(.72,1.,t)); }
