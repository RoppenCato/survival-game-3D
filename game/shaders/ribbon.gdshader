shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
/* the pale sweep a blade leaves: VERTEX.x along the way it has gone, VERTEX.y from the hand to the point.
   Seen edge on, as a level cut is from behind him, it would be a hair: it is never narrower than `wide` metres where it is fresh. */
global uniform vec4 uWx; uniform vec4 uA[40]; uniform vec4 uB[40]; uniform int uC=3; uniform float wide=.2; uniform float dull=0.; /* 1: the blade of one he fights */ varying vec2 vQ;
vec4 at(int i,float e){ int j=clamp(i,0,uC-1); vec4 a=uA[j]; return vec4(mix(a.xyz,uB[j].xyz,e),a.w); }
vec4 on(int j,float t,float e){ vec4 p=at(j-1,e), q=at(j,e), r=at(j+1,e), s=at(j+2,e); vec4 w=.5*(2.*q+(r-p)*t+(2.*p-5.*q+4.*r-s)*t*t+(3.*q-p-3.*r+s)*t*t*t); return vec4(w.xyz,clamp(mix(q.w,r.w,t),0.,1.)); }
void vertex(){
	float f=VERTEX.x*float(uC-1), e=VERTEX.y; int j=min(uC-2,int(f)); float t=f-float(j);
	vec4 w=on(j,t,e);
	mat3 V=mat3(VIEW_MATRIX);
	vec2 way=mix((V*(at(j+1,1.).xyz-at(j-1,1.).xyz)).xy,(V*(at(j+2,1.).xyz-at(j,1.).xyz)).xy,t);
	vec2 whole=(V*(at(uC-1,1.).xyz-at(0,1.).xyz)).xy;
	vec2 g=normalize(way+whole*.25+vec2(1e-5,0.)), across=vec2(-g.y,g.x);
	float has=dot((V*(on(j,t,1.).xyz-on(j,t,0.).xyz)).xy,across);
	// the blade's own side of its way, taken from the middle of the sweep so that it never turns over
	int m=uC/2; vec2 gm=normalize(whole+vec2(1e-5,0.)); float s=dot((V*(uB[m].xyz-uA[m].xyz)).xy,vec2(-gm.y,gm.x))<0.?-1.:1.;
	float more=max(wide*sqrt(w.w),s*has)*s-has;
	vec3 v=(VIEW_MATRIX*vec4(w.xyz,1.)).xyz;
	v.xy+=across*more*(e-.5);
	v.z+=.04;
	vQ=vec2(w.w,e);
	POSITION=PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){
	float a=vQ.x*vQ.x*smoothstep(0.,.6,vQ.y);
	float edge=smoothstep(.78,.90,vQ.y), rim=smoothstep(.93,.975,vQ.y);
	a*=mix(.62,1.,edge);
	ALBEDO=mix(mix(vec3(1.,.896,.694),vec3(1.,.97,.88),edge),vec3(.30,.17,.09),rim*.8);
	ALPHA=a*mix(.86,.60,rim);
	ALBEDO=mix(ALBEDO,mix(vec3(.70,.69,.62),vec3(.20,.14,.09),rim),dull); ALPHA*=mix(1.,.62,dull);
	// over snow a pale sweep is lost: there it is the blue of a shadow, its rim dark
	float snow=smoothstep(.3,.8,uWx.y); ALBEDO=mix(ALBEDO,mix(vec3(.30,.42,.60),vec3(.10,.13,.22),edge),snow); ALPHA=mix(ALPHA,min(1.,a*mix(.85,1.25,edge))*mix(1.,.5,dull),snow);
}
