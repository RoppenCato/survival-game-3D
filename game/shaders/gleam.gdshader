shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;
/* the sun caught in a blade: four thin rays that open and close */
uniform float t=0.; uniform float size=.3; varying vec2 vQ;
void vertex(){ vQ=UV*2.-1.; vec4 p=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.); p.xy+=VERTEX.xy*2.*size; p.z+=.25; POSITION=PROJECTION_MATRIX*p; }
void fragment(){ float open=sin(clamp(t,0.,1.)*PI); float a=.35+t*.5, c=cos(a), s=sin(a); vec2 q=abs(vec2(vQ.x*c-vQ.y*s,vQ.x*s+vQ.y*c)); float L=mix(.25,1.,open), w=.11*open;
	float ray=max((1.-q.x/L)*w-q.y,(1.-q.y/(L*.72))*w-q.x), core=.17*open-length(q); float d=max(ray,core); ALBEDO=mix(vec3(.96,.74,.34),vec3(1.,.985,.92),smoothstep(.0,.05,d)); ALPHA=smoothstep(-.02,.012,d); }
