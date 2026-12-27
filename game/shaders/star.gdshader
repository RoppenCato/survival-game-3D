shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* where a blow strikes: a drawn star, open for an instant */
uniform float t=0.; uniform float s=0.; uniform float big=0.; varying vec2 vQ;
void vertex(){ vQ=UV*2.-1.; vec4 p=MODELVIEW_MATRIX*vec4(0.,0.,0.,1.); p.xy+=VERTEX.xy*mix(.95,1.6,big); p.z+=.35; POSITION=PROJECTION_MATRIX*p; }
void fragment(){ float r=length(vQ), a=atan(vQ.y,vQ.x)+s, n=mix(5.,8.,big); float f=pow(abs(cos(a*n*.5)),7.)*(.55+.45*sin(a*2.3+s*7.)); float R=mix(.30,1.,sqrt(min(1.,t*1.6)))*(.16+.84*f); float in0=smoothstep(.0,.9,t*1.25-.12)*R*.9; float k=(1.-smoothstep(R*.82,R,r))*smoothstep(in0*.85,in0+.001,r); float o=(1.-smoothstep(R*.55,R*.80,r)); ALBEDO=mix(vec3(.90,.36,.10),vec3(1.,.95,.80),o); ALPHA=k*(1.-smoothstep(.55,1.,t)); }
