shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* a stroke of wind, or of a blade, drawn in the air with a dry brush: UV.x along it, UV.y across it (1: the edge that goes first).
   head, tail: how far along it has been drawn and wiped out; k: how much of it is left */
global uniform vec4 uWx;
uniform float head=1.; uniform float tail=0.; uniform float k=1.; uniform float seed=0.; uniform float hairs=9.;
uniform vec3 tone=vec3(1.,.95,.82); uniform vec3 rim=vec3(.30,.17,.09); varying vec2 q;
float n1(float x){ float i=floor(x), f=fract(x); f=f*f*(3.-2.*f); return mix(fract(sin(i*91.7+seed)*437.5),fract(sin((i+1.)*91.7+seed)*437.5),f); }
void vertex(){ q=UV; }
void fragment(){
	float in0=smoothstep(tail-.001,tail+.16,q.x)*(1.-smoothstep(head-.10,head,q.x));
	float wide=pow(max(0.,sin(clamp(q.x,0.,1.)*PI)),.45);                        // it thins out toward both its ends
	float y=1.-(1.-q.y)/max(.05,wide);
	float hair=n1(y*hairs+n1(q.x*5.)*.9), dry=smoothstep(.18,.62,hair+y*.55-(1.-k)*.6);
	float body=smoothstep(0.,.55,y)*dry, edge=smoothstep(.80,.88,y)*(1.-smoothstep(.97,1.,y));
	float line=smoothstep(.90,.94,y)*(1.-smoothstep(.975,1.,y));
	ALBEDO=mix(tone,rim,line*.85); ALPHA=in0*step(0.,y)*k*clamp(body*.50+edge*.55,0.,1.);
	float snow=smoothstep(.3,.8,uWx.y); ALBEDO=mix(ALBEDO,mix(vec3(.30,.42,.60),vec3(.10,.13,.22),line),snow);
}
