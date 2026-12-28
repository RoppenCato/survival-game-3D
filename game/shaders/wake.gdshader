shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* rings about a swimmer, and a wake behind him when he goes. state: how much he goes, how much he is in the water */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
uniform vec2 state = vec2(0.);
uniform vec2 at = vec2(3., 12.);   /* how deep it is there, and how far out */
varying vec2 q; varying vec2 w;
void vertex(){ q=VERTEX.xz; vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; w=p.xz; p.y=level(p.xz,at.x,at.y,uTime)+.03; VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz; }
void fragment(){ float go=state.x, on=state.y, n=texture(uN,w*.23+uTime*.012).r-.5, r=length(q*vec2(1.,.82))+n*.30, a=0., edge=mix(1.5,1.15,go);
	for(int i=0;i<3;i++){ float f=fract(uTime*.42+float(i)/3.), R=.42+f*edge; a=max(a,(1.-smoothstep(.0,.045+.03*f,abs(r-R)))*(1.-f)*.45); }
	float back=-q.y+.15, ax=abs(q.x)+n*.22, V=.30+back*.30, arm=(1.-smoothstep(.01,.035+.030*back,abs(ax-V)))*smoothstep(0.,.5,back)*exp(-back*.95)*smoothstep(.30,.55,n+.5);
	float churn=smoothstep(.52,.70,n+.5+.30*exp(-back*.9)-ax*.28)*smoothstep(.2,.9,back)*exp(-back*.75)*(1.-smoothstep(.3,.75,ax));
	a=max(a*(1.-go*.55),go*max(arm*.75,churn*.5))*on; if(a<.02) discard; ALBEDO=pow(vec3(.80,.88,.88),vec3(2.2)); ALPHA=a; }
