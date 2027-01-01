shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* what a rowing boat of others leaves on the water (src/rowers.gd): two low arms from her bow, broken by the small waves, and a little churned water behind her. His own boat's is the sea's (sea.gdshader). go: how fast she goes, 0 to 1 */
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/waves.gdshaderinc"
uniform float go = 0.;
uniform vec2 at = vec2(3., 12.);   /* how deep it is there, and how far out */
varying vec2 q; varying vec2 w;
void vertex(){ q=VERTEX.xz; vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; w=p.xz; p.y=level(p.xz,at.x,at.y,uTime)+.03; VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz; }
void fragment(){ float ax=abs(q.x), az=abs(q.y)/2.25; if(az<1.&&ax<.56*(1.-pow(az,2.2))) discard; /* no water in her */
	float n=texture(uN,w*.33+uTime*.010).r-.5, n2=texture(uN,w*1.35-uTime*.020).r-.5, n3=texture(uN,w*3.1+uTime*.014).r-.5, s=1.95-q.y;
	float arm=(1.-smoothstep(.0,.035+.012*s,abs(ax+n*.22-(.10+s*.215))))*smoothstep(.1,.9,s)*exp(-max(0.,s-1.2)*.40)*smoothstep(.44,.66,.5+n*.55+n2*.65);
	float back=-q.y-1.9, churn=back>0.?(1.-smoothstep(.04,.24+.05*back,ax+n2*.22))*smoothstep(0.,.3,back)*exp(-back*.62)*smoothstep(.46,.66,.5+n2*.6+n3*.55+.08*exp(-back)):0.;
	float a=go*max(arm*.50,churn*.46); if(a<.015) discard; ALBEDO=pow(vec3(.80,.88,.88),vec3(2.2)); ALPHA=a; }
