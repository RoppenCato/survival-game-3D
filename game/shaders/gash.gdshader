shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;
/* the way the blade went through what it struck: a drawn stroke, thick in the middle, gone in a tenth of a second */
uniform float t=0.; uniform float turn=0.; uniform float size=1.; uniform vec3 col=vec3(1.,.94,.78); varying vec2 vQ;
void vertex(){ vQ=UV*2.-1.; vec4 p=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.); float c=cos(turn), s=sin(turn); vec2 q=vec2(vQ.x*size,vQ.y*size*.16); p.xy+=vec2(q.x*c-q.y*s,q.x*s+q.y*c); p.z+=.45; POSITION=PROJECTION_MATRIX*p; }
void fragment(){ float go=min(1.,t*2.6), x=vQ.x*.5+.5; float from=smoothstep(.35,1.,t); float w=sin(clamp((x-from)/max(.001,go-from),0.,1.)*PI); float bend=vQ.y-(vQ.x*vQ.x-.35)*.35; float k=1.-smoothstep(w*.55-.12,w*.55,abs(bend)); float rim=smoothstep(w*.18,w*.42,abs(bend)); ALBEDO=mix(col,vec3(.72,.20,.07),rim*.85); ALPHA=k*step(.02,w)*(1.-smoothstep(.7,1.,t)); }
